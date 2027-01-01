extends SceneTree
## A player for the testing agent (skill play-test, 2026-12-22): runs the whole game as a phone player gets it
## and stops the game's time between moves, so an agent can look at the screen, choose one move,
## and see what happened. tools/playtest.py starts it and talks to it.
##
## **It only does what a thumb can do.** Every move is a touch on the screen: a tap on a button, the
## GAS and BRAKE pedals, the steering strip, the helicopter's pads. It never calls a game function,
## never moves the car or advances gameplay directly, because a check that skips the game's own gates can be
## green while the game is broken (Kebabulo's first call, #1838 and #1846). It reads the game to
## describe the screen and to find the way by road; that reading is in `_look`, `_probe` and `_route_state`.
##
## Moves come as JSON files `cmd-N.json` in the --play-dir folder, answers go back as `reply-N.json`
## (N from 1). While there is no next move the main loop waits and the game's clock stands still.
## Between screenshots the renderer draws neither the city nor the HUD (`_draw_views`), so on a cloud
## machine with no GPU a minute of play takes well under a minute, not seven.
##
## Moves ("do"):
##   look                      the screen as it is
##   wait     s                let s seconds pass; ends early on a new card (until: "text": on that text)
##   tap      what | x, y      a tap on the button with that text or name, or on a point
##   hold     what[], s        thumbs held on named controls: gas, brake, left, right, climb, sink
##            x, y, s          or one finger held on a point (pouring the sauce)
##   drive    s [x, z] [kmh]   drive by road to the arrow's goal (or x, z) the way a player follows the line
##   fly      s [x, z]         fly to the arrow's goal (or x, z), above the roofs, and stop over it
##   quit
## Every move may carry "shot": true for a screenshot after it. Drives and holds can request
## "frames": N for a consecutive sequence while the controls are still down.
##
##   godot --path game --resolution 1266x585 --fixed-fps 60 --quit-after 216000 --script res://tools/play_as_player.gd \
##       -- --nosave --prebuilt --play-dir=DIR

const PlaytestRoute := preload("res://scripts/playtest_route.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Messages := preload("res://scripts/messages.gd")
const PlayStats := preload("res://scripts/play_stats.gd")

## Fingers: the left thumb steers, the right thumb is on the pedals. A tap has the first finger too:
## nothing is held between moves, and the full-screen scenes (the counter, the tasting) hear only that one.
const STEER_FINGER := 0
const PEDAL_FINGER := 1
const TAP_FINGER := 0
## A tap's length in frames (the HUD takes up to 350 ms as a tap).
const TAP_FRAMES := 5
## How far (pt) the steering thumb goes for full lock, and the bearing (degrees) that asks for it.
const STEER_REACH := 42.0
const FULL_LOCK_DEG := 32.0
## The goal is reached within ARRIVE_M m at under ARRIVE_KMH (the first door reaches 4 m).
const ARRIVE_M := 3.0
const ARRIVE_KMH := 4.0
## With the gas held and no METRES moved for STUCK_S s the car is stuck: noted once, then the
## player backs out for BACK_S s, as a person would.
const STUCK_S := 3.0
const STUCK_MOVED_M := 1.5
const BACK_S := 1.6
## A drive ends when the pedals have been gone this long (s): a full-screen scene or a police talk is up.
const NO_PEDALS_S := 1.0
## The answer lists what came and went on the screen, looked at this often (s).
const WATCH_S := 0.2
## With no move for this long (s of real time) the agent is gone: quit.
const IDLE_QUIT_S := 1800.0
## A frame's worth of play at --fixed-fps 60.
const FRAME := 1.0 / 60.0
## Frames drawn before a screenshot is read (the city image, then the HUD over it, then the copy).
const SHOT_DRAWS := 3
## A short sequence fits in memory so no PNG is written until the move ends.
const MAX_MOTION_FRAMES := 12

var dir := ""
var _n := 0
var _cmd := {}
var _left := 0.0
var _t := 0.0
var _watch_left := 0.0
var _seen := {}
var _news: Array[Dictionary] = []
var _stops: Array[Dictionary] = []
var _hooked := false
var _card_was := ""
var _held := {}
var _tap_left := 0
var _tap_at := Vector2.INF
var _moved_at := Vector2.INF
var _still := 0.0
var _backing := 0.0
var _no_pedals := 0.0
var _back_side := 1.0
var _loading := true
var _motion: Array[Dictionary] = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--play-dir="):
			dir = a.trim_prefix("--play-dir=")
	if dir == "" or not "--nosave" in OS.get_cmdline_user_args():
		print("play_as_player: needs --nosave and --play-dir=DIR")
		quit(2)
		return
	if not OS.get_user_data_dir().simplify_path().begins_with(dir.simplify_path().trim_suffix("/") + "/"):
		print("play_as_player: user data must be inside the playtest run folder (start with tools/playtest.py)")
		quit(2)
		return
	change_scene_to_file("res://main.tscn")


func _main() -> Node:
	return root.get_node_or_null("Main")


func _process(dt: float) -> bool:
	if dir == "":
		return true
	var m := _main()
	_draw_views(false)
	if _loading:
		# The first answer comes once the title takes a tap (or the city is in, with --notitle).
		if m == null or not (m.get("_started") or (m.get("title") != null and m.title.ready_to_drive)):
			return false
		_loading = false
		_answer("ready")
	_t += dt
	_listen(m)
	_watch_left -= dt
	if _watch_left <= 0.0:
		_watch_left = WATCH_S
		_watch()
	if not _cmd.is_empty():
		_motion_frame(m)
		_step(m, dt)
	if _cmd.is_empty():
		return _next(m)
	return false


# --- moves -----------------------------------------------------------------------------------------

## Waits for the next move with the game's clock standing still. True: quit.
func _next(m: Node) -> bool:
	_n += 1
	var file := dir.path_join("cmd-%d.json" % _n)
	var since := Time.get_ticks_usec()
	while not FileAccess.file_exists(file):
		OS.delay_msec(20)
		if Time.get_ticks_usec() - since > IDLE_QUIT_S * 1000000.0:
			print("play_as_player: no move for %d s, quitting" % int(IDLE_QUIT_S))
			return true
	if m != null and m.get("eyes") != null:
		discount_pause(m.eyes, Time.get_ticks_usec() - since)
	var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	_cmd = got if got is Dictionary else {"do": "bad"}
	_news.clear()
	_stops.clear()
	_motion.clear()
	_left = float(_cmd.get("s", 0.0))
	_still = 0.0
	_moved_at = Vector2.INF
	_backing = 0.0
	_no_pedals = 0.0
	match str(_cmd.get("do", "")):
		"look":
			_end("looked")
		"quit":
			_end("bye")
			return true
		"wait":
			pass
		"tap":
			_tap_at = _find_tap()
			if _tap_at == Vector2.INF:
				_end("nothing on the screen to tap called '%s'" % _cmd.get("what", ""))
			else:
				_touch(TAP_FINGER, _tap_at, true)
				_tap_left = TAP_FRAMES
				_left = maxf(_left, 0.6)
		"hold":
			if _cmd.has("x") and _cmd.has("y"):
				_held["steer"] = Vector2(float(_cmd["x"]), float(_cmd["y"]))
				_touch(STEER_FINGER, _held["steer"], true)
			for w: String in _cmd.get("what", []):
				if not _press_control(w.to_lower(), true):
					_lift_all()
					_end("no control called '%s' on the screen" % w)
					break
		"drive", "fly":
			PlaytestRoute.clear_route()
		_:
			_end("unknown move")
	return false


func _step(m: Node, dt: float) -> void:
	_left -= dt
	if _tap_left > 0:
		_tap_left -= 1
		if _tap_left == 0:
			_touch(TAP_FINGER, _tap_at, false)
		return
	var card := _card_key(m)
	var new_card := card != "" and card != _card_was
	_card_was = card
	match str(_cmd["do"]):
		"wait":
			var want := str(_cmd.get("until", ""))
			if want != "":
				if _on_screen(want):
					_end("'%s' is on the screen" % want)
					return
			elif new_card:
				_end("a card came up")
				return
		"drive":
			if new_card:
				_end("a card came up")
				return
			if _drive(m, dt):
				return
		"fly":
			if new_card:
				_end("a card came up")
				return
			if _fly(m):
				return
	if _left <= 0.0:
		_end("time is up")


## Lets go of everything, looks once more and answers.
func _end(why: String) -> void:
	_lift_all()
	_watch()
	_answer(why)
	_cmd = {}


## One frame of driving with two thumbs. True when the move ended.
func _drive(m: Node, dt: float) -> bool:
	if m.get("flying") == true:
		_end("in the helicopter: use fly")
		return true
	_no_pedals = 0.0 if _named("gas").has_area() else _no_pedals + dt
	if _no_pedals > NO_PEDALS_S:
		_end("the pedals are gone: a scene or a talk is up, take a shot and tap it")
		return true
	var st := _route_state()
	if st.has("error"):
		_end(str(st["error"]))
		return true
	if str(st.get("goal_source", "")) == "":
		_end("no arrow and no goal given: nowhere to drive")
		return true
	var kmh := float(st["speed_kmh"])
	var far := float(st["goal_m"])
	if far < ARRIVE_M and kmh < ARRIVE_KMH:
		_end("arrived: standing %.1f m from the goal" % far)
		return true
	var at := Vector2(float(st["x"]), float(st["z"]))
	if _backing > 0.0:
		_backing -= dt
		_steer(_back_side)
		_pedal("brake")
		if _backing <= 0.0:
			_moved_at = at
			_still = 0.0
		return false
	if _moved_at == Vector2.INF or at.distance_to(_moved_at) > STUCK_MOVED_M:
		_moved_at = at
		_still = 0.0
	else:
		_still += dt
	var bearing := float(st.get("bearing_deg", 0.0))
	if _still > STUCK_S and far >= ARRIVE_M:
		_stops.append({"t": snappedf(_t, 0.1), "x": st["x"], "z": st["z"], "heading": st["heading_deg"],
				"street": st.get("street", ""), "place": st.get("place", ""), "side_m": st.get("side_m", 0.0), "bearing": bearing})
		_backing = BACK_S
		_back_side = -signf(bearing) if bearing != 0.0 else 1.0
		return false
	_steer(clampf(bearing / FULL_LOCK_DEG, -1.0, 1.0))
	var want := 0.0 if far < ARRIVE_M else float(st.get("want_kmh", 40.0))
	# Within 25 m of the goal a person rolls in: 1 km/h for each metre left.
	if far < 25.0 and want > 0.0:
		want = minf(want, maxf(8.0, far))
	if kmh > want + 6.0 or (want == 0.0 and kmh > ARRIVE_KMH):
		_pedal("brake")
	elif kmh < want:
		_pedal("gas")
	else:
		_pedal("")
	return false


## One frame of flying: up over the roofs, then the stick towards the goal. True when the move ended.
func _fly(m: Node) -> bool:
	if m.get("flying") != true:
		_end("not in the helicopter")
		return true
	var goal := _own_goal()
	if goal == Vector2.INF:
		var g := PlaytestRoute.get_goal()
		if g.is_empty():
			_end("no arrow and no goal given: nowhere to fly")
			return true
		goal = Vector2(float(g["x"]), float(g["z"]))
	var h: Node3D = m.heli
	var to := goal - Vector2(h.global_position.x, h.global_position.z)
	var over: float = h.global_position.y - float(m.map.top_height(h.global_position.x, h.global_position.z, 8.0))
	var up := over < 15.0 and to.length() > 20.0
	_control("climb", up)
	if to.length() < 6.0:
		_stick(Vector2.ZERO)
		_end("over the goal, %.0f m above what is under it" % over)
		return true
	# The stick turns the nose (x) and pushes ahead (up): turn to the goal first, then go.
	var nose := Vector2(-sin(h.rotation.y), -cos(h.rotation.y))
	var off := nose.angle_to(to)
	var push := clampf(to.length() / 40.0, 0.25, 1.0) * maxf(0.0, cos(off))
	_stick(Vector2(clampf(off, -1.0, 1.0) if absf(off) > 0.05 else 0.0, -push))
	return false


func _own_goal() -> Vector2:
	return Vector2(float(_cmd["x"]), float(_cmd["z"])) if _cmd.has("x") and _cmd.has("z") else Vector2.INF


func _route_state() -> Dictionary:
	var g := _own_goal()
	return PlaytestRoute.get_drive_state(g.x if g != Vector2.INF else NAN, g.y if g != Vector2.INF else NAN,
			false, float(_cmd.get("kmh", 36.0)))


# --- the thumbs -----------------------------------------------------------------------------------

func _touch(finger: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = finger
	e.position = at
	e.pressed = down
	Input.parse_input_event(e)


func _slide(finger: int, from: Vector2, to: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = finger
	e.position = to
	e.relative = to - from
	Input.parse_input_event(e)


## The steering thumb: down on the strip's middle, then slid `side` (-1 left .. 1 right) of its reach.
func _steer(side: float) -> void:
	_stick(Vector2(side, 0.0))


## The left thumb on the strip (the car) or the stick (the helicopter), `v` of its reach.
func _stick(v: Vector2) -> void:
	var hud := _hud()
	var pad := _drift_pad()
	if hud == null:
		return
	var home: Vector2 = pad.steer_home() if pad != null else hud._strip_hint_centre()
	if not _held.has("steer"):
		_touch(STEER_FINGER, home, true)
		_held["steer"] = home
	var to: Vector2 = home + v.limit_length(1.0) * (float(pad.THROW) if pad != null else STEER_REACH) * float(hud.pt)
	if to.distance_to(_held["steer"]) > 0.5:
		_slide(STEER_FINGER, _held["steer"], to)
		_held["steer"] = to


## The right thumb on one pedal, or on none ("").
func _pedal(which: String) -> void:
	if str(_held.get("pedal", "")) == which:
		return
	if _held.get("pedal", "") != "":
		_touch(PEDAL_FINGER, _held["pedal_at"], false)
	_held.erase("pedal")
	if which != "":
		var r := _named(which)
		if r.has_area():
			_touch(PEDAL_FINGER, r.get_center(), true)
			_held["pedal"] = which
			_held["pedal_at"] = r.get_center()


func _control(which: String, down: bool) -> void:
	if down:
		_pedal(which)
	elif _held.get("pedal", "") == which:
		_pedal("")


func _press_control(which: String, down: bool) -> bool:
	match which:
		"left", "right":
			_steer((-1.0 if which == "left" else 1.0) if down else 0.0)
			return true
		"gas", "brake", "hand", "climb", "sink":
			_control(which, down)
			return _held.get("pedal", "") == which
	return false


func _lift_all() -> void:
	_pedal("")
	if _held.has("steer"):
		_touch(STEER_FINGER, _held["steer"], false)
		_held.erase("steer")


# --- the screen -----------------------------------------------------------------------------------

func _hud() -> Node:
	var m := _main()
	return m.get("hud") if m != null else null


## The stadium's own screen (drift_pad.gd), when the car is driven there: the city's controls are hidden then.
func _drift_pad() -> Control:
	var m := _main()
	var at: Variant = m.get("drift") if m != null else null
	return at.drive.pad if at != null and at.inside() and at.drive != null else null


func _named(what: String) -> Rect2:
	var pad := _drift_pad()
	if pad != null:
		return pad.pedal_rect(what)
	var hud := _hud()
	if hud == null or not hud.is_visible():
		return Rect2()
	return hud.touch_targets().get(what, Rect2())


## Where to tap for the move: a point, a control's name, or the button (else the words) with that text.
func _find_tap() -> Vector2:
	if _cmd.has("x") and _cmd.has("y"):
		return Vector2(float(_cmd["x"]), float(_cmd["y"]))
	var what := str(_cmd.get("what", ""))
	var r := _named(what)
	if r.has_area():
		return r.get_center()
	var low := what.to_lower()
	var best := {}
	for it in _look():
		var text := str(it["text"]).to_lower()
		if low == "" or not low in text:
			continue
		var score := (4 if it["button"] else 0) + (2 if text == low else 0) + (1 if text.begins_with(low) else 0)
		if best.is_empty() or score > int(best["score"]):
			best = {"score": score, "at": it["at"]}
	return Vector2(best["at"][0], best["at"][1]) if not best.is_empty() else Vector2.INF


func _on_screen(what: String) -> bool:
	for it in _look():
		if what.to_lower() in str(it["text"]).to_lower():
			return true
	return false


## Every word on the screen now, as a person could read it: [{text, button, at, rect, off}].
## `off`: part of it is outside the screen. Words the game paints itself (draw_string) are not
## here: the screenshot shows them.
func _look() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_gather(root, out, 1.0)
	return out


func _gather(n: Node, out: Array[Dictionary], alpha: float) -> void:
	if n is SubViewport or n is Node3D:
		return
	if n is CanvasLayer and not (n as CanvasLayer).visible:
		return
	if n is CanvasItem:
		var c := n as CanvasItem
		if not c.visible:
			return
		alpha *= c.modulate.a
		if alpha < 0.1:
			return
		if c is Control:
			var text := ""
			if c is Button or c is Label or c is RichTextLabel:
				text = str(c.get("text")).strip_edges()
			var button := c is BaseButton
			if text != "" or button:
				var r := (c as Control).get_global_transform_with_canvas() * Rect2(Vector2.ZERO, (c as Control).size)
				var screen := Rect2(Vector2.ZERO, Vector2(root.size))
				if r.intersects(screen) and r.has_area():
					var words := text
					if button:
						var inner := _words_under(c)
						words = (text + " " + inner).strip_edges() if inner != "" else text
						if words == "":
							words = "[%s]" % c.name
					out.append({"text": words.replace("\n", " / "), "button": button,
							"at": [roundi(r.get_center().x), roundi(r.get_center().y)],
							"rect": [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y)],
							"off": not screen.grow(1.0).encloses(r)})
				if button:
					return
	for k in n.get_children():
		_gather(k, out, alpha)


func _words_under(c: Node) -> String:
	var words := PackedStringArray()
	for l in c.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree() and (l as Label).text != "":
			words.append((l as Label).text)
	return " · ".join(words)


## What came on the screen and what went since the last look. A line whose numbers alone changed is the
## same line (metres, clocks, the speed).
func _watch() -> void:
	var now := {}
	for it in _look():
		var text := str(it["text"])
		var key := ""
		for ch in text:
			key += "#" if ch in "0123456789" else ch
		while "##" in key:
			key = key.replace("##", "#")
		if key in ["", "#"]:
			continue
		now[key] = text
	for k: String in now:
		if not _seen.has(k):
			_news.append({"t": snappedf(_t, 0.1), "came": now[k]})
	for k: String in _seen:
		if not now.has(k):
			_news.append({"t": snappedf(_t, 0.1), "went": _seen[k]})
	_seen = now


## Captions drawn without a label (a hint's ticket, a bubble) are heard from the message director.
func _listen(m: Node) -> void:
	if _hooked or m == null or m.get("hud") == null:
		return
	_hooked = true
	m.hud.messages.started.connect(func(item: Dictionary) -> void:
		if str(item.get("channel", "")) in ["coach", "bubble", "panel"]:
			_news.append({"t": snappedf(_t, 0.1), "said": str(item.get("text_en", item.get("text", ""))),
					"channel": item.get("channel", ""), "points_at": str(item.get("target", ""))}))


func _card_key(m: Node) -> String:
	if m == null or m.get("hud") == null or not m.hud.visible or not m.hud.card_showing():
		return ""
	return "%s|%s" % [m.hud._card_title.text, m.hud._call_name.text if m.hud.call_showing() else ""]


# --- the answer ------------------------------------------------------------------------------------

func _answer(why: String) -> void:
	var since := Time.get_ticks_usec()
	var out := {"n": _n, "ended": why, "t": snappedf(_t, 0.1), "screen": _look(), "news": _news.duplicate(true),
			"stuck": _stops.duplicate(true), "game": _probe()}
	if _cmd.get("shot", false) or why == "ready":
		out["shot"] = _shot()
	if not _motion.is_empty():
		out["motion"] = _save_motion()
	var path := dir.path_join("reply-%d.json" % _n)
	var f := FileAccess.open(path + ".part", FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	DirAccess.rename_absolute(path + ".part", path)
	var m := _main()
	if m != null and m.get("eyes") != null:
		discount_pause(m.eyes, Time.get_ticks_usec() - since)


## What the game knows and the player does not see: for telling a cause, never for a verdict.
func _probe() -> Dictionary:
	var m := _main()
	if m == null or m.get("car") == null or m.get("graph") == null or m.get("hud") == null:
		return {}
	var out := PlaytestRoute.get_drive_state()
	out["title"] = m.title != null
	out["paused"] = paused
	out["zl"] = m.wallet.zl
	out["kebabs_paid"] = int(m.wallet.jobs.get("kebab", 0))
	out["context"] = Messages.CONTEXT_NAMES[m.hud.messages.context]
	out["call_may_ring"] = m.hud.call_ok()
	# The view drawn now, who holds it and the player's own choice: they differ in scenes, tunnels and races.
	var camera := viewed_camera(m)
	out["camera"] = camera[0]
	out["camera_owner"] = camera[1]
	out["camera_set"] = PlayStats.camera_name(m.settings.camera_view)
	out["pedals"] = _named("gas").has_area()
	out["physics"] = m.car.is_physics_processing() and m.car.collision_layer != 0 and m.car.collision_mask != 0
	out["collide"] = str(m.car.collide)
	out["soft"] = m._soft_on()
	# 0 the first delivery is still ahead, else Wallet.FIRST_WIN_PAID or FIRST_WIN_SKIPPED.
	out["first_win"] = int(m.wallet.intro.get(Wallet.FIRST_WIN_KEY, 0))
	# The activity that is on ("" when none) and the card that waits for a thumb, with its answers in order.
	out["activity"] = m.activities.busy_tag() if m.get("activities") != null else ""
	out["card"] = _card_key(m)
	# These are reads only. The opening test still has to see the meter and result buttons and touch them.
	out["tajny_paid"] = int(m.wallet.jobs.get("tajny", 0))
	var boars: Variant = m.wallet.keep.get("boar_rush")
	out["boar_runs"] = int(boars.get("runs", 0)) if boars is Dictionary else 0
	out["horn"] = m.hud.horn_on and _named("nitro").has_area()
	var panel: Control = m.hud.settings_panel
	var feedback: Control = panel.get_node_or_null("FeedbackCard") as Control if panel != null else null
	out["feedback_open"] = feedback != null and feedback.is_visible_in_tree()
	for scene_name: String in ["KebabStand", "PalmTasting", "KemalWindow"]:
		var scene := m.get_node_or_null(scene_name)
		if scene != null and scene.get("inside") == true:
			out["scene"] = scene_name
			break
	var answers := PackedStringArray()
	if out["card"] != "":
		var row: BoxContainer = m.hud._invite.buttons if m.hud._invite_up else (m.hud._call_buttons if m.hud._call_mode else m.hud._card_buttons)
		for i in row.get_child_count():
			var b := row.get_node_or_null("button%d" % i) as Button
			if b != null and b.is_visible_in_tree() and not b.disabled:
				answers.append((b.text + " " + _words_under(b)).strip_edges().replace("\n", " / "))
	out["answers"] = answers
	if m.get("flying") == true:
		# x, y, z are the parked car's: the helicopter's own place, and its height over what is under it.
		var h: Vector3 = m.heli.global_position
		out["heli_x"] = snappedf(h.x, 0.1)
		out["heli_z"] = snappedf(h.z, 0.1)
		out["heli_over_m"] = snappedf(h.y - float(m.map.top_height(h.x, h.z, 8.0)), 0.1)
	var status: Dictionary = m.hud.status_now()
	if not status.is_empty():
		out["objective"] = str(status.get("objective", ""))
		var clock := str(status.get("clock", "")).split(":")
		if out["horn"] and out["activity"] == "boar_rush" and clock.size() == 2:
			out["boar_clock"] = clock[0].to_int() * 60 + clock[1].to_int()
	return out


## When an opaque screen covers the city, the last street camera describes an older frame.
static func viewed_camera(m: Node) -> Array[String]:
	# A ternary of two array literals is untyped and cannot be returned as Array[String].
	var out: Array[String] = ["covered", "covered"]
	if not m._pause._covered:
		out = [str(m._camera_name), str(m._camera_source)]
	return out


## Samples the last frames of one running move, before its touch events are released.
func _motion_frame(m: Node) -> void:
	var count := clampi(int(_cmd.get("frames", 0)), 0, MAX_MOTION_FRAMES)
	if count == 0 or _motion.size() >= count or _left > (float(count) + 0.01) * FRAME:
		return
	if m == null or m.get("cam") == null:
		return
	var cam: Camera3D = m.cam
	var pose := cam.get_camera_transform()
	var since := Time.get_ticks_usec()
	var img := _image(1)
	discount_pause(m.eyes, Time.get_ticks_usec() - since)
	var camera := viewed_camera(m)
	_motion.append({"frame": Engine.get_process_frames(), "image": img, "camera": camera[0],
			"camera_owner": camera[1], "position": [pose.origin.x, pose.origin.y, pose.origin.z],
			"forward": [-pose.basis.z.x, -pose.basis.z.y, -pose.basis.z.z], "fov": cam.fov})


func _save_motion() -> Array[Dictionary]:
	for frame in _motion:
		var img: Image = frame["image"]
		var name := "motion-%03d-%06d.png" % [_n, frame["frame"]]
		frame["shot"] = name if img != null and img.save_png(dir.path_join(name)) == OK else ""
		frame.erase("image")
	return _motion


## EyeView uses wall time to spot a stale lens. Exclude the time this harness stops the game.
static func discount_pause(eyes: RefCounted, elapsed_usec: int) -> void:
	var last := int(eyes.get("_last_driver_us"))
	if last > 0:
		eyes.set("_last_driver_us", last + elapsed_usec)


## Switches the drawing of the city and the HUD at the renderer alone (the nodes keep their own state).
func _draw_views(on: bool) -> void:
	RenderingServer.viewport_set_active(root.get_viewport_rid(), on)
	var m := _main()
	if m != null and m.get("view") != null:
		for v in m.view.find_children("*", "SubViewport", true, false):
			RenderingServer.viewport_set_active((v as SubViewport).get_viewport_rid(), on)


func _image(draws: int) -> Image:
	_draw_views(true)
	for i in draws:
		RenderingServer.force_draw(false)
	var img := root.get_texture().get_image()
	_draw_views(false)
	return img


func _shot() -> String:
	var img := _image(SHOT_DRAWS)
	var path := dir.path_join("shot-%03d.png" % _n)
	return path if img != null and img.save_png(path) == OK else ""
