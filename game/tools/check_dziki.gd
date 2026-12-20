extends SceneTree
## Wild boar families (dziki.gd, dziki_rules.gd, F 2026-12-20), headless, without the map:
##   1. the rules: more encounters at dusk and night than by day, fewer in winter and rain; a family
##      is a sow and MIN_YOUNG.. young within the tier's cap, the young further back the later they
##      come; the car scares (closing or fast and near) or not (parked, driving away, far); a touch
##      only on the same level; the hop goes off the car's line; a path is cut where the ground is
##      bad and short pieces are dropped; along/heading/on_trail stay on the route;
##   2. the owner on a fake park (a square park round a footpath, a flat map, a fake view and
##      walkers): a forced family starts out of view and inside the cap; for 60 s of walking every
##      animal is finite, near its route (within 3.5 m) and the family stays together (within its
##      trail's reach); the instances drawn are the family's, in the cap; the horn makes it flee
##      away from the horn; a car driven through it touches one, which hops aside (no animal stays
##      inside the car), and nothing breaks; the walkers' calls are made while it is seen; a jump of
##      the view takes the family away and clears the drawing;
##   3. city_life.gd `set_wild`: the boars come on top of the dogs' slots and go with an empty list;
##   4. the data: dziki.json's sites have unique ids, weights over 0, reach 50-300 m; the lines
##      group `dziki` has Polish and English lines for "see", "horn" and "hit", under 70 characters.
## Prints "check_dziki: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_dziki.gd

const Rules := preload("res://scripts/dziki_rules.gd")
const Dziki := preload("res://scripts/dziki.gd")
const CityLife := preload("res://scripts/city_life.gd")

var problems: Array[String] = []
var _summary := ""


## A flat map with no water and no decks.
class FlatMap:
	extends Node
	func shore_distance(_x: float, _z: float) -> float:
		return -50.0
	func ground_height(_x: float, _z: float) -> float:
		return 0.0
	func deck_height(_g: int, _x: float, _z: float, _lanes := false) -> float:
		return 0.0


func _initialize() -> void:
	_rules()
	await _owner()
	_wild()
	_data()
	if problems.is_empty():
		print("check_dziki: OK (rules, owner on a fake park: %s, set_wild, data)" % _summary)
		quit(0)
	else:
		for p in problems:
			print("check_dziki: " + p)
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _rules() -> void:
	_expect(Rules.rate(3, false, 0.0) > Rules.rate(0, false, 0.0) * 3.0, "night is not boar time")
	_expect(Rules.rate(2, false, 0.0) > Rules.rate(0, false, 0.0) * 3.0, "dusk is not boar time")
	_expect(Rules.rate(3, true, 0.0) < Rules.rate(3, false, 0.0), "winter has as many boars")
	_expect(Rules.rate(3, false, 1.0) < Rules.rate(3, false, 0.0), "rain has as many boars")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for cap in [3, 4, 5, 7, 8]:
		for k in 40:
			var fam := Rules.family(rng, cap, k % 2 == 0)
			_expect(fam.size() >= 1 + Rules.MIN_YOUNG and fam.size() <= maxi(cap, 1 + Rules.MIN_YOUNG), "family of %d for cap %d" % [fam.size(), cap])
			_expect(bool(fam[0]["sow"]) and fam.slice(1).all(func(m: Dictionary) -> bool: return not bool(m["sow"])), "the sow is not first and alone")
			for i in range(2, fam.size()):
				_expect(float(fam[i]["gap"]) > float(fam[i - 1]["gap"]), "young %d is not behind the one before" % i)
			for i in range(1, fam.size()):
				_expect((fam[i]["scale"] as Vector3).z < (fam[0]["scale"] as Vector3).z, "a young one as long as the sow")
	# The car.
	_expect(Rules.threat(Vector2(10, 0), Vector2.ZERO, Vector2(6, 0)) == 2, "a car closing at 6 m/s from 10 m does not scare")
	_expect(Rules.threat(Vector2(4, 0), Vector2.ZERO, Vector2(0, 4)) == 2, "a car passing 4 m away at 14 km/h does not scare")
	_expect(Rules.threat(Vector2(30, 0), Vector2.ZERO, Vector2(10, 0)) == 0, "a car 30 m away scares")
	_expect(Rules.threat(Vector2(12, 0), Vector2.ZERO, Vector2(-8, 0)) == 0, "a car driving away scares")
	_expect(Rules.threat(Vector2(7, 0), Vector2.ZERO, Vector2.ZERO) == 1, "a parked car 7 m away is not even looked at")
	_expect(Rules.touches(Vector3(0, 0, 0), Vector3(1.0, 0.5, 0.0)), "a touch at 1 m is missed")
	_expect(not Rules.touches(Vector3(0, 0, 0), Vector3(1.0, 6.0, 0.0)), "a car on a deck 6 m up touches")
	var hop := Rules.hop_dir(Vector2(0, 0.3), Vector2(-1, 0), Vector2(8, 0))
	_expect(absf(hop.x) < 0.01 and hop.y > 0.9, "the hop is not off the car's line (%s)" % hop)
	# Yaw: the dog mesh faces -z, so moving +x the basis' -z must point +x.
	var y := Rules.yaw_of(Vector2(1, 0))
	_expect(Vector2(-sin(y), -cos(y)).distance_to(Vector2(1, 0)) < 0.01, "yaw_of does not face the motion")
	# Pieces: a 60 m line with a bad 10 m middle -> two pieces of ~25 m (both kept at min 20).
	var line := PackedVector2Array([Vector2(0, 0), Vector2(60, 0)])
	var bad := func(p: Vector2) -> bool: return p.x < 25.0 or p.x > 35.0
	var ps := Rules.pieces(line, bad, 1.5, 20.0)
	_expect(ps.size() == 2, "a cut path gives %d pieces, not 2" % ps.size())
	for piece in ps:
		for p in piece:
			_expect(bad.call(p), "a piece keeps a bad point %s" % p)
	_expect(Rules.pieces(line, func(p: Vector2) -> bool: return p.x < 10.0, 1.5, 24.0).is_empty(), "a 10 m piece is kept")
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10)])
	var cum := Rules.lengths(pts)
	_expect(is_equal_approx(cum[2], 20.0), "lengths wrong")
	_expect(Rules.along(pts, cum, 15.0).distance_to(Vector2(10, 5)) < 0.01, "along wrong")
	_expect(Rules.along(pts, cum, 99.0) == Vector2(10, 10) and Rules.along(pts, cum, -5.0) == Vector2.ZERO, "along is not clamped")
	var trail := PackedVector3Array([Vector3(0, 0, 0), Vector3(-0.3, 0, 0), Vector3(-0.6, 0, 0)])
	_expect(Rules.on_trail(trail, 0.45).distance_to(Vector3(-0.45, 0, 0)) < 0.01, "on_trail wrong")
	_expect(Rules.on_trail(trail, 50.0) == Vector3(-0.6, 0, 0), "on_trail is not clamped")


## The fake park: a 120 m square park with a footpath along x and one along z.
func _owner() -> void:
	var data := {
		"areas": [{"k": "park", "p": [-60.0, -60.0, 60.0, -60.0, 60.0, 60.0, -60.0, 60.0]}],
		"paths": [{"k": "foot", "p": [-55.0, 0.0, 55.0, 0.0]}, {"k": "foot", "p": [0.0, -55.0, 0.0, 55.0]},
				{"k": "cycle", "p": [-55.0, 20.0, 55.0, 20.0]}],
	}
	var sites := [{"id": "fake", "x": 0, "z": 0, "r": 100, "w": 1.0}]
	var d := Dziki.new()
	var focus := [Vector3(0, 0, 120)]
	var car := [Vector3(0, 0, 120), Vector3.ZERO]
	var fly := [false]
	var held := [false]
	var drawn := [[]]
	var walker_calls := [0]
	d.map = FlatMap.new()
	d.mode = Dziki.FORCE
	d.focus = func() -> Vector3: return focus[0]
	d.vehicle = func() -> Array: return [car[0], car[1].length() * 3.6, fly[0], 0.0, 0.0, car[1]]
	d.hold = func() -> bool: return held[0]
	d.look = func() -> int: return 3
	d.on_screen = func(p: Vector3, _h: float) -> bool: return Vector2(p.x, p.z).distance_to(Vector2(focus[0].x, focus[0].z)) < 40.0
	d.draw = func(list: Array) -> void: drawn[0] = list
	d.startle = func(_at: Vector2, _r: float) -> int:
		walker_calls[0] += 1
		return 0
	d.leap = func(_at: Vector2, _dir: Vector2, _r: float) -> int:
		walker_calls[0] += 1
		return 0
	root.add_child(d)
	await d.setup(data, sites)
	_expect(d.sites_found() == 1, "the fake park's site has no routes")
	# Out of view: the focus 120 m south, the paths' far parts are 45-130 m away and unseen.
	_step(d, 1.2)
	_expect(d.out(), "a forced family did not start")
	if not d.out():
		d.queue_free()
		return
	var cap := clampi(int(Dziki.Tiers.value(Dziki.Tiers.level, "boars", Dziki.BOARS)), 3, 8)
	_expect(d.animals().size() <= maxi(cap, 1 + Rules.MIN_YOUNG), "the family is over the cap")
	for p in d.animals():
		_expect(Vector2(p.x, p.z).distance_to(Vector2(0, 120)) >= Dziki.START_NEAR - 3.0, "an animal started too near the view")
	# Walk it for 60 s with the view on the park (its walkers asked).
	while focus[0].z > 10.5:
		focus[0].z = maxf(10.0, focus[0].z - 5.0)
		_step(d, 0.05)
	var worst := 0.0
	var spread := 0.0
	for k in 600:
		_step(d, 0.1)
		if not d.out():
			break
		var a := d.animals()
		for p in a:
			_expect(is_finite(p.x) and is_finite(p.y) and is_finite(p.z), "an animal is not finite")
			worst = maxf(worst, minf(absf(p.x), absf(p.z)))
			spread = maxf(spread, Vector2(p.x, p.z).distance_to(Vector2(a[0].x, a[0].z)))
	_expect(worst < 3.5, "an animal left the paths by %.1f m" % worst)
	_expect(spread < Rules.TRAIL_N * Rules.TRAIL_STEP + 3.0, "the family split by %.1f m" % spread)
	_expect(d.out(), "the family went while the view was on it")
	_expect(drawn[0].size() == d.animals().size(), "%d drawn for %d animals" % [drawn[0].size(), d.animals().size()])
	_expect(walker_calls[0] > 0, "the walkers were never asked")
	# Drawing reuses one list (no per-frame allocation): the same Array from draw to draw.
	var first: Array = drawn[0]
	_step(d, 0.2)
	_expect(d.out() and is_same(first, drawn[0]), "drawing made a new list")
	if not d.out():
		d.queue_free()
		return
	# The horn just north of the sow: the family flees.
	var sow := d.animals()[0]
	var before := Vector2(sow.x, sow.z)
	d.honk(sow + Vector3(0, 0, -6))
	d.honk(sow + Vector3(0, 0, -6))
	_step(d, 0.2)
	_expect(d.state_name() == "flee", "the horn did not scare the family (%s)" % d.state_name())
	_step(d, 1.0)
	var after := d.animals()[0]
	var horn := Vector2(sow.x, sow.z - 6.0)
	_expect(Vector2(after.x, after.z).distance_to(horn) > before.distance_to(horn) - 0.5, "the family fled towards the horn")
	var scares0 := d.scares
	# The car driven along the family's path at 30 km/h: one is touched and hops aside.
	var a0 := d.animals()
	var on_x := absf(a0[0].z) < absf(a0[0].x)
	var go := Vector3(1, 0, 0) if on_x else Vector3(0, 0, 1)
	car[0] = a0[0] - go * 15.0
	car[1] = go * 8.3
	for k in 40:
		car[0] += car[1] * 0.05
		_step(d, 0.05)
		if not d.out():
			break
		for p in d.animals():
			_expect(not (Vector2(p.x, p.z).distance_to(Vector2(car[0].x, car[0].z)) < 0.25), "an animal stays inside the car")
	_expect(d.touches > 0 or d.scares > scares0, "the car through the family neither touched nor scared it")
	car[1] = Vector3.ZERO
	# A car standing right by a young one (it walked into the car): it hops off and squeals.
	if d.out() and d.animals().size() > 1:
		var y0 := d.animals()[1]
		car[0] = y0 + Vector3(0.6, 0.0, 0.0)
		var t0 := d.touches
		_step(d, 0.6)
		_expect(d.touches > t0, "a car 0.6 m from a young one did not touch it")
		if d.out():
			_expect(Vector2(d.animals()[1].x, d.animals()[1].z).distance_to(Vector2(car[0].x, car[0].z)) > 1.0, "the touched one did not get away from the car")
	# A jump of the view: the family goes and the drawing clears.
	focus[0] = Vector3(900, 0, 900)
	_step(d, 0.2)
	_expect(not d.out(), "a view jump kept the family")
	_expect(drawn[0].is_empty(), "the drawing was not cleared")
	# Quiet (not forced): taking off or the guide holding the city sends an unseen family away,
	# and none starts meanwhile.
	focus[0] = Vector3(0, 0, 120)
	car[0] = focus[0]
	_step(d, 0.1)
	d.force_now()
	_expect(d.out(), "force_now did not start a family for the quiet test")
	d.mode = Dziki.AUTO
	fly[0] = true
	_step(d, 0.5)
	_expect(not d.out() and drawn[0].is_empty(), "flying kept an unseen family")
	d._rest = 0.0
	_step(d, 3.0)
	_expect(not d.out(), "a family started while flying")
	fly[0] = false
	held[0] = true
	_step(d, 3.0)
	_expect(not d.out(), "a family started while the guide held the city")
	held[0] = false
	d.mode = Dziki.FORCE
	_summary = "%d touches, %d scares, %d walker calls" % [d.touches, d.scares, walker_calls[0]]
	d.map.free()
	d.queue_free()


func _step(d: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds - 0.0001:
		d._process(0.05)
		t += 0.05


func _wild() -> void:
	var life := CityLife.new()
	life._build_drawing()
	var mm: MultiMesh = life._dog_mm
	_expect(mm.instance_count == CityLife.DOG_CAP + CityLife.WILD_MAX, "the dog MultiMesh has no wild slots")
	var list: Array = []
	for k in 5:
		list.append([Vector3(k, 0, 0), 0.0, Rules.SOW_SCALE, Rules.SOW_COAT])
	life.set_wild(list)
	_expect(mm.visible_instance_count == 5, "set_wild drew %d, not 5" % mm.visible_instance_count)
	var many: Array = []
	for k in 20:
		many.append([Vector3(k, 0, 0), 0.0, Rules.PIGLET_SCALE, Rules.PIGLET_COATS[0]])
	life.set_wild(many)
	_expect(mm.visible_instance_count == CityLife.WILD_MAX, "set_wild went over WILD_MAX")
	life.set_wild([])
	_expect(mm.visible_instance_count == 0, "an empty set_wild left %d" % mm.visible_instance_count)
	_expect(not life._dog_mmi.visible, "an empty set_wild with no dogs left the Dogs node on")
	# A boar-only view: the box is the boars' own, not the (empty) dogs' box at the origin.
	var far: Array = [[Vector3(500, 2, 300), 0.0, Rules.SOW_SCALE, Rules.SOW_COAT],
		[Vector3(504, 2, 303), 0.0, Rules.PIGLET_SCALE, Rules.PIGLET_COATS[0]]]
	life.set_wild(far)
	var box: AABB = mm.custom_aabb
	_expect(box.has_point(Vector3(500, 2.5, 300)) and box.has_point(Vector3(504, 2.5, 303)),
		"a boar-only view's box %s misses the boars" % str(box))
	_expect(not box.has_point(Vector3(0, 0.5, 0)), "a boar-only view's box %s still holds the origin" % str(box))
	_expect(life._dog_mmi.visible, "boars alone did not show the Dogs node")
	# With dogs: the boars go after the dogs' rows, never over them, and the box holds both.
	life.set_wild([])
	for k in 2:
		CityLife.put(life._dog_buf, k, Vector3(-200 + k, 0, -100), 0.0, Vector3.ONE, Color.WHITE, CityLife.LONG)
	var dogs := life._dog_buf.slice(0, 32)
	life._wild0 = 2
	life._dbox = AABB(Vector3(-200, 0, -100), Vector3(1, 0, 0))
	life.set_wild(far)
	_expect(mm.visible_instance_count == 4, "dogs + boars drew %d, not 4" % mm.visible_instance_count)
	_expect(life._dog_buf.slice(0, 32) == dogs, "set_wild wrote over the dogs' rows")
	box = mm.custom_aabb
	_expect(box.has_point(Vector3(-200, 0.5, -100)) and box.has_point(Vector3(504, 2.5, 303)),
		"the dogs + boars box %s misses one of them" % str(box))
	# The dogs' own step write after the boars (as _step_dogs does) leaves the boars' rows.
	var boars := life._dog_buf.slice(32, 64)
	CityLife.put(life._dog_buf, 1, Vector3(-190, 0, -100), 1.0, Vector3.ONE, Color.RED, CityLife.LONG)
	_expect(life._dog_buf.slice(32, 64) == boars, "a dog's step write touched the boars' rows")
	# The family leaves: the dogs stay, the boars go.
	life.set_wild([])
	_expect(mm.visible_instance_count == 2 and life._dog_mmi.visible, "the boars leaving took the dogs too")
	life.free()


func _data() -> void:
	var sites := Dziki.load_sites()
	_expect(sites.size() >= 6, "dziki.json has %d sites" % sites.size())
	var ids := {}
	for s: Dictionary in sites:
		var id := str(s.get("id", ""))
		_expect(id != "" and not ids.has(id), "site id %s empty or twice" % id)
		ids[id] = true
		_expect(float(s.get("w", 0.0)) > 0.0, "site %s has no weight" % id)
		var r := float(s.get("r", 0.0))
		_expect(r >= 50.0 and r <= 300.0, "site %s reach %.0f" % [id, r])
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var lines: Array = (d as Dictionary).get("dziki", [])
	for tag in ["see", "horn", "hit"]:
		var n := 0
		for l: Array in lines:
			if l.size() > 2 and (l[2] as Dictionary).get("only", "") == tag:
				n += 1
		_expect(n >= 2, "dziki has %d lines for %s" % [n, tag])
	for l: Array in lines:
		_expect(str(l[0]) != "" and str(l[1]) != "" and str(l[0]).length() < 70, "a dziki line is empty or long: %s" % str(l[0]))
