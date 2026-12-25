extends SceneTree
## Moped and motorbike riders (F 2026-12-20, scripts/bike_riders.gd and traffic.gd Kind.BIKE),
## headless, from the committed map (map/centrum.json) and data/dialogue.json; seeded:
##   1. the four bikes (models.gd TRAFFIC[Kind.BIKE]): shares that add up, a character each (the
##      mopeds' top speeds, the sport bike the quickest pull and pace), paints none of the reserved
##      ones; the meshes (riding, bike alone, the rider's four poses) small and the same family;
##   2. the car's answer (collide_rules.gd `bike_keep`, `bike_nudge`): light, never more speed out
##      than in, harder hits cost more;
##   3. real traffic with bikes in the band: they come, keep under their top speed, and never get
##      a body (the car would stop dead on one);
##   4. the hit (Astra review 20 Dec, A04-A09): the car's own box from behind at speed throws the
##      rider (the bike leaves the lanes, `bike_hit` with the light answer, the cost once a step);
##      a bike crossing a corner between two 30 fps samples is caught by the sweep; riding
##      alongside, a separating overlap, a bike 2.5 m above, one deep in a tunnel or a ghost car
##      (collider off) throw nobody; bikes give way to sirens; a skuter spawned on a fast road starts
##      under its top speed;
##   5. the throw: the rider goes up over the car's line, tumbles, lands by his lowest point (a
##      helmet or a boot never under the road), slides, lies, gets up (his line, once) and is gone by
##      LIFE; the bike ends on its side; on a slope each stays on the road under it; a wall in his
##      way stops both short of it;
##   6. the words: "bike_rider" lines for every bike, Polish with English, bubble-sized.
## Prints "check_bike_riders: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_bike_riders.gd [-- --verbose]

const Traffic := preload("res://scripts/traffic.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Models := preload("res://scripts/models.gd")
const BikeRiders := preload("res://scripts/bike_riders.gd")
const CollideRules := preload("res://scripts/collide_rules.gd")
const MotoModels := preload("res://scripts/moto_models.gd")
const Fakes := preload("res://tools/fakes.gd")

## Książęca at Kruczkowskiego (check_traffic_bodies' busy stand).
const AT := Vector2(419.0, 427.0)
## Reserved paints (art bible): the player's red and orange, the jobs' orange, the police blue.
const RESERVED := ["#e8322a", "#d62828", "#ff6a00", "#ff8a1f", "#1f5fd1", "#2f6fb5"]
const MAX_TRIS := 480
const BUBBLE_MAX := 75

## A road falling 1 m in 10 along -x (map_builder.gd `drive_height`), for the throw on a slope.
class SlopeMap extends Fakes.FlatMap:
	func drive_height(x: float, _z: float, _near_y: float) -> float:
		return x * 0.1

	func in_water(_x: float, _z: float, _y: float) -> bool:
		return false


var problems: Array[String] = []
var verbose := false
var _hits: Array = []
var _ups: Array = []
## The throw matrix's line for the OK print.
var _matrix := ""
var _wreck_racers := ""


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	await process_frame
	_check_table()
	_check_answer()
	_check_words()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 90.0
	root.add_child(cam)
	var focus := Vector3(AT.x, 0.0, AT.y)
	cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 80.0, 60.0)).looking_at(focus, Vector3.UP)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, {})
	traffic.bikes.set_process(false)
	traffic.bike_share = 1.0
	traffic.player_on_road = true
	traffic.player_pos = focus + Vector3(0.0, 0.0, 300.0)
	traffic.player_vel = Vector3.ZERO
	traffic.bike_hit.connect(func(at: Vector3, closing: float, keep: float, nudge: Vector3) -> void: _hits.append([at, closing, keep, nudge]))
	traffic.bikes.rider_up.connect(func(at: Vector3, shape: int) -> void: _ups.append([at, shape]))
	var shapes := {}
	var most := 0
	var over := 0
	var bodied := 0
	for f in 60 * 30:
		traffic.call("_process", 1.0 / 60.0)
		traffic.call("_bodies_step", 1.0 / 60.0)
		var n := 0
		for d in traffic.drivers():
			if d.kind != Traffic.Kind.BIKE:
				continue
			n += 1
			shapes[d.shape] = true
			if d.bike_top > 0.0 and d.v > d.bike_top + 0.3:
				over += 1
		most = maxi(most, n)
		for k in Traffic.BODIES:
			var bd = traffic._body_driver[k]
			if bd != null and bd.kind == Traffic.Kind.BIKE:
				bodied += 1
	_expect(most >= 4, "3: only %d bikes at once with every town car a bike" % most)
	_expect(shapes.size() >= 3, "3: only %d of the four bikes came in 30 s" % shapes.size())
	_expect(over == 0, "3: a moped went over its top speed %d frames" % over)
	# Bodies: the player's car among them (the band sits round the view, the bodies round the car).
	traffic.player_pos = focus
	for f in 60 * 5:
		traffic.call("_process", 1.0 / 60.0)
		traffic.call("_bodies_step", 1.0 / 60.0)
		for k in Traffic.BODIES:
			var bd = traffic._body_driver[k]
			if bd != null and bd.kind == Traffic.Kind.BIKE:
				bodied += 1
	_expect(bodied == 0, "3: a bike got a body %d times (the car would stop dead on it)" % bodied)
	_check_hit(traffic)
	_check_throw(traffic)
	_check_throw_matrix(traffic)
	_check_rest(traffic)
	_check_wreck(traffic)
	_check_wreck_racers(traffic)
	_check_run(traffic)
	await _check_wall(traffic)
	if problems.is_empty():
		print("check_bike_riders: OK (%d bikes at once, %d kinds, hit kept %.2f, throws %d; matrix %s; wreck %s)" % [most, shapes.size(),
				float(_hits[0][2]) if not _hits.is_empty() else 0.0, traffic.bikes.thrown, _matrix, _wreck_racers])
		quit(0)
	else:
		for p in problems:
			print("check_bike_riders: ", p)
		quit(1)


func _check_table() -> void:
	var looks: Array = Models.TRAFFIC[Traffic.Kind.BIKE]
	_expect(looks.size() == 4, "1: %d bike shapes, not 4" % looks.size())
	var share := 0.0
	for look: Dictionary in looks:
		share += float(look["share"])
		for p: String in look["paint"]:
			_expect(not RESERVED.has(p.to_lower()), "1: %s paints a reserved colour %s" % [look["name"], p])
		_expect(look["size"].x < 1.0 and look["size"].z < 2.6, "1: %s is not bike-sized" % look["name"])
	_expect(absf(share - 1.0) < 0.001, "1: the bikes' shares add up to %.2f" % share)
	var skuter: Dictionary = looks[BikeRiders.SKUTER]
	var scigacz: Dictionary = looks[BikeRiders.SCIGACZ]
	_expect(float(skuter["top"]) > 0.0 and float(skuter["top"]) <= 50.0, "1: the skuter is not a 50 cc moped")
	_expect(float(looks[BikeRiders.DOSTAWA]["top"]) > 0.0, "1: the delivery moped has no top speed")
	for look: Dictionary in looks:
		if look != scigacz:
			_expect(float(scigacz["pull"]) > float(look["pull"]), "1: the sport bike pulls no harder than the %s" % look["name"])
			_expect((scigacz["pace"] as Vector2).x > (look["pace"] as Vector2).y, "1: the sport bike is no quicker than the %s" % look["name"])
	# Every part of each bike inside its traffic size (width, length) and the riding family under 440.
	var all_shapes := BikeRiders.shapes()
	for k in all_shapes.size():
		var size: Vector3 = looks[k]["size"]
		for name: String in all_shapes[k]:
			var b: Array = all_shapes[k][name]
			var far := (b[0] as Vector3).abs() + (b[1] as Vector3) * 0.5
			_expect(far.x <= size.x * 0.5 + 0.01 and far.z <= size.z * 0.5 + 0.01 and far.y <= size.y + 0.01,
					"1: %s's %s sticks out of its %s size" % [looks[k]["name"], name, size])
	var riding_tris := BikeRiders.bike_mesh().surface_get_array_index_len(0) / 3
	_expect(riding_tris <= 440, "1: the riding bikes have %d triangles (most 440)" % riding_tris)
	for m: ArrayMesh in [BikeRiders.bike_mesh(), BikeRiders.bike_mesh(false), BikeRiders.rider_mesh()]:
		var tris := m.surface_get_array_index_len(0) / 3 if m.get_surface_count() == 1 else -1
		_expect(tris > 0 and tris <= MAX_TRIS, "1: a bike mesh has %d triangles (most %d)" % [tris, MAX_TRIS])


func _check_answer() -> void:
	var last := 1.0
	for v in [0.0, 2.5, 5.0, 10.0, 15.0, 25.0, 40.0]:
		var k := CollideRules.bike_keep(v)
		_expect(k <= 1.0 and k >= CollideRules.BIKE_KEEP_LEAST, "2: the car keeps %.2f at %.0f m/s" % [k, v])
		_expect(k <= last, "2: a harder hit keeps more speed (%.0f m/s)" % v)
		last = k
		_expect(CollideRules.bike_nudge(v) <= CollideRules.BIKE_NUDGE, "2: the nudge at %.0f m/s is over BIKE_NUDGE" % v)


func _check_words() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var lines: Array = all.get("bike_rider", [])
	var per := {}
	var free := 0
	for l: Array in lines:
		_expect(l.size() >= 2 and String(l[0]) != "" and String(l[1]) != "", "6: a bike_rider line without Polish and English")
		_expect(String(l[0]).length() <= BUBBLE_MAX and String(l[1]).length() <= BUBBLE_MAX, "6: a bike_rider line is too long: %s" % l[0])
		if l.size() > 2 and l[2] is Dictionary and (l[2] as Dictionary).has("only"):
			per[l[2]["only"]] = int(per.get(l[2]["only"], 0)) + 1
		else:
			free += 1
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var names: Array = (deny["names"] as Array) + (deny["rejected"] as Array)
	for l: Array in lines:
		var text := (String(l[0]) + " " + String(l[1])).to_lower()
		for n: String in names:
			_expect(not (" " + text + " ").contains(" " + n.to_lower() + " "), "6: a bike_rider line names a real brand: %s" % n)
	for tag: String in BikeRiders.TAGS:
		_expect(int(per.get(tag, 0)) >= 2, "6: the %s's rider has %d lines of his own" % [tag, int(per.get(tag, 0))])
	_expect(free >= 2, "6: only %d bike_rider lines for any rider" % free)


## 4: a bike in the lanes, the car's box on it.
func _check_hit(traffic: Traffic) -> void:
	var d: Traffic.Driver = null
	for o in traffic.drivers():
		if o.kind == Traffic.Kind.BIKE and o.v > 1.0 and o.clip > 0.0:
			d = o
			break
	if d == null:
		problems.append("4: no moving bike to hit")
		return
	# Alone: another bike riding close behind would be under the car's box too.
	for o in traffic.drivers().duplicate():
		if o != d and o.pos.distance_to(d.pos) < 15.0:
			traffic.remove(o)
	var bf := Vector3(-sin(d.yaw), 0.0, -cos(d.yaw))
	var far := Vector3(AT.x, 0.0, AT.y + 300.0)
	# Each case: the car's pose last step and now, its speed; whether it throws.
	var cases := [
		["alongside at its own speed", d.pos - bf * 3.0, d.pos - bf * 3.0, bf * d.v],
		["separating: overlapping, the car pulling away ahead", d.pos + bf * 2.5, d.pos + bf * 2.6, bf * (d.v + 6.0)],
		["a gap of 0.3 m behind it", d.pos - bf * (2.0 + d.size.z * 0.5 + 0.3), d.pos - bf * (2.0 + d.size.z * 0.5 + 0.3), bf * (d.v + 12.0)],
	]
	for c: Array in cases:
		_hit_case(traffic, d, c[1], c[2], d.yaw, c[3])
		_expect(d.active, "4: %s threw the rider" % c[0])
		if not d.active:
			return
	# Another level: the car 2.5 m above it (a deck), from behind.
	_hit_case(traffic, d, d.pos - bf * 3.0 + Vector3(0, 2.5, 0), d.pos - bf * 1.5 + Vector3(0, 2.5, 0), d.yaw, bf * (d.v + 12.0))
	_expect(d.active, "4: a car 2.5 m above threw the rider")
	# A ghost car (its collider off).
	traffic.player_hits = false
	_hit_case(traffic, d, d.pos - bf * 3.0, d.pos - bf * 1.5, d.yaw, bf * (d.v + 12.0))
	traffic.player_hits = true
	_expect(d.active, "4: a ghost car threw the rider")
	# Deep in a tunnel (not drawn).
	d.clip = 0.0
	_hit_case(traffic, d, d.pos - bf * 3.0, d.pos - bf * 1.5, d.yaw, bf * (d.v + 12.0))
	_expect(d.active, "4: a bike deep in a tunnel was hit")
	d.clip = 1.0
	# The car from behind at 12 m/s more: thrown, once.
	var before := traffic.bikes.thrown
	# Dressed on purpose, so an all-zero look can't pass: the man in the air is the man who rode.
	var dressed := MotoModels.COAT_BIT | 1024
	d.rider_bits = dressed
	var jacket := d.paint
	_hit_case(traffic, d, d.pos - bf * 3.6, d.pos - bf * 2.9, d.yaw, bf * (d.v + 12.0))
	_expect(traffic.bikes.crashes.any(func(k: BikeRiders.Crash) -> bool: return k.looks == dressed and k.paint == jacket),
			"4: the thrown rider lost his helmet, jacket or bike colour")
	_expect(traffic.bikes.thrown == before + 1, "4: the car's box on a bike at 12 m/s more threw nobody")
	_expect(not d.active, "4: the hit bike stayed in the lanes")
	_expect(_hits.size() == 1, "4: %d bike_hit signals for one hit" % _hits.size())
	if not _hits.is_empty():
		var h: Array = _hits[0]
		_expect(float(h[2]) < 1.0 and float(h[2]) >= CollideRules.BIKE_KEEP_LEAST, "4: the car kept %.2f" % float(h[2]))
		_expect((h[3] as Vector3).length() <= CollideRules.BIKE_NUDGE + 0.01, "4: the nudge is too hard")
	# A crossing at 30 fps (A06): the car north at 30 m/s, a bike east at 15 m/s, placed where the
	# two frames' poses are clear and a pose between them overlaps; the sweep must catch it.
	var e: Traffic.Driver = null
	for o in traffic.drivers():
		if o.kind == Traffic.Kind.BIKE and o.clip > 0.0:
			e = o
			break
	if e != null:
		traffic._frame_dt = 1.0 / 30.0
		e.yaw = -PI * 0.5
		e.v = 15.0
		var spot := _corner_spot(e)
		if spot == Vector3.INF:
			problems.append("4: no corner crossing found for the sweep case")
		else:
			if verbose:
				print("corner spot ", spot, " size ", e.size)
			var thrown := traffic.bikes.thrown
			e.pos = Vector3(spot.x, e.pos.y, spot.z)
			_hit_case(traffic, e, e.pos - spot + Vector3(0, 0, 1.0), e.pos - spot, 0.0, Vector3(0, 0, -30.0))
			_expect(traffic.bikes.thrown == thrown + 1, "4: a 30 fps crossing through the bike's corner was missed")
		traffic._frame_dt = 1.0 / 60.0
	# Sirens: a bike gives way like a town car.
	var dummy := Traffic.Driver.new()
	dummy.kind = Traffic.Kind.BIKE
	_expect(Traffic.gives_way(dummy), "4: a bike does not give way to a siren")
	dummy.kind = Traffic.Kind.POLICE
	_expect(not Traffic.gives_way(dummy), "4: a police car gives way to a siren")
	traffic.player_pos = far
	traffic.player_vel = Vector3.ZERO
	traffic.call("_bike_hits")


## A bike position (relative to the car at the origin, heading -z, that moved from z +1) where the
## frame's two poses are clear and one between them overlaps.
func _corner_spot(e) -> Vector3:
	var bf := Vector2(1.0, 0.0)
	for xi in range(-40, 41):
		for zi in range(-60, 61):
			var b := Vector2(xi * 0.05, zi * 0.05)
			var clear_now := not Traffic._sat(Vector2(0, -1), Traffic.CAR_BOX.z, Traffic.CAR_BOX.x, bf, e.size.z, e.size.x, b, 0.0)
			var b0 := b - Vector2(0.5, 0.0)
			var clear_was := not Traffic._sat(Vector2(0, -1), Traffic.CAR_BOX.z, Traffic.CAR_BOX.x, bf, e.size.z, e.size.x, b0 - Vector2(0, 1.0), 0.0)
			var mid := b - Vector2(0.25, 0.0) - Vector2(0, 0.5)
			if clear_now and clear_was and Traffic._sat(Vector2(0, -1), Traffic.CAR_BOX.z, Traffic.CAR_BOX.x, bf, e.size.z, e.size.x, mid, 0.0):
				return Vector3(b.x, 0.0, b.y)
	return Vector3.INF


## One physics step of the hit: the car was at `was`, is at `now` heading `yaw` going `vel`.
func _hit_case(traffic: Traffic, _d, was: Vector3, now: Vector3, yaw: float, vel: Vector3) -> void:
	traffic._hit_prev_pos = was
	traffic._hit_prev_yaw = yaw
	traffic.player_pos = now
	traffic.player_yaw = yaw
	traffic.player_vel = vel
	traffic.call("_bike_hits")


## The lowest corner of the rider's boxes as drawn (every corner turned: not low_reach's own sum).
static func lowest_corner(c: BikeRiders.Crash) -> float:
	var low := INF
	for b: Array in BikeRiders.POSES[c.pose]:
		var centre: Vector3 = b[0]
		var h: Vector3 = (b[1] as Vector3) * 0.5
		for k in 8:
			var corner := centre + Vector3(h.x if k & 1 else -h.x, h.y if k & 2 else -h.y, h.z if k & 4 else -h.z)
			low = minf(low, (c.r_basis * corner).y + c.rp.y)
	return low


## 5: every kind at closing speeds 2.5-40 m/s from either side and at 30, 60 and 120 steps a second
## (and an uneven one): one rise each, never a corner under the road, a tumble lands on the back
## (chest up, not the helmet first), at most one bounce, all over and finite.
func _check_throw_matrix(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	bikes.rays = false
	var cases := 0
	var worst := INF
	for shape in BikeRiders.TAGS.size():
		for closing: float in [2.5, 5.0, 12.0, 20.0, 40.0]:
			for rate: float in [30.0, 60.0, 120.0, 0.0]:
				for c0 in bikes.crashes:
					c0.on = false
				_ups.clear()
				var side := 1.0 if (cases % 2) == 0 else -1.0
				var at := Vector3(0.0, 1.0, 0.0)
				bikes.throw(shape, Color.WHITE, at, 0.0, Vector3(0, 0, -8), Vector3(side * 0.3 * closing, 0, -8.0 - closing), at + Vector3(side * 1.2, 0, 2.5), closing)
				var c: BikeRiders.Crash = null
				for k in bikes.crashes:
					if k.on:
						c = k
				var t := 0.0
				var f := 0
				var bounces := 0
				var was_bounced := false
				var first_touch := true
				var label := "%s at %.1f m/s, %s Hz" % [BikeRiders.TAGS[shape], closing, str(rate) if rate > 0.0 else "uneven"]
				while c.on and t < BikeRiders.LIFE + 1.0:
					var dt: float = 1.0 / rate if rate > 0.0 else [1.0 / 60.0, 1.0 / 24.0, 1.0 / 90.0][f % 3]
					bikes.step(dt)
					t += dt
					f += 1
					if not (c.rp.is_finite() and c.r_basis.is_finite()):
						problems.append("5: %s: the rider went non-finite" % label)
						break
					if c.r_still < 0.0:
						worst = minf(worst, lowest_corner(c) - c.ground)
						if lowest_corner(c) < c.ground - 0.02:
							problems.append("5: %s: a corner %.2f m under the road at %.2f s" % [label, c.ground - lowest_corner(c), t])
							break
					if c.bounced and not was_bounced:
						bounces += 1
					was_bounced = c.bounced
					if c.touched and first_touch:
						first_touch = false
						if closing >= BikeRiders.TUMBLE_FROM:
							var chest := (c.r_basis * Vector3.FORWARD).y
							_expect(chest > 0.6, "5: %s: lands chest %.2f up (want on his back)" % [label, chest])
				_expect(_ups.size() == 1, "5: %s: rose %d times" % [label, _ups.size()])
				_expect(bounces <= 1, "5: %s: %d bounces" % [label, bounces])
				_expect(not c.on, "5: %s: still on after %.0f s" % [label, t])
				cases += 1
	_matrix = "%d throws, lowest corner %.2f m over the road" % [cases, worst]


## 5b (release bench 22 Dec): once rider and bike are at rest the pool stops writing its buffers;
## a new throw writes again.
func _check_rest(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	for c0 in bikes.crashes:
		c0.on = false
	bikes.rays = false
	var at := Vector3(0.0, 2.0, 0.0)
	bikes.throw(BikeRiders.SKUTER, Color.WHITE, at, 0.0, Vector3(0, 0, -6), Vector3(0, 0, -12), at + Vector3(0, 0, 2.5), 9.0)
	var c: BikeRiders.Crash = null
	for k in bikes.crashes:
		if k.on:
			c = k
	var t := 0.0
	# At rest: up, his bike still, his run to it over (phase B).
	while c.on and not (BikeRiders.at_rest(c) and c.run == BikeRiders.RUN_OVER) and t < BikeRiders.SEEN_AFTER + 2.0:
		bikes.step(1.0 / 60.0)
		t += 1.0 / 60.0
	_expect(BikeRiders.at_rest(c) and c.run == BikeRiders.RUN_OVER, "5b: rider and bike not at rest %.1f s after a 9 m/s throw" % t)
	bikes.step(1.0 / 60.0)
	var w0 := bikes.writes
	for f in 60:
		bikes.step(1.0 / 60.0)
	_expect(bikes.writes == w0, "5b: %d buffer writes in 1 s with every crash at rest" % (bikes.writes - w0))
	bikes.throw(BikeRiders.CHOPPER, Color.WHITE, at, 0.0, Vector3(0, 0, -6), Vector3(0, 0, -12), at + Vector3(0, 0, 2.5), 9.0)
	bikes.step(1.0 / 60.0)
	_expect(bikes.writes == w0 + 1, "5b: a new throw beside a crash at rest was not written (%d writes)" % (bikes.writes - w0))
	for c0 in bikes.crashes:
		c0.on = false


## 7 (phase B): a bike come to rest on a lane stands in it as a parked, undrawn, bodiless driver
## until its crash is over, then the lane is free again; a car coming up the lane never drives
## through it; one wreck per crash, none left behind.
func _check_wreck(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	bikes.rays = false
	for c0 in bikes.crashes:
		if c0.on and c0.b_down:
			bikes.bike_cleared.emit(bikes.crashes.find(c0))
		c0.on = false
		c0.b_down = false
	_expect(traffic.wreck_count() == 0, "7: %d wrecks left from earlier throws" % traffic.wreck_count())
	var hit := traffic.graph.snap(AT, 40.0)
	if hit.is_empty():
		problems.append("7: no lane near the test spot")
		return
	var e: int = hit[0]
	var lane: int = hit[1]
	var s: float = hit[2]
	var q := traffic.graph.point_at(e, s, traffic.graph.lane_offset(e, lane))
	var y: float = traffic.map.call("drive_height", q.x, q.y, 0.0) if traffic.map != null and traffic.map.has_method("drive_height") else 0.0
	var at := Vector3(q.x, y, q.y)
	var dir := traffic.graph.direction(e, s)
	var yaw := atan2(-dir.x, -dir.y)
	# A slow knock: the bike barely moves, so it rests in the lane it rode in.
	bikes.throw(BikeRiders.SKUTER, Color.WHITE, at, yaw, Vector3.ZERO, Vector3(dir.x, 0, dir.y) * 0.5, at - Vector3(dir.x, 0, dir.y) * 2.0, 2.6)
	var c: BikeRiders.Crash = null
	for k in bikes.crashes:
		if k.on:
			c = k
	var t := 0.0
	while t < 3.0 and not c.b_down:
		bikes.step(1.0 / 60.0)
		t += 1.0 / 60.0
	_expect(c.b_down, "7: the bike never came to rest")
	_expect(traffic.wreck_count() == 1, "7: %d wrecks for one bike at rest" % traffic.wreck_count())
	var w: Traffic.Driver = traffic._wrecks.values()[0] if traffic.wreck_count() > 0 else null
	if w != null:
		_expect(w.parked and w.reg >= 0 and w.slot < 0 and w.kind == Traffic.Kind.BIKE, "7: the wreck is not a parked, slotless bike in a lane")
		_expect(not traffic.lane_free(w.edge, w.lane, w.s - 0.5, w.s + 0.5, 0.0), "7: the wreck's lane reads free")
	var ws := traffic.graph.project(e, Vector2(c.bp.x, c.bp.z))
	var car := traffic.add_car(e, lane, maxf(ws - 20.0, 1.0), 0, Color.WHITE)
	var through := 0
	# No stop line on the test edge, so only the wreck can stop the car (a crossing light sits there).
	var stops: PackedFloat32Array = traffic.graph.e_stops[e]
	traffic.graph.e_stops[e] = PackedFloat32Array()
	if car != null:
		car.persistent = true
		car.v = 10.0
		for f in 60 * 4:
			traffic.call("_process", 1.0 / 60.0)
			bikes.step(1.0 / 60.0)
			t += 1.0 / 60.0
			if car.active and car.edge == e and car.lane == lane and not car.in_conn and car.ls > ws - 1.5:
				through += 1
		car.persistent = false
		traffic.remove(car)
	traffic.graph.e_stops[e] = stops
	_expect(car != null, "7: no car to drive up to the wreck")
	_expect(through == 0, "7: a car drove into the lying bike %d frames" % through)
	while c.on and t < BikeRiders.LIFE + 1.0:
		bikes.step(1.0 / 60.0)
		t += 1.0 / 60.0
	_expect(traffic.wreck_count() == 0, "7: the wreck stayed after its crash")
	_expect(w == null or (not w.active and w.reg < 0), "7: the cleared wreck still holds its lane")


## 7b (audit 22 Dec): a rival in racer mode and a police car on a chase, each coming up the lane of
## a fresh wreck, get past it while it lies there (they go round it, as round any parked car) rather
## than queueing for the crash's 14 s; how long each took is in the status line.
func _check_wreck_racers(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	bikes.rays = false
	var hit := traffic.graph.snap(AT, 40.0)
	if hit.is_empty():
		return
	var e: int = hit[0]
	var lane: int = hit[1]
	var s: float = hit[2]
	var q := traffic.graph.point_at(e, s, traffic.graph.lane_offset(e, lane))
	var y: float = traffic.map.call("drive_height", q.x, q.y, 0.0) if traffic.map != null and traffic.map.has_method("drive_height") else 0.0
	var at := Vector3(q.x, y, q.y)
	var dir := traffic.graph.direction(e, s)
	var yaw := atan2(-dir.x, -dir.y)
	var stops: PackedFloat32Array = traffic.graph.e_stops[e]
	traffic.graph.e_stops[e] = PackedFloat32Array()
	var notes: Array[String] = []
	for who in ["rival", "police"]:
		for c0 in bikes.crashes:
			if c0.on and c0.b_down:
				bikes.bike_cleared.emit(bikes.crashes.find(c0))
			c0.on = false
			c0.b_down = false
		bikes.throw(BikeRiders.SKUTER, Color.WHITE, at, yaw, Vector3.ZERO, Vector3(dir.x, 0, dir.y) * 0.5, at - Vector3(dir.x, 0, dir.y) * 2.0, 2.6)
		var c: BikeRiders.Crash = null
		for k in bikes.crashes:
			if k.on:
				c = k
		var t := 0.0
		while t < 3.0 and not c.b_down:
			bikes.step(1.0 / 60.0)
			t += 1.0 / 60.0
		# Where the bike comes to rest is physics; the rule under test starts once a wreck holds
		# the lane, so pin this crash's wreck on the lane point (the runner's bike can land past
		# WRECK_SNAP, CI 22 Dec, and then nothing blocks at all).
		var id := bikes.crashes.find(c)
		traffic.call("_on_bike_down", id, at, yaw)
		var w: Traffic.Driver = traffic._wrecks.get(id)
		if w == null:
			problems.append("7b: the %s's wreck holds no lane (%d free drivers)" % [who, traffic._free.size()])
			continue
		var ws := w.ls
		var d: Traffic.Driver = traffic.add_crazy(e, lane, maxf(ws - 20.0, 1.0), 1) if who == "rival" else traffic.add_police(e, lane, maxf(ws - 20.0, 1.0))
		if d == null:
			problems.append("7b: no %s to drive up to the wreck" % who)
			continue
		d.persistent = true
		# The street is theirs: a queue that happens to stand there would hold them up, not the wreck.
		for o in traffic.drivers().duplicate():
			if o != d and o != w and o.edge == e:
				traffic.remove(o)
		if who == "police":
			d.chase = true
		d.v = 10.0
		var past := -1.0
		var gave := -1.0
		var met := 0.0
		var t0 := t
		while c.on and c.b_down and t - t0 < 10.0:
			traffic.call("_process", 1.0 / 60.0)
			bikes.step(1.0 / 60.0)
			t += 1.0 / 60.0
			# After the frame: still in the wreck's lane, behind it within WRECK_GIVE m, and the wreck
			# still holds the lane (a racer may also have pulled into the next lane to overtake, CI
			# 22 Dec, which needs no give-way).
			if w.reg >= 0 and traffic._lane_cars[w.reg].has(d) and d.ls < w.ls and w.ls - d.ls < Traffic.WRECK_GIVE:
				met += 1.0 / 60.0
			if gave < 0.0 and w.reg < 0:
				gave = t - t0
			if d.edge != e or (not d.in_conn and d.ls > ws + 2.0):
				past = t - t0
				break
		d.persistent = false
		traffic.remove(d)
		# The rule: the wreck leaves the lane as soon as the racer or chaser is within WRECK_GIVE m.
		_expect(met < 0.5, "7b: the wreck held its lane for %.1f s with a %s behind it in it (%.0f m)" % [met, who, ws - (d.ls if d.edge == e else 0.0)])
		# A rival in racer mode drives on by itself; a chaser goes where the chase takes it (the
		# player), so only its lane matters there and how long it took is noted, not asserted.
		if who == "rival":
			_expect(past >= 0.0, "7b: a rival waited behind the lying bike for %.0f s" % (t - t0))
		notes.append("%s %s" % [who, "past in %.1f s" % past if past >= 0.0 else "not past in %.1f s (it chased elsewhere)" % (t - t0)])
	traffic.graph.e_stops[e] = stops
	for c0 in bikes.crashes:
		if c0.on and c0.b_down:
			bikes.bike_cleared.emit(bikes.crashes.find(c0))
		c0.on = false
		c0.b_down = false
	_wreck_racers = ", ".join(notes)


## 8 (phase B): up again, the rider runs back to his lying bike: only once it lies still, at most
## RUN_MOST m, never closer than RUN_STOP, never under the road; with the way blocked he stays where
## he stood. Traffic's answer: the player or a moving car across the line blocks it, open road not.
func _check_run(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	bikes.rays = false
	var real := bikes.way_clear
	_expect(real.is_valid(), "8: traffic gave the bikes no way_clear")
	for clear in [true, false]:
		for c0 in bikes.crashes:
			if c0.on and c0.b_down:
				bikes.bike_cleared.emit(bikes.crashes.find(c0))
			c0.on = false
			c0.b_down = false
		bikes.way_clear = func(_a: Vector3, _b: Vector3) -> bool: return clear
		var ran0 := bikes.ran
		var at := Vector3(0.0, 2.0, 0.0)
		bikes.throw(BikeRiders.DOSTAWA, Color.WHITE, at, 0.0, Vector3(0, 0, -6), Vector3(0, 0, -14), at + Vector3(0, 0, 2.5), 10.0)
		var c: BikeRiders.Crash = null
		for k in bikes.crashes:
			if k.on:
				c = k
		var stood := Vector3.INF
		var start := 0.0
		var far := 0.0
		var low := INF
		var t := 0.0
		var ran_early := false
		while c.on and t < BikeRiders.LIFE + 1.0:
			bikes.step(1.0 / 60.0)
			t += 1.0 / 60.0
			if c.pose == BikeRiders.POSE_UP and stood == Vector3.INF:
				stood = c.rp
				start = Vector2(c.bp.x - c.rp.x, c.bp.z - c.rp.z).length()
			if stood != Vector3.INF:
				far = maxf(far, Vector2(c.rp.x - stood.x, c.rp.z - stood.z).length())
				low = minf(low, lowest_corner(c) - c.ground)
				if c.run == BikeRiders.RUN_GO and not c.b_down:
					ran_early = true
			if c.run == BikeRiders.RUN_OVER:
				break
		var label := "way %s" % ("clear" if clear else "blocked")
		_expect(stood != Vector3.INF, "8: %s: the rider never stood up" % label)
		_expect(not ran_early, "8: %s: he ran before his bike lay still" % label)
		_expect(low >= -0.02, "8: %s: a corner %.2f m under the road while up" % [label, -low])
		var end := Vector2(c.bp.x - c.rp.x, c.bp.z - c.rp.z).length()
		if clear:
			_expect(bikes.ran == ran0 + 1, "8: way clear: he never ran (%.1f m from his bike)" % start)
			_expect(far <= BikeRiders.RUN_MOST + 0.01, "8: way clear: he ran %.2f m (most %.1f)" % [far, BikeRiders.RUN_MOST])
			_expect(end >= BikeRiders.RUN_STOP - 0.01, "8: way clear: he ended %.2f m from his bike (stops %.1f short)" % [end, BikeRiders.RUN_STOP])
			_expect(start <= BikeRiders.RUN_STOP or end < start - 0.5, "8: way clear: %.1f m to the bike before, %.1f after" % [start, end])
		else:
			_expect(bikes.ran == ran0, "8: way blocked: he ran anyway")
			_expect(far < 0.01, "8: way blocked: he moved %.2f m" % far)
	bikes.way_clear = real
	for c0 in bikes.crashes:
		if c0.on and c0.b_down:
			bikes.bike_cleared.emit(bikes.crashes.find(c0))
		c0.on = false
		c0.b_down = false
	# Traffic's own answer.
	var keep_pos := traffic.player_pos
	var keep_vel := traffic.player_vel
	var away := Vector3(AT.x + 4000.0, 0.0, AT.y + 4000.0)
	traffic.player_pos = away + Vector3(300, 0, 0)
	traffic.player_vel = Vector3.ZERO
	_expect(traffic.bike_way_clear(away, away + Vector3(3, 0, 0)), "8: an empty road reads blocked")
	traffic.player_pos = away + Vector3(1.5, 0, 0.5)
	_expect(not traffic.bike_way_clear(away, away + Vector3(3, 0, 0)), "8: the player standing on the way reads clear")
	traffic.player_pos = away + Vector3(1.5, 0, 20)
	traffic.player_vel = Vector3(0, 0, -14)
	_expect(not traffic.bike_way_clear(away, away + Vector3(3, 0, 0)), "8: the player driving across the way reads clear")
	traffic.player_pos = keep_pos
	traffic.player_vel = keep_vel
	for d in traffic.drivers():
		if d.active and not d.parked and d.v > 2.0:
			var p := d.pos + Vector3(-sin(d.yaw), 0.0, -cos(d.yaw)) * d.v * 0.5
			_expect(not traffic.bike_way_clear(p + Vector3(-1.5, 0, 0), p + Vector3(1.5, 0, 0)), "8: a car about to cross the way reads clear")
			break


## 5: one throw on open ground, stepped to its end.
func _check_throw(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	for c in bikes.crashes:
		c.on = false
	bikes.rays = false
	_ups.clear()
	var at := Vector3(0.0, 2.0, 0.0)
	bikes.throw(BikeRiders.SCIGACZ, Color.WHITE, at, 0.0, Vector3(0, 0, -8), Vector3(0, 0, -20), at + Vector3(0, 0, 2.5), 12.0)
	var c: BikeRiders.Crash = null
	for k in bikes.crashes:
		if k.on:
			c = k
	if c == null:
		problems.append("5: throw made no crash")
		return
	var top := 0.0
	var landed := -1.0
	var under := 0
	var t := 0.0
	while c.on and t < BikeRiders.LIFE + 1.0:
		bikes.step(1.0 / 60.0)
		t += 1.0 / 60.0
		top = maxf(top, c.rp.y - at.y)
		if c.r_still < 0.0 and c.rp.y - BikeRiders.low_reach(c.r_basis, c.pose) < c.ground - 0.02:
			under += 1
		if landed < 0.0 and c.r_still >= 0.0:
			landed = t
	var flown := Vector2(c.rp.x - at.x, c.rp.z - at.z).length()
	_expect(top >= 1.8, "5: the rider rose only %.1f m" % top)
	_expect(landed > 0.4 and landed < 5.0, "5: the rider came to rest after %.1f s" % landed)
	_expect(flown > 4.0 and flown < 35.0, "5: the rider ended %.1f m away" % flown)
	_expect(under == 0, "5: a part of the tumbling rider was under the road %d frames" % under)
	_expect(_ups.size() == 1, "5: the rider rose %d times" % _ups.size())
	# The plan's reference hit (Astra 20 Dec, 4.1): a top of 2.1-2.7 m, at rest by 2.1 s, 10-19 m on.
	_expect(top >= 2.1 and top <= 2.7, "5: the reference throw's top %.2f m (want 2.1-2.7)" % top)
	_expect(landed <= 2.1, "5: the reference rider at rest only after %.2f s (want 2.1)" % landed)
	_expect(flown >= 10.0 and flown <= 19.0, "5: the reference rider ended %.1f m away (want 10-19)" % flown)
	_expect(absf(absf(c.b_roll) - 1.42) < 0.05, "5: the bike did not end on its side (roll %.2f)" % c.b_roll)
	_expect(not c.on, "5: the crash was still on after %.0f s" % t)
	if verbose:
		print("throw: up %.1f m, rest at %.1f s, %.1f m away" % [top, landed, flown])
	# The same throw down a slope: each ends on the road under it.
	var slope := SlopeMap.new()
	root.add_child(slope)
	bikes.map = slope
	bikes.throw(BikeRiders.CHOPPER, Color.WHITE, Vector3.ZERO, PI * 0.5, Vector3(-8, 0, 0), Vector3(-20, 0, 0), Vector3(2.5, 0, 0), 12.0)
	var s: BikeRiders.Crash = null
	for k in bikes.crashes:
		if k.on:
			s = k
	var off := 0.0
	for f in 60 * 3:
		bikes.step(1.0 / 60.0)
		off = maxf(off, absf(s.bp.y - s.bp.x * 0.1))
	var lie := absf(s.rp.y - BikeRiders.low_reach(s.r_basis, s.pose) - s.rp.x * 0.1)
	_expect(off < 0.05, "5: on a slope the bike left the road by %.2f m" % off)
	_expect(s.r_still < 0.0 or lie < 0.05, "5: on a slope the rider lies %.2f m off the road" % lie)
	bikes.map = null
	slope.queue_free()
	for k in bikes.crashes:
		k.on = false


## 5: a wall 4 m ahead of the flight: the rider never passes it.
func _check_wall(traffic: Traffic) -> void:
	var bikes: BikeRiders = traffic.bikes
	bikes.rays = true
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20.0, 6.0, 0.6)
	shape.shape = box
	wall.add_child(shape)
	wall.collision_layer = 1
	root.add_child(wall)
	wall.global_position = Vector3(50.0, 3.0, -4.0)
	await physics_frame
	await physics_frame
	for c in bikes.crashes:
		c.on = false
	var at := Vector3(50.0, 0.0, 0.0)
	bikes.throw(BikeRiders.SKUTER, Color.WHITE, at, 0.0, Vector3(0, 0, -6), Vector3(0, 0, -18), at + Vector3(0, 0, 2.5), 12.0)
	var c: BikeRiders.Crash = null
	for k in bikes.crashes:
		if k.on:
			c = k
	var crossed := 0
	for f in 60 * 4:
		bikes.step(1.0 / 60.0)
		if c.rp.z < -4.3 or c.bp.z < -4.3:
			crossed += 1
	_expect(crossed == 0, "5: the rider or the bike went through a wall (%d frames)" % crossed)
	wall.queue_free()
