extends SceneTree
## Vipkac's two questlines (vipkac.gd, vipkac_shop.gd, vipkac_drop.gd; docs/design/vipkac.md), on the
## activity kit with the shared stand-ins (fakes.gd) and the real director (activities.gd). Checks that:
## - every word the two scripts show is a line of dialogue.json group `vipkac` with its tag, in Polish and
##   English with the same placeholders, and the passengers' bubble groups have their tags;
## - the rules: the pay (late halves it, never negative), the results (any delivery or opened door
##   finishes: SILVER; GOLD on time with the bags, or with the whole committee), the drop's nearest-sitter
##   target, the queue's place on Vipkac's front;
## - the shopper's run through the kit: the call by its own clock only in its hours and through the call
##   gate, the offer, Klaudia at the door, a bump crumples one bag (not two in a row), Pani Bożena rings
##   half way while the car keeps driving, a declined call sends it back to Vipkac, the swap card holds
##   the clock, the Szeraton's card pays and finishes GOLD; late finishes SILVER at half pay; reaching the
##   Bristol first makes her ring at its door; the ✕ drops it with Klaudia's words; no helicopter on a run;
## - "done means done" and replays (F 2026-11-25, missions rule): a finished questline never phones by
##   the clock again, and its phone in QUESTS (`ring`) still starts it;
## - the drop: the queue is held for the run (crowds.gd `hold_queue`) and let go however the run ends
##   (the doors, the clock, the ✕); the target is always the nearest sitter left, then the door; three
##   sitters give GOLD and the top card, the clock out the empty box (SILVER);
## - crowds.gd's held queue: its site at Vipkac's front, held and let go;
## - both questlines join the QUESTS list from main.gd's generic `story_def` loop (the wiring regression).
##   godot --headless --path game --script res://tools/check_vipkac.gd -- --nosave

const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Crowds := preload("res://scripts/crowds.gd")
const StoryQuests := preload("res://scripts/story_quests.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Vipkac := preload("res://scripts/vipkac.gd")
const Shop := preload("res://scripts/vipkac_shop.gd")
const Drop := preload("res://scripts/vipkac_drop.gd")

const DT := 0.1
const SCRATCH := "user://check_vipkac_settlement.cfg"


## crowds.gd's `hold_queue` as the drop calls it: what is held now, and every call.
class FakeCrowds extends Node:
	var held := {}
	var calls: Array[int] = []
	func hold_queue(id: String, n: int) -> void:
		calls.append(n)
		if n > 0:
			held[id] = n
		else:
			held.erase(id)


## An activity that holds the opening (tajny_klient.gd's `holds_opening`) while `hold` is on.
class Opening extends "res://scripts/activity.gd":
	var hold := true
	func _process(_dt: float) -> void:
		pass
	func holds_opening() -> bool:
		return hold


## An activity with its own `story` field, as drift_event.gd keeps its def.
class Keeper extends Node:
	var story := {}
	func story_def() -> Dictionary:
		return {"id": "keeper"}


var _fails: Array[String] = []
var _pos := Vector3.ZERO
var _kmh := 0.0
var _flying := false
var _hour := 12.0
var _closed := {}
var _finished: Array[String] = []
var _gold: Array[String] = []
var _hud: Fakes.Hud
var _wallet: Wallet
var _dialogue: Fakes.Dialogue
var _car: Fakes.Car
var _crowds: FakeCrowds
var _director: Activities
var _world: Node3D
var _map: Node3D


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	_words()
	_rules()
	_crowds_queue()
	_make()
	_shop_run()
	_shop_late()
	_shop_fast_and_quit()
	_replay()
	_opening_first()
	_drop_run()
	_drop_clock_and_quit()
	_wiring()
	_faces()
	_wallet.free()
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	if _fails.is_empty():
		print("check_vipkac: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_vipkac: FAIL " + f)
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails.append(what)


# --- the words -----------------------------------------------------------------------------------

func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var tags := {}
	for l: Array in d.get(Vipkac.WORDS, []):
		var only: String = (l[2] as Dictionary).get("only", "") if l.size() > 2 and l[2] is Dictionary else ""
		_expect(only != "", "vipkac line with no tag: %s" % str(l[0]))
		_expect(str(l[0]) != "" and str(l[1]) != "", "vipkac %s: Polish and English" % only)
		_expect(str(l[0]).count("%") == str(l[1]).count("%"), "vipkac %s: the same placeholders in both" % only)
		tags[only] = true
	# Every tag the scripts ask for (`_w("...")`, both sides of a choice) and the drop's four result cards.
	var want := {}
	var re := RegEx.create_from_string("_w\\(\"([a-z0-9_]+)\"(?: if [^\"]* else \"([a-z0-9_]+)\")?")
	for path: String in ["res://scripts/vipkac_shop.gd", "res://scripts/vipkac_drop.gd"]:
		for m: RegExMatch in re.search_all(FileAccess.get_file_as_string(path)):
			for g in [1, 2]:
				if m.get_string(g) != "":
					want[m.get_string(g)] = true
	for n in Vipkac.SITTERS.size() + 1:
		want[Vipkac.drop_tier(n) + "_title"] = true
		want[Vipkac.drop_tier(n) + "_body"] = true
	_expect(want.size() >= 40, "the scripts' word tags were read (%d)" % want.size())
	for t: String in want:
		_expect(tags.has(t), "dialogue.json vipkac has no line tagged %s" % t)
	for g: Array in [[Vipkac.SHOP_LINES, ["hello", "bump", "ruined", "call", ""]], [Vipkac.DROP_LINES, ["hello", "bump", ""]],
			[Vipkac.SITTER_LINES, ["wiesia", "gienek", "julka"]]]:
		var seen := {}
		for l: Array in d.get(str(g[0]), []):
			_expect(str(l[0]) != "" and str(l[1]) != "", "%s: Polish and English" % g[0])
			seen[(l[2] as Dictionary).get("only", "") if l.size() > 2 and l[2] is Dictionary else ""] = true
		for t: String in g[1]:
			_expect(seen.has(t), "%s has a line for '%s'" % [g[0], t])
	var queue_lines := 0
	for l: Array in d.get("viral", []):
		if l.size() > 2 and l[2] is Dictionary and (l[2] as Dictionary).get("only", "") == "vipkac":
			queue_lines += 1
	_expect(queue_lines >= 2, "the queue at Vipkac has viral lines (%d)" % queue_lines)


# --- the rules -----------------------------------------------------------------------------------

func _rules() -> void:
	var full: Array = Vipkac.shop_pay(Vipkac.BAGS, 60.0)
	var late: Array = Vipkac.shop_pay(Vipkac.BAGS, 0.0)
	var none: Array = Vipkac.shop_pay(0, 0.0)
	_expect(int(full[0]) == Vipkac.SHOP_PAY + 60 and int(full[1]) == Vipkac.SHOP_RESPECT, "shop pay on time: pay + 1 zł a second")
	_expect(int(late[0]) == Vipkac.SHOP_PAY / 2, "shop pay late: halved")
	_expect(int(none[0]) >= 0 and int(none[1]) >= 0, "shop pay never negative")
	_expect(Vipkac.shop_result(Vipkac.BAGS, 1.0) == 2 and Vipkac.shop_result(Vipkac.SHOP_GOLD_BAGS - 1, 100.0) == 1
			and Vipkac.shop_result(Vipkac.BAGS, 0.0) == 1, "shop result: GOLD on time with the bags, else SILVER")
	_expect(int(Vipkac.drop_pay(3)[0]) == Vipkac.DROP_PAY + 3 * Vipkac.DROP_PAY_SITTER, "drop pay by sitters")
	_expect(Vipkac.drop_result(3) == 2 and Vipkac.drop_result(0) == 1, "drop result: GOLD with the committee, SILVER otherwise")
	var wiesia: Vector2 = Vipkac.SITTERS[0]["at"]
	_expect(Vipkac.drop_target([], wiesia + Vector2(5, 0)) == wiesia, "drop target: the nearest sitter")
	_expect(Vipkac.drop_target(["wiesia"], wiesia) != wiesia, "drop target: a sitter in the car is not a target")
	_expect(Vipkac.drop_target(["wiesia", "gienek", "julka"], wiesia) == Vipkac.DOOR, "drop target: the door once all three are in")
	var q := Vipkac.queue_at()
	var a: Vector2 = Vipkac.FRONT[0]
	var b: Vector2 = Vipkac.FRONT[1]
	var t := (q - a).dot((b - a).normalized()) / a.distance_to(b)
	_expect(t > 0.0 and t < 1.0 and q.distance_to(Vipkac.DOOR) < 25.0, "the queue stands on Vipkac's front by the door")


func _crowds_queue() -> void:
	var c := Crowds.new()
	c._add_site({"id": Vipkac.QUEUE_ID, "kind": "trend", "max": Vipkac.QUEUE_N, "tag": "", "at": Vipkac.queue_at()})
	var s: Dictionary = c.sites[c.by_id[Vipkac.QUEUE_ID]]
	s["next"] = 99.0
	c.hold_queue(Vipkac.QUEUE_ID, Vipkac.QUEUE_N)
	_expect(int(c.held.get(Vipkac.QUEUE_ID, 0)) == Vipkac.QUEUE_N and float(s["next"]) == 0.0, "crowds: the held queue rewrites at once")
	c.hold_queue(Vipkac.QUEUE_ID, 0)
	_expect(not c.held.has(Vipkac.QUEUE_ID), "crowds: a queue let go is gone")
	c.free()


# --- the kit -------------------------------------------------------------------------------------

func _make() -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_dialogue = Fakes.Dialogue.new()
	_car = Fakes.Car.new()
	_crowds = FakeCrowds.new()
	_map = Fakes.FlatMap.new()
	for n: Node in [_hud, _dialogue, _car, _crowds, _map]:
		_world.add_child(n)
	_director = Activities.new()
	_director.world_free = func() -> bool: return true


func _ctx() -> GameCtx:
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	ctx.world = _world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = _dialogue
	ctx.map = _map
	ctx.car = null
	ctx.crowds = _crowds
	ctx.vehicle = func() -> Array: return [_pos, _kmh, _flying, _kmh / 3.6]
	ctx.hour = func() -> float: return _hour
	return ctx


func _join(a: Activity) -> Activity:
	var ctx := _ctx()
	_expect(a.install(ctx), "%s installs" % a.get_script().resource_path)
	a.car = _car
	_world.add_child(a)
	a.setup_in(ctx)
	a.set_process(false)
	_director.add(a)
	a.joined(ctx)
	_car.bumped.connect(func(_c: Object, speed: float) -> void: a.call("on_bump", speed))
	a.story_closed = func(id: String) -> bool: return bool(_closed.get(id, false))
	a.story_finished = func(id: String) -> void:
		_finished.append(id)
		_closed[id] = true
		if QuestBook.mark_result(_wallet.intro, id, false):
			_wallet.save()
	a.story_gold = func(id: String) -> void:
		_gold.append(id)
		if QuestBook.mark_result(_wallet.intro, id, true):
			_wallet.save()
	a.invites[(a.call("story_def") as Dictionary)["id"]] = ["x", "x"]
	return a


## Reload while the receipt is still up, as if the app were closed on it.
func _saved_receipt(id: String, before: int) -> void:
	var back := Wallet.new()
	back.path = SCRATCH
	back.load_save()
	_expect(_hud.card != "" and back.zl == _wallet.zl and back.respect == _wallet.respect
			and QuestBook.is_done(back.intro, id) and QuestBook.StoryArc.is_gold(id, back.intro),
			"%s: the receipt's pay and gold result are both on disk" % id)
	_expect(_wallet.write_count() == before + 1, "%s: pay and result write together" % id)
	back.free()


func _run(a: Activity, seconds: float) -> void:
	for i in roundi(seconds / DT):
		a._process(DT)


func _park(a: Activity) -> void:
	var t: Vector3 = a.target_position()
	_pos = Vector3(t.x, 0.0, t.z)
	_kmh = 0.0


var _shop: Shop
var _drop: Drop


func _shop_run() -> void:
	_shop = _join(Shop.new()) as Shop
	var s := _shop
	_expect(s.hours == Vipkac.SHOP_HOURS and s.first_call >= Vipkac.SHOP_FIRST.x and s.first_call <= Vipkac.SHOP_FIRST.y,
			"shop: the call's hours and first call from pacing.json")
	# Out of hours the clock never rings; in hours it does once the first call is due.
	_hour = 22.0
	_run(s, s.first_call + 5.0)
	_expect(s.phase == Activity.Phase.IDLE, "shop: no call at 22:00")
	_hour = 12.0
	_hud.calls_ok = false
	_run(s, 2.0)
	_expect(s.phase == Activity.Phase.IDLE and s.call_waits(), "shop: a due call waits for the call gate (and says it waits)")
	_hud.calls_ok = true
	_run(s, 1.0)
	_expect(s.phase == Activity.Phase.RING and _hud.card.contains("KLAUDIA"), "shop: Klaudia rings in her hours")
	_hud.press(0)
	_expect(s.phase == Activity.Phase.OFFER, "shop: the offer card after the answer")
	_hud.press(0)
	_expect(s.phase == Activity.Phase.RUN and s.stage == Shop.Stage.TO_DOOR and _director.busy(), "shop: the run starts (director busy)")
	_expect(Vector2(s.target_position().x, s.target_position().z).distance_to(Vipkac.DOOR) < 0.1, "shop: sent to Vipkac's door")
	_expect(s.grounded().size() == 2 and str(s.grounded()[0]) != "", "shop: no helicopter on the run")
	_park(s)
	_run(s, 1.4)
	_expect(s.stage == Shop.Stage.LEG and s.leg == 0, "shop: Klaudia gets in at the door")
	_expect(Vector2(s.target_position().x, s.target_position().z).distance_to(Vipkac.BRISTOL) < 0.1, "shop: then to the Bristol")
	_car.bumped.emit(null, 6.0)
	_car.bumped.emit(null, 6.0)
	_expect(s.bags == Vipkac.BAGS - 1, "shop: a bump crumples one bag, not two in a row (%d)" % s.bags)
	# Drive towards the Bristol: under half the way no call; past it (and CALL_AFTER s in) she rings.
	var from := Vipkac.DOOR
	_pos = Vector3(from.x, 0.0, from.y)
	_kmh = 40.0
	_run(s, Vipkac.CALL_AFTER + 1.0)
	_expect(not s.called, "shop: no call before the way is half done")
	var half := from.lerp(Vipkac.BRISTOL, 0.6)
	_pos = Vector3(half.x, 0.0, half.y)
	var t0: float = s._run_t
	_run(s, 0.5)
	_expect(s.called and _hud.card.contains("BO") and _hud.card_is(s), "shop: Pani Bożena rings half way, the phone view is the shop's")
	_expect(Portraits.face(str(_hud.face)) != null, "shop: her call shows her face (face '%s')" % _hud.face)
	_run(s, 2.0)
	_expect(s._run_t > t0 + 2.0, "shop: the car keeps driving under her call (the run's clock goes on)")
	_expect(not s.takes_abort(), "shop: the ✕ waits while her call is up")
	_hud.press(1)
	_expect(s.leg == 1, "shop: declined, back to Vipkac (leg %d)" % s.leg)
	_expect(_hud.card == "", "shop: her call is down (%s)" % _hud.card)
	_expect(_dialogue.count(Vipkac.SHOP_LINES, "call") == 1, "shop: Klaudia says the news")
	_expect(Vector2(s.target_position().x, s.target_position().z).distance_to(Vipkac.DOOR) < 0.1, "shop: the target is Vipkac again")
	_park(s)
	_run(s, 1.4)
	_expect(s.stage == Shop.Stage.SWAP and _hud.card != "", "shop: the swap card at Vipkac")
	var left := s.left
	_run(s, 5.0)
	_expect(is_equal_approx(left, s.left), "shop: the clock stands while the swap card is up")
	_hud.press(0)
	_expect(s.leg == 2 and Vector2(s.target_position().x, s.target_position().z).distance_to(Vipkac.SZERATON) < 0.1, "shop: then the Szeraton")
	var money := _wallet.zl
	var writes := _wallet.write_count()
	_park(s)
	_run(s, 1.4)
	_expect(s.stage == Shop.Stage.DONE and _wallet.zl > money and not s.has_target(), "shop: the Szeraton pays, the target goes")
	_expect(s.result == Activity.Result.GOLD and not bool(s.last.get("late", true)), "shop: on time with 4 bags is GOLD")
	_saved_receipt(Vipkac.SHOP_ID, writes)
	writes = _wallet.write_count()
	_hud.press(0)
	_expect(_wallet.write_count() == writes, "shop: closing the receipt does not write again")
	_expect(s.phase == Activity.Phase.IDLE and _hud.status == "" and _finished.has(Vipkac.SHOP_ID) and _gold.has(Vipkac.SHOP_ID),
			"shop: the result card closes the run, finished GOLD")
	_expect(not _director.busy(), "shop: the director is free after it")
	_closed.erase(Vipkac.SHOP_ID)
	_finished.clear()
	_gold.clear()


func _to_leg(s: Shop) -> void:
	s.meet()
	_park(s)
	_run(s, 1.4)


func _shop_late() -> void:
	var s := _shop
	_to_leg(s)
	s.client_rings()
	_hud.press(0)
	s.left = 0.5
	_park(s)
	_run(s, 1.4)
	_hud.press(0)
	_park(s)
	_run(s, 1.4)
	_expect(s.stage == Shop.Stage.DONE and bool(s.last.get("late", false)) and int(s.last.get("pay", 0)) == Vipkac.SHOP_PAY / 2,
			"shop: late delivers at half pay")
	_hud.press(0)
	_expect(_finished.has(Vipkac.SHOP_ID) and not _gold.has(Vipkac.SHOP_ID), "shop: late still finishes the questline (SILVER)")
	_closed.erase(Vipkac.SHOP_ID)
	_finished.clear()


func _shop_fast_and_quit() -> void:
	var s := _shop
	_to_leg(s)
	_park(s)  # straight to the Bristol, before she rang
	_run(s, 1.4)
	_expect(s.called and _hud.card_is(s), "shop: at the Bristol before her call, she rings at its door")
	s.autopilot = true
	_run(s, Activity.AUTO_ANSWER + 0.3)
	_expect(s.leg == 1 and _hud.card == "", "shop: the autopilot answers her call")
	s.autopilot = false
	var toasts := _hud.toasts.size()
	_director.abort()
	_expect(s.phase == Activity.Phase.IDLE and not s.has_target() and _hud.toasts.size() == toasts + 1, "shop: the ✕ drops the run with Klaudia's words")
	_expect(_finished.is_empty(), "shop: a dropped run does not finish the questline")


## A finished questline never phones by the clock again, and the QUESTS phone still starts it.
func _replay() -> void:
	var s := _shop
	_closed[Vipkac.SHOP_ID] = true
	_hour = 12.0
	_run(s, Vipkac.SHOP_COOL + 60.0)
	_expect(s.phase == Activity.Phase.IDLE, "shop: done, Klaudia never phones by the clock again")
	_expect(not s.call_waits(), "shop: a closed questline holds nobody else's turn")
	_expect(s.ring() and s.phase == Activity.Phase.RING, "shop: the QUESTS phone still rings her (replay by choice)")
	_hud.press(1)
	_expect(s.phase == Activity.Phase.IDLE, "shop: a no leaves her idle")
	_closed.erase(Vipkac.SHOP_ID)


func _drop_run() -> void:
	_drop = _join(Drop.new()) as Drop
	var d := _drop
	_expect(d.hours == Vipkac.DROP_HOURS and d.first_call >= Vipkac.DROP_FIRST.x, "drop: the call's hours and first call from pacing.json")
	_expect(d.meet() and d.phase == Activity.Phase.RUN, "drop: met in person, the run starts")
	_expect(int(_crowds.held.get(Vipkac.QUEUE_ID, 0)) == Vipkac.QUEUE_N, "drop: the queue stands at Vipkac for the run")
	_park(d)
	_run(d, 1.4)
	_expect(d.stage == Drop.Stage.COMMITTEE, "drop: Fabian gets in")
	var order: Array[String] = []
	for i in Vipkac.SITTERS.size():
		var here := Vector2(_pos.x, _pos.z)
		var want := Vipkac.drop_target(d.picked, here)
		_run(d, 0.2)
		_expect(Vector2(d.target_position().x, d.target_position().z).distance_to(want) < 0.1, "drop: the target is the nearest sitter left (%d)" % i)
		_park(d)
		_run(d, 1.4)
		_expect(d.picked.size() == i + 1, "drop: sitter %d gets in" % (i + 1))
		order.append(d.picked[-1])
	_run(d, 0.2)
	_expect(Vector2(d.target_position().x, d.target_position().z).distance_to(Vipkac.DOOR) < 0.1, "drop: with the committee in, to the queue at Vipkac")
	var writes := _wallet.write_count()
	_park(d)
	_run(d, 1.4)
	_expect(d.stage == Drop.Stage.DONE and int(d.last.get("sitters", 0)) == 3 and d.result == Activity.Result.GOLD, "drop: three sitters in time is GOLD")
	_saved_receipt(Vipkac.DROP_ID, writes)
	writes = _wallet.write_count()
	_hud.press(0)
	_expect(_wallet.write_count() == writes, "drop: closing the receipt does not write again")
	_expect(d.phase == Activity.Phase.IDLE and _finished.has(Vipkac.DROP_ID) and _gold.has(Vipkac.DROP_ID), "drop: finished GOLD")
	_expect(not _crowds.held.has(Vipkac.QUEUE_ID), "drop: the queue goes with the run")
	_closed.erase(Vipkac.DROP_ID)
	_finished.clear()
	_gold.clear()


func _drop_clock_and_quit() -> void:
	var d := _drop
	d.meet()
	_park(d)
	_run(d, 1.4)
	_pos = Vector3(5000, 0, 5000)
	_kmh = 40.0
	_run(d, Vipkac.DROP_TIME + 1.0)
	_expect(d.stage == Drop.Stage.DONE and int(d.last.get("sitters", -1)) == 0 and d.result == Activity.Result.SILVER,
			"drop: the clock out gives the empty box (SILVER)")
	_expect(_hud.card != "", "drop: the empty box's card is up")
	_hud.press(0)
	_expect(_finished.has(Vipkac.DROP_ID) and not _crowds.held.has(Vipkac.QUEUE_ID), "drop: the clock-out finishes and lets the queue go")
	_closed.erase(Vipkac.DROP_ID)
	d.meet()
	_expect(_crowds.held.has(Vipkac.QUEUE_ID), "drop: a new run holds the queue again")
	_director.abort()
	_expect(d.phase == Activity.Phase.IDLE and not _crowds.held.has(Vipkac.QUEUE_ID), "drop: the ✕ lets the queue go too")


## Kebabulo's opening goes first (the director's `my_turn`): while it holds, neither friend phones by
## the clock, however long it is due; once it lets go the due call rings.
func _opening_first() -> void:
	var s := _shop
	var o := Opening.new()
	_world.add_child(o)
	_director.add(o)
	_hour = 12.0
	_run(s, Vipkac.SHOP_COOL + 60.0)
	_expect(s.phase == Activity.Phase.IDLE and s.call_waits(), "shop: no call while the opening holds (it waits)")
	o.hold = false
	_run(s, 1.0)
	_expect(s.phase == Activity.Phase.RING, "shop: the opening let go, Klaudia rings")
	_hud.press(1)
	_director.list.erase(o)
	o.free()


## main.gd joins both before `_build_stories`, which adds every activity's `story_def` (and the defs are
## whole: the QUESTS list, the start pins and the phone read them).
func _wiring() -> void:
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	var join_at := main.find("vipkac_shop.gd")
	var stories_at := main.find("\t_build_stories(world)")
	_expect(join_at > 0 and main.contains("vipkac_drop.gd") and join_at < stories_at, "main.gd joins both before _build_stories")
	_expect(main.contains("stories.add_own(activities.list)"), "main.gd's _build_stories adds every activity's story_def")
	var q := StoryQuests.new()
	for a: Activity in [_shop, _drop]:
		var def: Dictionary = a.call("story_def")
		for k: String in ["id", "pl", "en", "who", "hello", "closed", "blurb", "at", "colour", "hours", "call", "meet", "busy", "idle"]:
			_expect(def.has(k), "%s story_def has %s" % [def.get("id", "?"), k])
		_expect((def["call"] as Callable).is_valid() and (def["meet"] as Callable).is_valid(), "%s: its call and meet are callable" % def["id"])
		q.add(def)
	_expect(q.find(Vipkac.SHOP_ID) >= 0 and q.find(Vipkac.DROP_ID) >= 0, "both questlines join story_quests")
	q.free()
	# story_quests.gd `add_own`: after the defs already there, in join order; a keeper gets its def back,
	# an activity without the field gets nothing set (asked with `in`).
	var q2 := StoryQuests.new()
	q2.add({"id": "first"})
	var keep := Keeper.new()
	var plain := Node3D.new()
	q2.add_own([_shop, keep, plain, _drop])
	var ids: Array = q2.defs.map(func(d: Dictionary) -> String: return str(d["id"]))
	_expect(ids == ["first", Vipkac.SHOP_ID, "keeper", Vipkac.DROP_ID], "add_own keeps the order (%s)" % [ids])
	_expect(str(keep.story.get("id", "")) == "keeper", "add_own hands a keeper its def")
	_expect(not "story" in _shop, "the Vipkac activities keep no def of their own")
	keep.free()
	plain.free()
	q2.free()


## 2026-12-04: the questlines came in with no art, so all six speakers showed an initial on a disc.
## Every name that talks in a bubble, a call or a card must reach its own portrait file (a new
## sitter without art, or a renamed one, fails here).
func _faces() -> void:
	var names: Array = [Vipkac.SHOPPER, Vipkac.CLIENT, Vipkac.KID]
	for s: Dictionary in Vipkac.SITTERS:
		names.append(str(s["name"]))
	for who: String in names:
		var tex := Portraits.face(who)
		_expect(tex != null, "faces: '%s' has no portrait (key %s)" % [who, Portraits.key(who)])
		if tex != null:
			_expect(tex.resource_path.get_file() == Portraits.key(who) + ".png", "faces: '%s' shows %s, not its own face" % [who, tex.resource_path.get_file()])
