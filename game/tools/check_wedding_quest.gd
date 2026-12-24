extends SceneTree
## The wedding quest (wedding.gd; docs/design/wedding-quest.md) on the activity kit, the real director, the real
## wallet, the committed lane graph and the game's traffic; the convoy's drives are check_wedding.gd's.
##  Q1 the words: every tag the script and data/wedding.json ask for, in both languages, short;
##  Q2 the places: every stop and every step of the Old Town's ways is clear of the map's houses, each way ends at
##     its stop and starts at the one before, and nobody in a picture stands in another;
##  Q3 a whole run: photo, lanes, photo, brama (by the horn and by the sweets), leg, photo, leg, photo, album; paid
##     once, GOLD with both ribbons, the police's leave and Karowa's own wedding held only while it runs;
##  Q4 closed at every stop, before and after its picture: a new game goes on from there and is paid once; a record
##     that makes no sense starts from the beginning;
##  Q5 the ✕ at every stage: nothing is left, nothing paid, the cars and the traffic given back, and it starts clean.
##   godot --headless --path game --script res://tools/check_wedding_quest.gd -- --nosave
const Fakes := preload("res://tools/fakes.gd")
const RaceBench := preload("res://tools/race_bench.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Wedding := preload("res://scripts/wedding.gd")
const Convoy := preload("res://scripts/wedding_convoy.gd")
const Props := preload("res://scripts/scene_props.gd")
const QuestBook := preload("res://scripts/quest_book.gd")

const DT := 1.0 / 30.0
const SCRATCH := "user://check_wedding_quest.cfg"
## Half a small car and a hand (m).
const CAR_HALF := 1.2
const ASK_CHARS := 80
const LINE_CHARS := 62


## The street scenes' holder, by its group.
class Scenes extends Node:
	var held := {}
	func hold(id: StringName, on: bool) -> void:
		if on:
			held[id] = true
		else:
			held.erase(id)


class PoliceStub extends Node:
	var lenient := Callable()


## What dev_flags.gd asks the game about while it reads the flags.
class Game extends Node:
	var shots := PackedStringArray()
	var cam_test := ""
	var ram_test := 0
	var first_life := false


var bad: Array[String] = []
var _bench: RaceBench
var _world: Node3D
var _hud: Fakes.Hud
var _wallet: Wallet
var _dialogue: Fakes.Dialogue
var _car: Fakes.Car
var _traffic: Traffic
var _scenes: Scenes
var _police: PoliceStub
var _director: Activities
var _q: Wedding
var _kmh := 0.0
var _finished: Array[String] = []
var _gold: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	_bench = RaceBench.new()
	if not _bench.open(root):
		print("check_wedding_quest: OK (skipped: %s)" % _bench.error)
		quit(0)
		return
	_forget_file()
	_words()
	_open("on")
	_places()
	_whole_run()
	_resumes()
	_given_up()
	_shut()
	_bench.close()
	_forget_file()
	if bad.is_empty():
		print("check_wedding_quest: OK")
	for b in bad:
		print("check_wedding_quest: " + b)
	quit(0 if bad.is_empty() else 1)


func _forget_file() -> void:
	for path: String in [SCRATCH, SCRATCH.replace(".cfg", ".bak.cfg")]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# --- the words -----------------------------------------------------------------------------------

func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var tags := {}
	for g: String in [Wedding.WORDS, Wedding.TALK]:
		for l: Array in d.get(g, []):
			var only := str((l[2] as Dictionary).get("only", ""))
			tags[g + "/" + only] = true
			_ok(only != "" and str(l[0]) != "" and str(l[1]) != "" and str(l[0]).count("%") == str(l[1]).count("%"), "Q1 both languages, the same blanks: %s" % l[0])
			var most := ASK_CHARS if only in ["offer_body", "blurb"] else LINE_CHARS
			_ok(maxi(str(l[0]).length(), str(l[1]).length()) <= most, "Q1 longer than %d letters: %s" % [most, l[1]])
	var want := {}
	for m: RegExMatch in RegEx.create_from_string("_(?:words|drop_rope)\\(\"([a-z_]+)\"(?: if [^\"]* else \"([a-z_]+)\")?\\)").search_all(FileAccess.get_file_as_string("res://scripts/wedding.gd")):
		for i in [1, 2]:
			if m.get_string(i) != "":
				want[Wedding.WORDS + "/" + m.get_string(i)] = true
	_ok(want.size() > 15, "Q1 the script's word tags were read (%d)" % want.size())
	for t: String in ["taken", "close", "wait", "ahead", "amber", "wave", "gone_on", "there"]:
		want[Wedding.WORDS + "/" + t] = true
	want[Wedding.TALK + "/bump"] = true
	var first := true
	for s: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(Wedding.DATA)) as Dictionary)["stops"]:
		if not first:
			want[Wedding.TALK + "/to_" + str(s["id"])] = true
		first = false
		if s["end"] == "photo":
			want[Wedding.TALK + "/photo_" + str(s["id"])] = true
		if not str(s["by"]).begins_with("convoy"):
			want[Wedding.WORDS + "/hint_" + str(s["id"])] = true
	for t: String in want:
		_ok(tags.has(t), "Q1 dialogue.json has no line %s" % t)


# --- a game ---------------------------------------------------------------------------------------

func _open(flag: String) -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_dialogue = Fakes.Dialogue.new()
	_car = Fakes.Car.new()
	_scenes = Scenes.new()
	_scenes.add_to_group("place_scenes")
	_police = PoliceStub.new()
	var map := Fakes.FlatMap.new()
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 50.0
	_traffic = Traffic.new()
	for n: Node in [_hud, _wallet, _dialogue, _car, _scenes, _police, map, cam, _traffic]:
		_world.add_child(n)
	_traffic.setup(_bench.graph, _bench._map, cam, {})
	_traffic.set_process(false)
	_traffic.set_physics_process(false)
	_director = Activities.new()
	_director.world_free = func() -> bool: return true
	_director.wallet = _wallet
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	var game := Game.new()
	_world.add_child(game)
	ctx.flags.m = game
	ctx.flags.parse_with(PackedStringArray(["--wedding-quest=" + flag]))
	ctx.world = _world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = _dialogue
	ctx.map = map
	ctx.graph = _bench.graph
	ctx.traffic = _traffic
	ctx.police = _police
	ctx.vehicle = func() -> Array: return [_car.global_position, _kmh, false, _kmh / 3.6]
	ctx.hour = func() -> float: return 12.0
	ctx.place_car = func(at: Vector3, yaw: float) -> void:
		_car.global_position = at
		_car.rotation.y = yaw
	_q = Wedding.new()
	_ok(_q.install(ctx), "the wedding installs")
	_world.add_child(_q)
	_q.setup_in(ctx)
	_q.set_process(false)
	_q.log_on = false
	_q.car = _car
	_director.add(_q)
	_q.joined(ctx)
	_q.story_finished = func(id: String) -> void: _finished.append(id)
	_q.story_gold = func(id: String) -> void: _gold.append(id)
	_q.invites["wedding"] = ["x", "x"]
	_car.global_position = Vector3(-900.0, 0.0, 280.0)
	_kmh = 0.0
	_finished.clear()
	_gold.clear()


## The app is closed: no goodbye, only what was saved stays.
func _shut() -> void:
	_world.free()


func _tick(seconds: float) -> void:
	for i in ceili(seconds / DT):
		_q._process(DT)


func _until(done: Callable, most: float) -> bool:
	for i in ceili(most / DT):
		if done.call():
			return true
		_q._process(DT)
	return bool(done.call())


## The player gets to the stop under way (the convoy with them) and stands still.
func _arrive(ribbon: float) -> void:
	if _q.stage == Wedding.Stage.CONVOY:
		var c := _q.convoy
		_ok(c != null and c.leads() and c.guests.size() > 0, "no convoy to %s" % _q.stops()[_q.stop]["id"])
		c.ribbon = ribbon
		c.state = Convoy.State.THERE
		c.lead.pos = c.stop_at
		c.lead.v = 0.0
		_car.global_position = c.stop_at + Vector3(0.0, 0.0, 6.0)
	else:
		_car.global_position = _q.target_position()
	_tick(1.0)


## Everything from here on to the album, `ribbon` full.
func _go_on(ribbon: float, sweets := false) -> void:
	for guard in 12:
		match _q.stage:
			Wedding.Stage.DRIVE, Wedding.Stage.CONVOY:
				_arrive(ribbon)
			Wedding.Stage.PHOTO:
				_ok(_until(func() -> bool: return _q.stage != Wedding.Stage.PHOTO, 14.0), "the picture at %d never ends" % _q.stop)
			Wedding.Stage.GATE:
				_ok(_hud.card_is(_q), "no card at the rope")
				if sweets:
					_hud.press(1)
				else:
					_q.honk(Vector3.ZERO)
					_hud.press(0)
					_ok(_q.stage == Wedding.Stage.GATE and _q.hoots == 2, "the horn and the button count alike")
					_hud.press(0)
				_ok(_until(func() -> bool: return _q.stage == Wedding.Stage.CONVOY, 4.0), "the rope never drops")
			Wedding.Stage.DONE:
				return
	_ok(false, "the run gets stuck at %s" % _q.stops()[_q.stop]["id"])


# --- the places ----------------------------------------------------------------------------------

func _places() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var spots: Array = []
	var before := Vector2.INF
	for i in _q.stops().size():
		var row: Dictionary = _q.stops()[i]
		var stand := _q.stand(i).origin
		var at := Vector2(stand.x, stand.z)
		spots.append([at, "the car's place at " + str(row["id"])])
		if row.has("way"):
			var way: Array = row["way"]
			var pts := PackedVector2Array(way.map(func(p: Array) -> Vector2: return Wedding._point(p)))
			_ok(pts[-1].distance_to(at) < Wedding.NEAR * 0.5, "Q2 the way to %s ends %.0f m off" % [row["id"], pts[-1].distance_to(at)])
			_ok(pts[0].distance_to(before) < 15.0, "Q2 the way to %s starts %.0f m from the last stop" % [row["id"], pts[0].distance_to(before)])
			for k in pts.size() - 1:
				for m in ceili(pts[k].distance_to(pts[k + 1])):
					spots.append([pts[k].move_toward(pts[k + 1], float(m)), "the way to " + str(row["id"])])
		if row["end"] == "photo":
			var c := Wedding._point(row["couple"])
			spots.append([c, "the couple at " + str(row["id"])])
			_ok(c.distance_to(at) < 20.0, "Q2 the couple at %s stand %.0f m from the car" % [row["id"], c.distance_to(at)])
			_crowd(row)
		before = at
	for b: Dictionary in data["buildings"]:
		var ring := PackedVector2Array()
		var flat: Array = b["p"]
		for k in flat.size() / 2:
			ring.append(Vector2(flat[k * 2], flat[k * 2 + 1]))
		if ring.size() < 3:
			continue
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		box = box.grow(CAR_HALF)
		for s: Array in spots:
			if box.has_point(s[0]) and _gap(s[0], ring) < CAR_HALF:
				_ok(false, "Q2 a house stands in %s at %s" % [s[1], s[0]])
	var names := {}
	for set_name: String in ["wedding", "brama"]:
		for one: String in Props.SETS[set_name]:
			names[one] = true
	for m: Dictionary in _q.data["party"]:
		_ok(not m.has("thing") or names.has(m["thing"]), "Q2 no thing called %s" % m.get("thing"))


func _gap(p: Vector2, ring: PackedVector2Array) -> float:
	if Geometry2D.is_point_in_polygon(p, ring):
		return 0.0
	var best := INF
	for k in ring.size():
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[k], ring[(k + 1) % ring.size()])))
	return best


## Nobody poses inside somebody else.
func _crowd(row: Dictionary) -> void:
	var there: Array = []
	for one: Dictionary in _q.data["party"]:
		if one["who"] in row.get("away", []):
			continue
		var m := one.merged(row.get("spots", {}).get(one["who"], {}), true)
		var at := Wedding._point(m.get("crash", m["at"]))
		for other: Array in there:
			_ok(at.distance_to(other[0]) > 0.45, "Q2 %s stands in %s at %s" % [m["who"], other[1], row["id"]])
		there.append([at, m["who"]])


# --- the run --------------------------------------------------------------------------------------

func _whole_run() -> void:
	for sweets in [false, true]:
		var money := _wallet.zl
		_ok(not bool(_police.lenient.call()), "Q3 the police wave the player through with no wedding on")
		_q.start()
		_ok(_q.phase == Activity.Phase.RUN and _q.stage == Wedding.Stage.DRIVE and _q.stop == 0, "Q3 a yes sends the player to the first stop")
		_ok(bool(_police.lenient.call()) and _scenes.held.has(Wedding.OTHER_WEDDING), "Q3 no leave from the police, or two weddings on Karowa")
		_ok(int(_wallet.intro.get(QuestBook.RUN_KEY + "wedding", 0)) != 0, "Q3 the run is not marked for a closed app")
		_go_on(1.0 if not sweets else 0.5, sweets)
		var most := int(_q.data["pay"]["base"]) + 2 * int(_q.data["pay"]["ribbon"])
		var want := most if not sweets else most - int(_q.data["pay"]["ribbon"])
		_ok(_wallet.zl - money == want, "Q3 paid %d zł, not %d" % [_wallet.zl - money, want])
		_ok(not _wallet.keep.has(Wedding.KEY), "Q3 paid, and the save would still go on from a stop")
		_ok(not _q._can_abort(), "Q3 the paid album can be given up")
		_hud.press(0)
		_ok(_q.idle() and _wallet.zl - money == want, "Q3 the album closes and pays once")
		_ok("wedding" in _finished and (("wedding" in _gold) == (not sweets)), "Q3 finished %s, gold %s" % [_finished, _gold])
		_finished.clear()
		_gold.clear()
		_left_clean("Q3 after the album")


func _left_clean(when: String) -> void:
	_ok(_q.convoy == null and _q._cast == null and _q._left == null and _q._balloons == null, "%s: something of the wedding stays" % when)
	_ok(_traffic.density_most == INF, "%s: the traffic is not given back" % when)
	_ok(not _scenes.held.has(Wedding.OTHER_WEDDING) and not bool(_police.lenient.call()), "%s: Karowa or the police still wait" % when)
	_ok(not _q.has_target() and not _hud.card_is(_q) and _hud.minimap_route_owner() != Wedding.STORY, "%s: an arrow, a card or a route stays" % when)
	_ok(int(_wallet.intro.get(QuestBook.RUN_KEY + "wedding", 0)) == 0 and not _wallet.keep.has(Wedding.KEY), "%s: the next launch would go on with it" % when)


# --- the closed app -------------------------------------------------------------------------------

func _resumes() -> void:
	_ok(QuestBook.resumable("wedding"), "Q4 a wedding cut short is not taken up again")
	for i in _q.stops().size():
		for done: bool in [false, true]:
			if done and i == _q.stops().size() - 1:
				continue
			var what := "Q4 closed at %s, %s" % [_q.stops()[i]["id"], "after its end" if done else "before it"]
			_q.start()
			for guard in 20:
				if _q.stop == i and _q.stage in [Wedding.Stage.PHOTO, Wedding.Stage.GATE]:
					break
				_step_on()
			if done:
				_step_on()
			_shut()
			_open("on")
			var money := _wallet.zl
			_ok(QuestBook.cut_short(_wallet.intro, "wedding"), "%s: the next launch does not know" % what)
			_q.start()
			_ok(_q.stop == (i + 1 if done else i), "%s: goes on at stop %d" % [what, _q.stop])
			_ok(_car.global_position.distance_to(_q.stand(i).origin) < 1.0, "%s: the car is not put there" % what)
			_go_on(1.0)
			_ok(_wallet.zl > money, "%s: not paid" % what)
			_hud.press(0)
			_left_clean(what)
	for junk: Variant in ["x", {"stop": 99, "done": true, "ribbons": [0.0, 0.0]}, {"stop": 2, "done": 1, "ribbons": []}, {"stop": 1, "done": true, "ribbons": ["a", NAN]}]:
		_wallet.keep[Wedding.KEY] = junk
		_q.start()
		_ok(_q.stop == 0 and _q.stage == Wedding.Stage.DRIVE, "Q4 a broken record %s is followed" % junk)
		_q.drop(true)
	# Turned down: the wedding does not go on from the middle on another day.
	_wallet.keep[Wedding.KEY] = {"stop": 2, "done": true, "ribbons": [0.0, 0.0]}
	_q._refused(false)
	_ok(not _wallet.keep.has(Wedding.KEY), "Q4 a no keeps the old record")


func _step_on() -> void:
	var was := [_q.stage, _q.stop]
	match _q.stage:
		Wedding.Stage.DRIVE, Wedding.Stage.CONVOY:
			_arrive(0.5)
		Wedding.Stage.GATE:
			_hud.press(1)
	_until(func() -> bool: return [_q.stage, _q.stop] != was, 14.0)


# --- given up -------------------------------------------------------------------------------------

func _given_up() -> void:
	for steps in 9:
		var money := _wallet.zl
		_q.start()
		_ok(_q.stop == 0 and _q.stage == Wedding.Stage.DRIVE, "Q5 after a ✕ it starts at the beginning")
		for k in steps:
			_step_on()
		var where := "Q5 ✕ at %s (stage %d)" % [_q.stops()[_q.stop]["id"], _q.stage]
		if _q.stage == Wedding.Stage.DONE:
			_ok(false, "%s: too many steps" % where)
			return
		_q.drop(steps % 2 == 0)
		_ok(_q.idle() and _wallet.zl == money, "%s: paid or still on" % where)
		_left_clean(where)
