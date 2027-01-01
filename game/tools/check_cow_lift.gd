extends SceneTree
## The flying cow (cow_lift.gd, cow.gd; docs/design/heli-carry.md) on the activity kit, the real director,
## the real helicopter and the shared rope, over a flat world; the places on the committed map:
##  1. the words: every tag the script asks for is in dialogue.json in both languages, and each talker has
##     lines for each moment;
##  2. the rules: chilled, dizzy or wild by the churn, all paid, chilled best; three stars only for a chilled cow in time;
##  3. the places: the pickup lies on the beach's sand, clear of buildings and roads; the ring lies whole on
##     Chałubińskiego 8's own roof, with nobody of the crew where she comes down; the straight flight fits QUICK;
##  4. a whole run flown with the stick: the call only with the helicopter open, take-off, a missed hover,
##     a successful hook with tension on the towel before lift-off, resume at the beach, the climb
##     by itself, over the tower without ▼▲, no landing with a load, the rope lowers her onto the roof, paid once, GOLD;
##  5. a wild flight is a wild cow: still paid, SILVER; ✕ with a load pays nothing and leaves nothing behind;
##  6. stopped on the ring's edge she still comes down in its middle, not on the crew;
##  7. skipping the scenes, replaying and restarting at the receipt keep the payment at one per delivery.
##  8. nothing of hers is left drawn after a run: Mućka and the crew go when the player does.
##   godot --headless --path game --quit-after 600 --script res://tools/check_cow_lift.gd -- --nosave
const Fakes := preload("res://tools/fakes.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Heli := preload("res://scripts/heli.gd")
const Sling := preload("res://scripts/sling.gd")
const Cow := preload("res://scripts/cow.gd")
const CowLift := preload("res://scripts/cow_lift.gd")
const ClipCrew := preload("res://scripts/clip_crew.gd")
const QuestBook := preload("res://scripts/quest_book.gd")

const DT := 1.0 / 60.0
const ASK_CHARS := 80
const LINE_CHARS := 60
## The roof over the street, by the map (centrum.json has the tower at 140 m).
const TOWER := 140.0


## Flat ground with the video's tower on it.
class TowerMap extends Fakes.FlatMap:
	func top_height(x: float, z: float, _r := 0.0) -> float:
		return TOWER if Vector2(x, z).distance_to(CowLift.ROOF) < 15.0 else 0.0

var bad: Array[String] = []
var _world: Node3D
var _hud: Fakes.Hud
var _wallet: Wallet
var _dialogue: Fakes.Dialogue
var _heli: Heli
var _director: Activities
var _cow: CowLift
var _flying := false
var _scene_changes: Array[bool] = []


func _init() -> void:
	_run.call_deferred()


func _ok(good: bool, what: String) -> void:
	if not good:
		bad.append(what)


func _run() -> void:
	await process_frame
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	_words()
	_rules()
	_places(data)
	_make()
	_whole_run()
	_wild_run()
	_cow._scene_up = Callable()
	_from_the_edge()
	_given_up()
	_wallet.free()
	if bad.is_empty():
		print("check_cow_lift: OK")
	for b in bad:
		print("check_cow_lift: " + b)
	quit(0 if bad.is_empty() else 1)


func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var tags := {}
	for g: String in ["cow_lift", "cow_lift_mucka"]:
		for l: Array in d.get(g, []):
			tags[g + "/" + str((l[2] as Dictionary).get("only", "") if l.size() > 2 else "")] = true
			_ok(str(l[0]) != "" and str(l[1]) != "" and str(l[0]).count("{") == str(l[1]).count("{"), "%s: both languages, the same blanks: %s" % [g, l[0]])
			# F 2026-12-23: "too long a text". One breath for the ask, one glance for everything else.
			var most := ASK_CHARS if str((l[2] as Dictionary).get("only", "")) == "offer_body" else LINE_CHARS
			_ok(str(l[0]).length() <= most and str(l[1]).length() <= most, "%s: longer than %d letters: %s" % [g, most, l[1]])
	var want := ["mood_0", "mood_1", "mood_2"]
	for n in 3:
		want.append_array(["done_%d_title" % n, "done_%d_body" % n])
	for m: RegExMatch in RegEx.create_from_string("\"(hint_[a-z]+)\"|_w\\(\"([a-z_]+)\"").search_all(FileAccess.get_file_as_string("res://scripts/cow_lift.gd")):
		want.append(m.get_string(1) + m.get_string(2))
	_ok(want.size() > 20, "the script's word tags were read (%d)" % want.size())
	for t: String in want:
		_ok(t in ["mood_", "done_"] or tags.has("cow_lift/" + t), "dialogue.json cow_lift has no line tagged %s" % t)
	for t: String in ["hook", "swing", "river", "city", "roof"]:
		_ok(tags.has("cow_lift_mucka/" + t), "Mućka has no line for '%s'" % t)


func _rules() -> void:
	var chilled := CowLift.pay(0.0, 140.0)
	var late := CowLift.pay(0.0, 900.0)
	var dizzy := CowLift.pay(Sling.CAREFUL + 1.0, 140.0)
	var wild := CowLift.pay(999.0, 9999.0)
	_ok(chilled[2] == 3 and late[2] == 2 and dizzy[2] == 2 and wild[2] == 1, "stars: chilled in time 3, one missed 2, both missed 1")
	_ok(chilled[0] > late[0] and late[0] > dizzy[0] - CowLift.QUICK_PAY and dizzy[0] > wild[0] and wild[0] >= 200, "a chilled cow pays best, a wild one is still paid well")
	var rig := Cow.build()
	var n := (rig["root"] as Node3D).find_children("*", "MeshInstance3D", true, false).size()
	_ok(n <= 8, "Mućka is %d draw calls, not 8" % n)
	(rig["root"] as Node3D).free()
	var crew := ClipCrew.build()
	n = (crew["root"] as Node3D).find_children("*", "MeshInstance3D", true, false).size()
	_ok(n <= 5, "the crew is %d draw calls, not 5" % n)
	for at: Vector3 in [ClipCrew.PYZA_AT, ClipCrew.VIKA_AT, ClipCrew.LAMP_AT, ClipCrew.SPEAKERS_AT, ClipCrew.CHAIR_AT]:
		_ok(at.length() > ClipCrew.CLEAR, "somebody stands where she comes down: %s" % at)
	(crew["root"] as Node3D).free()


func _inside(p: Vector2, ring: Array) -> bool:
	var pts := PackedVector2Array()
	for i in ring.size() / 2:
		pts.append(Vector2(ring[i * 2], ring[i * 2 + 1]))
	return Geometry2D.is_point_in_polygon(p, pts)


func _places(data: Dictionary) -> void:
	for k in 8:
		var p := CowLift.BEACH + Vector2(8.0, 0).rotated(TAU * k / 8.0)
		var sand: Array = data["areas"].filter(func(a: Dictionary) -> bool: return a["k"] in ["sand", "beach"] and _inside(p, a["p"]))
		sand.append_array(data["sand"].filter(func(a: Dictionary) -> bool: return _inside(p, a["p"])))
		_ok(not sand.is_empty(), "the pickup's edge at %s is not on sand" % p)
		_ok(data["buildings"].filter(func(b: Dictionary) -> bool: return _inside(p, b["p"])).is_empty(), "a building stands in the ring at %s" % p)
		# The ring, and everybody of the crew, on the tower's own roof and not over its edge.
		for q: Vector2 in [CowLift.ROOF + Vector2(CowLift.DROP_R, 0).rotated(TAU * k / 8.0)]:
			_ok(data["buildings"].any(func(b: Dictionary) -> bool: return absf(float(b["h"]) - TOWER) < 8.0 and _inside(q, b["p"])), "the ring hangs over the roof's edge at %s" % q)
	# The first drop ring lay under a grove: nobody saw it, or her, from the air.
	var trees: Array = data["trees3d"]
	for i in range(0, trees.size(), 6):
		if CowLift.BEACH.distance_to(Vector2(trees[i], trees[i + 1])) < 8.0 + float(trees[i + 3]):
			bad.append("a tree stands over the pickup")


func _make(record: ConfigFile = null) -> void:
	_world = Node3D.new()
	root.add_child(_world)
	_flying = false
	_scene_changes.clear()
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.persistent = false
	if record != null:
		_wallet.zl = record.get_value("wallet", "zl", 0)
		_wallet.respect = record.get_value("wallet", "respect", 0)
		if record.has_section("intro"):
			for key in record.get_section_keys("intro"):
				_wallet.intro[key] = record.get_value("intro", key)
		if record.has_section("jobs"):
			for key in record.get_section_keys("jobs"):
				_wallet.jobs[key] = record.get_value("jobs", key)
	_dialogue = Fakes.Dialogue.new()
	_heli = Heli.new()
	_heli.bounds = Rect2(-9000, -9000, 18000, 18000)
	var map := TowerMap.new()
	_heli.top_height = map.top_height
	for n: Node in [_hud, _dialogue, _heli, map]:
		_world.add_child(n)
	_heli.set_physics_process(false)
	_heli.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_director = Activities.new()
	_director.wallet = _wallet
	_director.world_free = func() -> bool: return true
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	ctx.world = _world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = _dialogue
	ctx.map = map
	ctx.heli = _heli
	ctx.tod = Fakes.Clock.new()
	_world.add_child(ctx.tod)
	ctx.scene_up = func(up: bool) -> void: _scene_changes.append(up)
	ctx.vehicle = func() -> Array: return [_heli.global_position, _heli.speed() * 3.6, _flying, _heli.speed()]
	ctx.hour = func() -> float: return 12.0
	ctx.take_off = func() -> void:
		_flying = true
		_heli.place(Vector3(CowLift.BEACH.x - 60.0, 2.0, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
	_cow = CowLift.new()
	_ok(_cow.install(ctx), "the cow installs")
	_world.add_child(_cow)
	_cow.setup_in(ctx)
	_cow.set_process(false)
	_director.add(_cow)
	_cow.joined(ctx)
	_cow.invites["cow"] = ["x", "x"]
	_cow.resume_rings["cow"] = _cow.ring
	_cow.story_closed = func(id: String) -> bool: return QuestBook.is_done(_wallet.intro, id)
	_cow.story_finished = _mark_result.bind(false)
	_cow.story_gold = _mark_result.bind(true)
	var flight := CowLift.ROOF.distance_to(CowLift.BEACH)
	_ok(flight / 27.5 + 20.0 < CowLift.QUICK, "even a straight flight of %.0f m can't be quick" % flight)


func _mark_result(id: String, gold: bool) -> void:
	if QuestBook.mark_result(_wallet.intro, id, gold):
		_wallet.save()


## Recreate the mission with the wallet's save record in memory, as on a fresh launch.
func _restart(record: ConfigFile) -> void:
	_world.free()
	_wallet.free()
	_make(record)
	_cow._process(Activity.RESUME_SETTLE + DT)


func _skip() -> void:
	var scene := _cow.pixel_scenes
	if scene != null:
		for i in int(PixelScene.GRACE / DT) + 2:
			scene._process(DT)
		scene.skip()
		scene.skip()


## Frames of flight: the stick towards `to` as a player holds it (full, let go `ease` m before it), `side` a
## sideways wobble, `climb` the pads. Stops when `done` answers true.
func _fly(to: Vector2, secs: float, climb := 0.0, side := 0.0, done := Callable()) -> bool:
	for i in int(secs / DT):
		var p := _heli.global_position
		var d := to - Vector2(p.x, p.z)
		var push := clampf(d.length() / 30.0, 0.0, 1.0)
		var dir := d.normalized() * push + d.normalized().orthogonal() * side * signf(sin(i * DT * 0.8)) * push
		_heli.input_dir = Vector3(dir.x, 0, dir.y).limit_length(1.0)
		_heli.climb = climb
		_heli._step(DT)
		var at := _heli.global_position
		var vy := _heli.vy
		var v := _heli.vel
		_cow._process(DT)
		_ok(_heli.global_position == at and _heli.vy == vy and _heli.vel == v,
				"the mission moved the helicopter outside its flight step")
		if done.is_valid() and bool(done.call()):
			return true
	return false


func _missed_hook() -> void:
	var launch := _heli.global_position
	var low := Cow.TOWEL_TOP + Cow.LIE_TALL + Sling.ROPE
	var at := Vector3(CowLift.BEACH.x, low, CowLift.BEACH.y)
	_heli.place(at, 0.0, low)
	for i in int(Sling.HOOK_HOLD * 0.75 / DT):
		_cow._process(DT)
	_ok(_cow.sling.visible and _cow._hook_part.visible and not _cow.sling.attached,
			"the line should approach the harness during an incomplete hover")
	_heli.vel = Vector3.RIGHT * (Sling.HOOK_SPEED + 1.0)
	_cow._process(DT)
	_ok(not _cow.sling.visible and not _cow._hook_part.visible, "losing the hover leaves a hook in the air")
	_heli.place(at, 0.0, low)
	for i in int(Sling.HOOK_HOLD * 0.75 / DT):
		_cow._process(DT)
	var body: Node3D = _cow._rig["body"]
	_ok(_cow.stage == CowLift.Stage.FLY and not _cow.sling.attached and _heli.sling == 0.0
			and is_equal_approx(_cow._cow_at.y, Cow.TOWEL_TOP) and is_equal_approx(body.position.y, Cow.LIE_TALL - Cow.TALL),
			"interrupted hover time carried over, or a missed hook moved Mućka")
	_heli.place(launch, 0.0, Heli.CRUISE)


func _hook() -> void:
	_ok(_fly(CowLift.BEACH, 20.0, 0.0, 0.0, func() -> bool: return Vector2(_heli.global_position.x, _heli.global_position.z).distance_to(CowLift.BEACH) < 2.0),
			"the helicopter does not reach the beach")
	_fly(CowLift.BEACH, 2.0)
	_ok(_cow.sling.cue == Sling.Cue.LOWER and _dialogue.line_asks.has("sling:release"), "high over Mućka the status does not say what is missing")
	_ok(_fly(CowLift.BEACH, 15.0, -1.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.LIFT), "low over Mućka the harness does not hook on")
	_ok(_cow.sling.attached and _cow.sling.resting and is_equal_approx(_cow.sling.tall, Cow.LIE_TALL),
			"the hook skipped the lying pose or started with her in the air")
	_heli.alt_target = 0.0
	_fly(CowLift.BEACH, DT)
	_ok(_heli.alt_target >= Heli.CRUISE, "a held ▼ cancels the climb while she is taking up slack")
	var slack_seen := false
	var supported := true
	for i in 180:
		_fly(CowLift.BEACH, DT, -1.0)  # the player may still hold ▼: the lift finishes anyway
		if _cow.stage == CowLift.Stage.CARRY:
			break
		if _cow._slack_span != null and _cow._slack_span.visible:
			slack_seen = true
		supported = supported and _cow.sling.resting and is_equal_approx(_cow._cow_at.y, Cow.TOWEL_TOP)
	_ok(supported, "her feet left the towel during tension")
	_ok(slack_seen and _cow.stage == CowLift.Stage.CARRY and _cow.sling.resting
			and is_equal_approx(_cow.sling.tall, Cow.TALL) and _cow._slack_span == null
			and is_equal_approx(_cow.sling.length, Sling.anchor_of(_heli).distance_to(_cow.sling.p)),
			"the standing pose did not hand off a taut line while still on the towel")
	_ok(not _cow._beacon.visible, "the roof's target came with the lift: the camera looks away from her")
	_ok(_fly(CowLift.BEACH, 3.0, 0.0, 0.0, func() -> bool:
		return not _cow.sling.resting and _cow._cow_at.y > Cow.TOWEL_TOP and _cow._paddle > 0.1 and _cow.sling.angle > 0.005),
			"she never lifted clear, paddled her legs and started to swing")
	_fly(CowLift.BEACH, CowLift.AIM_AFTER + 0.5)
	_ok(_cow._beacon.visible and Vector2(_cow._target.x, _cow._target.z).distance_to(CowLift.ROOF) < 1.0,
			"the roof never becomes the target")


func _whole_run() -> void:
	_hud.vehicle_shown = false
	_ok(not _cow.ring() and _cow.phase == Activity.Phase.IDLE, "Pyza rings while the helicopter is locked")
	_hud.vehicle_shown = true
	_ok(_cow.ring(), "Pyza does not ring")
	_hud.press(0)
	_hud.press(0)
	_ok(_cow.pixel_scenes != null and _cow.pixel_scenes.id == "cow_roof"
			and _cow.pixel_scenes._ids == ["cow_beach"] and not _flying,
			"the intro is missing, reveals the clip, or took off under the scene")
	_skip()
	_ok(_scene_changes == [true, false] and _cow.pixel_scenes == null, "skipping the intro did not return control once")
	_ok(CowLift.GameTime.in_hours(_cow.clock_node.hour, CowLift.HOURS), "taking the cow after dark waits until daylight")
	_ok(_cow.phase == Activity.Phase.RUN and _flying and _cow.stage == CowLift.Stage.FLY, "taking the job does not take off")
	_flying = false
	_ok(_director.needs_heli() and _director.load_words().is_empty(), "on the ground before the pickup: the HELI hint, and landing is free")
	_flying = true
	_missed_hook()
	_hook()
	_ok(QuestBook.cut_short(_wallet.intro, "cow") and _wallet.zl == 0, "a hooked run could not resume")
	_restart(_wallet._save_config())
	_ok(_cow.phase == Activity.Phase.RUN and _cow.stage == CowLift.Stage.FLY and not _cow.sling.attached,
			"relaunch during the carry did not restart at the pickup")
	_skip()
	_hook()
	_ok(_director.load_words().size() == 2 and str(_director.load_words()[0]) != "", "the helicopter may land with a cow under it")
	var bay := CowLift.ROOF
	_fly(CowLift.BEACH, 4.0)
	_ok(_hud.status_title.contains(" · "), "the status line does not name her and her mood: %s" % _hud.status_title)
	_ok(_heli.global_position.y > Heli.CRUISE - 3.0, "after the hook the helicopter stays at %.0f m" % _heli.global_position.y)
	_ok(_fly(bay, 170.0, 0.0, 0.0, func() -> bool: return _cow.sling.lowering), "over the ring the rope does not pay out")
	var zl := _wallet.zl
	var writes := _wallet.write_count()
	_ok(_fly(bay, 15.0, 0.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.SHOW), "she never touches down in the ring")
	var banked := _wallet._save_config()
	var paid := int(_cow.last.get("pay", 0))
	print("check_cow_lift: a straight flight: %s" % _cow.last)
	_ok(_cow.last.get("stars") == 3 and _cow.result == Activity.Result.GOLD, "a smooth straight flight is not three stars: %s" % _cow.last)
	_ok(_wallet.zl == zl + paid and int(_wallet.jobs.get("cow_lift", 0)) == 1, "the pay is not in the wallet once")
	_ok(_wallet.write_count() == writes + 1 and QuestBook.is_done(_wallet.intro, "cow")
			and not QuestBook.cut_short(_wallet.intro, "cow"), "the delivery and pay were not banked together before the film")
	_ok(_heli.sling == 0.0 and not _cow.sling.visible, "set down: the rope is still there or the helicopter still heavy")
	_ok(absf(_cow._cow_at.y - TOWER) < 1.0, "she stands at %.0f m, not on the roof" % _cow._cow_at.y)
	_ok(_heli.global_position.y > TOWER + 10.0, "the set-down pulled the helicopter down to %.0f m" % _heli.global_position.y)
	_ok(_fly(bay, 5.0, 0.0, 0.0, func() -> bool: return _cow.pixel_scenes != null)
			and _cow.pixel_scenes.id == "cow_clip", "the final clip did not wait for the roof delivery")
	_skip()
	_ok(_cow.stage == CowLift.Stage.RESULT, "skipping the final clip did not open the receipt")
	_cow._set_down()
	_cow._card()
	_ok(_wallet.zl == zl + paid and _wallet.write_count() == writes + 1,
			"repeating the settlement or skipping the film paid twice")
	_hud.press(0)
	_ok(_cow.phase == Activity.Phase.IDLE and not _cow._rig.is_empty(), "she leaves with the card still in the air")
	_fly(CowLift.BEACH, 15.0)
	_ok(_cow._rig.is_empty() and _cow._crew.is_empty(), "the player is gone, she is not")
	_restart(banked)
	_ok(_cow.idle() and _wallet.zl == zl + paid and int(_wallet.jobs.get("cow_lift", 0)) == 1,
			"relaunch after payment resumed a settled delivery or lost its pay")


func _wild_run() -> void:
	var zl := _wallet.zl
	var jobs := int(_wallet.jobs.get("cow_lift", 0))
	_heli.place(Vector3(CowLift.BEACH.x - 60.0, Heli.CRUISE, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
	_flying = true
	_cow.intent = "replay"
	_ok(_cow.ring() and _cow.answer_now() and _cow.replay_run and _cow.pixel_scenes == null
			and QuestBook.cut_short(_wallet.intro, "cow"), "an intentional replay did not open at the beach or mark its run")
	_hook()
	var bay := CowLift.ROOF
	_fly(bay, 240.0, 0.0, 0.8, func() -> bool: return _heli.global_position.distance_to(_cow.roof_at) < 200.0)
	_ok(_fly(bay, 60.0, 0.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.RESULT), "the wild flight never lands")
	print("check_cow_lift: a wild flight: %s" % _cow.last)
	_ok(_cow.last.get("mood") == CowLift.Mood.WILD and int(_cow.last.get("pay", 0)) >= 200 and _cow.result == Activity.Result.SILVER,
			"weaving all the way is not a paid wild ride: %s" % _cow.last)
	_ok(_wallet.zl == zl + int(_cow.last.get("pay", 0)) and int(_wallet.jobs.get("cow_lift", 0)) == jobs + 1
			and not QuestBook.cut_short(_wallet.intro, "cow"), "the replay did not bank exactly one payment")
	_ok(_dialogue.count("cow_lift_mucka", "swing") > 0, "nobody says a word about the swinging")
	_hud.press(0)


## Stopped right on the ring's edge, over a roof only a few metres under her: she still comes down in the middle,
## and not on the crew.
func _from_the_edge() -> void:
	for k in 4:
		var edge := CowLift.ROOF + Vector2(CowLift.DROP_R - 1.0, 0).rotated(TAU * k / 4.0 + 0.4)
		_heli.place(Vector3(CowLift.BEACH.x - 60.0, Heli.CRUISE, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
		_cow.start()
		_hook()
		_fly(edge, 150.0, 0.0, 0.0, func() -> bool: return Vector2(_heli.global_position.x, _heli.global_position.z).distance_to(edge) < 1.0)
		_ok(_fly(edge, 20.0, 0.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.SHOW), "from the ring's edge she never lands")
		var off := Vector2(_cow._cow_at.x, _cow._cow_at.z).distance_to(CowLift.ROOF)
		_ok(off < Sling.WAIT_IN + 0.6, "from the ring's edge she lands %.1f m from the middle, among the crew" % off)
		_fly(edge, 6.0, 0.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.RESULT)
		_hud.press(0)


func _given_up() -> void:
	_heli.place(Vector3(CowLift.BEACH.x - 60.0, Heli.CRUISE, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
	_cow.start()
	_hook()
	var zl := _wallet.zl
	_cow.drop(true)
	_ok(_wallet.zl == zl and _heli.sling == 0.0 and not _cow.sling.visible and _cow._rig.is_empty(),
			"given up with a load: something of hers is left, or it was paid")
	_ok(_cow.ring(), "Pyza must be callable again after quitting")
	_cow._process(_cow.life_now() + 1.0)
	_ok(_cow.idle() and _cow.ring(), "ignoring Pyza's call must not lose the mission")
	_hud.press(1)
	_ok(_cow.ring(), "declining Pyza's call must not lose the mission")
	_cow.set_aside()
