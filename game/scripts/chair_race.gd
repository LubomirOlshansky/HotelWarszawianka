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
## Łucka: within MARK_R m the door's ring glows at RING (`set_mark`, gold), a start
## circle (start_circle.gd, as THE TAPCZAN's): driven into, the visit begins or its card asks. The run is a visit:
##   - the lobby (chair_lobby.gd): Pan Zenek's line (dialogue.json `chair_guard`), the league chips by the
##     saved progress, the day's bonus count, RACE and LEAVE; RACE takes the coffee fund once a visit
##     (`pay.fund` zł through the wallet, on the firm when it is short), the lift, the race;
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
##
## PR 3b "after hours" (chair-race.md 13.12, critique-2 items 17 and 19):
##   - the invite: a beer-pong game against the open-space crew at THE TAPCZAN (tapczan.gd keeps
##     `tapczan_office_played`; an older save with any pong win counts) is how the crew meets the player.
##     INVITE_AFTER s of free driving later (pacing.json `chairs`; the quiet after a finish and a hidden HUD
##     wait, the kit's `_hushed`), a COTAM note from the crew (dialogue.json `chair_invite`, the messenger's
##     green, messages.gd QUEST_LINE: a note, as the night club's pins, not a card of a run), [keep]
##     `chair_invited`, the map mark and the QUESTS row with its NEW mark (SHOW ON MAP is the row's own
##     button). Until then the map mark stays hidden; the ring and the pill still work at the door, and a
##     save that already raced (`chair_races`) is invited;
##   - after hours: from `after_hours.from` to `to` o'clock the floor is empty and the lobby's RACE is AFTER
##     HOURS: no fund, no slot, no bots, `laps` laps alone against the ghost of the best after-hours lap
##     (chair_ghost.gd's pose stream in [keep] `chair_ghost_<track>_r<rev>`, its time in [best]
##     `chair_ah_lap_<track>_r<rev>`: another rev's is never read), the league chip picks the medal times
##     (`medals`: bronze, silver, gold), each medal paying `medal_pay` once a save per league ([keep]
##     `chair_medal_<league>`, the best medal won, 0 to 3);
##   - the chairs: `skins` opened by a medal or a league's first win (worked out from the save, never kept
##     twice), picked in the lobby's YOUR CHAIR ([keep] `chair_skin`), drawn from skins.png.
## Flags (Circle Back): `:floor:38` (the 3D floor, also with the `chairs_3d` setting off: the lift goes to
## 38, `gp:floor:38` straight onto its grid; `:bot` lets the fast test pilot drive; `:off:a+b` turns 3D
## features off to find what a phone's driver chokes on: msaa, shadow, fog, cloth, anim, view, tape (the incident recorder); floor.gd `off`).
## Flags (PR 3b): `:night` (after hours at any hour), `:skins` (the lobby opens on YOUR CHAIR),
## --chairs=invite (the office's pong game counted at the join, the invite after 2 s).
##
## The story's chapter (F 2026-12-10: the chair race joins the story after padel, THE TAPCZAN stays a
## side quest; story_arc.json "chairs"): the activity describes its own questline (`story_def`, joined by
## story_quests.gd `add_own`). Aga from IT phones (`_call_card`, `_offer_card`), the run drives to the
## staff door first (`_drive`: the kit's target, the HUD's ✕ drops it), then the visit as by the pill.
## Meeting her at the door (`meet`) or the pill is the visit straight away. The chapter is done when a
## race of the visit is finished (SILVER; a win or after hours' gold medal: GOLD, `_bank_chapter`), and
## Zenek's goodbye hands off to the next chapter (`_bye_done`: the city back, then GRAJ / PÓŹNIEJ). A DEV
## or flag race (`_plain`) is never the chapter. Words: dialogue.json `chair_story`.
##
## Circle Back (docs/design/chair3d-spec.md), the 3D option of the same office: with the `chairs_3d` setting
## on (or `:floor:38` in the flag) the lobby's RACE opens the lift's panel, floor 45 (this pixel race) or
## floor 38 (scripts/chair3d/floor.gd, loaded with `load()` only then, so the gate off loads no 3D script or
## asset). Floor 38 keeps this host's contracts: `started` at GO takes the day's slot (shared by both floors),
## `finished` is booked once before its card, `closed` goes to Zenek's goodbye, and the city comes back the
## same way. Its records are kept under its own track id ("floor38"). Its Time Trial and Appeal take no slot
## and pay nothing by day (`_floor38_solo`); after hours floor 38's RACE is the Time Trial against the ghost
## of the best run, with medals paid once each like floor 45's (no fund, no slot). [keep]
## `chair_floor` remembers the last floor picked. `:tier:low|medium|high|ultra` forces only the floor profile.
##
## The pixel scenes (F 2026-12-24, skill pixel-scene): the first visit, and the story's, begin in a meeting on the
## floor (`chairs_out`): somebody has to take a task on, three chairs roll out, Kasia from HR looks up and asks where to (pixel_talk.gd; any
## answer, or none, leads to the race), and after the race comes her invitation (`chairs_back`), then Zenek. They show
## from the lift, by day only (after hours nobody is there), never in a replay, a DEV race or a scripted visit.
##
## Cost idle: a distance test 4 times a second; the ring (one beacon) only within MARK_R m; one map mark;
## the invite's countdown (a few compares a frame until it is sent).

const Tiers := preload("res://scripts/tiers.gd")
## The race (with its rules and art) and the lobby: 6,000 lines loaded as the player first goes in (`_make_views`),
## not with the game (check_load_memory.gd).
const MATCH := "res://scripts/chair_match.gd"
const LOBBY := "res://scripts/chair_lobby.gd"
const MapMarkers := preload("res://scripts/map_markers.gd")
const MapIcons := preload("res://scripts/map_icons.gd")
const Table := preload("res://scripts/chair_table.gd")
const Lang := preload("res://scripts/lang.gd")
const Messages := preload("res://scripts/messages.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Ghost := preload("res://scripts/chair_ghost.gd")
const Lines := preload("res://scripts/quest_lines.gd")

const STEERS := ["slide", "point"]
const START_WAIT := 20.0
## The staff door (chair-race.md 13.3, measured from centrum.json's roads): the ring on the service
## drive's north edge off Łucka, 2 m off its centre line, and the door in the tower's south face behind it
## (spire_staff_door.gd dresses it).
const RING := Vector2(-2712.5, 237.6)
const DOOR := Vector2(-2719.6, 230.4)
const MARK_R := 120.0
const PILL := "chairs"
## The saved league ladder's rungs in order (the gentle profile is STAŻ's until the first win).
const RUNGS := ["staz", "etat", "zarzad"]
## Floor 38 Solo 1 (Trial, Ghost 1, CB1) shipped under save suffix r2.
const FLOOR38_SOLO_SAVE_REV := 2
## The way in from Łucka (centrum.json's roads: the 4.5 m service spur and drive), for the probe's rays.
const DRIVE_IN: Array[Vector2] = [Vector2(-2684.6, 253.0), Vector2(-2685.4, 247.8), Vector2(-2689.0, 239.0),
		Vector2(-2693.0, 235.2), Vector2(-2700.0, 236.4), RING]
## The story chapter's id (story_arc.json) and how long its handoff card waits (s).
const STORY_ID := "chairs"
const HANDOFF_LIFE := 30.0
## The story run's drive ends this close to the ring (m), at any speed.
const ARRIVE_R := 16.0
## A visit played by the decent script (--chairs=door:bot, lobby:bot): its presses' delays (s).
const AUTO_PRESS := 1.0
## PR 3b: the invite's wait in s of free driving (pacing.json `chairs`), the quest row's id and its NEW mark.
static var INVITE_AFTER: Vector2 = Pacer.span("chairs", "invite_after")
const ROW_ID := "job_chairs"
const MEDALS := 3
## Kasia from HR: her words (dialogue.json) and the answers in their order; saying nothing is the right one.
const KASIA_WORDS := "chair_kasia"
const KASIA_ANSWERS: Array[String] = ["space", "dropped", "nothing"]
## COTAM's green (street_meet.gd's, the messenger parody's pins).
const COTAM_GREEN := Color("#2fd36b")

## The race full screen (chair_match.gd) and the lobby (chair_lobby.gd), made on the first visit; null until then.
var race_view: Node
var lobby: Node
## Circle Back's floor 38 view (floor.gd), made only when the `chairs_3d` gate is on; null otherwise.
var floor3d: CanvasLayer
## The floor this race is on (45 pixel, 38 the 3D one) and whether floor 38 is offered.
var _floor_no := 45
var _three_d := false
## The graphics level in use (main.gd `quality`, tiers.gd) and the settings: the gate is read each time the
## lift's panel opens, so a phone whose Auto drops to Medium after the join offers floor 45 only.
var _quality: Callable
var _settings: Variant
## Where the 3D floor's view goes when it is first needed (the HUD's parent).
var _parent: Node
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
## PR 3a: the lane graph (the probe), the ring and the visit's state.
var graph: RefCounted
var _poll := 0.0
var _mark_on := false
## This run is a visit through the door (the lobby, the pay) rather than a DEV race.
var _visit := false
## The offer card up is the staff door's own (`enter_circle`).
var _at_door := false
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
## PR 3b: this visit's race is after hours; the invite's countdown (-1 none yet; it runs while free).
var _after := false
var _invite_t := -1.0
## This visit opened with the meeting, so it closes with the invitation; Kasia while she asks.
var _filmed := false
var talk: PixelTalk
var _told := false
## The story run's first stage: driving to the staff door (the call taken); a DEV or flag race (never
## the chapter); the chapter that follows on the handoff card ("" none).
var _drive := false
var _plain := false
var _handoff := ""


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
	default_result = Result.NONE  # the chapter is done only by a finished race (`_bank_chapter`)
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
	_settings = ctx.settings
	_quality = ctx.quality
	_three_d = int(_opts.get("floor", 0)) == 38
	return true


## Floor 38 offered now: the flag's `floor:38`, or the setting on at the level in use (High and up).
func floors_on() -> bool:
	return _three_d or floors_now(_settings, _quality)


## The gate as it stands now: the settings' `chairs_3d` and the level `quality` returns at this call.
static func floors_now(settings: Variant, quality: Callable) -> bool:
	var on: bool = settings != null and "chairs_3d" in settings and bool(settings.get("chairs_3d"))
	return offers_3d(on, int(quality.call()) if quality.is_valid() else Tiers.HIGH)


## Circle Back's floor 38 is offered when the setting is on and the phone draws at High or above;
## Low and Medium (Auto's choice for weak phones) keep the pixel race, the fallback (release thread,
## 2026-12-18), and never load the 3D art.
static func offers_3d(setting_on: bool, level: int) -> bool:
	return setting_on and level >= Tiers.HIGH


## The flag's options: {"go": true for `gp`, "mode" "door" or "lobby" (PR 3a), "bot", "seed", "feel", "steer", "track", "zoom", "league", "items",
## "hazards"}.
static func parse(flag: String) -> Dictionary:
	var out := {}
	var parts := flag.split(":")
	if parts.is_empty() or not parts[0] in ["gp", "door", "lobby", "invite"]:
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
			"bot", "hold", "night", "skins", "book", "trial":
				out[k] = true
				i += 1
				continue
			"seed":
				out["seed"] = int(v)
			"feel":
				if v in Table.FEELS:
					out["feel"] = v
			"steer":
				if v in STEERS:
					out["steer"] = v
			"track":
				if v in Table.TRACKS:
					out["track"] = v
			"zoom":
				out["zoom"] = clampf(float(v), Table.ZOOM_MIN, Table.ZOOM_MAX)
			"league":
				if v in Table.LEAGUES:
					out["league"] = v
			"items", "hazards":
				out[k] = v != "0"
			"floor":
				out["floor"] = 38 if int(v) == 38 else 45
			"tier":
				var tier := Tiers.floor38_flag(v)
				if tier >= 0:
					out["tier"] = tier
			"off":
				out["off"] = v.split("+", false)
			_:
				push_warning("chair_race.gd: unknown --chairs part '%s'" % k)
				i += 1
				continue
		i += 2
	return out


func setup(world: Node3D) -> void:
	super.setup(world)
	# On the root viewport beside the HUD, as THE TAPCZAN's pong view: the city's SubViewport, where
	# this activity lives, stops drawing while the race plays.
	var parent: Node = hud.get_parent() if hud != null and hud.get_parent() != null else self
	_parent = parent
	if _three_d:
		_make_floor3d(parent)
	hud.context_pressed.connect(func(who: String) -> void:
		if who == PILL and phase == Phase.IDLE:
			hud.hide_pill()
			enter())
	_put_mark()
	var panel: Variant = hud.get("settings_panel")
	if panel is Control and (panel as Control).has_signal("changed"):
		(panel as Control).connect("changed", func(key: String, _v: Variant) -> void:
			if key == "chairs":
				_ask_in.call_deferred())


## The race's view and the lobby, on the first visit.
func _make_views() -> void:
	if race_view != null:
		return
	race_view = load(MATCH).new()
	race_view.name = "ChairMatch"
	race_view.log_on = log_on
	_parent.add_child(race_view)
	race_view.finished.connect(_on_finished)
	race_view.closed.connect(_on_closed)
	race_view.sound = func(n: String, gain: float, pitch: float) -> void:
		if sfx != null and sfx.has_method("play"):
			sfx.play(n, gain, pitch)
	race_view.cue = func(n: String) -> void:
		if hud != null and hud.has_method("cue"):
			hud.cue(n)
	race_view.started.connect(_on_started)
	lobby = load(LOBBY).new()
	lobby.name = "ChairLobby"
	lobby.log_on = log_on
	_parent.add_child(lobby)
	lobby.race_pressed.connect(_on_race_pressed)
	lobby.leave_pressed.connect(_on_leave_pressed)
	lobby.lift_done.connect(_from_lift)
	lobby.skin_picked.connect(func(id: String) -> void:
		if wallet != null and id in skins_open(wallet):
			wallet.call("keep_set", "chair_skin", id))
	lobby.bye_done.connect(_bye_done)
	lobby.floor_pressed.connect(_on_floor_pressed)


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
		"invite":
			# The office's pong game counted now; the invite follows 2 s of free driving.
			if wallet != null and not invited(wallet):
				wallet.call("keep_set", "tapczan_office_played", 1)
				_invite_t = 2.0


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
			_plain = true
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
	var words := Table.ui(_request_toast)
	hud.toast(str(words[0]), str(words[1]), Messages.ALERT)
	_request_toast = ""


## Let the director start the race on the first free tick, then forget an old request.
func _idle_tick(dt: float) -> void:
	if _flag_start_pending and not _airborne() and start_blocker.call() == "":
		_plain = true
		start()
		return
	if _visit_pending and not _airborne() and start_blocker.call() == "":
		_visit_pending = false
		enter()
		return
	_door_tick(dt)
	_invite_tick(dt)
	if _pending_start > 0.0:
		_pending_start = maxf(0.0, _pending_start - dt)
		if _pending_start == 0.0:
			_request_toast = ""
			_log("queued start expired")
		elif not _airborne() and start_blocker.call() == "":
			_log("queued start ready")
			_plain = true
			start()
			return
	if _request_toast != "":
		_show_request_toast()


func _begin() -> void:
	_flag_start_pending = false
	_pending_start = 0.0
	_request_toast = ""
	if not _visit and not _plain:
		_drive_to_door()
		return
	_go_in()


## The story's call taken: the drive to the staff door, with the kit's target and the ✕.
func _drive_to_door() -> void:
	_drive = true
	if wallet != null and not invited(wallet):
		wallet.call("keep_set", "chair_invited", 1)
		_put_mark()
	set_target(RING)
	status(Lang.pick(str(_sw("name")[0]), str(_sw("name")[1])), "", "", _sw("drive"), 0.0)
	_log("story: driving to the staff door")


## The story run at the door: within ARRIVE_R of the ring at any speed, on the ground, the visit begins.
func _run_tick(_dt: float) -> void:
	if not _drive or not vehicle.is_valid():
		return
	var v: Array = vehicle.call()
	var p: Vector3 = v[0]
	if bool(v[2]) or Vector2(p.x, p.z).distance_to(RING) > ARRIVE_R:
		return
	_drive = false
	hide_status()
	clear_target()
	_visit = true
	_log("story: at the staff door")
	_go_in()


## Into the floor: the HUD and the car away, the city off, then the lobby (a visit) or the race.
func _go_in() -> void:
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
	_make_views()
	race_view.visit = _visit
	_floor_no = 38 if floor3d != null and int(_opts.get("floor", 0)) == 38 else 45
	if _visit:
		_fund_paid = false
		_fund_due = 0
		_slot = -1
		_visit_races = 0
		_race_open = false
		_visit_won = false
		_promoted = false
		_after = false
		_filmed = false
		_picked = top_league(wallet)
		_show_lobby()
		_log("in: the lobby (visit), wallet %d zł" % _zl())
		return
	_start_race(false)


## A race on the canvas: the DEV page's (the session's ladder) or the visit's (the picked league).
func _start_race(again: bool) -> void:
	if phase != Phase.RUN:
		return
	if _floor_no == 38 and floor3d != null:
		_start_floor38()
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
	race_view.zoom = float(_opts.get("zoom", Table.ZOOM_DEFAULT))
	race_view.league = str(_opts.get("league", _league))
	if _visit:
		race_view.league = race_league(_picked, wallet)
	race_view.after = _after
	race_view.skin = skin_of(wallet) if _visit else "office"
	race_view.ghost = PackedByteArray()
	race_view.ghost_t = INF
	if _after:
		race_view.league = _picked
		race_view.targets = medal_times(_picked)
		race_view.ghost = ghost_of(wallet, race_view.track)
		race_view.ghost_t = wallet.call("best_time", ah_key(race_view.track)) if not race_view.ghost.is_empty() else INF
		if race_view.hour >= 6.0 and race_view.hour < 21.0:
			race_view.hour = 22.0  # `:night` by day: the floor's night look all the same
	race_view.items = bool(_opts.get("items", true))
	race_view.hazards = bool(_opts.get("hazards", true))
	race_view.start(int(_opts.get("seed", 0)), again)
	_log("in: league %s" % race_view.league)


func _on_finished(r: Dictionary) -> void:
	if r.has("frames"):
		var f: Dictionary = r["frames"]
		_log("frames: floor 38, %d frames, p50 %.2f ms, p95 %.2f ms, p99 %.2f ms, draws up to %d" % [int(f.get("n", 0)),
			float(f.get("p50", 0.0)), float(f.get("p95", 0.0)), float(f.get("p99", 0.0)), int(f.get("draws", 0))])
	if _visit:
		if not _race_open:
			return
		# One save for the whole settlement (audit, #1692): the records, the ghost (up to ~53 KB of text), the
		# medals and the floor's own kept values land together.
		var hold := wallet != null and wallet.has_method("hold_save")  # test wallets have no batching
		if hold:
			wallet.call("hold_save")
		var keep_v: Variant = r.get("keep", {})
		if keep_v is Dictionary:
			for key: Variant in keep_v:
				_floor38_keep(str(key), (keep_v as Dictionary)[key])
		_visit_finished(r)
		if hold:
			wallet.call("release_save")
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
		# LIFT DOWN or the ✕: the invitation when the visit began with the meeting, Zenek's goodbye, then the car.
		if _filmed and _visit_races > 0:
			_filmed = false
			var film: Array[String] = ["chairs_back"]
			play_scenes(film, _say_bye)
			return
		_say_bye()
		return
	finish()


## Zenek's goodbye after a race.
func _say_bye() -> void:
	var tag := "bye_won" if _visit_won else "bye_lost"
	if _promoted:
		tag = "league"
	elif _after:
		tag = "bye_night"
	lobby.show_bye(_guard(tag))
	if _auto():
		_auto_t = 0.0


# --- the pixel scenes ------------------------------------------------------------------------------

## The meeting shows on this visit: the story's, or the save's first, by day, played by a person.
func _films() -> bool:
	if not _visit or _after or _auto() or autopilot or replay_run or not _scene_up.is_valid():
		return false
	return run_story != "" or int(_keep(wallet).get("chair_races", 0)) == 0


## The lift is up: the meeting first, or straight to the grid.
func _from_lift() -> void:
	_filmed = _films()
	if not _filmed:
		_start_race(false)
		return
	var film: Array[String] = ["chairs_out"]
	play_scenes(film, _kasia)


## Kasia looks up. Without her pictures the race just starts.
func _kasia() -> void:
	if phase != Phase.RUN:
		return
	_told = false
	talk = PixelTalk.new("kasia", dialogue)
	talk.answered.connect(_kasia_heard)
	if not show_talk(talk, _kasia_gone):
		talk = null
		_start_race(false)
		return
	talk.ask("kasia", _kasia_says("where"), KASIA_ANSWERS.map(_kasia_says), KASIA_ANSWERS.find("nothing"))


## A line of hers or an answer to her, [pl, en].
func _kasia_says(what: String) -> Array:
	return (dialogue.line(KASIA_WORDS, what, true) as Array).slice(0, 2)


## Her one reply to the answer; after it, or when the player turns away, the chairs roll on.
func _kasia_heard(i: int) -> void:
	if _told or i == PixelTalk.LEFT:
		talk.close()
		return
	_told = true
	talk.ask("kasia", _kasia_says(KASIA_ANSWERS[i] + "_re"), [_kasia_says("go")])


func _kasia_gone() -> void:
	talk = null
	_start_race(false)


func _ended() -> void:
	_back_to_city()
	_at_door = false
	_visit = false
	_drive = false
	_plain = false
	_handoff = ""
	_auto_t = -1.0
	_log("out: the city drawn again")


## The floor left: the race and the lobby down, the city, the HUD and the car back (twice is harmless).
func _back_to_city() -> void:
	if race_view != null and race_view.inside:
		race_view.leave()
	if floor3d != null and floor3d.inside:
		floor3d.leave()
	if lobby != null:
		lobby.hide_all()
	if _city_drawn.is_valid():
		_city_drawn.call(true)
	hud.visible = _hud_was
	if _car_body != null:
		_car_body.process_mode = Node.PROCESS_MODE_INHERIT


## The match has its own ✕ (the HUD's is hidden with the HUD); the story's drive to the door has the HUD's.
func _can_abort() -> bool:
	return _drive


func stop_spot() -> Vector3:
	return Vector3.INF


## On foot during the visit (venues.gd), including the lobby, lift and goodbye.
func inside() -> bool:
	return phase == Phase.RUN and ((race_view != null and race_view.inside) or (floor3d != null and floor3d.inside)
			or (_visit and lobby != null and lobby.showing()))


## No camera of its own: the city is not drawn while it plays.
func view(_c: Camera3D, _pitch: float, _dt: float) -> bool:
	return false


# --- PR 3a: the staff door ------------------------------------------------------------------------

## Into the lobby (the pill, or a flag).
func enter() -> void:
	if phase != Phase.IDLE:
		return
	if wallet != null and not invited(wallet):
		# PR 3b: found the door without the invite: invited now, the mark goes up.
		wallet.call("keep_set", "chair_invited", 1)
		_put_mark()
	_visit = true
	start()


## The staff door's ring driven into: chosen, the visit begins; else its own card, which is never the chapter's.
func enter_circle(at: Vector2, go: bool) -> void:
	if go:
		enter()
		return
	_at_door = true
	call_origin = CallOrigin.PLAYER  # a no here is no answer to Aga
	super(at, false)


func _invite_id() -> String:
	return "" if _at_door else super()


func start() -> void:
	if _at_door:  # the door's card was taken: in, as by the button
		_at_door = false
		_visit = true
		if wallet != null and not invited(wallet):
			wallet.call("keep_set", "chair_invited", 1)
			_put_mark()
	super()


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
			set_mark(Vector3(RING.x, _ground(RING), RING.y), StartCircle.R, UiKit.GOLD)
		elif _mark != null:
			_mark.visible = false
	circle_tick(RING if want_mark else Vector2.INF, PILL, Table.ui("enter"), bool(opening_settled.call()))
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
	var t: Dictionary = Table.table().get("pay", {})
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
	var rev := int(Table.table().get("rev", 1))
	return ["chair_gp_lap_%s_r%d" % [track_id, rev], "chair_gp_%s_r%d" % [track_id, rev]]


## A line of `chair_guard` (tag) in the player's language.
func _guard(tag: String) -> String:
	if dialogue == null or not dialogue.has_method("line"):
		return ""
	var l: Array = dialogue.call("line", "chair_guard", tag, true)
	return Lang.pick(str(l[0]), str(l[1])) if l.size() >= 2 else ""


func _fund() -> int:
	return int((Table.table().get("pay", {}) as Dictionary).get("fund", 20))


## The lobby's state for chair_lobby.gd, and Zenek's line for it.
func _show_lobby() -> void:
	var slots := int((Table.table().get("pay", {}) as Dictionary).get("slots", 3))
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
	var night := night_now()
	if night:
		tag = "door" if int(k.get("chair_races", 0)) == 0 and not k.has("chair_medal_staz") else "night"
	var race := Table.ui("race_go")
	if night:
		race = Table.ui("after_hours")
	elif not _fund_paid:
		race = Table.ui("race_btn") if _zl() >= _fund() else Table.ui("race_free")
	var rw := Lang.pick(str(race[0]), str(race[1]))
	if rw.contains("%d"):
		rw = rw % _fund()
	var floors := floors_on()
	if floors and floor3d == null:
		_make_floor3d(_parent)  # the first time the panel may offer it: no 3D asset is read before
	if floors and floor3d != null:
		floor3d.warm()  # its art loads on a worker thread while the panel is up (shared_art.gd)
	lobby.pt = race_view.pt
	lobby.hour = float(clock.call()) if clock.is_valid() else 12.0
	lobby.show_lobby({"line": _guard(tag), "open": open_leagues(wallet), "league": _picked, "race": rw,
			"bonus": [maxi(0, slots - used), slots], "night": night, "medals": medals_of(wallet), "skin": skin_of(wallet),
			"skins": skin_rows(wallet), "floors": floors, "floor": int(k.get("chair_floor", 45))})
	if bool(_opts.get("skins", false)):
		lobby.show_skins(true)
	if _auto():
		_auto_t = 0.0


func _tick(dt: float) -> void:
	if _auto_t < 0.0 or phase != Phase.RUN:
		return
	_auto_t += dt
	if _auto_t < AUTO_PRESS:
		return
	_auto_t = -1.0
	if lobby.screen == lobby.Screen.LOBBY:
		lobby.press_race()
		if lobby.screen == lobby.Screen.PANEL:
			_auto_t = 0.0  # Circle Back's panel: the floor is pressed a moment later
	elif lobby.screen == lobby.Screen.PANEL:
		lobby.press_floor(38 if int(_opts.get("floor", 0)) == 38 else 45)
	elif lobby.screen == lobby.Screen.BYE:
		lobby.tap(Vector2.ZERO)


## RACE: the coffee fund once a visit (on the firm when short), then the lift.
func _on_race_pressed(league: String, remember_floor := false) -> void:
	if phase != Phase.RUN or not _visit:
		return
	_picked = league if league in open_leagues(wallet) else top_league(wallet)
	_after = night_now()
	# Floor 38 pays at its first Cup's GO. The lift and its solo modes are free.
	var fee := _fund_price() if _floor_no == 45 else 0
	if fee > 0:
		var refusal: String = wallet.call("commit_shop", fee, func() -> void:
			if remember_floor:
				wallet.call("keep_progress", "chair_floor", _floor_no))
		if refusal != "":
			return
	elif remember_floor and wallet != null:
		wallet.call("keep_set", "chair_floor", _floor_no)
	if _floor_no == 45:
		_note_fund(fee)
	lobby.show_lift(_floor_no)


## The fund is on the firm when the wallet is short.
func _fund_price() -> int:
	return _fund() if not _fund_paid and not _after and _zl() >= _fund() else 0


func _note_fund(price: int) -> void:
	if _fund_paid or _after:
		return
	_fund_paid = true
	_fund_due = price
	_log("coffee fund: %s, wallet %d -> %d" % ["%d zł" % price if price > 0 else "on the firm", _zl() + price, _zl()])


func _on_leave_pressed() -> void:
	if phase != Phase.RUN:
		return
	if _visit_races == 0:
		finish()
		return
	lobby.show_bye(_guard("bye_night" if _after else ("bye_won" if _visit_won else "bye_lost")))


## GO (a race begins, a rematch too): the visit takes the day's next paid slot now, so a ✕ uses it.
func _on_started(again: bool) -> void:
	if not _visit or wallet == null:
		return
	if _floor_no == 38 and floor3d.mode != "cup":
		# Circle Back's Time Trial and Appeal: alone, unpaid by day (the web game's "No wallet changes").
		_race_open = true
		_log("go: floor 38 %s%s, ghost %s" % [floor3d.mode, " (again)" if again else "",
				"%.2f s" % floor3d.ghost_t if floor3d.ghost_t < INF else "none"])
		return
	if _after:
		_race_open = true
		_log("go: after hours%s, league %s, ghost %s" % [" (again)" if again else "", _picked,
				"%.2f s" % race_view.ghost_t if race_view.ghost_t < INF else "none"])
		return
	var day := today()
	var slots := int((Table.table().get("pay", {}) as Dictionary).get("slots", 3))
	var used := slots_used(wallet, day)
	var facts := {"chair_day": day, "chair_paid": used + int(used < slots), "chair_rev": int(Table.table().get("rev", 1))}
	var kept: Dictionary = wallet.get("keep")
	var fee := _fund_price() if _floor_no == 38 else 0
	if fee > 0:
		var refusal: String = wallet.call("commit_shop", fee, func() -> void: kept.merge(facts, true))
		if refusal != "":
			floor3d.refuse_start()
			return
	else:
		kept.merge(facts, true)
		if wallet.has_method("save"):
			wallet.call("save")
	if _floor_no == 38:
		_note_fund(fee)
	_slot = used if used < slots else -1
	_race_open = true
	_log("go: %s, slot %s of the day's %d" % ["rematch" if again else "race", str(_slot + 1) if _slot >= 0 else "none (spent)", slots])


## The visit's race is over (its card, or the ✕): the counts, the leagues, the pay, the records and the slip.
func _visit_finished(r: Dictionary) -> void:
	if not _race_open:
		return
	_race_open = false
	if _floor_no == 38 and str(r.get("mode", "cup")) != "cup":
		if str(r.get("mode", "")) != "test":  # a test drive keeps nothing
			_floor38_solo(r)
		return
	if _floor_no == 38 and bool(r.get("finished", false)):
		_floor38_credit(int(r.get("bonus", 0)))
	if _after:
		_after_finished(r)
		return
	var skins_before := skins_open(wallet)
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
	_bank_chapter(done, Result.GOLD if won else Result.SILVER, zl, respect)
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
			"record": _records(r) if done else "", "lines": _new_skins(skins_before)}
	_log("pay: P%d %s, slot %s, double %s, league first %s: %d zł + %d respect, fund %d, wallet %d -> %d" % [place,
			"finished" if done else "not finished", str(_slot + 1) if _slot >= 0 else "none", str(_slot == 0 and done),
			str(league_first), zl, respect, _fund_due, before, _zl()])
	_fund_due = 0
	_active_view().slip = slip
	# A rematch from the card runs the picked rung (STAŻ proper after the first win).
	race_view.league = race_league(_picked, wallet)


## The records of a finished race under the tune's rev (wallet.gd at 0.01 s); the card's headline: the race
## record's gain, else the lap record's, else FIRST RECORD on the first time the race is kept ("" none).
func _records(r: Dictionary) -> String:
	var track_id := str(r.get("track", "tour"))
	var keys := record_keys(track_id)
	var step := 0.01
	var board_key := ""
	if track_id == "floor38":
		var config: Dictionary = r.get("cup_config", {})
		if config.get("rules") != "v2":
			return ""
		board_key = floor3d.cup_board_key(config.level, config.duel)
		keys = floor3d.cup_record_keys(board_key)
		step = 0.001
	var lap_prev: float = wallet.call("best_time", keys[0])
	var race_prev: float = wallet.call("best_time", keys[1])
	var t := float(r.get("time", INF))
	var lap := float(r.get("best_lap", INF))
	var key := ""
	var gain := 0.0
	if is_finite(t) and bool(wallet.call("record", keys[1], t, step)):
		key = "record_new" if race_prev < 0.0 else "record_race"
		gain = race_prev - snappedf(t, step)
	if is_finite(lap) and bool(wallet.call("record", keys[0], lap, step)) and key != "record_race" and lap_prev >= 0.0:
		key = "record_lap"
		gain = lap_prev - snappedf(lap, step)
	if not board_key.is_empty():
		floor3d.cup_bests[board_key] = _floor38_best(board_key)
	if key == "":
		return ""
	_log("record: %s, race %.3f (was %.3f), lap %.3f (was %.3f)" % [key, t, race_prev, lap, lap_prev])
	var w := Table.ui(key)
	var pl := str(w[0])
	var en := str(w[1])
	if key != "record_new":
		var shown := "%.3f" % gain if step == 0.001 else "%.2f" % gain
		pl = pl % shown.replace(".", ",")
		en = en % shown
	return Lang.pick(pl, en)


# --- PR 3b: the invite, after hours, the chairs, QUESTS ----------------------------------------

static func _keep(w: Node) -> Dictionary:
	var k: Variant = w.get("keep") if w != null else null
	return k if k is Dictionary else {}


## Invited: the COTAM note came, or the save already raced (an old save keeps its mark).
static func invited(w: Node) -> bool:
	var k := _keep(w)
	return int(k.get("chair_invited", 0)) == 1 or int(k.get("chair_races", 0)) > 0


## The crew has met the player: a pong game against the open-space crew at THE TAPCZAN, or (an older save,
## from before that was kept) any pong game won (critique-2 item 19).
static func invite_ready(w: Node) -> bool:
	if w == null or invited(w):
		return false
	var jobs: Variant = w.get("jobs")
	return int(_keep(w).get("tapczan_office_played", 0)) == 1 or (jobs is Dictionary and int((jobs as Dictionary).get("pong", 0)) >= 1)


## The staff door's mark on both maps (a swivel chair, SERVICE layer, group "chairs") once invited.
func _put_mark() -> void:
	if hud == null or hud.get("markers") == null:
		return
	var marks: Array = []
	if invited(wallet):
		marks.append({"key": "door", "layer": MapMarkers.Layer.SERVICE, "at": RING, "colour": UiKit.GOLD,
				"shape": MapIcons.POI_CHAIR, "group": "chairs"})
	hud.markers.put_all("chairs", marks)


## The invite's countdown (idle): it starts when the crew has met the player and runs only while the
## player drives free on the ground with the HUD up and no quiet after a finish; then the COTAM note.
func _invite_tick(dt: float) -> void:
	if wallet == null or not invite_ready(wallet):
		return
	if _invite_t < 0.0:
		_invite_t = randf_range(INVITE_AFTER.x, INVITE_AFTER.y)
		_log("invite: the crew met the player, the note in %.0f s" % _invite_t)
	if _airborne() or not hud.visible or _hushed() or not free_now.call():
		return
	_invite_t -= dt
	if _invite_t > 0.0:
		return
	send_invite()


## The COTAM note from the crew, the save's `chair_invited`, the mark and QUESTS' NEW row.
func send_invite() -> void:
	var line: Array = dialogue.call("line", "chair_invite", "", false) if dialogue != null and dialogue.has_method("line") else []
	var body := Lang.pick(str(line[0]), str(line[1])) if line.size() >= 2 else ""
	var intro: Variant = wallet.get("intro")
	if intro is Dictionary:
		(intro as Dictionary)[QuestBook.NEW_KEY + ROW_ID] = 1
	wallet.call("keep_set", "chair_invited", 1)
	_invite_t = -1.0
	_put_mark()
	if not (intro is Dictionary and QuestBook.StoryArc.next_id(intro, wallet.jobs) == STORY_ID):
		var who := Table.ui("invite_from")
		hud.show_note("COTAM · %s" % Lang.pick(str(who[0]), str(who[1])), body, COTAM_GREEN, Messages.QUEST_LINE)
	print("chairs: invite: the map mark is up")
	if bool(_opts.get("book", false)):
		# `--chairs=invite:book` (shots): the QUESTS screen's jobs tab 4 s after the note, the new row on it.
		get_tree().create_timer(4.0).timeout.connect(func() -> void:
			hud.map_pressed.emit()
			if hud.full_map_open():
				hud.full_map.open_screen("jobs", "job_chairs"))


## After hours now: the clock in chair_race.json `after_hours` [from, to) (or `:night`).
func night_now() -> bool:
	return bool(_opts.get("night", false)) or is_night(float(clock.call()) if clock.is_valid() else 12.0)


static func is_night(h: float) -> bool:
	var ah: Dictionary = Table.table().get("after_hours", {})
	var a := float(ah.get("from", 21))
	var b := float(ah.get("to", 6))
	return h >= a or h < b if a > b else (h >= a and h < b)


## A league's medal lap times [bronze, silver, gold].
static func medal_times(league: String) -> Array:
	return ((Table.table().get("after_hours", {}) as Dictionary).get("medals", {}) as Dictionary).get(league, [])


## The medal (0 none, 1 bronze .. 3 gold) a lap of `lap` s wins in `league` (snapped to 0.01 s first).
static func medal_of(league: String, lap: float) -> int:
	var t := medal_times(league)
	var m := 0
	for i in t.size():
		if snappedf(lap, 0.01) <= float(t[i]):
			m = i + 1
	return m


## The best medal won in each league {staz: 0..3, ...}.
static func medals_of(w: Node) -> Dictionary:
	var out := {}
	for lg: String in RUNGS:
		out[lg] = int(_keep(w).get("chair_medal_" + lg, 0))
	return out


## The after-hours best lap's key in [best] and the ghost's in [keep], under the tune's rev.
static func ah_key(track_id: String) -> String:
	return "chair_ah_lap_%s_r%d" % [track_id, _solo_save_rev(track_id)]


static func ghost_key(track_id: String) -> String:
	return "chair_ghost_%s_r%d" % [track_id, _solo_save_rev(track_id)]


static func _solo_save_rev(track_id: String) -> int:
	return FLOOR38_SOLO_SAVE_REV if track_id == "floor38" else int(Table.table().get("rev", 1))


## The saved ghost of `track_id` under this rev (empty when none: another rev's key is never read).
static func ghost_of(w: Node, track_id: String) -> PackedByteArray:
	return Ghost.from_text(str(_keep(w).get(ghost_key(track_id), "")))


## The chairs the save has opened, in order (the office chair always).
static func skins_open(w: Node) -> PackedStringArray:
	var sk: Dictionary = Table.table().get("skins", {})
	var k := _keep(w)
	var best_medal := 0
	for lg: String in RUNGS:
		best_medal = maxi(best_medal, int(k.get("chair_medal_" + lg, 0)))
	var out := PackedStringArray()
	for id: String in sk.get("order", ["office"]):
		var u: Array = (sk.get(id, {}) as Dictionary).get("unlock", [])
		var open := u.is_empty()
		if u.size() == 2 and str(u[0]) == "medal":
			open = best_medal >= int(u[1])
		elif u.size() == 2 and str(u[0]) == "first":
			open = k.has("chair_first_" + str(u[1]))
		if open:
			out.append(id)
	return out


## The picked chair (the office chair when the kept one is not open, or unknown).
static func skin_of(w: Node) -> String:
	var id := str(_keep(w).get("chair_skin", "office"))
	return id if id in skins_open(w) else "office"


## YOUR CHAIR's rows: [id, open, name, what opens it] in the player's language.
static func skin_rows(w: Node) -> Array:
	var sk: Dictionary = Table.table().get("skins", {})
	var open := skins_open(w)
	var out: Array = []
	for id: String in sk.get("order", ["office"]):
		var u: Array = (sk.get(id, {}) as Dictionary).get("unlock", [])
		var nm := Table.ui("skin_" + id)
		var how := Table.ui("unlock_%s_%s" % [str(u[0]), str(u[1]) if u[1] is String else str(int(u[1]))]) if u.size() == 2 else ["", ""]
		out.append([id, id in open, Lang.pick(str(nm[0]), str(nm[1])), Lang.pick(str(how[0]), str(how[1]))])
	return out


## The slip's lines for chairs opened since `before`.
func _new_skins(before: PackedStringArray) -> Array:
	var out: Array = []
	for id in skins_open(wallet):
		if not id in before:
			var nm := Table.ui("skin_" + id)
			var w := Table.ui("slip_skin")
			out.append(Lang.pick(str(w[0]) % str(nm[0]), str(w[1]) % str(nm[1])))
			_log("skin open: %s" % id)
	return out


## An after-hours session is over (its card, or the ✕): the best lap kept with its ghost when it beats the
## saved one (under the rev), the medals of the picked league paid once each, the medal slip.
func _after_finished(r: Dictionary) -> void:
	var before := skins_open(wallet)
	var hold := wallet.has_method("hold_save")
	if hold:
		wallet.hold_save()
	var lap := float(r.get("best_lap", INF))
	var tr := str(r.get("track", "tour"))
	var prev: float = wallet.call("best_time", ah_key(tr))
	var head := ""
	var g: PackedByteArray = r.get("ghost", PackedByteArray())
	if lap < INF and bool(wallet.call("record", ah_key(tr), lap, 0.01)):
		if not g.is_empty():
			wallet.call("keep_set", ghost_key(tr), Ghost.to_text(g))
		var w := Table.ui("ghost_first" if prev < 0.0 else "ghost_record")
		head = Lang.pick(str(w[0]), str(w[1]))
		if prev >= 0.0:
			var gain := prev - snappedf(lap, 0.01)
			head = Lang.pick(str(w[0]) % ("%.2f" % gain).replace(".", ","), str(w[1]) % ("%.2f" % gain))
	var medal_key := "chair_medal_" + _picked
	var keep := _keep(wallet)
	var had := int(keep.get(medal_key, 0))
	var got := medal_of(_picked, lap) if lap < INF else 0
	var rows: Array = []
	var lines: Array = []
	var zl := 0
	var respect := 0
	var pays: Array = (Table.table().get("after_hours", {}) as Dictionary).get("medal_pay", [])
	for m in range(had, got):
		var mp: Array = pays[m] if m < pays.size() else [0, 0]
		rows.append(["slip_medal_%d" % (m + 1), int(mp[0])])
		zl += int(mp[0])
		respect += int(mp[1])
	if got > had:
		keep[medal_key] = got
	_bank_chapter(bool(r.get("finished", false)), Result.GOLD if got >= MEDALS else Result.SILVER, zl, respect)
	if hold:
		wallet.release_save()
	if got > had:
		var rw := Table.ui("slip_respect")
		lines.append(Lang.pick(str(rw[0]), str(rw[1])) % respect)
	else:
		var nw := Table.ui("slip_kept" if got > 0 else "slip_no_medal")
		lines.append(Lang.pick(str(nw[0]), str(nw[1])))
	lines.append_array(_new_skins(before))
	race_view.slip = {"title": "ah_slip", "rows": rows, "total": zl, "lines": lines, "record": head}
	print("chairs: after hours: league %s, best lap %s (was %s), medal %d (had %d), paid %d zl + %d respect, ghost %d bytes" % [
			_picked, "%.2f" % lap if lap < INF else "-", "%.2f" % prev if prev >= 0.0 else "-", got, had, zl, respect, g.size()])


## QUESTS' row (main.gd `_quest_entries`): the staff door under RACES once invited (plan row 7), [] before.
func quest_entries() -> Array:
	if not invited(wallet):
		return []
	var t := QuestBook.words(ROW_ID)
	return [Lines.entry("chairs_door", "chairs", Lines.Line.CAR, str(t[0]), str(t[1]), RING, UiKit.GOLD)]


## QUESTS' facts for the row (main.gd `_fill_map_list`, quest_book.gd `_jobs`): the league open, races and
## wins, the records under this rev, the medals by league, the chairs open, the NEW mark of the invite.
func book_facts() -> Dictionary:
	return facts_of(wallet)


static func facts_of(w: Node) -> Dictionary:
	if w == null or not invited(w):
		return {}
	var k := _keep(w)
	var keys := record_keys("tour")
	var intro: Variant = w.get("intro")
	# The medals by league as words ("STAŻ 2/3 · ETAT 0/3 · ... · 20,31 s"), shown once one is won or a lap kept.
	var pl := PackedStringArray()
	var en := PackedStringArray()
	var got := 0
	for lg: String in RUNGS:
		var n := int(k.get("chair_medal_" + lg, 0))
		got += n
		var nm := Table.ui("league_" + lg)
		pl.append("%s %d/%d" % [str(nm[0]), n, MEDALS])
		en.append("%s %d/%d" % [str(nm[1]), n, MEDALS])
	var ah := float(w.call("best_time", ah_key("tour")))
	if ah > 0.0:
		pl.append(("%.2f" % ah).replace(".", ",") + " s")
		en.append("%.2f s" % ah)
	return {"league": top_league(w), "league_w": Table.ui("league_" + top_league(w)),
			"medals_w": [" · ".join(pl), " · ".join(en)] if got > 0 or ah > 0.0 else [], "races": int(k.get("chair_races", 0)), "wins": int(k.get("chair_wins", 0)),
			"lap": float(w.call("best_time", keys[0])), "race": float(w.call("best_time", keys[1])),
			"ah": ah, "medals": medals_of(w),
			"skins": [skins_open(w).size(), ((Table.table().get("skins", {}) as Dictionary).get("order", []) as Array).size()],
			"new": intro is Dictionary and (intro as Dictionary).has(QuestBook.NEW_KEY + ROW_ID)}


# --- the story chapter (F 2026-12-10) ------------------------------------------------------------

## The chapter's words, dialogue.json `chair_story` by tag ([pl, en]; ["", ""] without the talk).
func _sw(t: String) -> Array:
	var l: Array = dialogue.call("line", "chair_story", t, true) if dialogue != null and dialogue.has_method("line") else []
	return [str(l[0]), str(l[1])] if l.size() >= 2 else ["", ""]


## The questline (story_quests.gd `add_own`): Aga from IT, met at the staff door, any hour.
func story_def() -> Dictionary:
	var nm := _sw("name")
	return {"id": STORY_ID, "pl": str(nm[0]), "en": str(nm[1]), "who": _sw("who"),
			"hello": _sw("hello"), "closed": ["", ""], "blurb": _sw("blurb"),
			"at": RING, "colour": colour, "hours": Vector2(-1.0, -1.0), "days": [],
			"call": ring, "meet": meet, "busy": busy, "idle": idle}


func _call_card() -> Dictionary:
	var who := _sw("who")
	return {"who": Lang.pick(str(who[0]), str(who[1])), "about": _sw("call")}


func _offer_card() -> Dictionary:
	if _at_door:
		return {"title": Table.ui("offer_title"), "body": Table.ui("offer")}
	return {"title": _sw("name"), "body": QuestBook.StoryArc.prepend(QuestBook.StoryArc.hook(STORY_ID, "opening"), _sw("offer"))}


## A win now: the day's first race pays double, a league's first win on top.
func _reward() -> Array:
	if wallet == null:
		return super()
	var pay := pay_of(1, true, slots_used(wallet, today()), not (wallet.keep as Dictionary).has("chair_first_" + top_league(wallet)))
	var zl := int(pay["base"]) + int(pay["bonus"]) + int(pay["league"])
	return up_to(zl) if zl > 0 else InviteCard.words("glory")


## Met at the door (the story's walk-up): the visit at once, as the pill.
func meet() -> bool:
	if phase != Phase.IDLE:
		return false
	enter()
	return phase == Phase.RUN


## A DEV or flag race is never the chapter.
func _invite() -> Array:
	return [] if _plain else super()


## A race of the story's visit is over: the chapter's result (`best`, never lowered) banked with its pay
## in one save when `finished`; otherwise only the pay (or the keep's counts) saved.
func _bank_chapter(finished: bool, best: Result, zl: int, respect: int) -> void:
	var chapter := finished and run_story != ""
	if chapter and result != Result.GOLD:
		result = best
	var paid := zl > 0 or respect > 0
	pay_and_bank(zl, respect, "chair_gp", paid, chapter)
	if not paid and wallet != null and wallet.has_method("save"):
		wallet.call("save")


## Zenek's goodbye is over: the run ends, or (a chapter just done, a next one owed) the city comes back
## with the handoff card: GRAJ starts the next chapter, PÓŹNIEJ (or the card left) lets its friend phone.
func _bye_done() -> void:
	if phase != Phase.RUN:
		return
	_handoff = handoff_id() if result != Result.NONE else ""
	if _handoff == "":
		finish()
		return
	_back_to_city()
	var offer := handoff_offer(_handoff)
	_handoff = offer["id"]
	show_card(_sw("name"), offer["line"], offer["buttons"], HANDOFF_LIFE)
	_log("story: handoff to %s" % _handoff)


func _card_pressed(index: int) -> void:
	hand_off(_handoff, index == 0)


func _card_expired() -> void:
	hand_off(_handoff, false)


# --- Circle Back, floor 38 (scripts/chair3d/) ---------------------------------------------------------

## The 3D floor's view, on the root viewport beside the pixel one. Loaded here only, so with the gate off
## no 3D script or asset is ever read.
func _make_floor3d(parent: Node) -> void:
	var script: GDScript = load("res://scripts/chair3d/floor.gd")
	floor3d = script.new()
	floor3d.name = "ChairFloor38"
	floor3d.quality = _quality
	parent.add_child(floor3d)
	floor3d.visible = false
	floor3d.finished.connect(_on_finished)
	floor3d.closed.connect(_on_closed)
	floor3d.started.connect(_on_started)
	floor3d.remember.connect(_floor38_keep)
	floor3d.remember_all.connect(_floor38_keep_all)
	floor3d.buy_chair = _floor38_buy


## The view the race is on now (the payslip goes to it).
func _active_view() -> Node:
	return floor3d if _floor_no == 38 and floor3d != null else race_view


## The lift's panel picked a floor (before any money moves): remembered, then RACE as before.
func _on_floor_pressed(floor_no: int, league: String) -> void:
	if phase != Phase.RUN or not _visit:
		return
	_floor_no = 38 if floor_no == 38 and floor3d != null and floors_on() else 45
	_log("floor: %d" % _floor_no)
	_on_race_pressed(league, true)


## Floor 38: Denis on his Mesh task (the garage comes later), a fresh seed unless the flag pins one.
func _start_floor38() -> void:
	floor3d.forced_tier = int(_opts.get("tier", Tiers.AUTO))
	floor3d.visit = _visit
	floor3d.auto = "fast" if bool(_opts.get("bot", false)) else ""
	floor3d.auto_seed = int(_opts.get("seed", 0))
	floor3d.off = PackedStringArray(_opts.get("off", []))
	floor3d.pause_on_focus = floor3d.auto == ""  # a test pilot's run never waits for the window's focus
	floor3d.hold_card = bool(_opts.get("hold", false))
	floor3d.after_hours = _after
	floor3d.prefs = _floor38_prefs()
	floor3d.cup_bests = _floor38_bests()
	floor3d.mode = "trial" if _after or bool(_opts.get("trial", false)) else "cup"
	floor3d.auto_runs = 2 if bool(_opts.get("trial", false)) and floor3d.auto != "" else 1  # the ghost bench: off, then on
	floor3d.ghost = _ghost38().from_text(str(_keep(wallet).get(ghost_key("floor38"), ""))) if wallet != null else PackedByteArray()
	var tt: float = float(wallet.call("best_time", ah_key("floor38"))) if wallet != null else -1.0
	floor3d.ghost_t = tt if tt > 0.0 and not floor3d.ghost.is_empty() else INF
	floor3d.open()
	_log("in: floor 38 (Circle Back)%s" % (" after hours, the Time Trial" if _after else ""))


func _floor38_best(board_key: String) -> Array:
	var times := []
	for key: String in floor3d.cup_record_keys(board_key):
		var time: float = wallet.call("best_time", key) if wallet != null else INF
		times.append(time if time >= 1.0 and time <= 10800.0 else INF)
	return times


func _floor38_bests() -> Dictionary:
	var bests := {"previous": _floor38_best("previous")}
	for board_key: String in floor3d.prefs["chair3d_laps_v2"]:
		bests[board_key] = _floor38_best(board_key)
	return bests


## Circle Back's Procurement credits (main.js: `settings.balance += r.stats.bonus` for a finished cup
## race): kept in [keep] "chair3d_balance" and handed to the floor at once.
func _floor38_credit(bonus: int) -> void:
	if bonus <= 0 or wallet == null:
		return
	var balance := mini(int(floor3d.prefs.get("chair3d_balance", 0)) + bonus, 10000000)
	wallet.call("keep_set", "chair3d_balance", balance)
	floor3d.prefs["chair3d_balance"] = balance


## Circle Back's kept choices (floor.gd `remember`): only keys under "chair3d_", into [keep], saved now.
func _floor38_keep(key: String, value: Variant) -> void:
	if wallet != null and key.begins_with("chair3d_"):
		wallet.call("keep_set", key, value)


## Procurement credits and the owned, equipped chair share the wallet's checked write.
func _floor38_buy(setup: Dictionary, balance: int) -> bool:
	return wallet != null and wallet.call("commit_shop", 0, func() -> void:
		wallet.call("keep_progress", "chair3d_setup", setup)
		wallet.call("keep_progress", "chair3d_balance", balance)) == ""


## Floor 38's preferences that belong together (the Cup form): every key, then one save.
func _floor38_keep_all(values: Dictionary) -> void:
	var hold := wallet != null and wallet.has_method("hold_save")  # test wallets have no batching
	if hold:
		wallet.call("hold_save")
	for key: Variant in values:
		_floor38_keep(str(key), values[key])
	if hold:
		wallet.call("release_save")


## The kept "chair3d_" values for floor.gd's `prefs` (the nickname, the alias, the rivals, the garage).
func _floor38_prefs() -> Dictionary:
	var out := {}
	var k := _keep(wallet)
	for key: String in k:
		if key.begins_with("chair3d_"):
			out[key] = k[key]
	return floor3d.clean_prefs(out)


## Circle Back's ghost codec (scripts/chair3d/ghost.gd), loaded only once floor 38 is in use (the gate:
## the host preloads nothing of the 3D floor).
static func _ghost38() -> GDScript:
	return load("res://scripts/chair3d/ghost.gd")


## Circle Back's Time Trial or Appeal is over: the trial's best three laps kept in [best] with its ghost in
## [keep] when it beats the saved one (the next trial races it), the Appeal's best kept in [keep]
## `chair3d_appeal`; after hours (21:00 on) the trial pays its medals once each like floor 45's
## (chair_race.json after_hours `medals.floor38`) and counts for the story's chapter.
func _floor38_solo(r: Dictionary) -> void:
	_visit_races += 1
	var done := bool(r.get("finished", false))
	var t := float(r.get("time", 0.0)) if done else INF
	if str(r.get("mode", "")) == "appeal":
		var best_v: Variant = _keep(wallet).get("chair3d_appeal", {})
		var best: Dictionary = best_v if best_v is Dictionary else {}
		var was: Variant = best.get("ms", 0)
		if done and (not (was is int or was is float) or int(was) <= 0 or roundi(t * 1000.0) < int(was)):
			var splits: Array = []
			for x: float in r.get("splits", []):
				splits.append(roundi(x * 1000.0))
			wallet.call("keep_set", "chair3d_appeal", {"ms": roundi(t * 1000.0), "splits": splits})
		floor3d.slip = {"rows": [], "record": ""}
		_log("appeal: %s" % ("%.3f s" % t if done else "not finished"))
		return
	var head := ""
	var rows: Array = []
	var zl := 0
	var prev: float = wallet.call("best_time", ah_key("floor38"))
	var g: PackedByteArray = r.get("ghost", PackedByteArray())
	if done and bool(wallet.call("record", ah_key("floor38"), t, 0.001)):
		if not g.is_empty():
			wallet.call("keep_set", ghost_key("floor38"), _ghost38().to_text(g))
			floor3d.ghost = g
		floor3d.ghost_t = snappedf(t, 0.001)
		var w := Table.ui("ghost_first" if prev < 0.0 else "ghost_record")
		head = Lang.pick(str(w[0]), str(w[1]))
		if prev >= 0.0:
			var gain := prev - snappedf(t, 0.001)
			head = Lang.pick(str(w[0]) % ("%.2f" % gain).replace(".", ","), str(w[1]) % ("%.2f" % gain))
	if _after:
		var keep := _keep(wallet)
		var had := int(keep.get("chair_medal_floor38", 0))
		var got := medal_of("floor38", t) if done else 0
		var respect := 0
		var pays: Array = (Table.table().get("after_hours", {}) as Dictionary).get("medal_pay", [])
		for m in range(had, got):
			var mp: Array = pays[m] if m < pays.size() else [0, 0]
			rows.append(["slip_medal_%d" % (m + 1), int(mp[0])])
			zl += int(mp[0])
			respect += int(mp[1])
		if got > had:
			wallet.call("keep_set", "chair_medal_floor38", got)
		var won := got >= MEDALS
		if won:
			_visit_won = true
		_bank_chapter(done, Result.GOLD if won else Result.SILVER, zl, respect)
	floor3d.slip = {"rows": rows, "total": zl, "record": head}
	_log("time trial: %s (best was %s)%s, ghost %d bytes" % ["%.3f s" % t if done else "not finished",
			"%.3f s" % prev if prev >= 0.0 else "-", ", after hours, paid %d zl" % zl if _after else "", g.size()])
