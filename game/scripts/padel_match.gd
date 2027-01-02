extends Node
## "Padel na Desce", the pixel padel (F's ask 2026-11-08, made again as 2.0 on 2026-12-24,
## docs/design/padel.md): you and a friend against a pair, two games of 0/15/30/40 with the golden point.
## The rules, the ball and the players are padel_sim.gd; this node runs a visit (the start screen, the
## how-to, the warm-up, the match, the result), turns the sim's events into effects and sound, and reads
## the thumbs. What is seen is drawn by its parts in padel_px/: court.gd (the place and the crowd),
## figures.gd (the players), hud.gd (the scoreboard, the buttons, the callouts), cards.gd (the start screen
## and the result), shapes.gd (the ball, rings, words), words.gd (every line on screen).
##
## The look: drawn pixels on one grid. The canvas is the screen divided by a whole number (at least MIN_H
## rows and MIN_W columns), shown at that number with no filtering, so every pixel is the same size on every
## phone; nothing is turned, scaled or smoothed. The buttons are part of the picture.
##
## Touch: you run to the ball by yourself; the left thumb anywhere on the left half is a stick that aims
## the shot (a corner, deep, a drop) and runs you, HIT (a drive, a volley, a jumping smash on a high ball;
## tap as the ring closes on the ball), LOB, the flame (full: the next hard hit is a PETARDA) on the right,
## × gives the match up. Keys: arrows / WASD, Space or J, K, E for the flame, Esc. Pad: A, X, right stick, B.
##
## A visit: Kuba's match and an open match go straight onto the court; a free visit (`menu`) opens with the
## start screen, where the cup of the five pairs (padel_pairs.gd, shared with the 3D court) or one match
## against a chosen pair is played as often as you like. padel_door.gd owns what is saved and paid.
##
## Cost: while it runs the city's 3D is off (main.gd stops the city's SubViewport), so the frame is this
## canvas alone: about ninety draws, most of them one picture each. The art loads at the first visit.

const Gamepad := preload("res://scripts/gamepad.gd")
const PadelSim := preload("res://scripts/padel_sim.gd")
const PixelKit := preload("res://scripts/pixel_kit.gd")
const Pairs := preload("res://scripts/padel_pairs.gd")
const Lang := preload("res://scripts/lang.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Haptics := preload("res://scripts/haptics.gd")
const Court := preload("res://scripts/padel_px/court.gd")
const Figures := preload("res://scripts/padel_px/figures.gd")
const Guest := preload("res://scripts/padel_px/guest.gd")
const Hud := preload("res://scripts/padel_px/hud.gd")
const Cards := preload("res://scripts/padel_px/cards.gd")
const Shapes := preload("res://scripts/padel_px/shapes.gd")
const Words := preload("res://scripts/padel_px/words.gd")
const Sounds := preload("res://scripts/padel_px/sounds.gd")

## The canvas is never smaller than this; the whole number it is shown at follows from it.
const MIN_H := 200
const MIN_W := 400
## The result card comes this long after the deciding point (s, real time); in Kuba's match it goes back to
## the city by itself END_HOLD later. Real time, not the capped game clock (Astra hunt A26: at 8 fps the
## 0.05 s step cap stretched the hold to ten seconds and the result looked frozen).
const CARD_AFTER := 2.4
const END_HOLD := 9.0
## The × during play gives the match up only on a second tap within this many seconds (build 20 plan T2):
## the first tap says what a second one does. After the deciding point one tap ends it, with the result.
const QUIT_CONFIRM_S := 3.0
const INTRO_S := 2.2

const GOLD := Hud.GOLD
const WHITE := Hud.WHITE
const MUTED := Hud.MUTED
const US := Hud.US
const THEM := Hud.THEM
const HOT := Hud.HOT
const LIME := Hud.LIME
const DUST: Array[Color] = [Color8(170, 176, 204), Color8(118, 128, 168)]
const FLAMES: Array[Color] = [Color8(255, 220, 96), Color8(255, 140, 44), Color8(238, 66, 46)]

## The buttons' places and sizes (screen points from the bottom right; the thumb's reach).
const HIT_AT := Vector2(94, 88)
const LOB_AT := Vector2(202, 52)
const FLAME_AT := Vector2(86, 198)
const HIT_R := 52.0
const LOB_R := 36.0
const FLAME_R := 32.0
const STICK_R := 56.0

## Every line of the match's own group; check_padel checks each has its words in both languages.
const GROUP := Words.OWN
const KEYS := ["title", "hint", "serve", "net", "short", "long", "wide", "winner", "over", "out",
		"back", "stall", "point_us", "point_them", "golden", "game_us", "game_them", "win", "lose",
		"perfect", "early", "late", "yours", "rally", "racket", "smash", "whiff",
		"you", "hit", "lob", "coach", "basia", "vs", "howto_title", "howto", "howto_go", "howto_close",
		"howto_coach", "warm", "skip", "warm_clean", "warm_good", "warm_early", "warm_late", "warm_miss",
		"warm_done", "prezes_warm", "quit_confirm", "quit_free", "away", "title_hall", "hall_hello", "single",
		"st_points", "st_rally", "st_clean", "st_smash", "beaten", "let", "boar", "boar_takes", "boar_let", "courier", "courier_let", "granny", "granny_let"]

## The visit's end: games won by your pair and by the rivals, the sim's stats.
signal done(games_us: int, games_them: int, stats: Dictionary)
## A match starts / is decided / a value to keep, for padel_door.gd (as the 3D court's own signals).
signal began(mode: StringName, level: int)
signal finished(games_us: int, games_them: int, stats: Dictionary)
signal keep(key: String, value: Variant)
## enter's `on_game` ([ours, theirs]): told after each game that leaves the match open, so the owner
## can keep the games for a cold resume (Astra hunt A14).
var _on_game: Callable

var hud: CanvasLayer
var radio: Node
var log_on := false
## Plays itself (Autopilot, the shots, the check).
var auto_play := false
var hour := 12.0
var inside := false
var sim: PadelSim
var partner := "Kuba"
var rivals: Array = ["Prezes", "Zbyszek"]
var flew := false
## The covered court (PALETY PADEL's membrane hall on the Błonia, landmarks/praga.gd `padel_blonia`).
var indoor := false
## Where the visit is: "menu" (the start screen), "play", "result".
var stage: StringName = &"play"
## The match's kind ("story", "cup", "match") and the rival pair's place in padel_pairs.gd.
var mode: StringName = &"story"
var pair := Pairs.FINAL
var cup := {}

## The canvas, in its own points, and the whole number of screen pixels one point is.
var W := MIN_W
var H := MIN_H
var K := 1
var _info := {}
var _menu := false
## The app is away (`_hold`), since when, and whether a tap must bring the match back.
var _held := false
var _held_ms := 0
var _away := false
var _layer: CanvasLayer
var _vp: SubViewport
var _canvas: Node2D
var _tex: TextureRect
var _pen: PixelKit
var _court := Court.new()
var _figs := Figures.new()
var _hud := Hud.new()
var _cards := Cards.new()
var _guest := Guest.new()
## The four sheets on the court: you, the friend, the pair.
var _who: Array = ["you", "kuba", "prezes", "zbyszek"]
var _t := 0.0
## The deciding point's real time (ms), -1 before it; the ×'s first tap (ms).
var _end_t := -1.0
var _booked := false
var _quit_arm := -100000.0
var _shake := 0.0
var _rng := RandomNumberGenerator.new()
## Particles: [court position, velocity, life left, colour, size, gravity]; shock rings: [position, age, colour].
var _parts: Array = []
var _rings: Array = []
## The ball's last places.
var _trail: Array[Vector3] = []
var _callout := ""
var _callout_t := 0.0
var _callout_age := 0.0
var _callout_c := Color.WHITE
var _sub := ""
var _sub_t := 0.0
var _crowd_cheer := 0.0
var _crowd_ooh := 0.0
var _wave_t := -10.0
var _dog_t := -10.0
var _sfx: Array[AudioStreamPlayer] = []
var _sfx_i := 0
var _music: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _sounds := {}
var _takes := {}
## Touch: index -> "stick" / "hit" / "lob" / "flame" / "quit" ...; the stick's base and knob (screen px).
var _touches := {}
var _stick_on := false
var _stick_base := Vector2.ZERO
var _stick_knob := Vector2.ZERO
var _keys := Vector2.ZERO
var _pad_stick := Vector2.ZERO
var _hit_glow := 0.0
var _hit_press := 0.0
var _lob_press := 0.0
var _coach_i := 0
## Hit-stop (s left): the frame freezes a beat on a clean hit, a smash and a PETARDA.
var _stop := 0.0
var _rackets := 1
var _tell := 0.0
var _tell_s := ""
var _ring_flash := 0.0
var _yours_t := -10.0
var _flame_told := false
## The how-to card is up (the sim waits for a tap), and whether this match opened with it.
var _howto := false
var _howto_shown := false
var _warm_end_t := -100.0
var _result := {}
## The how-to and the warm-up come with the first match of each run of the game (not saved: a
## returning player gets them once a session, one tap skips them).
static var _taught := false


func _ready() -> void:
	set_process(false)


# --- in and out -------------------------------------------------------------------------------

## Onto the court: `info` {partner, rivals [2], hour, flew, seed, indoor, games, on_game, howto, menu, cup, pair,
## mode, reward, next}. Builds the canvas and the sounds once.
func enter(info: Dictionary) -> void:
	_info = info
	partner = str(info.get("partner", "Kuba"))
	hour = float(info.get("hour", 12.0))
	flew = bool(info.get("flew", false))
	indoor = bool(info.get("indoor", false))
	cup = info.get("cup", {})
	pair = int(info.get("pair", Pairs.FINAL))
	mode = StringName(str(info.get("mode", "story")))
	_menu = bool(info.get("menu", false)) and not auto_play
	_rng.seed = int(info.get("seed", 1))
	_on_game = info.get("on_game", Callable())
	if _layer == null:
		_build()
	_court.open(hour, indoor)
	_t = 0.0
	inside = true
	_hold(false)
	_layer.visible = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_resize()
	Sfx.duck("padel")
	Sfx.scene_hold("padel", true)  # fix 4: the engine, rotor, beds and horns fade out under the court
	if _music != null:
		_music.play()
		_amb.play()
	var back: Array = info.get("games", [])
	if _menu and (back.size() != 2 or int(back[0]) + int(back[1]) == 0):
		_open_menu()
	else:
		_start(back)  # free play too: a match the phone closed goes on, with the club's buttons after it
	set_process(true)
	_log("city before: %d draw calls, %d objects in the frame" % [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))])
	_log("in: %s with %s vs %s, hour %.1f, %s%s" % ["auto" if auto_play else "player", partner, rivals, hour,
			"start screen" if stage == &"menu" else str(mode), ", landed by helicopter" if flew else ""])


## The start screen: four bots play behind it. After a match its pair stays picked.
func _open_menu() -> void:
	stage = &"menu"
	_howto = false
	_fresh_sim(posmod(_rng.randi(), 100000), pair, false)
	sim.auto_human = true
	sim.serve_tap = false
	_cards.open(0)


## A match from its first point, or from the `back` games a closed app left (Astra hunt A14).
func _start(back: Array = []) -> void:
	stage = &"play"
	var resumed := back.size() == 2 and int(back[0]) + int(back[1]) > 0
	_howto = not auto_play and not resumed and (not _taught or bool(_info.get("howto", false)))
	_howto_shown = _howto
	_fresh_sim(int(_info.get("seed", 1)) if not _menu else posmod(_rng.randi(), 100000), pair, _howto)
	if resumed:
		sim.resume_at(back)
	began.emit(mode, 0)
	if not _howto:
		_intro_lines()
	elif flew and not indoor:
		_say_sub(Words.one("basia"), 4.5)


func _fresh_sim(seed_value: int, against: int, warm: bool) -> void:
	var them := Pairs.pair(against)
	pair = posmod(against, Pairs.PAIRS.size())
	rivals = them["names"]
	_who = ["you", Figures.friend(partner), them["players"][0], them["players"][1]]
	sim = PadelSim.new()
	sim.auto_human = auto_play
	sim.taste = them["px"]
	sim.setup(seed_value, partner, rivals, warm)
	_figs.start(_who)
	_hud.reset()
	_guest.reset(_rng)
	_parts.clear()
	_rings.clear()
	_trail.clear()
	_result = {}
	_stop = 0.0
	_shake = 0.0
	_rackets = 1
	_booked = false
	_flame_told = false
	_warm_end_t = -100.0
	_end_t = -1.0
	_quit_arm = -100000.0
	# Astra hunt A25: the view is reused, its cue stamps were the last match's clock.
	_yours_t = -10.0
	_wave_t = -10.0
	_dog_t = -10.0
	_tell = 0.0
	_callout_t = 0.0
	_sub_t = 0.0
	_release_input()


## The match's title and who plays whom (at once, or after the warm-up).
func _intro_lines() -> void:
	var title := Words.shared("cup") if mode == &"cup" else Words.one("title_hall" if indoor else "title")
	_say(title, GOLD, INTRO_S)
	if indoor and mode == &"story":
		_say_sub(Words.one("hall_hello"), 4.0)
	elif flew and not _howto_shown:
		_say_sub(Words.one("basia"), 4.5)
	elif mode == &"story":
		_say_sub(Words.one("vs") % [Words.one("you"), partner, _short(rivals[0]), _short(rivals[1])], INTRO_S)
	else:
		_say_sub(Words.pair(Pairs.pair(pair)["id"], "d"), 3.5)


## A name as the scoreboard has room for it.
static func _short(who: String) -> String:
	return who.trim_prefix("Pani ").trim_prefix("Pan ")


## The how-to card is answered: over the start screen it only closes, before a match the warm-up begins.
func _start_warmup() -> void:
	_howto = false
	if stage == &"menu":
		return
	_taught = true
	_say_sub(Words.one("howto_coach"), 4.0)


## SKIP in the warm-up (or on the card): straight to the match.
func _skip_warmup() -> void:
	_howto = false
	if stage == &"menu":
		return
	_taught = true
	sim.end_warmup()


## × or the end: hand back. Leaving before the end is not a loss (GDD §7, "✕ is never a loss";
## Astra critique #7: it was scored as a lost match, paid, and finished Kuba's chapter): the
## stats say `quit`, and trend_job.gd `arcade_done` pays nothing and leaves the chapter open.
## Once a point has decided the match (`PadelSim.decided`) the × hands back that result at once
## (Astra hunt A02: it was a quit until GAME_PAUSE later). Before, the first tap only arms the
## × (QUIT_CONFIRM_S), so a thumb that slips on it does not end the match. A free visit goes back to its
## start screen first; × there leaves the club.
func leave() -> void:
	if not inside:
		return
	if stage == &"menu":
		if _howto:
			_howto = false
		else:
			_finish(0, 0, true)
		return
	if sim.decided() >= 0:
		_settle()
		return
	var now := float(Time.get_ticks_msec())
	if not auto_play and now - _quit_arm > QUIT_CONFIRM_S * 1000.0:
		_quit_arm = now
		_say_sub(Words.one("quit_confirm" if mode == &"story" else "quit_free"), QUIT_CONFIRM_S)
		_log("quit armed: a second × within %.0f s gives the match up" % QUIT_CONFIRM_S)
		return
	if _menu:
		if _on_game.is_valid():
			_on_game.call([0, 0])  # given up: nothing to come back to
		_open_menu()
		return
	_finish(int(sim.games[0]), int(sim.games[1]), true)


## True while the × waits for its second tap.
func quit_armed() -> bool:
	return float(Time.get_ticks_msec()) - _quit_arm <= QUIT_CONFIRM_S * 1000.0


## The point that decides the match: told at once, so the pay is not lost if the app is closed on the
## result; the cup moves on.
func _book() -> void:
	if _booked:
		return
	_booked = true
	var g := sim.final_games()
	if mode == &"cup":
		cup = Pairs.after(cup, sim.decided() == 0)
		keep.emit("cup", cup)
	finished.emit(int(g[0]), int(g[1]), sim.stats.duplicate())


## The decided match hands back its final score (the game the deciding point won counted).
func _settle() -> void:
	_book()
	var g := sim.final_games()
	_finish(int(g[0]), int(g[1]))


func _finish(g0: int, g1: int, quit := false) -> void:
	inside = false
	_layer.visible = false
	# Astra hunt A21: the court's SubViewport rendered on (UPDATE_ALWAYS) under the city all session.
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	set_process(false)
	Sfx.release("padel")
	Sfx.scene_hold("padel", false)
	if _music != null:
		_music.stop()
		_amb.stop()
	_log("out: games %d:%d%s, %s" % [g0, g1, " (left)" if quit else "", sim.stats])
	var stats: Dictionary = sim.stats.duplicate()
	stats["quit"] = quit
	done.emit(g0, g1, stats)


## The [pl, en] lines of `key` in the match's own group, in order.
static func lines_of(key: String) -> Array:
	return Words.lines(key)


# --- the cards ----------------------------------------------------------------------------------

## A button of the start screen or the result was pressed.
func _choose(what: StringName) -> void:
	if what == &"":
		return
	_play("tick", -4.0)
	match what:
		&"prev", &"next":
			pair = posmod(pair + (1 if what == &"next" else -1), Pairs.PAIRS.size())
		&"howto":
			_howto = true
		&"cup":
			mode = &"cup"
			pair = clampi(int(cup.get("round", 0)), 0, Pairs.FINAL)
			_start()
		&"single":
			mode = &"match"
			_start()
		&"again":
			_start()
		&"club":
			_open_menu()
		&"leave":
			_settle()


## What the result card says: the score, four numbers, the rivals' last word, the pay, what comes next.
func _make_result() -> Dictionary:
	var g := sim.final_games()
	var won := sim.decided() == 0
	var id: String = Pairs.pair(pair)["id"]
	var pay := ""
	if _info.get("reward") is Callable:
		# The door knows which match of the visit pays, so it takes no score (padel_door.gd `_reward`).
		var sum: Dictionary = (_info["reward"] as Callable).call()
		pay = Words.shared("pay_sum", sum) if not sum.is_empty() else Words.shared("pay_friendly")
	var on := ""
	var list: Array = []
	if _menu:
		if mode == &"cup":
			var at := Pairs.pair(int(cup.get("round", 0)))
			if won and pair == Pairs.FINAL:
				on = Words.shared("cup_won")
			else:
				on = "%s: %s + %s" % [Words.shared("cup_ahead" if won else "cup_stay"), at["names"][0], at["names"][1]]
			list.append([&"cup", Words.shared(("cup_again" if pair == Pairs.FINAL else "cup_next") if won else "rematch"), true])
		else:
			list.append([&"again", Words.shared("rematch"), true])
		list.append([&"club", Words.shared("to_title"), false])
	list.append([&"leave", Words.shared("leave"), not _menu])
	var next: Variant = _info.get("next")
	return {"won": won, "games": g, "us": _who.slice(0, 2), "them": _who.slice(2, 4), "quote": Words.pair(id, "won" if won else "lost"),
		"rows": [[Words.one("st_points"), "%d/%d" % [sim.stats["points"], sim.stats["rallies"]]], [Words.one("st_rally"), sim.stats["longest"]],
			[Words.one("st_clean"), sim.stats["clean"]], [Words.one("st_smash"), sim.stats["smashes"]]],
		"pay": pay, "cup": on, "buttons": list,
		"next": "%s: %s" % [Words.shared("next_up"), Lang.pick(str(next[0]), str(next[1]))] if next is Array else ""}


# --- building -----------------------------------------------------------------------------------

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	_vp = SubViewport.new()
	_vp.size = Vector2i(MIN_W, MIN_H)
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vp.snap_2d_transforms_to_pixel = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_scene)
	_vp.add_child(_canvas)
	_pen = PixelKit.new(_canvas)
	_cards.figures = _figs
	_tex = TextureRect.new()
	_tex.texture = _vp.get_texture()
	_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_SCALE
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_tex)
	_layer.visible = false
	get_viewport().size_changed.connect(_resize)
	_build_audio()


## The whole number the picture is shown at, and the canvas that then covers the screen (its last column and
## row may hang over the edge).
func _resize() -> void:
	if _vp == null:
		return
	var s := get_viewport().get_visible_rect().size
	K = maxi(1, int(minf(s.y / MIN_H, s.x / MIN_W)))
	W = maxi(1, ceili(s.x / K))
	H = maxi(1, ceili(s.y / K))
	_vp.size = Vector2i(W, H)
	_tex.position = Vector2.ZERO
	_tex.size = Vector2(W, H) * K
	_court.resize(W, H)


# --- the frame ----------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside or _held:
		return
	dt = minf(dt, 0.05)
	_t += dt
	var stick := _pad_stick if _pad_stick != Vector2.ZERO else _keys
	if _stick_on:
		var d := (_stick_knob - _stick_base) / (STICK_R * _pt())
		stick = Vector2(d.x, -d.y)
	sim.stick = stick.limit_length(1.0) if stage == &"play" else Vector2.ZERO
	if _howto and stage == &"play":
		pass
	elif _stop > 0.0:
		_stop -= dt
	else:
		sim.step(dt)
		if stage == &"play":
			_guest.tick(dt, sim)
			_on_guest()
	for ev: Array in sim.events:
		if stage == &"menu":
			_on_demo(str(ev[0]), ev[1])
		else:
			_on_event(str(ev[0]), ev[1])
	sim.events.clear()
	if stage == &"menu" and sim.over():
		_fresh_sim(posmod(_rng.randi(), 100000), pair, false)
		sim.auto_human = true
	_fx_tick(dt)
	_hud.tick(dt, sim)
	if _warm_end_t >= 0.0 and _t - _warm_end_t > 2.6:
		# After GRAMY NA SERIO: the match's title and who plays whom.
		_intro_lines()
		_warm_end_t = -100.0
	if log_on and int(_t / 10.0) != int((_t - dt) / 10.0):
		_log("bench: %d draw calls, %d objects, %.0f fps" % [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), Engine.get_frames_per_second()])
	if stage != &"menu" and sim.decided() >= 0 and not _end_tick():
		return
	if stage == &"play" and sim.flame_ready() and not _flame_told and not auto_play:
		_flame_told = true
		_play("flame", -4.0)
		_say_sub(Words.shared("w_petarda_" + _input_kind()), 3.0)
	elif float(sim.bars[0]) < 0.5:
		_flame_told = false
	_hit_glow = 1.0 if sim.can_hit(sim.players[0]) else maxf(_hit_glow - dt * 4.0, 0.0)
	_hit_press = maxf(_hit_press - dt * 5.0, 0.0)
	_lob_press = maxf(_lob_press - dt * 5.0, 0.0)
	_canvas.queue_redraw()


## After the deciding point: booked, then the result card; Kuba's match and the bots go back by themselves.
## False once the match has handed back.
func _end_tick() -> bool:
	_book()
	var now := float(Time.get_ticks_msec())
	if _end_t < 0.0:
		_end_t = now
	var since := (now - _end_t) / 1000.0
	if stage == &"play" and since > CARD_AFTER and sim.over():
		stage = &"result"
		_end_t = now  # the hold counts from the card, however slow the frames were
		_callout_t = 0.0
		_sub_t = 0.0
		_result = _make_result()
		_cards.open(0)
	elif stage == &"result" and not _menu and since > (END_HOLD if not auto_play else 4.0):
		_settle()
		return false
	return true


func _input_kind() -> String:
	if not Input.get_connected_joypads().is_empty() and Gamepad.in_use():
		return "pad"
	return "touch" if DisplayServer.is_touchscreen_available() else "keys"


func _fx_tick(dt: float) -> void:
	_court.follow(sim.ball.p.x, dt)
	_shake = maxf(_shake - dt * 9.0, 0.0)
	_court.jolt = Vector2(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * _shake * 2.5 if _shake > 0.0 else Vector2.ZERO
	_court.jolt = _court.jolt.round()
	_callout_t -= dt
	_callout_age += dt
	_sub_t -= dt
	_tell -= dt
	_ring_flash = maxf(_ring_flash - dt * 5.0, 0.0)
	_crowd_cheer = maxf(_crowd_cheer - dt, 0.0)
	_crowd_ooh = maxf(_crowd_ooh - dt, 0.0)
	if sim.held:
		_trail.clear()
	elif _stop <= 0.0:
		_trail.push_front(sim.ball.p)
		if _trail.size() > 9:
			_trail.pop_back()
		if sim.petarda and sim.phase == PadelSim.Phase.PLAY:
			for i in 2:
				_spawn(sim.ball.p, Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(0.5, 2.0)), _rng.randf_range(0.2, 0.4),
						FLAMES[_rng.randi() % 3], 2 + _rng.randi() % 2, -2.0)
	var i := 0
	while i < _parts.size():
		var p: Array = _parts[i]
		p[2] = float(p[2]) - dt
		if float(p[2]) <= 0.0:
			_parts.remove_at(i)
			continue
		var v: Vector3 = p[1]
		v.z -= float(p[5]) * dt
		p[1] = v
		p[0] = (p[0] as Vector3) + v * dt
		i += 1
	i = 0
	while i < _rings.size():
		_rings[i][1] = float(_rings[i][1]) + dt
		if float(_rings[i][1]) > 0.3:
			_rings.remove_at(i)
		else:
			i += 1


func _spawn(at: Vector3, v: Vector3, life: float, c: Color, size: int, grav := 6.0) -> void:
	if _parts.size() > 200:
		_parts.pop_front()
	_parts.append([at, v, life, c, size, grav])


func _burst(at: Vector3, cols: Array, n: int, speed: float) -> void:
	for i in n:
		var a := _rng.randf() * TAU
		var u := _rng.randf_range(-0.6, 1.0)
		var v := Vector3(cos(a) * sqrt(1.0 - u * u), sin(a) * sqrt(1.0 - u * u), u) * speed * _rng.randf_range(0.4, 1.0)
		_spawn(at, v, _rng.randf_range(0.2, 0.5), cols[_rng.randi() % cols.size()], 1 + _rng.randi() % 2, 4.0)


## The start screen's bots: they swing and the dust flies, with no sound and no words.
func _on_demo(kind: String, d: Dictionary) -> void:
	if kind == "hit":
		_figs.strike(int(d["who"]), int(d["shot"]), sim.time)
		_burst(d["p"], [US if int(d["team"]) == 0 else THEM, WHITE], 6, 3.0)
	elif kind == "point":
		_crowd_cheer = 1.2


func _on_event(kind: String, d: Dictionary) -> void:
	match kind:
		"hit":
			_on_hit(d)
		"bounce":
			for i in 5:
				_spawn(d["p"], Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(-0.6, 0.6), _rng.randf_range(0.4, 1.4)), 0.4,
						DUST[i % 2] if not sim.petarda else FLAMES[i % 3], 1 if not sim.petarda else 2, 5.0)
			_play("bounce", -3.0, _rng.randf_range(0.95, 1.1))
		"glass":
			_play("glass", -6.0, _rng.randf_range(0.95, 1.08))
			_rings.append([d["p"], 0.0, WHITE])
			_shake = maxf(_shake, 0.4)
			if bool(d["legal"]):
				_crowd_ooh = 1.1
				_play("ooh", -14.0)
		"mesh":
			_play("mesh", -8.0)
		"net":
			_play("net", -4.0)
			_shake = maxf(_shake, 0.3)
		"whiff":
			if int(d["who"]) == 0:
				_over_head(Words.one("whiff"))
				if sim.warming():
					_say_sub(Words.one("warm_miss"), 1.6)
		"warm_done":
			_say(Words.one("warm_done"), GOLD, 1.6)
			if pair == Pairs.FINAL:
				_say_sub(Words.one("prezes_warm"), 2.6)
			_crowd_cheer = 1.0
			_play("cheer", -12.0)
			_warm_end_t = _t
		"yours":
			_yours_t = _t
		"point":
			_on_point(d)
		"serve_ready":
			if sim.golden():
				_say(Words.one("golden"), GOLD, 1.6)
			elif int(d["server"]) == 0 and not auto_play and _t - _warm_end_t > 3.0 and _sub_t <= 0.0:
				_say_sub(Words.one("serve"), 2.0)
			elif _t > 0.5 and _t < 20.0 and not auto_play and not _howto_shown and not sim.warming() and _sub_t <= 0.0:
				_say_sub(Words.one("hint", int(_t / 6.0)), 3.0)
		"game":
			var team := int(d["team"])
			var gs: Array = d["games"]
			if _on_game.is_valid() and maxi(int(gs[0]), int(gs[1])) < PadelSim.GAMES_TO_WIN:
				_on_game.call(gs.duplicate())
			_say(Words.one("game_us" if team == 0 else "game_them"), US if team == 0 else THEM, PadelSim.GAME_PAUSE)
			if team == 0 and pair == Pairs.FINAL:
				# Prezes changes racket after every game he loses, then blames the strings.
				_rackets += 1
				_say_sub(Words.one("racket", 0 if _rackets < 3 else 1) % _rackets, PadelSim.GAME_PAUSE)
			_hud.flip = 1.0
			_crowd_cheer = 2.5
			_play("cheer", -8.0)
		"match":
			var won := int(d["winner"]) == 0
			_say(Words.one("win" if won else "lose"), US if won else THEM, 6.0)
			_crowd_cheer = 6.0
			_play("cheer", -6.0)
			if won:
				for k in 5:
					_burst(Vector3(3.0 + k * 3.5, 5.0, 3.0), [GOLD, US, THEM, WHITE], 16, 5.0)


## The boar, the courier and the granny: the crowd sees them come, the ball they stop is played again.
func _on_guest() -> void:
	match _guest.news:
		"in":
			_crowd_ooh = 1.6
			_play("ooh", -10.0)
			if _guest.kind == &"boar":
				_say(Words.one("boar"), GOLD, 1.4)
				_play("snort", -4.0)
			else:
				_say_sub(Words.one(String(_guest.kind), _rng.randi()), 3.6)
			_log("guest: %s" % _guest.kind)
		"take":
			sim.let()
			_say(Words.one("boar_takes" if _guest.kind == &"boar" else "let"), GOLD, PadelSim.POINT_PAUSE)
			_say_sub(Words.one("%s_let" % _guest.kind, _rng.randi()), PadelSim.POINT_PAUSE + 0.8)
			_crowd_cheer = 2.0
			_play("clap", -8.0)
			if _guest.kind == &"boar":
				_play("snort", -2.0, 1.25)
			_log("guest: the %s stops the ball, the point again" % _guest.kind)
		"keep":
			_play("snort", -4.0, 1.25)
			_crowd_cheer = 1.4


func _on_hit(d: Dictionary) -> void:
	var team := int(d["team"])
	var c := US if team == 0 else THEM
	var q := float(d["q"])
	var shot := int(d["shot"])
	var hot := bool(d.get("petarda", false))
	var clean := bool(d.get("clean", false))
	_figs.strike(int(d["who"]), shot, sim.time)
	_burst(d["p"], [c, WHITE], 6 + int(q * 8.0), 3.0 + q * 3.0)
	_play("hit", 0.0 if shot != PadelSim.Shot.SMASH else 3.0, 0.9 + q * 0.25 + (0.15 if shot == PadelSim.Shot.VOLLEY else 0.0))
	if hot:
		_stop = 0.1
		_shake = 1.6
		_crowd_cheer = 1.6
		_rings.append([d["p"], 0.0, FLAMES[0]])
		_burst(d["p"], FLAMES, 26, 8.0)
		_play("boom", 0.0)
		_say(Words.shared("w_petarda") + "!", HOT, 1.0)
	elif shot == PadelSim.Shot.SMASH:
		_stop = 0.06
		_shake = 1.0
		_crowd_cheer = 1.2
		_play("cheer", -14.0)
		_say(Words.one("smash"), c, 0.9)
		_burst(d["p"], [GOLD, WHITE], 12, 6.0)
	if int(d["who"]) != 0 or not sim.players[0].human or auto_play:
		return
	_hit_press = 1.0
	var err := float(d["err"])
	# PT-61: each of your hits with its tap's error in game time, so a tester can match
	# every CZYSTO to the tap that made it (--padel-log).
	if log_on:
		_log("hit you: shot %d, %s, clean %s, q %.2f, clean total %d, bar %.2f%s, t %.2f" % [shot,
				"err %+d ms" % roundi(err * 1000.0) if absf(err) >= 0.0001 else "no booked tap",
				clean, q, int(sim.stats["clean"]), sim.bars[0], ", PETARDA" if hot else "", sim.time])
	if sim.warming() and shot != PadelSim.Shot.SERVE:
		var key := "warm_clean"
		if not clean:
			key = "warm_good" if absf(err) < 0.0001 or PadelSim.grade(err) >= 0.8 else ("warm_early" if err > 0.0 else "warm_late")
		_say_sub(Words.one(key, 0 if pair != Pairs.FINAL else _rng.randi()), 2.2)
	_tell_s = ""
	if hot:
		Haptics.buzz(120, 1.0)
	elif bool(d.get("block", false)):
		_say(Words.shared("w_block"), GOLD, 1.0)
		_crowd_cheer = 1.6
		_play("cheer", -10.0)
	elif bool(d.get("beaten", false)):
		_over_head(Words.one("beaten"))
	elif bool(d.get("glass", false)):
		_say(Words.shared("w_off_glass"), GOLD, 0.8)
	elif clean and shot != PadelSim.Shot.SMASH:
		_over_head(Words.one("perfect"))
	elif not clean and absf(err) > PadelSim.GOOD_S and shot != PadelSim.Shot.SERVE:
		_over_head(Words.one("early" if err > 0.0 else "late"))
	if clean:
		_stop = maxf(_stop, 0.05)
		_ring_flash = 1.0
		_shake = maxf(_shake, 0.35)
		_play("chime", -8.0, 1.5)
		Haptics.buzz(45, 0.6)


func _on_point(d: Dictionary) -> void:
	if sim.warming():
		# Warm-up balls don't count: a soft chime, no score, no callout.
		_play("chime", -10.0, 1.2)
		return
	_guest.point()
	var team := int(d["team"])
	var why := str(d["why"])
	_hud.flip = 1.0
	_play("chime", -6.0, 1.0 if team == 0 else 0.8)
	var head := Words.one("point_us" if team == 0 else "point_them")
	var col := US if team == 0 else THEM
	if why in KEYS:
		_say(Words.one(why), col, PadelSim.POINT_PAUSE)
		_say_sub(head, PadelSim.POINT_PAUSE)
	else:
		_say(head, col, PadelSim.POINT_PAUSE)
	if team == 0:
		_crowd_cheer = 1.6
		_play("clap", -8.0)
	elif sim.players[0].human and not auto_play and _rng.randf() < 0.45:
		_say_sub(Words.one("coach", _coach_i), PadelSim.POINT_PAUSE + 0.4)
		_coach_i += 1
	if int(sim.games[0]) + int(sim.games[1]) == 1:
		_wave_t = _t
	elif int(d["hits"]) >= 8 or int(sim.games[0]) + int(sim.games[1]) == 2:
		_dog_t = _t
	_log("point %s (%s, %d hits): %s" % ["us" if team == 0 else "them", why, int(d["hits"]), sim.score_text()])


func _say(text: String, c: Color, life: float) -> void:
	_callout = text
	_callout_c = c
	_callout_t = life
	_callout_age = 0.0


func _say_sub(text: String, life: float) -> void:
	_sub = text
	_sub_t = life


## A short word over your own head: how the tap was.
func _over_head(text: String) -> void:
	_tell_s = text
	_tell = 0.8


func _log(text: String) -> void:
	if log_on:
		print("padel: " + text)


# --- drawing ------------------------------------------------------------------------------------

## A court point (x along, y across, z up, m) on the canvas.
func _proj(p: Vector3) -> Vector2:
	return _court.at(p)


func _draw_scene() -> void:
	if sim == null or not inside:
		return
	_court.draw_far(_pen)
	_court.draw_crowd(_pen, _t, _crowd_cheer, _crowd_ooh, _t - _wave_t, sim.phase == PadelSim.Phase.SERVE and stage == &"play")
	var dog := (_t - _dog_t) / 4.0
	if dog > 0.0 and dog < 1.0:
		_court.draw_dog(_pen, dog, _t)
	_court.draw_back(_pen)
	_draw_ground()
	_draw_bodies()
	_court.draw_front(_pen)
	_draw_fx()
	match stage:
		&"menu":
			if _howto:
				_hud.howto(_pen, W, H, _t, "howto_close")
			else:
				_cards.start(_pen, W, H, _t, cup, pair, Words.one("title_hall" if indoor else "title"))
			_hud.cross(_pen, _quit_c() / K, _r(17.0), false)
		&"result":
			_cards.result(_pen, W, H, _t, _result)
		_:
			_draw_play()


## The shadows and the marks on the ground: you, where the run takes you, the ball.
func _draw_ground() -> void:
	var me := sim.players[0]
	for pl in sim.players:
		Court.shadow(_pen, _proj(Vector3(pl.pos.x, pl.pos.y, 0)), 6)
	if stage == &"play" and me.human:
		Shapes.ring(_pen, _proj(Vector3(me.pos.x, me.pos.y, 0)), 11, 4, Color8(120, 232, 110) if _hit_glow > 0.5 else GOLD, 2)
		if me.planned and sim.phase == PadelSim.Phase.PLAY and me.pos.distance_to(Vector2(me.plan_p.x, me.plan_p.y)) > 0.7:
			var r := 6 + int(_t * 8.0) % 3
			Shapes.ring(_pen, _proj(Vector3(me.plan_p.x, me.plan_p.y, 0)), r, int(r * 0.5), GOLD, 1)
	if _guest.here():
		Court.shadow(_pen, _proj(Vector3(_guest.pos.x, _guest.pos.y, 0)), 13)
	if not _no_ball():
		Court.shadow(_pen, _proj(Vector3(sim.ball.p.x, sim.ball.p.y, 0)), 2)


## No ball to draw: it is in the server's hand, or a boar has it.
func _no_ball() -> bool:
	return sim.held or _guest.has_ball and sim.phase != PadelSim.Phase.PLAY


func _draw_bodies() -> void:
	# Far to near: the players, the guest and the ball among them.
	var order: Array = sim.players.duplicate()
	order.sort_custom(func(a: PadelSim.Player, b: PadelSim.Player) -> bool: return a.pos.y > b.pos.y)
	var ball_done := _no_ball()
	var guest_done := not _guest.here()
	for pl: PadelSim.Player in order:
		if not ball_done and sim.ball.p.y > pl.pos.y + 0.2:
			_draw_ball()
			ball_done = true
		if not guest_done and _guest.pos.y > pl.pos.y:
			_draw_guest()
			guest_done = true
		var hop := absf(sin(_t * 9.0)) * 0.6 if _guest.scares(pl.pos) else 0.0
		var foot := _proj(Vector3(pl.pos.x, pl.pos.y, maxf(pl.jump, hop)))
		_figs.draw(_pen, _who[pl.idx], _figs.picture(pl, sim, _t), foot, Figures.faces_right(pl))
	if not guest_done:
		_draw_guest()
	if not ball_done:
		_draw_ball()


func _draw_guest() -> void:
	_guest.draw(_pen, _proj(Vector3(_guest.pos.x, _guest.pos.y, 0.0)), _t)


func _draw_ball() -> void:
	var hot := sim.petarda and sim.phase == PadelSim.Phase.PLAY
	for i in range(_trail.size() - 1, 1, -1):
		if not hot and i % 2 == 1:
			continue
		var q := _proj(_trail[i])
		var s := (5 if hot else 3) - i / 3
		var col: Color = FLAMES[mini(i / 3, 2)] if hot else (LIME if i < 4 else LIME.darkened(0.25))
		_pen.rect(q.x - s / 2, q.y - s / 2, maxi(s, 1), maxi(s, 1), col)
	var p := _proj(sim.ball.p)
	# The ring that closes on the ball: tap as it meets the ball (CZYSTO is the gold moment).
	var rf := _ring_frac()
	if rf >= 0.0 and not auto_play:
		var clean := absf(sim.cue_left()) <= PadelSim.CLEAN_S
		var r := 6 + int(round(15.0 * rf))
		Shapes.ring(_pen, p, r, r, GOLD if clean else WHITE, 2 if clean or rf < 0.3 else 1)
	if _ring_flash > 0.0:
		var r2 := 6 + int(12.0 * (1.0 - _ring_flash))
		Shapes.ring(_pen, p, r2, r2, GOLD, 2)
	Shapes.ball(_pen, p, hot)


## How open the ring is: 1 when it first shows (0.7 s before the ideal tap), 0 as it closes, -1: no ring.
## It stays up 0.12 s past the ideal moment, the late taps' grace.
func _ring_frac() -> float:
	if sim == null or stage != &"play" or sim.cue_at < 0.0 or sim.phase != PadelSim.Phase.PLAY or sim.players[0].swing >= 0.0:
		return -1.0
	var left := sim.cue_left()
	if left > 0.7 or left < -0.12:
		return -1.0
	return clampf(left / 0.7, 0.0, 1.0)


func _draw_fx() -> void:
	for r: Array in _rings:
		var size := 4 + int(float(r[1]) * 90.0)
		Shapes.ring(_pen, _proj(r[0]), size, size, r[2], 2 if float(r[1]) < 0.15 else 1)
	for p: Array in _parts:
		var q := _proj(p[0])
		var s := int(p[4]) if float(p[2]) > 0.12 else 1
		_pen.rect(q.x, q.y, s, s, p[3])


## Everything over the court while a match is on.
func _draw_play() -> void:
	var me := sim.players[0]
	if me.human:
		var over := _proj(Vector3(me.pos.x, me.pos.y, me.jump)) - Vector2(0, 40)
		if _tell > 0.0 and _tell_s != "":
			Shapes.word(_pen, _tell_s, over.x, over.y - 3, GOLD if _tell_s == Words.one("perfect") else WHITE)
		elif _t - _yours_t < 0.7 and not auto_play:
			Shapes.word(_pen, Words.one("yours"), over.x, over.y - 3, Color8(150, 240, 120))
		elif sim.phase == PadelSim.Phase.SERVE or (sim.phase == PadelSim.Phase.PLAY and sim.rally_hits < 2):
			# Whose figure is yours, as a point begins; the gold ring says it from then on.
			Shapes.word(_pen, Words.one("you"), over.x, over.y - 3, GOLD)
	if not auto_play and not _howto:
		_draw_buttons()
	_hud.board(_pen, W, sim, [[Words.one("you"), partner], [_short(rivals[0]), _short(rivals[1])]])
	if not auto_play:
		_hud.cross(_pen, _quit_c() / K, _r(17.0), quit_armed())
	if _howto:
		_hud.howto(_pen, W, H, _t, "howto_go")
		_hud.skip(_pen, _skip_c() / K, 0)
		if quit_armed():
			_hud.talk(_pen, W, _sub, 46.0)
		return
	if sim.warming():
		var n := mini(PadelSim.WARM_BALLS - sim.warm_left + 1, PadelSim.WARM_BALLS)
		Shapes.word(_pen, Words.one("warm") % [n, PadelSim.WARM_BALLS], W * 0.5, Hud.TOP + Hud.TALL + 2, GOLD)
		_hud.skip(_pen, _skip_c() / K, 0)
	elif sim.phase == PadelSim.Phase.PLAY and sim.rally_hits >= 6 and _callout_t <= 0.0:
		_hud.rally(_pen, W, sim.rally_hits)
	if _callout_t > 0.0 and _callout != "":
		_hud.callout(_pen, W, _callout, _callout_c, _callout_age, _callout_t)
	if _sub_t > 0.0 and _sub != "":
		_hud.talk(_pen, W, _sub, 66.0 if _callout_t > 0.0 else 46.0)


func _r(points: float) -> int:
	return maxi(4, roundi(points * _pt() / K))


func _draw_buttons() -> void:
	var s := get_viewport().get_visible_rect().size
	var base := _stick_base if _stick_on else Vector2(104 * _pt(), s.y - 96 * _pt())
	var knob := (_stick_knob - _stick_base) / K if _stick_on else Vector2.ZERO
	var smash := not sim.held and sim.ball.p.z > 1.85 and sim.bounces == 0 and sim.can_hit(sim.players[0])
	_hud.pads(_pen, {"hit": _hit_c() / K, "lob": _lob_c() / K, "flame": _flame_c() / K, "stick": base / K},
			{"hit": _r(HIT_R), "lob": _r(LOB_R), "flame": _r(FLAME_R), "stick": _r(STICK_R)}, knob.round(), sim,
			{"glow": _hit_glow, "hit": _hit_press, "lob": _lob_press, "ring": _ring_frac(), "held": _stick_on, "smash": smash,
				"clean": absf(sim.cue_left()) <= PadelSim.CLEAN_S})


# --- the thumbs ---------------------------------------------------------------------------------

func _pt() -> float:
	if hud != null and "pt" in hud:
		return float(hud.pt)
	return maxf(get_viewport().get_visible_rect().size.y / 390.0, 0.5)


func _corner(at: Vector2) -> Vector2:
	return get_viewport().get_visible_rect().size - at * _pt()


func _hit_c() -> Vector2:
	return _corner(HIT_AT)


func _lob_c() -> Vector2:
	return _corner(LOB_AT)


func _flame_c() -> Vector2:
	return _corner(FLAME_AT)


func _quit_c() -> Vector2:
	return Vector2(get_viewport().get_visible_rect().size.x - 34 * _pt(), 32 * _pt())


func _skip_c() -> Vector2:
	return Vector2(get_viewport().get_visible_rect().size.x - 108 * _pt(), 84 * _pt())


func _release_input() -> void:
	_keys = Vector2.ZERO
	_touches.clear()
	_stick_on = false
	_stick_base = Vector2.ZERO
	_stick_knob = Vector2.ZERO
	_pad_stick = Vector2.ZERO


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_release_input()
		_hold(true)
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED] and not _away:
		_hold(false)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and inside:
		leave()


## The app goes away (a call, the notification shade): the ball waits, or the rivals would take points off nobody.
## A live match goes on at a tap; a start screen or a result card by itself. The bots play on.
func _hold(on: bool) -> void:
	if not inside or auto_play or on == _held:
		return
	_held = on
	if on:
		_held_ms = Time.get_ticks_msec()
		_away = stage == &"play" and not _howto and sim.decided() < 0
		if _away:
			_say(Words.one("away"), GOLD, INTRO_S)
			_canvas.queue_redraw()
	else:
		_away = false
		_callout_t = 0.0
		if _end_t >= 0.0:
			_end_t += float(Time.get_ticks_msec() - _held_ms)  # the result's own seconds don't run out unseen
	for p: AudioStreamPlayer in [_music, _amb]:
		if p != null:
			p.stream_paused = on


func _input(event: InputEvent) -> void:
	if not inside:
		return
	# Taken before it is read: the tap that leaves the court must not press the city's button under it.
	if not event is InputEventAction:
		get_viewport().set_input_as_handled()
	if _away:
		if event.is_pressed() and not event.is_echo():
			_hold(false)  # this tap only wakes the match: it must not swing or arm the ✕
		return
	if event is InputEventJoypadMotion:
		var stick := Gamepad.stick()
		_pad_stick = Vector2(stick.x, -stick.y)
	elif event is InputEventJoypadButton:
		_on_pad(event as InputEventJoypadButton)
	elif event is InputEventScreenTouch:
		_on_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		var e := event as InputEventScreenDrag
		if str(_touches.get(e.index, "")) == "stick":
			_stick_knob = _stick_base + (e.position - _stick_base).limit_length(STICK_R * _pt())
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.echo:
			return
		_on_key(k.keycode, k.pressed)


## Astra bug hunt 2026-12-07 E14: the pad can take the how-to, warm up and play the match.
func _on_pad(event: InputEventJoypadButton) -> void:
	var command := Gamepad.command(event)
	if stage != &"play" and not _howto:
		match command:
			"primary":
				_choose(_cards.chosen())
				return
			"zoom_in", "flash":
				_cards.walk(-1)
				return
			"zoom_out", "radio":
				_cards.walk(1)
				return
	if command == "primary":
		if _howto:
			_start_warmup()
		else:
			_press(PadelSim.Shot.DRIVE)
	elif command == "secondary" and not _howto:
		_press(PadelSim.Shot.LOB)
	elif command == "follow" and not _howto:
		_arm()
	elif command == "settings" and (_howto or sim.warming()):
		_skip_warmup()
	elif Gamepad.closes(event):
		leave()


func _on_touch(e: InputEventScreenTouch) -> void:
	if not e.pressed:
		if str(_touches.get(e.index, "")) == "stick":
			_stick_on = false
		_touches.erase(e.index)
		return
	_cards.keyed = false
	var what := _zone(e.position, _pt())
	if what == "stick" and _touches.values().has("stick"):
		return
	_touches[e.index] = what
	match what:
		"howto":
			_start_warmup()
		"skip":
			_skip_warmup()
		"hit":
			_press(PadelSim.Shot.DRIVE)
		"lob":
			_press(PadelSim.Shot.LOB)
		"flame":
			_arm()
		"quit":
			leave()
		"card":
			_choose(_cards.at(e.position / K))
		"stick":
			_stick_on = true
			_stick_base = e.position
			_stick_knob = e.position


func _on_key(code: Key, on: bool) -> void:
	if stage != &"play" and not _howto and on:
		match code:
			KEY_LEFT, KEY_UP, KEY_A, KEY_W:
				_cards.walk(-1)
				return
			KEY_RIGHT, KEY_DOWN, KEY_D, KEY_S, KEY_TAB:
				_cards.walk(1)
				return
			KEY_SPACE, KEY_J, KEY_ENTER, KEY_KP_ENTER:
				_choose(_cards.chosen())
				return
	match code:
		KEY_LEFT, KEY_A:
			_keys.x = -1.0 if on else (0.0 if _keys.x < 0 else _keys.x)
		KEY_RIGHT, KEY_D:
			_keys.x = 1.0 if on else (0.0 if _keys.x > 0 else _keys.x)
		KEY_UP, KEY_W:
			_keys.y = 1.0 if on else (0.0 if _keys.y > 0 else _keys.y)
		KEY_DOWN, KEY_S:
			_keys.y = -1.0 if on else (0.0 if _keys.y < 0 else _keys.y)
		KEY_SPACE, KEY_J, KEY_ENTER, KEY_KP_ENTER:
			if on and _howto:
				_start_warmup()
			elif on:
				_press(PadelSim.Shot.DRIVE)
		KEY_K, KEY_L:
			if on:
				_press(PadelSim.Shot.LOB)
		KEY_E:
			if on:
				_arm()
		KEY_P, KEY_TAB:
			# POMIŃ from a keyboard (Autopilot, the Mac): the same as the pill. Enter answers the card
			# like a tap (the warm-up starts), so a player dismissing a card does not lose it.
			if on and (_howto or sim.warming()):
				_skip_warmup()
		KEY_ESCAPE:
			if on:
				leave()


func _zone(p: Vector2, pt: float) -> String:
	if stage != &"result" and p.distance_to(_quit_c()) < 28 * pt:
		return "quit"
	if _howto and stage == &"menu":
		return "howto"
	if stage != &"play":
		return "card"
	if (_howto or sim.warming()) and ((p - _skip_c()) / pt).abs().x < 44.0 and ((p - _skip_c()) / pt).abs().y < 26.0:
		return "skip"
	if _howto:
		return "howto"
	if sim.power_on and not sim.warming() and p.distance_to(_flame_c()) < 46 * pt:
		return "flame"
	if p.distance_to(_hit_c()) < 78 * pt:
		return "hit"
	if p.distance_to(_lob_c()) < 54 * pt:
		return "lob"
	if p.x < get_viewport().get_visible_rect().size.x * 0.55:
		return "stick"
	# Anywhere else on the right: a hit (a big target for a thumb).
	return "hit"


func _arm() -> void:
	if auto_play or stage != &"play":
		return
	sim.arm()
	if sim.armed and _sub == Words.shared("w_petarda_" + _input_kind()):
		_sub_t = 0.0
	_play("flame" if sim.armed else "tick", -4.0)
	if log_on:
		_log("flame: %s, bar %.2f, t %.2f" % ["armed" if sim.armed else "off", sim.bars[0], sim.time])


func _press(shot: int) -> void:
	if auto_play or stage != &"play":
		return
	if shot == PadelSim.Shot.LOB:
		_lob_press = 1.0
	else:
		_hit_press = 1.0
	if log_on:
		var left := sim.cue_left()
		_log("tap: shot %d, %s, t %.2f" % [shot, "ring %+d ms" % roundi(left * 1000.0) if left < INF else "no ring", sim.time])
	sim.press(shot)


# --- sound --------------------------------------------------------------------------------------

func _build_audio() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = &"Scene"  # fix 4: SFX and Ambience fade out under the court (sfx.gd scene_hold)
		add_child(p)
		_sfx.append(p)
	_sounds = Sounds.make()
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	var tune := load(Sounds.MUSIC) as AudioStreamOggVorbis
	tune.loop = true
	_music.stream = tune
	_music.volume_db = -9.0
	add_child(_music)
	_amb = AudioStreamPlayer.new()
	_amb.bus = &"Scene"
	var murmur := "res://audio/sfx/crowd_murmur.wav"
	if ResourceLoader.exists(murmur):
		_amb.stream = load(murmur)
	_amb.volume_db = -4.0
	add_child(_amb)


func _play(name: String, db := 0.0, pitch := 1.0) -> void:
	if _sfx.is_empty() or not _sounds.has(name):
		return
	var takes: Array = _sounds[name]
	_takes[name] = (int(_takes.get(name, -1)) + 1) % takes.size()
	var p := _sfx[_sfx_i]
	_sfx_i = (_sfx_i + 1) % _sfx.size()
	p.stream = takes[_takes[name]]
	p.volume_db = db
	p.pitch_scale = pitch
	p.play()
