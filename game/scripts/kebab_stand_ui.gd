extends Node
## The kebab stand's view and touch (kebab_stand.gd has the rules): Kemal's shop on Aleje Jerozolimskie
## in pixels (kemal_scene.gd draws it, scene_strip.gd says the words), full screen, the city's 3D off
## while it is up (GameCtx.city_drawn), as beer pong does.
##
## The order: the street and the grand opening (his first customer only), Kemal behind the counter
## and the dishes as gold buttons, the sauces, "Dla kogo?", he carves the Palace of Culture and
## wraps; then the pour close up: hold anywhere, let go in the green of the gauge; BLIP; WYJDŹ.
## Things to tap in the shop: the tip jar, the DŻEMINI flyer, the note about the boars, the flat
## on the menu for 799 000 zł.
##
## Keys for the Mac: 1-4 the buttons, Space the pour, Enter WYJDŹ. A pad: the cross and A, B leaves.
##
## Cost: kemal_scene.gd's few textured rects and a handful of labels; nothing runs while it is closed.

const Gamepad := preload("res://scripts/gamepad.gd")
const Stand := preload("res://scripts/kebab_stand.gd")
const Scene := preload("res://scripts/kemal_scene.gd")
const Strip := preload("res://scripts/scene_strip.gd")
const UiKit := preload("res://scripts/ui_kit.gd")
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")
const Sfx := preload("res://scripts/sfx.gd")

const WIPE_S := 0.45
const ZOOM_S := 0.5
## How long he carves before he wraps (of Stand.BUILD_S), and the carving's pictures, eight a second.
const CARVE_S := 2.9
const CARVE := [0, 0, 1, 2, 2, 3, 3, 3]
## The gauge (points): its width, how far from the right edge and the top.
const GAUGE_W := 34.0
const GAUGE_IN := 26.0
## The least a toy's touch takes up (points).
const TOUCH_PT := 44.0

## The stand closed after WYJDŹ: the order, or an empty result when leaving after a failed payment.
signal finished(result: Dictionary)

var stand: Stand
var auto_play := false
var auto_pour := false
var log_on := false
var inside := false
## The wallet's złoty for the chip (the owner keeps it current) and the tip's payment: () -> bool.
var zl := 0
var pay_tip := Callable()
## Optional (order) -> actual price, or -1 on failure. Run before the terminal can confirm.
var pay_order := Callable()
var _paid_price := -1
## (name) -> void: a UI cue (hud.gd cue: tick, win, fail); empty in checks.
var cue := Callable()
var scene: Scene
var strip: Strip

var _layer: CanvasLayer
var _gauge: Control
var _dark: ColorRect
var _t := 0.0
var _wipe := 1.0
var _leaving := false
var _finger := false
var _key_finger := false
var _pad_finger := false
var _pad_choice := 0
var _zoom_t := 0.0
var _shake_t := 0.0
var _last_phase := -1
var _last_line := ""
var _last_cut := false
var _auto_t := 0.0


func _ready() -> void:
	set_process(false)


# --- in and out ---------------------------------------------------------------------------------

## The stand `id` (data/kebab_stand.json); `who` asks "Dla kogo?".
## `wish` (dish, sauce): Kebabulo's MLASK order (trend_job.gd): his ticket pinned top left, his tab,
## no "Dla kogo?"; (-1, -1) for Tajny's run.
## `payer` "crew": the bar crawl's group's order instead (their ticket, their tab).
func open(id := "kemal", who := true, wish := Vector2i(-1, -1), payer := "") -> void:
	if _layer == null:
		_build()
	stand = Stand.new(id, who)
	if wish.x >= 0 and wish.y >= 0:
		stand.for_order(wish.x, wish.y, payer)
	stand.auto_play = auto_play
	stand.auto_pour = auto_pour
	_t = 0.0
	_wipe = 1.0
	_leaving = false
	_finger = false
	_key_finger = false
	_pad_finger = false
	_pad_choice = 0
	_zoom_t = 0.0
	_shake_t = 0.0
	_last_phase = -1
	_last_line = ""
	_auto_t = 0.0
	_paid_price = -1
	inside = true
	_layer.visible = true
	set_process(true)
	_show()
	strip.lay_out()
	_log("open %s" % id)


func _leave() -> void:
	if _leaving or (not stand.leave() and not _payment_pending()):
		return
	_leaving = true
	_cue("tick")
	_log("leave: " + stand.summary())


## The world held while a 2D counter is up (this stand, Kemal's window) and let go after, for every
## owner (Tajny's run, the MLASK; one copy, no private ones): the city's 3D off (`city_drawn`), the
## car stopped and still, the HUD away, and back as it was. Returns the HUD's visibility to keep for
## the let-go (pass it back as `hud_was`). Fix 4 (2026-12-10, F: the city, the engine and the radio
## played under Kemal's tasting): the world's sound fades out too (sfx.gd `scene_hold`, under
## `reason`) and back on the let-go; the scene's own cues (hud.cue, Sfx.ui) are on Master and keep on.
static func hold_world(held: bool, car: Node, hud: Node, city_drawn: Callable, hud_was := true, reason := "stand") -> bool:
	Sfx.scene_hold(reason, held)
	if held:
		hud_was = hud == null or hud.get("visible") != false
	if hud != null:
		hud.set("visible", hud_was if not held else false)
		if held and hud.has_method("release_all"):
			hud.release_all()  # the opening finger lift goes to the counter, so GAS would stay on after it (hunt 14 Dec B01)
	if city_drawn.is_valid():
		city_drawn.call(not held)
	if car != null:
		if held:
			if "vel" in car:
				car.set("vel", Vector3.ZERO)
			if "forward_speed" in car:
				car.set("forward_speed", 0.0)
		car.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
	return hud_was


## The owner's side, one copy for every owner (Tajny's run, the MLASK, the crawl's kebab): the
## autopilot and DOSTĘP's auto-pour, the log, the wallet's złoty and tip jar (KebabStand.TIP), the
## HUD's sound cues. Called before each `open`.
func wire(hud: Node, wallet: Node, auto: bool, logs: bool) -> void:
	auto_play = auto
	auto_pour = Access.auto_pour
	log_on = logs
	zl = int(wallet.zl) if wallet != null else 0
	pay_tip = func() -> bool:
		if wallet == null or wallet.commit_shop(Stand.TIP) != "":
			return false
		zl = int(wallet.zl)
		return true
	cue = func(n: String) -> void:
		if hud != null and hud.has_method("cue"):
			hud.cue(n)


## The world held for this stand (`hold_world`), remembered so `release` lets go once, whoever ends it.
var _held_by: Array = []


func hold(car: Node, hud: Node, city_drawn: Callable) -> void:
	if not _held_by.is_empty():
		return
	var was := hold_world(true, car, hud, city_drawn, true, _reason())
	_held_by = [car, hud, city_drawn, was]


func release() -> void:
	if _held_by.is_empty():
		return
	hold_world(false, _held_by[0], _held_by[1], _held_by[2], _held_by[3], _reason())
	_held_by = []


## This stand's own reason for the sound's scene hold (fix 4), so two counters never let go for each other.
func _reason() -> String:
	return "stand_%d" % get_instance_id()


## Taken down at once by its owner (the run dropped): no `finished`; the world let go.
func hide_now() -> void:
	release()
	inside = false
	if _layer != null:
		_layer.visible = false
	set_process(false)


func _close() -> void:
	inside = false
	_layer.visible = false
	set_process(false)
	finished.emit({} if _payment_pending() else stand.result())


func _log(text: String) -> void:
	if log_on:
		print("kebab stand: " + text)


func _cue(n: String) -> void:
	if cue.is_valid():
		cue.call(n)


func _w(tag: String) -> String:
	return _pick(Stand.say(tag, stand.words() if stand != null else "kemal"))


func _pick(pair: Array) -> String:
	return Lang.pick(str(pair[0]), str(pair[1]))


# --- building -----------------------------------------------------------------------------------

func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 30
	add_child(_layer)
	scene = Scene.new()
	_layer.add_child(scene)
	scene.load_art()
	_gauge = Control.new()
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gauge.draw.connect(_draw_gauge)
	_layer.add_child(_gauge)
	strip = Strip.new()
	_layer.add_child(strip)
	_dark = ColorRect.new()
	_dark.color = UiKit.NIGHT_CARD
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_dark)
	_layer.visible = false
	if is_inside_tree():
		get_viewport().size_changed.connect(strip.lay_out)


# --- the frame ----------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not inside:
		return
	_t += dt
	_zoom_t = maxf(0.0, _zoom_t - dt)
	_shake_t = maxf(0.0, _shake_t - dt)
	if _leaving:
		_wipe = minf(1.0, _wipe + dt / WIPE_S)
		if _wipe >= 1.0:
			_close()
			return
	else:
		_wipe = maxf(0.0, _wipe - dt / WIPE_S)
		if (_wipe <= 0.0 or auto_play) and not _payment_pending():
			stand.tick(dt, _holding())
	_react()
	if auto_play and stand.phase == Stand.Phase.DONE and not _leaving:
		_auto_t += dt
		if _auto_t >= Stand.AUTO_DONE_S:
			_leave()
	_show()


func _holding() -> bool:
	return _finger or _key_finger or _pad_finger


## The sounds, the zoom and the shake as the rules move on.
func _react() -> void:
	var p := int(stand.phase)
	if p != _last_phase:
		_last_phase = p
		match stand.phase:
			Stand.Phase.BUILD:
				if stand.cam and not Access.calm:
					_zoom_t = ZOOM_S
				_log("order: " + "/".join(stand.picks))
			Stand.Phase.PAY:
				_confirm_order()
			Stand.Phase.DONE:
				_log("paid %d zl" % _shown_price())
	var cut := _carving() == 1
	if cut and not _last_cut:
		_cue("carve")
	_last_cut = cut
	if stand.line != _last_line:
		_last_line = stand.line
		if stand.line != "":
			_cue("voice_kemal")
		match stand.line:
			"pour_good":
				_cue("win")
				_log("pour good %.2f" % stand.level)
			"pour_dry":
				_log("pour dry %.2f" % stand.level)
			"pour_jacket":
				if not Access.calm:
					_shake_t = 0.25
				_cue("fail")
				_log("pour jacket %.2f" % stand.level)


func _payment_pending() -> bool:
	return stand.phase == Stand.Phase.PAY and pay_order.is_valid() and _paid_price < 0


func _confirm_order() -> void:
	if pay_order.is_valid():
		_paid_price = int(pay_order.call(stand.result()))
		if _paid_price < 0:
			return
		zl -= _paid_price
	_cue("tick")


func _shown_price() -> int:
	return _paid_price if _paid_price >= 0 else stand.price()


## The carving's picture now, -1 when he isn't carving.
func _carving() -> int:
	if stand.phase != Stand.Phase.BUILD or stand.t >= CARVE_S:
		return -1
	return CARVE[int(stand.t * 8.0) % CARVE.size()]


## The picture and the words of this moment.
func _show() -> void:
	if not is_inside_tree():
		return
	var screen := _dark.get_viewport_rect().size
	var ph := stand.phase
	scene.shot = Scene.Shot.POUR if ph == Stand.Phase.POUR else (Scene.Shot.OUTSIDE if stand.on_street() else Scene.Shot.INSIDE)
	scene.carving = _carving()
	match ph:
		Stand.Phase.DISH, Stand.Phase.SAUCE, Stand.Phase.WHO:
			scene.pose = Scene.Pose.LEAN
		Stand.Phase.BUILD:
			scene.pose = Scene.Pose.ROLL
		Stand.Phase.PAY:
			scene.pose = Scene.Pose.PAPER
		Stand.Phase.DONE:
			scene.pose = Scene.Pose.HAND_OVER
		_:
			scene.pose = Scene.Pose.ARMS
	scene.tipped = stand.tipped
	scene.sparklers = stand.cam
	scene.dish = str(stand.dishes()[stand.dish].get("id", "bun")) if stand.dish < stand.dishes().size() else "bun"
	scene.sauce = str(stand.sauces()[stand.sauce].get("colour", "white")) if stand.sauce < stand.sauces().size() else "white"
	scene.poured = stand.level / maxf(stand.green().y, 0.01)
	scene.pouring = ph == Stand.Phase.POUR and stand.pour == "" and (_holding() or ((stand.auto_pour or stand.auto_play) and stand.t >= 0.5))
	scene.on_sleeve = stand.pour == "jacket"
	scene.zoom_at = Vector2(150, 130) if _zoom_t > 0.0 else Vector2.ZERO
	scene.shake = Vector2(roundf(sin(_t * 71.0) * 1.5), roundf(cos(_t * 53.0))) if _shake_t > 0.0 else Vector2.ZERO
	scene.show_at(_t, screen)
	# darkness in four steps, like the picture's own flat colours
	_dark.visible = _wipe > 0.0
	_dark.modulate.a = ceilf(_wipe * 4.0) / 4.0
	_gauge.visible = ph == Stand.Phase.POUR and stand.pour == ""
	if _gauge.visible:
		_gauge.queue_redraw()
	_say()


func _say() -> void:
	var ph := stand.phase
	if stand.on_street():
		strip.say("", "")
		strip.buttons([])
		strip.chips("", _w("street"))
		return
	var owner: Array = stand.stand.get("owner", ["", ""])
	var text := _w(stand.line)
	if stand.line == "hello":
		text += " " + _w("hello_note")
	strip.say(_pick(owner).to_upper(), text)
	var names: Array[String] = []
	match ph:
		Stand.Phase.DISH:
			for i in stand.dishes().size():
				names.append("%s\n%s" % [_w("dish_%d" % i), _w("price").format({"zl": int(stand.dishes()[i].get("price", 0))})])
		Stand.Phase.SAUCE:
			for i in stand.sauces().size():
				names.append(_w("sauce_%d" % i))
		Stand.Phase.WHO:
			names = [_w("who_0"), _w("who_1")]
		Stand.Phase.POUR:
			if stand.pour == "" and not stand.auto_pour:
				names = [_w("btn_pour")]
		Stand.Phase.PAY:
			if _payment_pending():
				names = [Lang.pick("PONÓW", "RETRY"), _w("btn_leave")]
		Stand.Phase.DONE:
			names = [_w("btn_leave")]
	strip.buttons(names)
	strip.pick(_pad_choice if Gamepad.in_use() and names.size() > 1 else -1)
	# Kebabulo's ticket hangs there the whole time; without one, the wallet
	var tk := stand.ticket()
	var blipped := ph == Stand.Phase.DONE or (ph == Stand.Phase.PAY and stand.t >= 0.9 and not _payment_pending())
	var shown_zl := zl
	if _paid_price >= 0 and not blipped:
		shown_zl += _paid_price
	elif not pay_order.is_valid() and blipped:
		shown_zl -= stand.price()
	var corner := "%s %s" % [_w(stand._t_tag("ticket_head")), _pick(tk)] if not tk.is_empty() \
			else _w("wallet").format({"zl": maxi(0, shown_zl)})
	var middle := ""
	if ph == Stand.Phase.POUR and stand.pour == "":
		middle = _w("pour_auto" if stand.auto_pour else "pour_hint")
	var aside := ""
	if ph >= Stand.Phase.PAY and not _payment_pending():
		aside = "BLIP..."
		if blipped:
			aside = _w(stand._t_tag("blip_tab")) if stand.tab else (_w("blip_free") if stand.price() == 0 else _w("blip_paid").format({"zl": _shown_price()}))
	strip.chips(corner, middle, aside)


## The pour's gauge at the right edge: the green, the sauce so far, the line where it is now.
func _draw_gauge() -> void:
	var pt := strip.pt
	var bottom := (strip.rects()["strip"] as Rect2).position.y - 14.0 * pt
	var r := Rect2(strip.safe.end.x - (GAUGE_IN + GAUGE_W) * pt, strip.safe.position.y + 16.0 * pt, GAUGE_W * pt, 0.0)
	r.size.y = bottom - r.position.y
	var g := stand.green()
	var full := stand.spill()
	var y := func(v: float) -> float: return r.end.y - r.size.y * clampf(v / full, 0.0, 1.0)
	_gauge.draw_rect(r.grow(5.0 * pt), UiKit.NIGHT_CARD)
	_gauge.draw_rect(r, UiKit.GOLD_TINT)
	_gauge.draw_rect(Rect2(r.position.x, y.call(g.y), r.size.x, y.call(g.x) - y.call(g.y)), UiKit.GO)
	var top: float = y.call(stand.level)
	_gauge.draw_rect(Rect2(r.position.x + 6.0 * pt, top, r.size.x - 12.0 * pt, r.end.y - top), Scene.SAUCES[scene.sauce])
	_gauge.draw_rect(Rect2(r.position.x - 5.0 * pt, top - 2.0 * pt, r.size.x + 10.0 * pt, 4.0 * pt), UiKit.GOLD)


# --- touch --------------------------------------------------------------------------------------

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and inside:
		_leave()


func _input(event: InputEvent) -> void:
	if not inside or _leaving:
		return
	var vp := get_viewport()
	Gamepad.note(event)
	if event is InputEventJoypadButton:
		_pad_input(event as InputEventJoypadButton)
		vp.set_input_as_handled()
	elif event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.index != 0:
			return
		if e.pressed:
			_down(e.position)
		else:
			_finger = false
		vp.set_input_as_handled()
	elif event is InputEventScreenDrag:
		vp.set_input_as_handled()
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.echo:
			return
		if k.keycode == KEY_SPACE:
			_key_finger = k.pressed
		elif k.pressed and k.keycode >= KEY_1 and k.keycode <= KEY_4:
			_choose(int(k.keycode - KEY_1))
		elif k.pressed and (k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER):
			_leave()
		vp.set_input_as_handled()


## Astra bug hunt 2026-12-07 C08: the pad uses the counter's existing picks, pour and leave.
func _pad_input(button: InputEventJoypadButton) -> void:
	if button.button_index == JOY_BUTTON_A:
		_pad_finger = button.pressed and stand.phase == Stand.Phase.POUR
		if not button.pressed:
			return
		if stand.phase == Stand.Phase.HELLO:
			stand.tap_hello()
		else:
			_choose(_pad_choice)
	elif button.pressed and button.button_index == JOY_BUTTON_B:
		_leave()
	elif button.pressed and button.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
		var count := 0
		match stand.phase:
			Stand.Phase.DISH:
				count = stand.dishes().size()
			Stand.Phase.SAUCE:
				count = stand.sauces().size()
			Stand.Phase.WHO:
				count = 2
		if count > 0:
			_pad_choice = wrapi(_pad_choice + (1 if button.button_index == JOY_BUTTON_DPAD_RIGHT else -1), 0, count)


## A finger down at `at` (screen px): the pour takes all of the screen; else a button, a toy, or a
## tap through the hello.
func _down(at: Vector2) -> void:
	if _wipe > 0.2:
		return
	if stand.phase == Stand.Phase.POUR:
		_finger = true
		return
	var i := strip.button_at(at)
	if i >= 0:
		_choose(i)
		return
	var toy := toy_at(at)
	if toy != "":
		_play(toy)
	elif stand.phase == Stand.Phase.HELLO:
		stand.tap_hello()


## Button `i` of this phase.
func _choose(i: int) -> void:
	if _payment_pending():
		if i == 0:
			_confirm_order()
		elif i == 1:
			_leave()
	elif stand.phase == Stand.Phase.DONE:
		if i == 0:
			_leave()
	elif stand.pick(i):
		_pad_choice = 0
		_cue("tick")


## The thing in the shop under a finger at `at` (screen px), "" for none; the jar only while it takes money.
func toy_at(at: Vector2) -> String:
	if scene.shot != Scene.Shot.INSIDE:
		return ""
	for n: String in Scene.TOYS:
		if n == "tip" and not stand.can_tip():
			continue
		var r := scene.on_screen(Scene.TOYS[n])
		var more := (Vector2.ONE * TOUCH_PT * strip.pt - r.size).max(Vector2.ZERO) * 0.5
		if r.grow_individual(more.x, more.y, more.x, more.y).has_point(at):
			return n
	return ""


func _play(toy: String) -> void:
	if toy != "tip":
		stand.remark(toy)
		_cue("boar" if toy == "note" else "tick")
	elif stand.can_tip() and (not pay_tip.is_valid() or bool(pay_tip.call())):
		if stand.tip():
			_cue("tick")
			_log("tip")
