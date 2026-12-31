extends SceneTree
## The wedding quest (wedding.gd; docs/design/wedding-quest.md) on the activity kit, the real director, the real
## wallet, the committed lane graph and the game's traffic; the convoy's drives are check_wedding.gd's.
##  Q1 the words: every tag the script and data/wedding.json ask for, in both languages, short; whoever speaks has a
##     face, no line comes twice before the others of its tag, and a stop's sound is one sfx.gd has;
##  Q2 the places: every stop and every step of the Old Town's ways is clear of the map's houses, each way ends at
##     its stop and starts at the one before, and nobody in a picture stands in another;
##  Q3 a whole run: photo, lanes, photo, brama (by the horn and by the sweets), leg, photo, leg, photo, album; paid
##     once, GOLD with both ribbons, the police's leave and Karowa's own wedding held only while it runs;
##  Q4 closed at every stop, before and after its picture: a new game goes on from there and is paid once; a record
##     that makes no sense starts from the beginning;
##  Q5 the ✕ at every stage: nothing is left, nothing paid, the cars and the traffic given back, and it starts clean;
##  Q6 the picture: which second is which verdict, the shutter works only when it is up, three pictures a stop and
##     the best one kept, NEXT needs one, nobody has to tap, the HUD is away meanwhile and comes back; what the figures
##     do in their round is smooth, clear of the couple at the moment, and ends where it began;
##  Q7 what is heard and said: the guests' shout, the cheer or the laugh with the print, the mishap's sound and Aunt
##     Bożenka's word once a round (never over the first stop's lesson), and the couple's talk on every drive.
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
const Cast := preload("res://scripts/scene_cast.gd")
const Shot := preload("res://scripts/wedding_shoot.gd")
const QuestBook := preload("res://scripts/quest_book.gd")
const Portraits := preload("res://scripts/portraits.gd")
const Dialogues := preload("res://scripts/dialogue.gd")
const Sfx := preload("res://scripts/sfx.gd")

const DT := 1.0 / 30.0
## A photo stop is over by itself within this long (s).
const NOBODY_TAPS := 30.0
const PICTURES := "user://check_wedding_quest_photos"
const SCRATCH := "user://check_wedding_quest.cfg"
## Half a small car and a hand (m).
const CAR_HALF := 1.2
const ASK_CHARS := 80
const LINE_CHARS := 62
## A person runs no faster than this in a picture (m/s), and stands this far from the couple at the moment (m).
const RUN := 8.0
const ROOM := 0.7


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
var _sfx: Fakes.Sfx
var _bubbles: Fakes.Bubbles
var _car: Fakes.Car
var _traffic: Traffic
var _scenes: Scenes
var _police: PoliceStub
var _director: Activities
var _q: Wedding
var _kmh := 0.0
var _flies := false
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
	_turns()
	_places()
	_rounds()
	_whole_run()
	_pictures()
	_heard()
	_resumes()
	_given_up()
	_in_the_air()
	_shut()
	_one_leg()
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
	var tags_made: Array = ["v_", "said_", "cover_"].map(func(p: String) -> Array: return Shot.NAMES.map(func(n: String) -> String: return p + n))
	tags_made[1].erase("said_outtake")
	for t: String in tags_made[0] + tags_made[1] + tags_made[2] + ["close", "wait", "ahead", "amber", "wave", "gone_on", "there"]:
		want[Wedding.WORDS + "/" + t] = true
	for t: String in ["bump", "rain"]:
		want[Wedding.TALK + "/" + t] = true
	var first := true
	for s: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(Wedding.DATA)) as Dictionary)["stops"]:
		if not first:
			want[Wedding.TALK + "/to_" + str(s["id"])] = true
		first = false
		if s["end"] == "photo":
			want[Wedding.TALK + "/photo_" + str(s["id"])] = true
			want[Wedding.TALK + "/aunt_" + str(s["id"])] = true
			if s.has("sound"):
				_ok(Sfx.SHOTS.has(s["sound"][0]) and s["sound"][1] > Shot.MOMENT.x and s["sound"][1] < Shot.MISHAP.y, "Q1 the sound of %s: %s" % [s["id"], s["sound"]])
			want[Wedding.WORDS + "/joke_" + str(s["id"])] = true
		if not str(s["by"]).begins_with("convoy"):
			want[Wedding.WORDS + "/hint_" + str(s["id"])] = true
	for t: String in want:
		_ok(tags.has(t), "Q1 dialogue.json has no line %s" % t)
	for l: Array in d[Wedding.TALK]:
		var who := str((l[2] as Dictionary).get("who", ""))
		_ok(who != "" and Portraits.face(who) != null, "Q1 nobody's face for %s (%s)" % [l[0], who])
	_ok(Portraits.face(Wedding.BEST_MAN) != null and QuestBook.icon("wedding") != null, "Q1 no face for the caller, or no icon")
	for name: String in Dialogues.words(Wedding.WORDS, "neighbours"):
		_ok(not Portraits.has_face(name), "Q1 a crowd with a face: %s" % name)


## The lines of a tag come one after the other.
func _turns() -> void:
	for key: String in ["wait", "said_frame", "joke_karowa"]:
		var all := Dialogues.all_words(Wedding.WORDS, key)
		var heard := {}
		for i in all.size():
			heard[_q._pick(Wedding.WORDS, key)[0]] = true
		_ok(all.size() > 1 and heard.size() == all.size(), "Q1 %d of the %d lines of %s in a row" % [heard.size(), all.size(), key])


# --- a game ---------------------------------------------------------------------------------------

func _open(flag: String) -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_dialogue = Fakes.Dialogue.new()
	_sfx = Fakes.Sfx.new()
	_bubbles = Fakes.Bubbles.new()
	_car = Fakes.Car.new()
	_scenes = Scenes.new()
	_scenes.add_to_group("place_scenes")
	_police = PoliceStub.new()
	var map := Fakes.FlatMap.new()
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 50.0
	_traffic = Traffic.new()
	for n: Node in [_hud, _wallet, _dialogue, _sfx, _bubbles, _car, _scenes, _police, map, cam, _traffic]:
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
	ctx.sfx = _sfx
	ctx.bubbles = _bubbles
	ctx.map = map
	ctx.graph = _bench.graph
	ctx.traffic = _traffic
	ctx.police = _police
	ctx.vehicle = func() -> Array: return [_car.global_position, _kmh, _flies, _kmh / 3.6]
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
		# Near by the road's count alone (the other carriageway of Karowa): not there yet.
		_car.global_position = c.stop_at + Vector3(0.0, 0.0, 75.0)
		c.gap = 5.0
		_q._tick_t = 0.0
		_q._convoy_tick(DT, [_car.global_position, 0.0, false, 0.0])
		_ok(_q.stage == Wedding.Stage.CONVOY, "Q3 the convoy's stop counts from 75 m away")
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
				_ok(_until(func() -> bool: return _q.stage != Wedding.Stage.PHOTO, NOBODY_TAPS), "the picture at %d never ends" % _q.stop)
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
	for set_name: String in ["wedding_photo", "brama"]:
		for one: String in Props.SETS[set_name]:
			names[one] = true
	var things: Array = _q.data["party"].duplicate()
	for s: Dictionary in _q.photo_stops():
		things.append_array(s.get("extras", []))
	for m: Dictionary in things:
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
		var at := Wedding._point(m["at"])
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
	_ok(_q.convoy == null and _q._cast == null and _q._left == null and _q._balloons == null and _q.finder == null, "%s: something of the wedding stays" % when)
	_ok(_hud.visible, "%s: the HUD stays hidden" % when)
	_ok(_traffic.density_most == INF and _traffic.density == 1.0, "%s: the traffic is not given back" % when)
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
			# By itself, as the next launch does it (activity.gd `_resume_tick`).
			_ok(_until(func() -> bool: return _q.phase == Activity.Phase.RUN, Activity.RESUME_SETTLE + 5.0), "%s: it does not go on by itself" % what)
			_ok(_q.stop == (i + 1 if done else i), "%s: goes on at stop %d" % [what, _q.stop])
			_ok(_car.global_position.distance_to(_q.stand(i).origin) < 1.0, "%s: the car is not put there" % what)
			_go_on(1.0)
			_ok(_wallet.zl > money, "%s: not paid" % what)
			_hud.press(0)
			_left_clean(what)
	for junk: Variant in ["x", {"stop": _q.stops().size() - 1, "done": true, "ribbons": [0.0, 0.0]}, {"stop": 99, "done": true, "ribbons": [0.0, 0.0]}, {"stop": 2, "done": 1, "ribbons": []}, {"stop": 1, "done": true, "ribbons": ["a", NAN]},
			{"stop": 1, "done": true, "ribbons": [0.0, 0.0], "shots": 3}]:
		_wallet.keep[Wedding.KEY] = junk
		_q.start()
		_ok(_q.stop == 0 and _q.stage == Wedding.Stage.DRIVE, "Q4 a broken record %s is followed" % junk)
		_q.drop(true)
	# Pictures that make no sense are left out; a record from before the pictures has none.
	_wallet.keep[Wedding.KEY] = {"stop": 1, "done": true, "ribbons": [0.0, 0.0], "shots": {"zamkowy": 2, "rynek": 9, "brama": 1, "x": 2, "most": "a"}}
	_q.start()
	_ok(_q.album == {"zamkowy": Shot.Verdict.FRAME}, "Q4 pictures read as %s" % _q.album)
	_q.drop(true)
	_wallet.keep[Wedding.KEY] = {"stop": 1, "done": true, "ribbons": [0.0, 0.0]}
	_q.start()
	_ok(_q.stop == 2 and _q.album.is_empty(), "Q4 a record without pictures is not followed")
	_go_on(1.0)
	_ok(_hud.card_is(_q) and _q._picture("zamkowy") == null, "Q4 no album with a picture missing")
	_hud.press(0)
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
	_until(func() -> bool: return [_q.stage, _q.stop] != was, NOBODY_TAPS)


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


## Taking off puts the call and the offer off; nothing starts in the air.
func _in_the_air() -> void:
	for answered: bool in [false, true]:
		_ok(_q.ring(), "Q5 the wedding does not ring")
		if answered:
			_hud.press(0)
			_ok(_q.phase == Activity.Phase.OFFER, "Q5 no offer after the call")
		_flies = true
		_tick(0.1)
		_ok(_q.idle() and not _hud.card_is(_q), "Q5 the %s stays up in the air" % ("offer" if answered else "call"))
		_flies = false


## A leg driven alone (a flag) gives everything back and does not finish the questline.
func _one_leg() -> void:
	_open("convoy2")
	_q.start()
	_arrive(1.0)
	_ok(_q.idle() and _finished.is_empty() and _gold.is_empty(), "Q5 one leg alone finishes the wedding: %s" % [_finished])
	_left_clean("Q5 after one leg")
	_shut()


# --- the picture ----------------------------------------------------------------------------------

func _rounds() -> void:
	var seen := {}
	for i in ceili(Shot.ROUND / DT):
		var t := i * DT
		var v := Shot.verdict(t)
		seen[v] = seen.get(v, 0.0) + DT
		_ok(v == Shot.verdict(t + Shot.ROUND * 3.0), "Q6 the rounds differ at %.2f" % t)
		_ok(v != Shot.Verdict.FRAME or Shot.calling(t), "Q6 a moment nobody announces at %.2f" % t)
	_ok(seen.get(Shot.Verdict.FRAME, 0.0) >= 1.5 and seen.get(Shot.Verdict.OUTTAKE, 0.0) >= 1.0 and seen.get(Shot.Verdict.ALBUM, 0.0) >= 1.5, "Q6 the round's shares are %s" % seen)
	_ok(Shot.MOMENT.x - Shot.CALL >= 0.4, "Q6 the shout comes too late to act on")
	for row: Dictionary in _q.photo_stops():
		var scene := Shot.scene(row, _q.data["party"], {"car": Wedding._point(row["couple"]) + Vector2(6, 6), "lead": Wedding._point(row["couple"]) + Vector2(9, 4)}, 2.0)
		var figures := {}
		for m: Dictionary in scene["cast"]:
			figures[m["id"]] = m
		for id: String in row.get("play", {}):
			_ok(figures.has(id), "Q6 %s plays at %s and is not there" % [id, row["id"]])
		for id: String in figures:
			_plays(id, figures[id], figures, str(row["id"]))


## One figure's round: the seconds go up, nobody jumps, it starts where they stand, and is clear of the couple.
func _plays(id: String, m: Dictionary, figures: Dictionary, where: String) -> void:
	var what := "Q6 %s at %s" % [id, where]
	var keys: Array = m["after"]
	var person: bool = not m.has("thing") or m["thing"] == "bride"
	var hidden := id != "hat" and str((m["loop"][0] as Array)[4]) == "gone"
	if not hidden:
		_ok(_at(keys, 0.0).distance_to(_at(m["loop"], 0.0)) < 0.05, "%s: the round starts somewhere else" % what)
	for k in keys.size():
		var next: Array = keys[(k + 1) % keys.size()]
		var gap := float(next[0]) - float(keys[k][0]) + (Shot.ROUND if k == keys.size() - 1 else 0.0)
		_ok(gap > 0.0, "%s: the seconds go back after %s" % [what, keys[k][0]])
		var out: bool = keys[k].size() > 4 and str(keys[k][4]) == "gone"
		if person and not out and k < keys.size() - 1:
			_ok(_at(keys, float(next[0])).distance_to(_at(keys, float(keys[k][0]))) / maxf(gap, 0.01) < RUN, "%s: runs too fast after %s" % [what, keys[k][0]])
	if not person or id in ["bride", "groom"]:
		return
	for t: float in [Shot.MOMENT.x + 0.1, (Shot.MOMENT.x + Shot.MOMENT.y) * 0.5]:
		if _shown(keys, t):
			for one: String in ["bride", "groom"]:
				_ok(_at(keys, t).distance_to(_at(figures[one]["after"], t)) > ROOM, "%s: stands in the %s at the moment" % [what, one])


static func _key(keys: Array, t: float) -> int:
	var a := 0
	while a + 1 < keys.size() and float(keys[a + 1][0]) <= t:
		a += 1
	return a


static func _at(keys: Array, t: float) -> Vector2:
	var a: Array = keys[_key(keys, t)]
	var b: Array = keys[mini(_key(keys, t) + 1, keys.size() - 1)]
	var u := clampf((t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0)
	return Vector2(a[1], a[2]).lerp(Vector2(b[1], b[2]), u)


static func _shown(keys: Array, t: float) -> bool:
	var k: Array = keys[_key(keys, t)]
	return k.size() < 5 or str(k[4]) != "gone"


## Waits for second `u` of the couple's round, then taps.
func _tap_at(u: float) -> void:
	_ok(_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE and absf(fposmod(_q._cast.clock, Shot.ROUND) - u) < DT, 12.0), "Q6 the shutter is not up at %.1f s" % u)
	_ok(_q.primary(), "Q6 the button does nothing at a picture")


func _played(n: String) -> int:
	return _sfx.played.filter(func(p: Array) -> bool: return p[0] == n).size()


## Is what the viewfinder says one of the lines of `key`?
func _finder_has(key: String) -> bool:
	return Dialogues.all_words(Wedding.TALK, key).any(func(l: Array) -> bool: return _q.finder._line.text in [l[0], l[1]])


func _heard() -> void:
	_q.start()
	_sfx.played.clear()
	_arrive(1.0)
	_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 6.0)
	_tick(Shot.MISHAP.x + 0.3)
	_ok(_played("wedding_gorzko") == 1, "Q7 %d shouts in the first round" % _played("wedding_gorzko"))
	_ok(not _finder_has("aunt_zamkowy") and _q.finder._line.text != "", "Q7 the aunt talks over the lesson")
	_tap_at(3.0)
	_ok(_played("wedding_cheer") == 1 and _played("wedding_laugh") == 0, "Q7 no cheer at a kiss")
	_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 6.0)
	_ok(_until(func() -> bool: return _finder_has("aunt_zamkowy"), Shot.ROUND) and _q.finder._face.visible, "Q7 the aunt says nothing, or has no face")
	_q.move_on()
	_until(func() -> bool: return _q.stage == Wedding.Stage.DRIVE, 8.0)
	_bubbles.said.clear()
	_tick(Wedding.CHAT_IN + 1.0)
	_ok(_bubbles.said == [Dialogues.all_words(Wedding.TALK, "to_rynek")[0][0]], "Q7 on the way to the Rynek they say %s" % [_bubbles.said])
	_arrive(1.0)
	_sfx.played.clear()
	_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 6.0)
	_tick(Shot.ROUND)
	_ok(_played("ice_skid") == 1 and _finder_has("aunt_rynek"), "Q7 the skater is heard %d times in a round" % _played("ice_skid"))
	_tap_at(Shot.MISHAP.x + 0.5)
	_ok(_played("wedding_laugh") == 1, "Q7 no laugh at an outtake")
	_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 6.0)
	_q.move_on()
	_until(func() -> bool: return _q.stage == Wedding.Stage.DRIVE, 8.0)
	_arrive(1.0)
	_ok(_played("wedding_accordion") == 1, "Q7 no accordion at the brama")
	_step_on()
	_ok(_q.stage == Wedding.Stage.CONVOY and _q._chats.size() == 1 + Dialogues.all_words(Wedding.TALK, "on_convoy1").size(), "Q7 the back seat has %s for the first leg" % [_q._chats])
	_bubbles.said.clear()
	for i in 6:
		_q._chat(Wedding.CHAT_GAP)
	_ok(_bubbles.said.size() == 5 and _q._chats.is_empty(), "Q7 on the first leg they say %s" % [_bubbles.said])
	_q.drop(true)


func _pictures() -> void:
	var good := (Shot.MOMENT.x + Shot.MOMENT.y) * 0.5
	var bad_one := (Shot.MISHAP.x + Shot.MISHAP.y) * 0.5
	_q.start()
	_arrive(1.0)
	_ok(_q.stage == Wedding.Stage.PHOTO and _q.finder != null and not _hud.visible, "Q6 no viewfinder, or the HUD is still up")
	_q.tap()
	_q.move_on()
	_ok(_q.taken.is_empty() and _q.shoot == Wedding.Shoot.WALK, "Q6 a tap counts while the couple walk")
	_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 6.0)
	_q.secondary()
	_ok(_q.shoot == Wedding.Shoot.LIVE, "Q6 NEXT works without a picture")
	# The pause screen is the HUD's: it must show over the viewfinder (Android's back, a pad's START).
	paused = true
	_q.finder._process(DT)
	_ok(_hud.visible and not _q.finder.visible, "Q6 paused under the viewfinder: no pause screen to see")
	paused = false
	_q.finder._process(DT)
	_ok(not _hud.visible and _q.finder.visible, "Q6 the viewfinder is not back after the pause")
	_tap_at(bad_one)
	_q.tap()
	_ok(_q.taken.size() == 1 and _q.taken[0][0] == Shot.Verdict.OUTTAKE, "Q6 one tap in the mishap gives %s" % [_q.taken])
	var held := _q._cast.clock
	_tick(0.5)
	_ok(_q._cast.clock == held, "Q6 the couple go on under the print")
	_tap_at(good)
	_ok(_q.taken.size() == 2 and _q.taken[1][0] == Shot.Verdict.FRAME, "Q6 a tap at the kiss gives %s" % [_q.taken])
	_tap_at(1.0)
	_ok(_until(func() -> bool: return _q.shoot == Wedding.Shoot.LEAVE, 3.0) and _q.taken.size() == Wedding.SHOTS, "Q6 the third picture is not the last")
	_ok(_q.album == {"zamkowy": Shot.Verdict.FRAME} and _hud.visible and _q.finder == null, "Q6 kept %s" % _q.album)
	_ok(_until(func() -> bool: return _q.stop == 1 and _q.stage == Wedding.Stage.DRIVE, 8.0), "Q6 the drive does not go on")
	_ok((_wallet.keep[Wedding.KEY] as Dictionary).get("shots") == _q.album, "Q6 the picture's verdict is not saved")
	# Nothing but outtakes: the pay is the plain one and the aunt orders copies.
	_arrive(1.0)
	_tap_at(bad_one)
	_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 4.0)
	_ok(_q.secondary() and _q.shoot == Wedding.Shoot.LEAVE, "Q6 NEXT does not go on")
	_q.album["zamkowy"] = Shot.Verdict.OUTTAKE
	for guard in 12:
		if _q.stage == Wedding.Stage.DONE:
			break
		if _q.stage == Wedding.Stage.PHOTO and _q.shoot == Wedding.Shoot.WALK:
			_tap_at(bad_one)
			_until(func() -> bool: return _q.shoot == Wedding.Shoot.LIVE, 4.0)
			_q.move_on()
		else:
			_step_on()
	var words: Array = _q._words("album_aunt")
	_ok(_q.last["pay"] == int(_q.data["pay"]["base"]) + int(_q.data["pay"]["ribbon"]) and _hud.body.begins_with(str(words[0])), "Q6 four outtakes: %s, %s" % [_q.last, _hud.body])
	_ok(_hud.art is Wedding.Finder.Album, "Q6 the album has no pictures")
	(_hud.art as Wedding.Finder.Album).choose(2)
	_hud.press(0)
	_ok(_hud.toasts[-1] == str(_q._words("cover_outtake")[0]), "Q6 the cover's word is %s" % _hud.toasts[-1])
	_left_clean("Q6 after the pictures")
	# The files: written with the picture, read back by a later game, and a lost one is an empty frame.
	_q.album_dir = PICTURES
	_q._files = true
	_q.start()
	_arrive(1.0)
	_tap_at(good)
	_q.taken[0][2] = Image.create(72, 48, false, Image.FORMAT_RGB8)
	_q.move_on()
	_q._pictures.clear()
	_ok(_q._picture("zamkowy") != null, "Q6 the picture is not read back from its file")
	DirAccess.remove_absolute(PICTURES + "/zamkowy.jpg")
	_ok(_q._picture("zamkowy") == null, "Q6 a lost file is not an empty frame")
	DirAccess.remove_absolute(PICTURES)
	_q._files = false
	_q.drop(true)
	# Four kisses: the most there is.
	_q.start()
	_q.ribbons = [1.0, 1.0]
	for s: Dictionary in _q.photo_stops():
		_q.album[s["id"]] = Shot.Verdict.FRAME
	_ok(_q.pay() == [360, 40], "Q6 the best wedding pays %s" % [_q.pay()])
	_q.drop(true)
