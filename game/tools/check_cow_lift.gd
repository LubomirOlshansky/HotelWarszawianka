extends SceneTree
## The flying cow (cow_lift.gd, cow.gd; docs/design/heli-carry.md) on the activity kit, the real director,
## the real helicopter and the shared rope, over a flat world; the places on the committed map:
##  1. the words: every tag the script asks for is in dialogue.json in both languages, and each talker has
##     lines for each moment;
##  2. the rules: milk, cream and butter by the churn, all paid, milk best; three stars only for milk in time;
##  3. the places: the pickup lies on the beach's sand, clear of buildings and roads; the ring by
##     KROWA 2.0 is on paving, off the roads and near the bar's door; the straight flight at full speed fits QUICK;
##  4. a whole run flown with the stick: the call only with the helicopter open, take-off, the hook, the climb
##     by itself, no landing with a load, the rope lowers her, paid once, GOLD;
##  5. a wild flight is butter: still paid, SILVER; ✕ with a load pays nothing and leaves nothing behind;
##  6. nothing of hers is left drawn after a run: Mućka goes when the player does.
##   godot --headless --path game --script res://tools/check_cow_lift.gd -- --nosave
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
const Storefronts := preload("res://scripts/storefronts.gd")

const DT := 1.0 / 60.0
const ASK_CHARS := 80
const LINE_CHARS := 60
const SCRATCH := "user://check_cow_lift.cfg"


var bad: Array[String] = []
var _hud: Fakes.Hud
var _wallet: Wallet
var _dialogue: Fakes.Dialogue
var _heli: Heli
var _director: Activities
var _cow: CowLift
var _flying := false
var _unlocked := true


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
	_make(data)
	_whole_run()
	_wild_run()
	_given_up()
	_wallet.free()
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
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
	var want := ["product_0", "product_1", "product_2"]
	for n in 3:
		want.append_array(["done_%d_title" % n, "done_%d_body" % n])
	for m: RegExMatch in RegEx.create_from_string("\"(hint_[a-z]+)\"|_w\\(\"([a-z_]+)\"").search_all(FileAccess.get_file_as_string("res://scripts/cow_lift.gd")):
		want.append(m.get_string(1) + m.get_string(2))
	_ok(want.size() > 20, "the script's word tags were read (%d)" % want.size())
	for t: String in want:
		_ok(t in ["product_", "done_"] or tags.has("cow_lift/" + t), "dialogue.json cow_lift has no line tagged %s" % t)
	for t: String in ["hook", "swing", "river", "palace", "bar"]:
		_ok(tags.has("cow_lift_mucka/" + t), "Mućka has no line for '%s'" % t)


func _rules() -> void:
	var milk := CowLift.pay(0.0, 140.0)
	var late := CowLift.pay(0.0, 900.0)
	var cream := CowLift.pay(Sling.CAREFUL + 1.0, 140.0)
	var butter := CowLift.pay(999.0, 9999.0)
	_ok(milk[2] == 3 and late[2] == 2 and cream[2] == 2 and butter[2] == 1, "stars: milk in time 3, one missed 2, both missed 1")
	_ok(milk[0] > late[0] and late[0] > cream[0] - CowLift.QUICK_PAY and cream[0] > butter[0] and butter[0] >= 200, "milk pays best, butter is still paid well")
	var rig := Cow.build()
	var n := (rig["root"] as Node3D).find_children("*", "MeshInstance3D", true, false).size()
	_ok(n <= 8, "Mućka is %d draw calls, not 8" % n)
	(rig["root"] as Node3D).free()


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
		var q := CowLift.BAR + Vector2(CowLift.DROP_R, 0).rotated(TAU * k / 8.0)
		for at: Vector2 in [p, q]:
			_ok(data["buildings"].filter(func(b: Dictionary) -> bool: return _inside(at, b["p"])).is_empty(), "a building stands in the ring at %s" % at)
		# She is let down over the ring's middle: it is where she stands that stays off the road.
		q = CowLift.BAR + Vector2(3.5, 0).rotated(TAU * k / 8.0)
		for r: Dictionary in data["roads"]:
			var line: Array = r["p"]
			for i in line.size() / 2 - 1:
				var near := Geometry2D.get_closest_point_to_segment(q, Vector2(line[i * 2], line[i * 2 + 1]), Vector2(line[i * 2 + 2], line[i * 2 + 3]))
				if near.distance_to(q) < float(r["w"]) * 0.5:
					bad.append("she stands on %s at %s" % [r["name"], q])
	# The first drop ring lay under a grove: nobody saw it, or her, from the air.
	var trees: Array = data["trees3d"]
	for i in range(0, trees.size(), 6):
		for ring: Array in [[CowLift.BEACH, 8.0], [CowLift.BAR, CowLift.DROP_R]]:
			if (ring[0] as Vector2).distance_to(Vector2(trees[i], trees[i + 1])) < float(ring[1]) + float(trees[i + 3]):
				bad.append("a tree stands over the ring at %s" % ring[0])
	var door := Storefronts.HYPE["krowa_norblin"] as Array
	_ok(CowLift.BAR.distance_to(Vector2((door[1] - 21.024) * 68200.0, (52.234 - door[0]) * 111300.0)) < 60.0, "the ring is far from KROWA 2.0's door")


func _make(data: Dictionary) -> void:
	var world := Node3D.new()
	root.add_child(world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_dialogue = Fakes.Dialogue.new()
	_heli = Heli.new()
	_heli.bounds = Rect2(-9000, -9000, 18000, 18000)
	var map := Fakes.FlatMap.new()
	for n: Node in [_hud, _dialogue, _heli, map]:
		world.add_child(n)
	_heli.set_physics_process(false)
	_heli.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_director = Activities.new()
	_director.world_free = func() -> bool: return true
	var ctx := GameCtx.new()
	ctx.flags = DevFlags.new()
	ctx.world = world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = _dialogue
	ctx.map = map
	ctx.heli = _heli
	ctx.vehicle = func() -> Array: return [_heli.global_position, _heli.speed() * 3.6, _flying, _heli.speed()]
	ctx.hour = func() -> float: return 12.0
	ctx.take_off = func() -> void:
		_flying = true
		_heli.place(Vector3(CowLift.BEACH.x - 60.0, 2.0, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
	_cow = CowLift.new()
	_ok(_cow.install(ctx), "the cow installs")
	world.add_child(_cow)
	_cow.setup_in(ctx)
	_cow.set_process(false)
	_director.add(_cow)
	_cow.joined(ctx)
	_cow.invites["cow"] = ["x", "x"]
	var flight := CowLift.BAR.distance_to(CowLift.BEACH)
	_ok(flight / 27.5 + 20.0 < CowLift.QUICK, "even a straight flight of %.0f m can't be quick" % flight)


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
		_cow._process(DT)
		if done.is_valid() and bool(done.call()):
			return true
	return false


func _hook() -> void:
	_ok(_fly(CowLift.BEACH, 20.0, 0.0, 0.0, func() -> bool: return Vector2(_heli.global_position.x, _heli.global_position.z).distance_to(CowLift.BEACH) < 2.0),
			"the helicopter does not reach the beach")
	_ok(_fly(CowLift.BEACH, 15.0, -1.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.CARRY), "low over Mućka the harness does not hook on")


func _whole_run() -> void:
	_hud.vehicle_shown = false
	_ok(not _cow.ring() and _cow.phase == Activity.Phase.IDLE, "Sylwia rings while the helicopter is locked")
	_hud.vehicle_shown = true
	_ok(_cow.ring(), "Sylwia does not ring")
	_hud.press(0)
	_hud.press(0)
	_ok(_cow.phase == Activity.Phase.RUN and _flying and _cow.stage == CowLift.Stage.FLY, "taking the job does not take off")
	_flying = false
	_ok(_director.needs_heli() and _director.load_words().is_empty(), "on the ground before the pickup: the HELI hint, and landing is free")
	_flying = true
	_hook()
	_ok(_director.load_words().size() == 2 and str(_director.load_words()[0]) != "", "the helicopter may land with a cow under it")
	var bay := CowLift.BAR
	_fly(CowLift.BEACH, 4.0)
	_ok(_hud.status_title.contains(" · "), "the status line does not name her and the milk: %s" % _hud.status_title)
	_ok(_heli.global_position.y > Heli.CRUISE - 3.0, "after the hook the helicopter stays at %.0f m" % _heli.global_position.y)
	_ok(_fly(bay, 170.0, 0.0, 0.0, func() -> bool: return _cow.sling.lowering), "over the ring the rope does not pay out")
	var zl := _wallet.zl
	_ok(_fly(bay, 15.0, 0.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.RESULT), "she never touches down in the ring")
	print("check_cow_lift: a straight flight: %s" % _cow.last)
	_ok(_cow.last.get("stars") == 3 and _cow.result == Activity.Result.GOLD, "a smooth straight flight is not three stars: %s" % _cow.last)
	_ok(_wallet.zl == zl + int(_cow.last["pay"]) and int(_wallet.jobs.get("cow_lift", 0)) == 1, "the pay is not in the wallet once")
	_ok(_heli.sling == 0.0 and not _cow.sling.visible, "set down: the rope is still there or the helicopter still heavy")
	_ok(_heli.global_position.y > 30.0, "the set-down pulled the helicopter down to %.0f m" % _heli.global_position.y)
	_hud.press(0)
	_ok(_cow.phase == Activity.Phase.IDLE and not _cow._rig.is_empty(), "she leaves with the card still in the air")
	_fly(CowLift.BEACH, 15.0)
	_ok(_cow._rig.is_empty(), "the player is gone, she is not")


func _wild_run() -> void:
	_heli.place(Vector3(CowLift.BEACH.x - 60.0, Heli.CRUISE, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
	_cow.start()
	_hook()
	var bay := CowLift.BAR
	_fly(bay, 240.0, 0.0, 0.8, func() -> bool: return _heli.global_position.distance_to(_cow.bar_at) < 200.0)
	_ok(_fly(bay, 60.0, 0.0, 0.0, func() -> bool: return _cow.stage == CowLift.Stage.RESULT), "the wild flight never lands")
	print("check_cow_lift: a wild flight: %s" % _cow.last)
	_ok(_cow.last.get("product") == CowLift.Product.BUTTER and int(_cow.last.get("pay", 0)) >= 200 and _cow.result == Activity.Result.SILVER,
			"weaving all the way is not paid butter: %s" % _cow.last)
	_ok(_dialogue.count("cow_lift_mucka", "swing") > 0, "nobody says a word about the swinging")
	_hud.press(0)


func _given_up() -> void:
	_heli.place(Vector3(CowLift.BEACH.x - 60.0, Heli.CRUISE, CowLift.BEACH.y + 30.0), 0.0, Heli.CRUISE)
	_cow.start()
	_hook()
	var zl := _wallet.zl
	_cow.drop(true)
	_ok(_wallet.zl == zl and _heli.sling == 0.0 and not _cow.sling.visible and _cow._rig.is_empty(),
			"given up with a load: something of hers is left, or it was paid")
