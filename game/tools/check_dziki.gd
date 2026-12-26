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
##   3. boar_models.gd's mesh and walk: light, the shader's numbers the script's, no hoof that slides;
##   4. the data: dziki.json's sites have unique ids, weights over 0, reach 50-300 m; the lines
##      group `dziki` has Polish and English lines for "see", "horn" and "hit", under 70 characters.
## Prints "check_dziki: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_dziki.gd

const Rules := preload("res://scripts/dziki_rules.gd")
const Dziki := preload("res://scripts/dziki.gd")
const BoarModels := preload("res://scripts/boar_models.gd")
const Fakes := preload("res://tools/fakes.gd")

var problems: Array[String] = []
var _summary := ""


## A flat map with no water and no decks.
## The shared flat map, dry everywhere (map_builder's shore_distance: positive in the water).
class FlatMap extends Fakes.FlatMap:
	func shore_distance(_x: float, _z: float) -> float:
		return -50.0


func _initialize() -> void:
	_rules()
	await _owner()
	_model()
	_data()
	if problems.is_empty():
		print("check_dziki: OK (rules, owner on a fake park: %s, the model's walk, data)" % _summary)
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
				_expect(Rules.bulk(fam[i]) < Rules.bulk(fam[0]), "a young one as long as the sow")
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
	var walker_calls := [0]
	d.map = FlatMap.new()
	d.mode = Dziki.FORCE
	d.focus = func() -> Vector3: return focus[0]
	d.vehicle = func() -> Array: return [car[0], car[1].length() * 3.6, fly[0], 0.0, 0.0, car[1]]
	d.hold = func() -> bool: return held[0]
	d.look = func() -> int: return 3
	d.on_screen = func(p: Vector3, _h: float) -> bool: return Vector2(p.x, p.z).distance_to(Vector2(focus[0].x, focus[0].z)) < 40.0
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
	_expect(d._mm.visible_instance_count == d.animals().size(), "%d drawn for %d animals" % [d._mm.visible_instance_count, d.animals().size()])
	_expect(d._mm.custom_aabb.has_point(d.animals()[0] + Vector3(0, 0.5, 0)), "the family is outside the box it is drawn in")
	_expect(walker_calls[0] > 0, "the walkers were never asked")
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
	_expect(not d._mmi.visible, "the drawing was not cleared")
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
	_expect(not d.out() and not d._mmi.visible, "flying kept an unseen family")
	d._rest = 0.0
	_step(d, 3.0)
	_expect(not d.out(), "a family started while flying")
	fly[0] = false
	held[0] = true
	_step(d, 3.0)
	_expect(not d.out(), "a family started while the guide held the city")
	held[0] = false
	d.mode = Dziki.FORCE
	_tier_change(d, focus, car)
	_summary = "%d touches, %d scares, %d walker calls" % [d.touches, d.scares, walker_calls[0]]
	d.map.free()
	d.queue_free()


## The quality level is set after the boars are built (main.gd) and can change while a family is out: a
## new family takes the level's cap as it is then, and a lower level trims the one that is out.
func _tier_change(d: Node, focus: Array, car: Array) -> void:
	var was: int = Dziki.Tiers.level
	focus[0] = Vector3(0, 0, 120)
	car[0] = focus[0]
	Dziki.Tiers.level = Dziki.Tiers.ULTRA
	_step(d, 0.1)
	var most := 0
	for k in 40:
		d.force_now()
		most = maxi(most, d.animals().size())
		if most > 5:
			break
	_expect(most > 5 and most <= 7, "set to Ultra after the build, the biggest of 40 families is %d (cap 7, High's 5)" % most)
	Dziki.Tiers.level = Dziki.Tiers.LOW
	_step(d, 0.2)
	var low := maxi(3, 1 + Rules.MIN_YOUNG)
	_expect(d.out() and d.animals().size() == low, "dropped to Low: %d animals out, not %d" % [d.animals().size(), low])
	_expect(d._mm.visible_instance_count == d.animals().size(), "dropped to Low: %d drawn for %d animals" % [d._mm.visible_instance_count, d.animals().size()])
	Dziki.Tiers.level = was


func _step(d: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds - 0.0001:
		d._process(0.05)
		t += 0.05


## The model and its walk: one light mesh, the numbers the shader and boar_models.gd both keep, and a stride as
## long as the ground a hoof covers while it is down (else the hooves slide).
func _model() -> void:
	var mesh := BoarModels.mesh()
	var tris := mesh.surface_get_array_index_len(0) / 3
	_expect(tris > 300 and tris <= 2500, "the boar mesh has %d triangles" % tris)
	var arrays := mesh.surface_get_arrays(0)
	for uv: Vector2 in arrays[Mesh.ARRAY_TEX_UV]:
		_expect(uv.y >= 0.0 and uv.y <= float(BoarModels.LEG + 3), "a vertex on no bone (%.1f)" % uv.y)
	var code := FileAccess.get_file_as_string("res://shaders/boar.gdshader")
	var number := RegEx.create_from_string("-?\\d+\\.\\d+")
	var told: Array[float] = []
	for line in ["HIP_GROWN =", "HIP_PIGLET =", "REACH ="]:
		var from := code.find("const", code.find(" " + line) - 12)
		for hit in number.search_all(code.substr(code.find("=", from), code.find(";", from) - code.find("=", from))):
			told.append(float(hit.get_string()))
	var want := [BoarModels.HIP[0], BoarModels.HIP[1], BoarModels.REACH]
	_expect(told.size() == want.size(), "boar.gdshader keeps %d leg numbers, not %d" % [told.size(), want.size()])
	for k in mini(told.size(), want.size()):
		_expect(is_equal_approx(told[k], want[k]), "leg number %d is %f in the shader and %f in boar_models.gd" % [k, told[k], want[k]])
	_expect(not code.contains("float[]("), "boar.gdshader has a const table, which old Adreno drivers fail on")
	_expect(code.contains("mix(mix(0.62, 0.46, trot), 0.32, run)"), "the shader's time on the ground is not boar_models.gd stride's")
	for g: Array in [[1.0, 0.62], [2.0, 0.46], [3.0, 0.32]]:
		var slide := BoarModels.stride(g[0], 1.5, 0) * float(g[1]) - BoarModels.REACH * float(BoarModels.HIP[0]) * 1.5
		_expect(absf(slide) < 0.001, "a hoof slides %.3f m a step at gait %.0f" % [slide, g[0]])
	# A stand, a walk, a trot and a run in that order as it goes faster.
	var last := -1.0
	for v: float in [0.0, 1.0, 2.6, 5.2]:
		var g := BoarModels.gait(v, Rules.SOW_SCALE, 0)
		_expect(g > last, "a sow at %.1f m/s has the gait %.2f" % [v, g])
		last = g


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
