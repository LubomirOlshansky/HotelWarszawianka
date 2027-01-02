extends SceneTree
## The 2D kebab stand (kebab_stand.gd's rules, kebab_stand_ui.gd's view; plan doc "First 10
## minutes: Tajny klient", "The 2D kebab stand"):
##   - every stand in data/kebab_stand.json has four dishes with a price and a grade bonus, three
##     sauces with a speed and a colour, and a pour green inside the bottle;
##   - the pour: under the green is dry, over it the jacket; a tap is not a pour; held on, it stops
##     at the spill as the jacket; auto-pour (DOSTĘP) lands in the green; never a fail;
##   - an order to the end: the picks, the price (nothing for the camera's VIP kebab), the tip once;
##     a stand that does not ask "Dla kogo?" goes from the sauce to the build;
##   - the prices painted on the board in the picture are the ones that are charged;
##   - every line the stand and its view ask is in dialogue.json "kebab_stand" in both languages, and
##     on a wide and on a small phone every line and button fits: the words stay in the bottom
##     third, beside the buttons, and the shop's toys can be tapped above them;
##   - the view plays a whole order by itself (auto) to `finished`.
##   godot --headless --path game --script res://tools/check_kebab_stand.gd -- --nosave

const Stand := preload("res://scripts/kebab_stand.gd")
const StandUi := preload("res://scripts/kebab_stand_ui.gd")
const Scene := preload("res://scripts/kemal_scene.gd")
const Lang := preload("res://scripts/lang.gd")

## Every tag the rules and the view ask (literal or built: "pour_" + the verdict, the dish's number).
const TAGS := ["hello", "hello_note", "menu", "sauce", "who", "build", "hot", "vip", "pour", "pour_hint", "pour_auto",
		"pour_good", "pour_dry", "pour_jacket", "pay", "pay_cam", "paid", "paid_cam", "tip", "flyer", "dish_0", "dish_1",
		"dish_2", "dish_3", "sauce_0", "sauce_1", "sauce_2", "who_0", "who_1",
		"street", "btn_pour", "note", "flat", "btn_leave", "blip_paid", "blip_free", "price", "wallet",
		"setting_auto_pour", "hello_back", "pay_tab", "paid_tab", "blip_tab", "ticket_head",
		"hello_back_crew", "pay_tab_crew", "paid_tab_crew", "blip_tab_crew", "ticket_head_crew"]

## A HUD that notes `release_all` (the held GAS must be let go when the counter takes the world).
class StubHud extends Node:
	var released := false
	func release_all() -> void:
		released = true


var problems: Array[String] = []
var checks := 0
var _view: StandUi
var _got: Array = []
var _steps := 0


func _initialize() -> void:
	var sh := StubHud.new()
	StandUi.hold_world(true, null, sh, Callable())
	_expect(sh.released, "B01 hunt 14 Dec: the counter holding the world lets go of the HUD's held GAS")
	sh.free()
	_data()
	_pour()
	_orders()
	_check_failed_tip()
	_words()
	_view = StandUi.new()
	_view.auto_play = true
	root.add_child(_view)
	_view.finished.connect(func(r: Dictionary) -> void: _got.append(r))
	_view.open("kemal", true)
	await process_frame
	_layout()
	_pad_and_viewport()
	_android_back()


func _process(_dt: float) -> bool:
	if _got.is_empty() and _steps < 3000:
		_view._process(1.0 / 30.0)
		_steps += 1
		return false
	_expect(_got.size() == 1, "the view's auto order ends with `finished` (after %d steps)" % _steps)
	if _got.size() == 1:
		var r: Dictionary = _got[0]
		_expect(int(r["dish"]) == 0 and int(r["sauce"]) == 0 and not bool(r["cam"]), "the auto order is the first of each: %s" % r)
		_expect(str(r["pour"]) == "good", "the auto pour lands in the green: %s" % r)
		_expect(int(r["price"]) == 24, "the auto order costs the bun's 24 zł: %s" % r)
		_expect(_steps / 30.0 < 30.0, "the auto order takes under 30 s (%.1f s)" % (_steps / 30.0))
	_expect(not _view.inside, "the view is closed after WYJDŹ")
	_expect(not _view._layer.visible and not _view.is_processing(), "C25: the finished stand is still drawn")
	for p in problems:
		print("  PROBLEM " + p)
	print("check_kebab_stand: %s" % ("OK (%d checks, the auto order in %.1f s)" % [checks, _steps / 30.0] if problems.is_empty() else "%d problems" % problems.size()))
	quit(0 if problems.is_empty() else 1)
	return true


func _check_failed_tip() -> void:
	var shop := preload("res://tools/fakes.gd").ShopWrite.new("tip", 10)
	var view := StandUi.new()
	root.add_child(view)
	view.wire(null, shop.wallet, false, false)
	view.open("kemal", true)
	shop.block()
	view._play("tip")
	_expect(shop.failed() and shop.wallet.zl == 10 and not view.stand.tipped and view.inside,
			"failed tip: no debit or blessing and the counter stays open")
	shop.unblock()
	view._play("tip")
	view._play("tip")
	_expect(shop.committed(10 - Stand.TIP, -Stand.TIP) and view.stand.tipped, "tip retry: one debit and blessing")
	view.free()
	shop.close()


## Use only pad events to order, pour and leave, then check that a stand can be used again.
func _pad_and_viewport() -> void:
	var view := StandUi.new()
	root.add_child(view)
	view.open("kemal", true)
	view._process(StandUi.WIPE_S + 0.01)
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	view._input(a)
	var right := InputEventJoypadButton.new()
	right.button_index = JOY_BUTTON_DPAD_RIGHT
	right.pressed = true
	view._input(right)
	view._input(a)
	_expect(view.stand.phase == Stand.Phase.SAUCE and view.stand.dish == 1,
			"C08: D-pad right and A did not pick the second kebab dish")
	view.stand = _to_pour()
	view._input(a)
	for i in 25:
		view._process(1.0 / 30.0)
	a.pressed = false
	view._input(a)
	view._process(1.0 / 30.0)
	_expect(view.stand.level > 0.0 and view.stand.pour != "", "C08: holding and releasing A did not pour sauce")
	var balance := [10]
	view.pay_tip = func() -> bool:
		balance[0] -= Stand.TIP
		return true
	view.stand.phase = Stand.Phase.DONE
	for i in 3:
		view._play("tip")
	_expect(balance[0] == 10 and not view.stand.tipped, "AS01: the paid screen must never charge for a tip")
	view._show()
	_expect(view.toy_at(view.scene.on_screen(Scene.TOYS["tip"]).get_center()) == "", "AS01: the jar can still be tapped after the payment")
	var back := InputEventJoypadButton.new()
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	view._input(back)
	view._process(StandUi.WIPE_S + 0.01)
	_expect(not view.inside, "C08: B did not leave after the order")
	view.hide_now()
	_expect(not view._layer.visible and not view.is_processing(), "C25: the hidden stand is still drawn")
	view.open("kemal", true)
	_expect(view._layer.visible and view.is_processing(), "C25: the reused stand did not come back")
	view._play("tip")
	view._play("tip")
	_expect(balance[0] == 10 - Stand.TIP and view.stand.tipped, "AS01: an open order can still tip once")
	view.free()


## Android Back respects the same exit rules as the counter's buttons.
func _android_back() -> void:
	var view := StandUi.new()
	root.add_child(view)
	view.open("kemal", true)
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	view._process(StandUi.WIPE_S + 0.01)
	_expect(view.inside and not view._leaving, "Android Back leaves an unfinished order open")
	view.stand.phase = Stand.Phase.DONE
	view.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	view._process(StandUi.WIPE_S + 0.01)
	_expect(not view.inside, "Android Back leaves the counter after the order")
	view.free()


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		problems.append(what)


func _data() -> void:
	var stands: Dictionary = Stand.data().get("stands", {})
	_expect(stands.has("kemal"), "data/kebab_stand.json has Kemal's stand")
	for id: String in stands:
		var s: Dictionary = stands[id]
		var dishes: Array = s.get("dishes", [])
		var sauces: Array = s.get("sauces", [])
		_expect(dishes.size() == 4, "%s: four dishes (the pictures'), got %d" % [id, dishes.size()])
		for d: Dictionary in dishes:
			_expect(int(d.get("price", 0)) > 0 and int(d.get("price", 0)) <= 60, "%s: %s has a price" % [id, d.get("id")])
			var b := float(d.get("bonus", -1.0))
			_expect(b >= 0.0 and b <= 0.5, "%s: %s's grade bonus is 0-0.5" % [id, d.get("id")])
			_expect(int(Scene.BOARD.get(str(d.get("id", "")), -1)) == int(d.get("price", 0)), "%s: %s costs %s zł and the board in the picture says %s" % [id, d.get("id"), d.get("price"), Scene.BOARD.get(str(d.get("id", "")))])
			_expect(Scene.SAUCE_LINE.has(str(d.get("id", ""))), "%s: the view draws %s" % [id, d.get("id")])
		_expect(sauces.size() == 3, "%s: three sauces (the three bottles), got %d" % [id, sauces.size()])
		for c: Dictionary in sauces:
			_expect(float(c.get("speed", 0)) > 0.2 and float(c.get("speed", 0)) < 1.5, "%s: %s pours at a sane speed" % [id, c.get("id")])
			_expect(str(c.get("colour", "")) in Scene.SAUCES, "%s: %s has a colour the view knows" % [id, c.get("id")])
		var st := Stand.new(id)
		var g := st.green()
		_expect(g.x > 0.1 and g.x < g.y and g.y < st.spill(), "%s: the green %s sits inside the bottle (spill %.2f)" % [id, g, st.spill()])
		# the hot one is the hardest: it must still leave time to let go in the green (a 0.15 s window at least)
		for c: Dictionary in sauces:
			_expect((g.y - g.x) / float(c.get("speed", 1.0)) >= 0.15, "%s: %s's green lasts long enough to hit" % [id, c.get("id")])


func _pour() -> void:
	var g := Vector2(0.56, 0.8)
	_expect(Stand.judge(0.3, g) == "dry", "under the green is dry")
	_expect(Stand.judge(0.7, g) == "good", "in the green is good")
	_expect(Stand.judge(0.9, g) == "jacket", "over the green is the jacket")


## An order to the pour; returns the stand there.
func _to_pour(who := true, cam := false, sauce := 0) -> Stand:
	var s := Stand.new("kemal", who)
	_expect(s.on_street(), "the first customer sees the street first")
	s.tick(Stand.HELLO_S + Stand.STREET_S + 0.01, false)
	_expect(s.phase == Stand.Phase.DISH, "the hello gives way to the board")
	s.pick(3)
	s.pick(sauce)
	if who:
		_expect(s.phase == Stand.Phase.WHO, "after the sauce: \"Dla kogo?\"")
		s.pick(1 if cam else 0)
	_expect(s.phase == Stand.Phase.BUILD, "then Kemal builds it")
	s.tick(Stand.BUILD_S + 0.01, false)
	_expect(s.phase == Stand.Phase.POUR, "then the pour")
	return s


func _orders() -> void:
	# held into the green, let go
	var s := _to_pour(true, true)
	var n := 0
	while s.level < (s.green().x + s.green().y) * 0.5 and n < 400:
		s.tick(1.0 / 60.0, true)
		n += 1
	s.tick(1.0 / 60.0, false)
	_expect(s.pour == "good", "held to the middle of the green and let go: good (%.2f)" % s.level)
	s.tick(1.3, false)
	_expect(s.phase == Stand.Phase.PAY, "then BLIP")
	s.tick(Stand.PAY_S + 0.01, false)
	_expect(s.phase == Stand.Phase.DONE and s.leave(), "then WYJDŹ")
	var r := s.result()
	_expect(int(r["price"]) == 0 and bool(r["cam"]) and int(r["dish"]) == 3, "the camera's VIP XXL is on the house: %s" % r)
	# let go early: dry
	s = _to_pour()
	for i in 20:
		s.tick(1.0 / 60.0, true)
	s.tick(1.0 / 60.0, false)
	_expect(s.pour == "dry", "let go early: dry (%.2f)" % s.level)
	_expect(int(s.result()["price"]) == 39, "the XXL for himself costs 39 zł")
	# held on: the jacket, by itself at the spill
	s = _to_pour(true, false, 2)
	for i in 600:
		s.tick(1.0 / 60.0, true)
	_expect(s.pour == "jacket" and is_equal_approx(s.level, s.spill()), "held on: it stops at the spill on the jacket (%.2f)" % s.level)
	# a tap is not a pour
	s = _to_pour()
	s.tick(0.03, true)
	s.tick(0.03, false)
	_expect(s.pour == "" and s.level == 0.0, "a tap shorter than TAP_S pours nothing")
	# auto-pour
	s = _to_pour()
	s.auto_pour = true
	for i in 300:
		s.tick(1.0 / 60.0, false)
	_expect(s.pour == "good", "auto-pour lands in the green (%.2f)" % s.level)
	# a stand that does not ask who
	_to_pour(false)
	# the tip, once
	s = Stand.new()
	_expect(s.tip() and not s.tip(), "the tip jar takes 2 zł once")
	# Kebabulo's order (trend_job.gd's kebab MLASK): his ticket, his tab, no "Dla kogo?"
	s = Stand.new("kemal", false)
	s.for_kebabulo(2, 0)
	_expect(s.ticket() == ["BOX · CZOSNKOWY", "BOX · GARLIC"] and s.tab and not s.ask_who, "Kebabulo's ticket and tab: %s" % str(s.ticket()))
	s.auto_play = true
	for i in 3000:
		if s.phase == Stand.Phase.DONE:
			break
		s.tick(1.0 / 30.0, false)
	var kr := s.result()
	_expect(int(kr["dish"]) == 2 and int(kr["sauce"]) == 0 and int(kr["price"]) == 0 and str(kr["pour"]) == "good", "the autopilot makes his wish, on his tab: %s" % kr)
	_expect(Stand.new().ticket().is_empty() and not Stand.new().tab, "Tajny's stand: no ticket, no tab")
	# The bar crawl's crew (bar_crawl.gd's kebab stop): their tab's words, Kemal's crew hello
	s = Stand.new("kemal", false)
	s.for_order(1, 2, "crew")
	_expect(s.payer == "crew" and s.line == "hello_back_crew" and s.ticket() == ["NA CIENKIM · OSTRY", "THIN PITA · HOT"] and s.price() == 0, "the crew's order: %s, %s" % [s.line, str(s.ticket())])
	# picks out of range do nothing
	s = Stand.new()
	s.tap_hello()
	_expect(not s.pick(7) and s.phase == Stand.Phase.DISH, "a pick off the board does nothing")


func _words() -> void:
	var st := Stand.new()
	for t: String in TAGS:
		_expect(Stand.has_words(t, st.words()), "dialogue.json \"%s\" has no line \"%s\"" % [Stand.GROUP, t])
		var p: Array = Stand.say(t, st.words())
		_expect(str(p[0]) != "" and str(p[1]) != "", "\"%s\" in both languages" % t)


## Every phase and every line of Kemal's on a wide and on a small phone, in both languages.
func _layout() -> void:
	var was := root.size
	var view := StandUi.new()
	root.add_child(view)
	view.open("kemal", true)
	view._wipe = 0.0
	for screen: Vector2i in [Vector2i(2532, 1170), Vector2i(1334, 750)]:
		root.size = screen
		for code: String in ["pl", "en"]:
			Lang.set_code(code)
			for ph: int in Stand.Phase.values():
				var lines: Array = {Stand.Phase.HELLO: ["hello", "hello_back", "hello_back_crew"], Stand.Phase.DISH: ["menu", "flat", "note", "flyer", "tip"],
						Stand.Phase.SAUCE: ["sauce", "flat"], Stand.Phase.WHO: ["who", "flat"], Stand.Phase.BUILD: ["build", "hot", "vip"],
						Stand.Phase.POUR: ["pour", "pour_good", "pour_dry", "pour_jacket"], Stand.Phase.PAY: ["pay", "pay_cam", "pay_tab", "pay_tab_crew"],
						Stand.Phase.DONE: ["paid", "paid_cam", "paid_tab", "paid_tab_crew"]}[ph]
				for tag: String in lines:
					view.stand.phase = ph as Stand.Phase
					view.stand.t = 2.0
					view.stand.line = tag
					view._show()
					view.strip.lay_out()
					var r := view.strip.rects()
					var what := "%s, %s, %s \"%s\"" % [screen, code, Stand.Phase.keys()[ph], tag]
					var words: Rect2 = r["strip"]
					_expect(words.position.y >= screen.y * 0.66 and words.end.y <= screen.y, "%s: the words are in the bottom third (%s)" % [what, words])
					_expect(bool(r["fits"]), "%s: the buttons' words fit" % what)
					for b: Rect2 in r["buttons"]:
						_expect(not b.intersects(words) and b.end.x <= screen.x and b.size.x >= 44.0 * view.strip.pt, "%s: the button %s beside the words %s" % [what, b, words])
			view.stand.phase = Stand.Phase.DISH
			view._show()
			for toy: String in Scene.TOYS:
				var at := view.scene.on_screen(Scene.TOYS[toy]).get_center()
				_expect(view.toy_at(at) == toy and view.strip.button_at(at) < 0, "%s: a finger on the %s finds it" % [screen, toy])
	Lang.set_code("pl")
	root.size = was
	view.free()
