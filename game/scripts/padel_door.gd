extends Node
## The way onto a padel court and back: owns the choice between the pixel match (padel_match.gd) and the
## 3D one (padel3d/match3d.gd), and hands either one's end to main.gd in the same words, so
## trend_job.gd pays and saves the same way for both. The 3D court is loaded when it is chosen and
## freed when the player leaves; a player who stays with the pixels never loads any of it.
##
## Saved under its own key (KEY), away from the games of an open match (`padel_games`,
## `palety_games`, trend_job.gd): the mode last played, the 3D match's settings and records, and the
## open 3D match of each court. A save without it is a pixel player's.

signal done(games_us: int, games_them: int, stats: Dictionary)
## The court covers the screen (true: the city need not be drawn) or the city shows again.
signal covered(on: bool)

const Release := preload("res://scripts/release.gd")  # flags only in a debug run (check_dev_flags)
const PIXEL_MATCH := "res://scripts/padel_match.gd"  ## loaded as it first opens, not with the game: check_load_memory.gd
const Pairs := preload("res://scripts/padel_pairs.gd")
const Pick := preload("res://scripts/padel_pick.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Lang := preload("res://scripts/lang.gd")
const COURT3D := "res://scripts/padel3d/match3d.gd"
const Metrics := preload("res://scripts/padel3d/metrics.gd")
const Art := preload("res://scripts/threaded_art.gd")
## What the 3D court loads, each on a worker thread (threaded_art.gd: Godot 4.7.2's main-thread scene load
## can deadlock on the phone): the court's script with everything it preloads (the crowd, the leaves), then
## the four athletes. The script itself is never loaded before the player picks 3D.
const ART_3D: PackedStringArray = [COURT3D, "res://art/padel3d/athletes/alex.glb", "res://art/padel3d/athletes/ines.glb",
	"res://art/padel3d/athletes/leo.glb", "res://art/padel3d/athletes/mia.glb"]
const KEY := "padel3d"
## Never paid and never a loss, however they end.
const PRACTICE: Array[StringName] = [&"practice", &"target", &"training", &"lesson"]
## The modes whose games can be picked up again after the app was closed in the middle.
const RESUMES: Array[StringName] = [&"story", &"cup", &"quick", &"full"]

var inside := false
var hud: Node
var radio: Node
var wallet: Node
var log_on := false
var auto_play := false
## The 3D court is on offer (offers_3d, --padel-3d); off: straight to the pixel match.
var offer_3d := false
## Settings "Padel 3D" on Auto offers the 3D court from this graphics level up (tiers.gd HIGH): the
## phones that run the city at Low or Medium keep the pixel match alone (release, 2026-12-18). It was
## ULTRA for an evening while the iPhone 11 drew the court black (the A13's sampler slots,
## check_shader_budget.gd `aniso_repeat`).
const AUTO_3D_FROM: int = preload("res://scripts/tiers.gd").HIGH


## Whether the Pixel/3D choice is offered: `mode` is settings.gd padel_3d (-1 Auto, 0 off, 1 on),
## `quality` the graphics level the city runs at.
static func offers_3d(mode: int, quality: int) -> bool:
	return mode == 1 or (mode < 0 and quality >= AUTO_3D_FROM)
## The graphics level the city runs at (tiers.gd).
var quality := 2
## Straight to the 3D court without asking (--padel-match with --padel-3d).
var straight_3d := false
## --padel-reel: no menus, lesson, intro or HUD; the bots play (a clean frame for shooting a Reel).
var reel := false
## --padel-bench=S (with --padel-match --padel-3d): S seconds of 3D play are timed, then one line
## "padel3d bench: ..." summarizes the run and the game quits. For the phones.
var bench := 0.0
## The run's dev flags (dev_flags.gd, untyped: it preloads main.gd), or null in the checks: the door reads
## its own test flags at each visit (--padel-bench, --padel-reel, --padel-cycles).
var flags: Variant
## --padel-cycles=N: the enter/leave test runs N visits (`_cycles`) before the one `done`.
var cycles := 0
var _cycling := false
var _frames: PackedFloat32Array = []
var _draws: PackedInt32Array = []
var _bench_played := 0.0
var _bench_started := 0
var _bench_sampling_us := 0
var _entry_started := 0
var _entry_pipelines := PackedInt64Array()
var _first_play := 0
var _render_windows := {}
var _first_draw_pending := false

var pixel: Node  ## padel_match.gd
var court: CanvasLayer
var pick: Pick
var _info := {}
## The visit's first finished 3D match: [ours, theirs, stats]. It is the one that counts.
var _booked: Array = []
## The match that just ended is the one the visit pays for.
var _paid_now := false
var _begun := false
var _mode: StringName = &""
var _resuming := false
## Counts visits: a court still loading for a visit that was backed out of never opens in a later one.
var _visit := 0


func enter(info: Dictionary) -> void:
	if inside:
		return
	if flags != null:
		bench = flags.padel_bench
		reel = flags.padel_reel
		cycles = flags.padel_cycles
	if cycles > 0 and not _cycling:
		_cycles(info)
		return
	inside = true
	_visit += 1
	_info = info
	_booked = []
	_begun = false
	var open: Dictionary = _saved().get(_open_key(), {})
	if bool(info.get("story", false)) and not info.has("games"):
		open = {}
	if str(open.get("look", "3d")) == "pixel":
		_play_pixel(open)
	elif not offer_3d:
		_play_pixel()
	elif straight_3d:
		_play_3d({})
	elif info.has("games"):
		# An open match goes on in the mode it was played in; one saved before there was a choice is pixel.
		if bool(info.get("story", false)) and not open.is_empty():
			_play_3d(open)
		else:
			_play_pixel()
	elif not bool(info.get("story", false)) and not open.is_empty():
		_play_3d(open)
	elif auto_play:
		_play_pixel()
	else:
		_ask()


func _ask() -> void:
	pick = Pick.new()
	pick.venue = _venue()
	pick.last = StringName(str(_saved().get("play", "pixel")))
	pick.picked.connect(_on_picked)
	pick.cancelled.connect(_on_cancel)
	add_child(pick)


## Back on the pick, before the choice or while the 3D court loads: out, nothing played.
func _on_cancel() -> void:
	_end(0, 0, {"quit": true, "cancelled": true})


func _on_picked(mode: StringName) -> void:
	_save("play", str(mode))
	if mode == &"3d":
		_play_3d({})
	else:
		_drop_pick()
		_play_pixel()


## The pixel match. A free visit opens on its start screen; Kuba's match, the bots and an `open` match (one
## a closed app left, with its pair and kind) go straight onto the court.
func _play_pixel(open := {}) -> void:
	if pixel == null:
		pixel = (load(PIXEL_MATCH) as GDScript).new()
		pixel.name = "PadelMatch"
		pixel.hud = hud
		pixel.radio = radio
		add_child(pixel)
		pixel.done.connect(_leave_pixel)
		pixel.began.connect(_on_began)
		pixel.finished.connect(_on_finished)
		pixel.keep.connect(_on_keep)
	pixel.log_on = log_on
	pixel.auto_play = auto_play
	var story := bool(_info.get("story", false))
	var info := _info.duplicate()
	var games: Array = open.get("games", _info.get("games", [0, 0]))
	# A 3D match left open stays kept behind the start screen: only a match that starts replaces it (`_on_began`).
	_resuming = not open.is_empty()
	info.merge({"games": games, "menu": not story and not auto_play, "cup": _saved().get("cup", {}),
		"mode": str(open.get("mode", "story" if story else "match")), "pair": int(open.get("pair", Pairs.FINAL)), "on_game": _on_pixel_game}, true)
	if _info.get("reward") is Callable:
		info["reward"] = _reward
	pixel.enter(info)
	covered.emit(true)


## A game of the pixel match ended and the match goes on ([0, 0]: it was given up on the way to the start
## screen): kept as the 3D court's are, marked with its look, so it comes back in pixels.
func _on_pixel_game(games: Array) -> void:
	if not _booked.is_empty():
		return
	var open := int(games[0]) + int(games[1]) > 0
	_save(_open_key(), {"look": "pixel", "mode": str(pixel.mode), "pair": pixel.pair, "games": games} if open else null)
	if bool(_info.get("story", false)) or _info.has("games"):
		_tell(int(games[0]), int(games[1]))


func _leave_pixel(us: int, them: int, stats: Dictionary) -> void:
	if _begun:
		_save(_open_key(), null)
	if not _booked.is_empty():
		_end(int(_booked[0]), int(_booked[1]), _booked[2])
		return
	if bool(stats.get("quit", false)) and not _begun:
		stats["cancelled"] = true
	_end(us, them, stats)


func _play_3d(open: Dictionary) -> void:
	if pick == null:
		pick = Pick.new()
		pick.venue = _venue()
		add_child(pick)
	pick.wait_for_court()
	if not pick.cancelled.is_connected(_on_cancel):
		pick.cancelled.connect(_on_cancel)
	Sfx.duck("padel")
	Sfx.scene_hold("padel", true)
	covered.emit(true)
	var measure := bench > 0.0 or _cycling
	var construction_pipelines := PackedInt64Array()
	if measure:
		_entry_started = Time.get_ticks_usec()
		_entry_pipelines = Metrics.pipelines()
		_render_windows.clear()
		_first_play = 0
		_first_draw_pending = true
	# The art loads on worker threads while the pick's words are up (the first visit only; then it is held).
	# A load that failed on an earlier visit (low memory) is asked again, not held as broken for the whole run.
	Art.retry(ART_3D)
	Art.request(ART_3D)
	var visit := _visit
	await get_tree().process_frame
	while not Art.ready(ART_3D):
		Art.poll(ART_3D)
		await get_tree().process_frame
		if not inside or visit != _visit:
			return
	if not inside or visit != _visit:
		return
	if measure:
		print("padel3d entry: %s/%d art %.3f ms pipelines %s" % [
			_venue(), quality, (Time.get_ticks_usec() - _entry_started) / 1000.0, Metrics.pipeline_delta(_entry_pipelines)])
		construction_pipelines = Metrics.pipelines()
	var script := Art.take(COURT3D) as GDScript
	if script == null or not script.can_instantiate() or not Art.failed(ART_3D).is_empty():
		push_error("padel: the 3D court did not load")
		_end(0, 0, {"quit": true, "cancelled": true, "broken": true})
		return
	var kept := _saved()
	var story := bool(_info.get("story", false))
	var interactive: bool = bench <= 0.0 and not reel and not auto_play
	var preferred: Variant = kept.get("preferred_level")
	var preferred_level: int = clampi(int(preferred), 0, 2) if preferred is int or preferred is float else 0
	var first: Dictionary = {"menus": not story and bench <= 0.0 and not reel, "reel": reel, "story": story, "fixed_venue": true, "indoor": _info.get("indoor", false),
		"quality": quality, "measure": measure, "seed": int(_info.get("seed", 1)), "auto_play": auto_play,
		"story_picker": story and interactive and open.is_empty(), "preferred_level": preferred_level if interactive else 0,
		"settings": kept.get("settings", {}), "streaks": kept.get("streaks", [0, 0, 0]), "best_target": int(kept.get("best", 0)),
		"cup": kept.get("cup", {})}
	if story:
		var them: Array = _info["rivals"]
		first.merge({"mode": &"story", "partner": _info["partner"], "names_us": "%s / %s" % [Lang.pick("Ty", "You"), _info["partner"]],
				"names_them": "%s / %s" % them, "players": ["alex", "kuba", "prezes", "zbyszek"]})
	if not open.is_empty():
		first["resume"] = {"mode": str(open["mode"]), "level": int(open.get("level", 0)),
			"games": _info.get("games", open.get("games", [0, 0])), "sets": open.get("sets", [0, 0]),
			"served": open.get("served", -1), "ends": open.get("ends", 0), "tally": open.get("tally", {}), "pair": int(open.get("pair", 0))}
	if _info.get("reward") is Callable:
		first["reward"] = _reward
	if _info.has("next"):
		first["next"] = Lang.pick(str(_info["next"][0]), str(_info["next"][1]))
	_resuming = not open.is_empty()
	court = script.new()
	court.name = "Padel3D"
	court.connect("began", _on_began)
	court.connect("game", _on_game)
	court.connect("finished", _on_finished)
	court.connect("keep", _on_keep)
	court.connect("done", func(_us: int, _them: int, _stats: Dictionary) -> void: _leave_3d())
	add_child(court)
	court.call("enter", first)
	if measure:
		print("padel3d entry: %s/%d construction_ms %s pipelines %s" % [
			_venue(), quality, court.get("metrics").stages, Metrics.pipeline_delta(construction_pipelines)])
	_reveal(visit)
	if measure and DisplayServer.get_name() != "headless" and not RenderingServer.frame_post_draw.is_connected(_first_court_frame):
		RenderingServer.frame_post_draw.connect(_first_court_frame)
	if log_on:
		print("padel3d: in, %s, %s%s" % [_venue(), "story" if story else "free play", "" if open.is_empty() else ", resumed"])


func _on_began(mode: StringName, _level: int) -> void:
	_mode = mode
	_begun = _begun or not mode in PRACTICE
	# A match picked up again stays marked as open until its next game or its end.
	if not _resuming:
		_save(_open_key(), null)
	_resuming = false


## A game ended and the match goes on: kept, so a match the phone closed comes back here.
func _on_game(state: Dictionary) -> void:
	if not StringName(str(state["mode"])) in RESUMES or not _booked.is_empty():
		return
	_save(_open_key(), state)
	if state["mode"] == "story":
		_tell(int(state["games"][0]), int(state["games"][1]))


## Only the visit's first match counts; it is written down at once as the decided first-to-two it is
## worth, so the pay is not lost if the app is closed on the result screen (trend_job.gd settles it).
func _on_finished(us: int, them: int, stats: Dictionary) -> void:
	# A closed court checkpoint and the activity's payable result are one save boundary.
	if wallet != null:
		wallet.hold_save()
	_save(_open_key(), null)
	_paid_now = false
	if _booked.is_empty() and not _mode in PRACTICE:
		_booked = [us, them, stats]
		_paid_now = true
		_tell(us, them)
	if wallet != null:
		wallet.release_save()


## What the match on the result screen pays, for that screen: trend_job.gd's own sum for the visit's
## first match, nothing for a rematch.
func _reward() -> Dictionary:
	return (_info["reward"] as Callable).call(int(_booked[0]), int(_booked[1])) if _paid_now and not _booked.is_empty() else {}


func _on_keep(key: String, value: Variant) -> void:
	match key:
		"streaks", "cup":
			_save(key, value)
		"best_target":
			_save("best", value)
		"preferred_level":
			if not auto_play and not reel and bench <= 0.0:
				_save(key, value)
		_:
			var all: Dictionary = (_saved().get("settings", {}) as Dictionary).duplicate()
			all[key] = value
			_save("settings", all)


func _leave_3d() -> void:
	_save(_open_key(), null)
	if _booked.is_empty():
		_end(0, 0, {"quit": true, "cancelled": not _begun})
	else:
		_end(int(_booked[0]), int(_booked[1]), _booked[2])


func _end(us: int, them: int, stats: Dictionary) -> void:
	if not inside:
		return
	inside = false
	_drop_pick()
	if court != null:
		court.queue_free()
		court = null
	Sfx.release("padel")
	Sfx.scene_hold("padel", false)
	covered.emit(false)
	if log_on:
		print("padel: out %d:%d, %s" % [us, them, stats])
	if not _cycling:
		done.emit(us, them, stats)


## --padel-cycles=N (the phones' enter/leave test): N visits to the 3D court, the courts in turn. The first
## is backed out of while the court loads, the second left the frame the court opens, the rest play 4 s
## and sample pause and replay before leaving. One `padel cycle:` line a visit (growth counted from the third), then
## `padel cycles: done` and the one `done` (main.gd quits on it, as after --padel-match).
func _cycles(info: Dictionary) -> void:
	_cycling = true
	var base := [0, 0, 0.0]
	for i in cycles:
		var t0 := Time.get_ticks_msec()
		var d := info.duplicate()
		d["indoor"] = i % 2 == 1
		d["seed"] = int(info.get("seed", 1)) + i
		enter(d)
		var how := "played"
		var to_court := -1
		var worst := 0.0
		if i == 0:
			await get_tree().process_frame
			var loading := court == null and pick != null
			if loading:
				pick._back()
			how = "backed out while loading" if loading else "no load to back out of"
		else:
			while court == null and inside and Time.get_ticks_msec() - t0 < 60000:
				await get_tree().process_frame
			to_court = Time.get_ticks_msec() - t0
			if court == null:
				print("padel cycle: %d FAIL no court in 60 s" % i)
				break
			if i == 1:
				how = "left the frame it opened"
				court.call("_on_menu", &"leave", {})
			else:
				court.call("_begin", &"quick", 0)
				var played := 0.0
				while played < 4.0 and court != null:
					await get_tree().process_frame
					var dt := get_process_delta_time()
					played += dt
					worst = maxf(worst, dt)
				if court != null:
					court.call("toggle_pause")
					for f in 4:
						await get_tree().process_frame
				if court != null and court.get("stage") == &"pause":
					court.call("_on_menu", &"replay", {})
					for f in 4:
						await get_tree().process_frame
				if court != null:
					court.call("_on_menu", &"leave", {})
		var returned := Time.get_ticks_usec()
		for f in 20:
			await get_tree().process_frame
		if i > 0:
			_print_render_windows()
			var render: Variant = "unavailable"
			if DisplayServer.get_name() != "headless":
				render = {"canvas_draws": get_viewport().get_render_info(Metrics.CANVAS, Metrics.DRAW),
					"global_draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
					"global_primitives": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))}
			if _first_draw_pending:
				print("padel3d entry: no submitted court frame observed on this visit")
			print("padel3d return: %s %.3f ms after 20 frames, render %s, pipelines %s" % [
				_venue(), (Time.get_ticks_usec() - returned) / 1000.0, render, Metrics.pipeline_delta(_entry_pipelines)])
		var now := [int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)),
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0]
		if i == 2:
			base = now
		print("padel cycle: %d %s, %s, court in %d ms, worst frame %.0f ms, inside %s, door %d nodes, %d nodes (%+d), %d objects (%+d), orphans %d, static %.0f MB (%+.1f), video %.0f MB" % [
				i, _venue(), how, to_court, worst * 1000.0, inside, find_children("*", "", true, false).size(), now[0], now[0] - base[0] if i > 2 else 0,
				now[1], now[1] - base[1] if i > 2 else 0, int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), now[2],
				now[2] - base[2] if i > 2 else 0.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	await _wait_for_bench_audio()
	print("padel cycles: done")
	_cycling = false
	done.emit(0, 0, {"quit": true, "cancelled": true})


## F 2026-12-20 playtest ("when 3D padel loaded I still saw black for a few seconds, I thought it was a
## glitch"): the court's own layer (60, over the opening card's 29) showed its HUD over a black 3D view
## while the phone compiled the court's pipelines, and the card was dropped the frame the court entered.
## Now the card is lifted over the court (COVER_LAYER) and stays until the court has drawn SETTLE_MIN
## frames and no new pipeline was compiled for SETTLE_FRAMES frames in a row, at most SETTLE_MAX s.
const COVER_LAYER := 70
const SETTLE_MIN := 3
const SETTLE_FRAMES := 12
const SETTLE_MAX := 8.0


## Every pipeline compiled so far (the Mobile renderer compiles a new material's on its first draw).
static func pipelines() -> int:
	var n := 0
	for m in [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH,
			Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW,
			Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]:
		n += int(Performance.get_monitor(m))
	return n


## Whether the court may be shown: `frames` drawn under the card, `quiet` of them in a row with no new
## pipeline, `elapsed` seconds since it entered.
static func settled(frames: int, quiet: int, elapsed: float) -> bool:
	return elapsed >= SETTLE_MAX or (frames >= SETTLE_MIN and quiet >= SETTLE_FRAMES)


## The opening card stays over the court that draws under it until it has settled (`settled`).
func _reveal(visit: int) -> void:
	if pick == null:
		return
	pick.layer = COVER_LAYER
	var t0 := Time.get_ticks_msec()
	var frames := 0
	var quiet := 0
	var last := pipelines()
	while true:
		await get_tree().process_frame
		if not inside or visit != _visit or pick == null:
			return
		frames += 1
		var now := pipelines()
		quiet = quiet + 1 if now == last else 0
		last = now
		if settled(frames, quiet, (Time.get_ticks_msec() - t0) / 1000.0):
			break
	if log_on:
		print("padel3d: court shown after %d frames, %d ms, %d pipelines" % [frames, Time.get_ticks_msec() - t0, last])
	_drop_pick()


func _drop_pick() -> void:
	if pick != null:
		pick.queue_free()
		pick = null


func _tell(us: int, them: int) -> void:
	var on_game: Callable = _info.get("on_game", Callable())
	if on_game.is_valid():
		on_game.call([us, them])


func _venue() -> String:
	return "palety" if _info.get("indoor", false) else "deska"


## Each court keeps its own open match, and Kuba's match is apart from a free one on the same court.
func _open_key() -> String:
	return "open_%s%s" % [_venue(), "_story" if bool(_info.get("story", false)) else ""]


func _saved() -> Dictionary:
	var v: Variant = wallet.keep.get(KEY) if wallet != null else null
	return v if v is Dictionary else {}


func _save(key: String, value: Variant) -> void:
	if wallet == null or _saved().get(key) == value:
		return
	var all := _saved().duplicate()
	if value == null:
		all.erase(key)
	else:
		all[key] = value
	wallet.keep_set(KEY, all)


func _first_court_frame() -> void:
	if court != null:
		var sample: Dictionary = court.call("render_sample")
		if sample.get("court_draws", 0) <= 0:
			return
		# The picker is dropped before the first court frame is submitted.
		print("padel3d entry: first submitted and uncovered court frame observed by %.3f ms, render %s, pipelines %s" % [
			(Time.get_ticks_usec() - _entry_started) / 1000.0, sample, Metrics.pipeline_delta(_entry_pipelines)])
		_first_draw_pending = false
	RenderingServer.frame_post_draw.disconnect(_first_court_frame)


## One snapshot of the last submitted frame. Compatibility can supply counts and CPU timing.
func _sample_render(now: int, stage: StringName, delta: float) -> Dictionary:
	var sample: Dictionary = court.call("render_sample")
	if _first_draw_pending:
		if sample.is_empty():
			print("padel3d entry: first court frame unavailable in headless mode")
			_first_draw_pending = false
		return {}
	if stage == &"play":
		if _first_play == 0:
			_first_play = now
		stage = &"opening" if now - _first_play < 2000000 else &"steady"
	if not _render_windows.has(stage):
		_render_windows[stage] = {"frames": 0, "worst_game_frame_ms": 0.0, "sums": {}, "samples": {},
			"pipeline_start": Metrics.pipelines(), "pipelines": {}}
	var window: Dictionary = _render_windows[stage]
	window.frames += 1
	window.worst_game_frame_ms = maxf(window.worst_game_frame_ms, delta * 1000.0)
	for key: String in sample:
		window.sums[key] = window.sums.get(key, 0.0) + sample[key]
		window.samples[key] = window.samples.get(key, 0) + 1
	window.pipelines = Metrics.pipeline_delta(window.pipeline_start)
	return sample


func _print_render_windows() -> void:
	for stage: StringName in _render_windows:
		var w: Dictionary = _render_windows[stage]
		var means := {}
		for key: String in w.sums:
			means[key] = snappedf(w.sums[key] / w.samples[key], 0.01)
		print("padel3d frame window: %s %d frames, means %s, worst game frame %.2f ms, pipelines since window start %s" % [
			stage, w.frames, means if not means.is_empty() else "unavailable", w.worst_game_frame_ms, w.pipelines])


func _process(delta: float) -> void:
	if (bench <= 0.0 and not _cycling) or court == null:
		return
	var now := Time.get_ticks_usec()
	var stage := StringName(court.get("stage"))
	var sample := _sample_render(now, stage, delta)
	if bench <= 0.0 or stage != &"play":
		return
	if _bench_started == 0:
		_bench_started = now
	_frames.append(delta)
	if sample.has("global_draws"):
		_draws.append(sample.global_draws)
	_bench_played += delta
	_bench_sampling_us += Time.get_ticks_usec() - now
	if _bench_played < bench:
		return
	var sorted := _frames.duplicate()
	sorted.sort()
	var low: float = sorted[mini(sorted.size() - 1, int(sorted.size() * 0.99))]
	var draws := _draws.duplicate()
	draws.sort()
	var draw_summary := "unavailable" if draws.is_empty() else "median %d max %d" % [draws[draws.size() / 2], draws[-1]]
	_print_render_windows()
	print("padel3d bench: %s quality %d, %d frames in %.2f game s / %.2f wall s, fps %.1f, 1%% low %.1f, worst %.1f ms, draws %s, sampling %.3f ms/frame, static %.0f MB, video %.0f MB" % [
		_venue(), quality, _frames.size(), _bench_played, (now - _bench_started) / 1e6,
		_frames.size() / _bench_played, 1.0 / maxf(low, 0.0001), sorted[-1] * 1000.0, draw_summary, _bench_sampling_us / (1000.0 * _frames.size()),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	if "--nosave" not in Release.game_args() and DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_png("user://padel3d_bench.png")
	bench = 0.0
	court.queue_free()
	court = null
	await _wait_for_bench_audio()
	get_tree().quit()


## The audio mixer releases the last voices on its own clock, even in a fixed-fps bench.
func _wait_for_bench_audio() -> void:
	await get_tree().process_frame
	var until := Time.get_ticks_msec() + 300
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
