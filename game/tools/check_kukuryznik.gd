extends SceneTree
## F's scooter chaos (2026-11-19, docs/design/kukuryznik.md): the Kukuryźnik riders of
## scripts/city_life.gd and the walkers' leap (scripts/pedestrians.gd), headless, from the committed
## map data (map/centrum.json: the lane graph, the paths, the kebab pois placed as jobs.gd places them)
## and data/dialogue.json; seeded, no clock of its own (every hour is synthetic):
##   1. the rules: riders by the hour, two on one deck a quarter of the time, the gang at one stand in
##      three a night (none by day), the mob's hours and gap, who goes for an overtake; a wheelie keeps
##      its back wheel on the ground;
##   2. the mesh: one surface, with the same split looks at all three detail levels;
##   3. the words: every situation has lines, each Polish with English, a bubble's length, no real
##      brand (data/brand_denylist.json); KEBAB FM's two tags;
##   4. the real city at 17:00 by a stand: the rule's riders near the view, drawn in their own
##      MultiMesh; walkers ahead leap (a shout at most every SHOUT_GAP s); an encounter stops one
##      rider (still, in the wipeout or the phone shape) and lets him go;
##   5. the overtake: the car at 29 km/h with a kerb rider behind it: he speeds past it, says his line,
##      and is back to his speed when it stops;
##   6. the mob at 23:30: a column on one road, still together after 20 s; the gang at a stand with
##      its line for a car rolling by; KEBAB FM's mob line; the step's cost;
##   7. fun drives lane C (F 2026-12-10): the car driving at a Kukuryźnik or a Pędzik bumps him (he
##      wobbles, tips over, lies, gets up, says his "bump" line, rides on), never closer to the car than
##      the clearing, once per BUMP_AGAIN s, nothing for a car passing beside him; walkers on a real
##      pedestrians.gd footway dive clear of a car coming along it and across it (the car's footprint
##      never reaches them), get up and walk back onto the footway; none for a slow car or a car on
##      another level.
##   8. how every rider rides (F 2026-12-26 "they fly about too sharply"): cyclists, couriers and scooters
##      through the real streets for RIDE_S s with no car near, as drawn: none turns faster than TRAIL_TURN
##      (nobody flips round on the spot), speeds up or brakes with a jerk, rides faster than his kind does,
##      or jumps between two frames; some turn round at a path's end; the bus's whole length keeps clear.
## Prints "check_kukuryznik: OK (...)" or the problems (exit 1).
##   9. the new gang by day, both directions, 60 s of smooth riding, independent flights,
##      recovery and a bowling chain. The old bump and night column run with --gangs=off.
##   godot --headless --path game --quit-after 600 --script res://tools/check_kukuryznik.gd -- --nosave

const Chatter := preload("res://scripts/chatter.gd")
const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Notebook := preload("res://scripts/notebook.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Fakes := preload("res://tools/fakes.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const PeopleModels := preload("res://scripts/people_models.gd")
const KerbModels := preload("res://scripts/kerb_models.gd")
const RiderGlide := preload("res://scripts/rider_glide.gd")

## The rider situations and the radio's tags, each with at least this many lines.
const TAGS := ["overtake", "gleba", "mama", "mob", "gang", "near_miss", "bump"]
const RADIO_TAGS := ["kukuryznik", "kukuryznik_mob"]
const NEW_LINES := {"fly_apart": 6, "bowling": 4, "wrong_way": 4}
const MIN_LINES := 2
const BUBBLE_MAX := 75
## Part 8: how long it watches (s), the frame's rate, and how far a rider may move in one frame more than he rides (m).
const RIDE_S := 90.0
const RIDE_FPS := 60.0
const RIDE_SLACK := 0.06

var problems: Array[String] = []
var verbose := false
var now := {"hour": 17.0, "weekday": 3}
var cal := {"live": false, "month": 7, "date": 0, "look": "Day", "rain": false}
var eye := Vector3.ZERO
var veh: Array = [Vector3.INF, 0.0, false, 0.0, 0.0]
var _summary := {}


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _run() -> void:
	await process_frame
	_check_rules()
	_check_mesh()
	_check_words()
	_check_glide_uploads()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var book: Notebook = Notebook.new()
	root.add_child(book)
	if not data is Dictionary or not book.setup(data):
		print("check_kukuryznik: PROBLEM (no map data or places.json)")
		quit(1)
		return
	await _check_city(book, data)
	book.queue_free()
	await process_frame
	_check_dives()
	if problems.is_empty():
		print("check_kukuryznik: %s" % _summary.get("day_gang", "?"))
		print("check_kukuryznik: %s" % _summary.get("flights", "?"))
		print("check_kukuryznik: %s" % _summary.get("corn_cost", "?"))
		print("check_kukuryznik: OK (rules; mesh %s; words %s; city %s; overtake %s; bump %s; ride %s; mob %s; gang %s; radio %s; cost %s; dives %s)" % [
				_summary.get("mesh", "?"), _summary.get("words", "?"), _summary.get("city", "?"), _summary.get("overtake", "?"),
				_summary.get("bump", "?"), _summary.get("ride", "?"), _summary.get("mob", "?"), _summary.get("gang", "?"), _summary.get("radio", "?"),
				_summary.get("cost", "?"), _summary.get("dives", "?")])
		quit(0)
	else:
		print("check_kukuryznik: PROBLEM")
		for p in problems:
			print("  - " + p)
		quit(1)


# 1. ------------------------------------------------------------------------------------------

func _check_rules() -> void:
	_expect(CityLife.scoot_count(10.0) == 1 and CityLife.scoot_count(17.0) == 4 and CityLife.scoot_count(23.0) == 3
			and CityLife.scoot_count(1.0) == 2 and CityLife.scoot_count(4.0) == 0, "riders by the hour")
	_expect(CityLife.scoot_count(17.0, 0.5) == 2, "riders at half the amount")
	_expect(CityLife.scoot_shape(0.1) == CityLife.SC_DUO and CityLife.scoot_shape(0.9) == CityLife.SC_SOLO, "the shape's roll")
	# The gang: one stand in three a night, another set the next day, none by day.
	var on := 0
	for st in 30:
		on += int(CityLife.gang_on(st, 12, 23.5))
		_expect(not CityLife.gang_on(st, 12, 13.0), "a gang at stand %d by day" % st)
		_expect(CityLife.gang_on(st, 12, 23.5) != CityLife.gang_on(st, 13, 23.5) or not CityLife.gang_on(st, 12, 23.5),
				"stand %d has the gang two nights running" % st)
	_expect(on == 10, "the gang at %d of 30 stands (want 10)" % on)
	_expect(CityLife.mob_due(1000.0, 0.0, 23.0) and CityLife.mob_due(1000.0, 0.0, 1.0), "the mob at night")
	_expect(CityLife.mob_due(180.0, 0.0, 11.0) and not CityLife.mob_due(179.9, 0.0, 15.0), "the day gang's 180-second gap")
	_expect(not CityLife.mob_due(1000.0, 0.0, 10.99) and not CityLife.mob_due(1000.0, 0.0, 2.0), "a gang outside its hours")
	_expect(not CityLife.mob_due(1000.0, 0.0, 15.0, false) and not CityLife.mob_due(599.0, 0.0, 23.0, false)
			and CityLife.mob_due(600.0, 0.0, 22.5, false), "the legacy mob's hours and gap")
	_expect(CityLife.wants_overtake(30.0, 0.95, true, 10.0), "an overtake behind a car at 30")
	_expect(not CityLife.wants_overtake(50.0, 0.95, true, 10.0), "an overtake of a car too fast for a calm scooter")
	_expect(not CityLife.wants_overtake(15.0, 0.95, true, 10.0), "an overtake of a slow car")
	_expect(not CityLife.wants_overtake(30.0, -0.9, true, 10.0), "an overtake the other way")
	_expect(not CityLife.wants_overtake(30.0, 0.95, false, 10.0), "an overtake from ahead")
	_expect(not CityLife.wants_overtake(30.0, 0.95, true, 30.0), "an overtake from far behind")
	# A wheelie: the back wheel's contact (0, 0, 0.56) stays at the ground, the front up.
	var buf := PackedFloat32Array()
	buf.resize(16)
	CityLife.put_scoot(buf, 0, Vector3(3, 1, 4), 0.7, Color.WHITE, CityLife.SC_SOLO, true)
	var xf := Transform3D(Basis(Vector3(buf[0], buf[4], buf[8]), Vector3(buf[1], buf[5], buf[9]), Vector3(buf[2], buf[6], buf[10])),
			Vector3(buf[3], buf[7], buf[11]))
	var back := xf * Vector3(0, 0, 0.56)
	var front := xf * Vector3(0, 0, -0.52)
	_expect(absf(back.y - 1.0) < 0.06, "a wheelie's back wheel %.2f m off the ground" % (back.y - 1.0))
	_expect(front.y > 1.25, "a wheelie's front only %.2f m up" % (front.y - 1.0))
	# Lane C: who is bumped, and the roll's course (a small wobble, down on his side, up again).
	var v15 := Vector2(0, -8.3)
	_expect(CityLife.bumped(Vector2(0.4, -3.0), v15, 30.0), "a rider straight ahead of the car not bumped")
	_expect(not CityLife.bumped(Vector2(2.6, -3.0), v15, 30.0), "a rider in the next lane bumped")
	_expect(not CityLife.bumped(Vector2(0.4, 4.0), v15, 30.0), "a rider behind the car bumped")
	_expect(not CityLife.bumped(Vector2(0.4, -3.0), v15 * 0.2, 6.0), "a rider bumped by a crawling car")
	_expect(CityLife.bumped(Vector2(0.4, -3.0), v15, 12.0) and not CityLife.bumped(Vector2(0.4, -3.0), v15, 11.99),
			"the existing sweep must start at 12 km/h")
	var top := 0.0
	var wob := 0.0
	var e := 0.0
	while e < CityLife.BUMP_T + 0.2:
		var r := CityLife.bump_roll(e)
		top = maxf(top, r)
		if e < CityLife.WOBBLE_T:
			wob = maxf(wob, absf(r))
		e += 0.02
	_expect(absf(top - CityLife.BUMP_ROLL) < 0.01 and wob > 0.1 and wob < 0.3, "the bump's roll: top %.2f, wobble %.2f" % [top, wob])
	_expect(CityLife.bump_roll(0.0) == 0.0 and CityLife.bump_roll(CityLife.BUMP_T) == 0.0, "the bump doesn't start and end upright")
	_expect(CityLife.bump_down(CityLife.WOBBLE_T + CityLife.FALL_T + 0.1) and not CityLife.bump_down(0.1), "the bump's time down")
	# A bumped rider tips his head away from the car, whichever side it comes from and whichever way he rides.
	for yaw: float in [0.0, 1.1, -2.4]:
		var fwd := Vector2(-sin(yaw), -cos(yaw))
		for car_side: float in [1.0, -1.0]:
			var right := Vector2(-fwd.y, fwd.x)
			var car2 := right * car_side * 1.2
			var roll := CityLife.bump_roll(CityLife.WOBBLE_T + CityLife.FALL_T + 0.05) * CityLife.roll_away(Vector2.ZERO, car2, fwd)
			var head := (Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll)) * Vector3.UP
			_expect(Vector2(head.x, head.z).dot(car2) < -0.1, "a bumped rider (yaw %.1f) tips towards the car on his %s" % [yaw, "right" if car_side > 0.0 else "left"])
	# The dive (F 20 Dec "they just lie down"): each kind leaves and ends on its feet; the theatrical
	# one leaps (hips and head at least 0.40 m over standing), lands on its seat, springs up; no
	# point of the figure ever under the ground; the alpha shows the right shape, keeps the trousers.
	var shapes := Models.walker_shapes()
	for kind in 4:
		_expect(Pedestrians.dive_sample(0.0, kind)[0] == Pedestrians.POSE_STILL and Pedestrians.dive_sample(Pedestrians.DIVE_ALL - 0.01, kind)[0] == Pedestrians.POSE_STILL,
				"dive kind %d does not start and end standing" % kind)
		var peak := -INF
		var stand := -INF
		for q: Vector3 in shapes[0].pos:
			stand = maxf(stand, q.y)
		var at_e := 0.0
		while at_e < Pedestrians.DIVE_ALL:
			var look: Array = Pedestrians.dive_sample(at_e, kind)
			var x := Pedestrians.dive_place(look, 0.7)
			var low := INF
			for q: Vector3 in shapes[look[0]].pos:
				var w := x * q
				low = minf(low, w.y)
				peak = maxf(peak, w.y - stand)
			_expect(low >= -0.001, "dive kind %d at %.2f s: the figure %.2f m into the ground" % [kind, at_e, -low])
			at_e += 1.0 / 60.0
		if kind == Pedestrians.DiveKind.THEATRICAL:
			_expect(peak >= 0.4, "the theatrical dive's head rises only %.2f m over standing (want 0.40)" % peak)
	_expect(Pedestrians.dive_sample(0.3, Pedestrians.DiveKind.THEATRICAL)[0] == Pedestrians.POSE_LEAP
			and Pedestrians.dive_sample(0.7, Pedestrians.DiveKind.THEATRICAL)[0] == Pedestrians.POSE_CATCH, "the theatrical dive: leap, then catch")
	_expect(Pedestrians.dive_kind(3, 9, true) == Pedestrians.DiveKind.CAREFUL, "a walker with an umbrella sits down in a dive")
	var kinds := {}
	for slot in 40:
		kinds[Pedestrians.dive_kind(slot, slot % 7, false)] = true
	_expect(kinds.size() == 4, "only %d dive kinds among 40 walkers" % kinds.size())
	for tr: float in [0.0, 0.2, 0.49, 0.5, 0.7, 0.99]:
		for shape in 4:
			var a := Pedestrians.pose_alpha(tr, shape)
			var picked := int(a - floorf((a + 0.5) / 4.0) * 4.0 + 0.5)  # actor.gdshader's family pick
			_expect(picked == shape and a >= 2.0 and absf(fposmod(a, 1.0) - tr) < 0.0001 and absf(Pedestrians.walk_alpha(a) - tr) < 0.0001,
					"pose_alpha(%.2f, %d) = %.3f: shape %d, trousers %.3f" % [tr, shape, a, picked, fposmod(a, 1.0)])
		var own := int(tr - floorf((tr + 0.5) / 4.0) * 4.0 + 0.5)
		_expect(own <= 1, "a walking walker (alpha %.2f) shows dive shape %d" % [tr, own])
	# A walker's look (F 2026-12-22, the alpha's 16s) survives his dive and his walk back, and the
	# shader's family pick and leg-swing test (alpha mod 16 < 2) still see his own alpha under it.
	for look: int in [0, 1, 18, 31, 1023]:
		for tr: float in [0.0, 0.49, 0.5, 0.99]:
			var walking: float = tr + 16.0 * look
			var dived := Pedestrians.pose_alpha(walking, 2)
			var picked := int(dived + 0.5) & 3
			_expect(int(dived / 16.0) == look and picked == 2 and fposmod(dived, 16.0) >= 2.0
					and absf(Pedestrians.walk_alpha(dived) - walking) < 0.0001 and fposmod(walking, 16.0) < 2.0,
					"look %d trousers %.2f: dive alpha %.3f, back %.3f" % [look, tr, dived, Pedestrians.walk_alpha(dived)])
	# Looks: every bit drawn by some people and not all, from the key alone.
	var seen: Array[int] = []
	seen.resize(Models.LOOKS)
	for key in 1000:
		var lk := Models.person_look(key)
		_expect(Models.person_look(key) == lk and lk < 1 << Models.LOOKS, "person_look(%d) is over its bits" % key)
		for bit in Models.LOOKS:
			seen[bit] += (lk >> bit) & 1
	for bit in Models.LOOKS:
		_expect(seen[bit] > 30 and seen[bit] < 700, "look bit %d on %d of 1000 people" % [bit, seen[bit]])
	# The figure's look rows are marked for the shader (20 + bit, the hanging forearm 40 + phone).
	var marks := {}
	for u: Vector2 in shapes[0].uv:
		if u.y > 19.5:
			marks[int(u.y + 0.5)] = true
	_expect(marks.size() == 6 and marks.has(int(Models.NOT_LOOK) + Models.LOOK_PHONE), "look marks on the figure: %s" % [marks.keys()])
	# The walking pose and the standing crowd figure have the same bounds.
	_expect(Models.walker_family().get_aabb().is_equal_approx(Models.person_mesh().get_aabb()), "walker_family's walking figure differs from person_mesh")
	CityLife.put_scoot(buf, 0, Vector3(3, 1, 4), 0.7, Color.WHITE, CityLife.SC_DUO, false)
	_expect(absf(buf[7] - 1.0) < 0.001 and absf(buf[15] - CityLife.SC_DUO) < 0.001, "an upright one's height and shape")


# 2. ------------------------------------------------------------------------------------------

func _check_mesh() -> void:
	var mesh := CityLife.kukuryznik_mesh()
	var tris := 0
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		tris += idx.size() / 3 if not idx.is_empty() else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	_expect(mesh.get_surface_count() == 1, "the mesh has %d surfaces (want 1: one draw call)" % mesh.get_surface_count())
	_expect(tris > 0 and tris <= 360, "the box Kukuryźnik has %d triangles (want ≤ 360)" % tris)
	var lite: Array = PeopleModels.corn_shapes(true)
	var detailed: Array = PeopleModels.corn_shapes(false)
	for shapes: Array in [lite, detailed]:
		_expect(shapes.size() == 4, "the corn detail family needs four poses")
		var tags := {}
		for uv: Vector2 in shapes[0].uv:
			tags[int(uv.y)] = true
		for tag: int in [40 + CityLife.CORN_NO_BIKE, 40 + CityLife.CORN_NO_RIDER, 20 + CityLife.CORN_CRASH]:
			_expect(tags.has(tag), "the corn detail family is missing look tag %d" % tag)
	_summary["mesh"] = "%d/%d/%d triangles (box/lite/detail), one surface" % [tris, lite[0].pos.size() / 3, detailed[0].pos.size() / 3]


# 3. ------------------------------------------------------------------------------------------

func _check_words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var names: Array = (deny.get("names", []) as Array) + (deny.get("rejected", []) as Array)
	var by := {}
	var all: Array = []
	for l: Array in d.get("kukuryznik", []):
		var only := str((l[2] as Dictionary).get("only", "")) if l.size() > 2 and l[2] is Dictionary else ""
		by[only] = int(by.get(only, 0)) + 1
		if only in NEW_LINES or only == "mama":
			_expect(str(l[0]).length() < 60 and str(l[1]).length() < 60, "a new line is too long: %s" % l[0])
		all.append(l)
	for tag: String in NEW_LINES:
		_expect(by.get(tag, 0) == NEW_LINES[tag], "%s needs %d lines" % [tag, NEW_LINES[tag]])
	for tag: String in TAGS:
		_expect(int(by.get(tag, 0)) >= MIN_LINES, "kukuryznik %s: %d lines (want %d)" % [tag, int(by.get(tag, 0)), MIN_LINES])
	var walkers: Array = d.get("kukuryznik_walker", [])
	var plain := 0
	for l: Array in walkers:
		all.append(l)
		plain += int(l.size() < 3)
	_expect(plain >= 5, "kukuryznik_walker: %d lines for any street (want 5)" % plain)
	var radio := {}
	for l: Array in d.get("radio_host", []):
		if l.size() > 2 and l[2] is Dictionary and str((l[2] as Dictionary).get("only", "")) in RADIO_TAGS:
			var tg := str((l[2] as Dictionary)["only"])
			radio[tg] = int(radio.get(tg, 0)) + 1
			_check_line(l, names, 140)
			_adult_words(l)
	for tg: String in RADIO_TAGS:
		_expect(int(radio.get(tg, 0)) >= MIN_LINES, "radio_host %s: %d lines (want %d)" % [tg, int(radio.get(tg, 0)), MIN_LINES])
	for l: Array in all:
		_check_line(l, names, BUBBLE_MAX)
		_adult_words(l)
	var pbump := 0
	for l: Array in d.get("pedzik", []):
		if l.size() > 2 and l[2] is Dictionary and str((l[2] as Dictionary).get("only", "")) == "bump":
			pbump += 1
			_check_line(l, names, BUBBLE_MAX)
	_expect(pbump >= MIN_LINES, "pedzik bump: %d lines (want %d)" % [pbump, MIN_LINES])
	var dive: Array = d.get("walker_dive", [])
	_expect(dive.size() >= 5, "walker_dive: %d lines (want 5)" % dive.size())
	for l: Array in dive:
		_check_line(l, names, BUBBLE_MAX)
	_summary["words"] = "%d rider, %d walker, %d radio lines" % [(d.get("kukuryznik", []) as Array).size(), walkers.size(),
			int(radio.get("kukuryznik", 0)) + int(radio.get("kukuryznik_mob", 0))]


func _check_line(l: Array, names: Array, most: int) -> void:
	_expect(l.size() >= 2 and str(l[0]) != "" and str(l[1]) != "" and str(l[0]) != str(l[1]), "a line without its English: %s" % [l])
	_expect(str(l[0]).length() <= most, "%d characters: %s" % [str(l[0]).length(), l[0]])
	for side in 2:
		var low := " " + str(l[side]).to_lower() + " "
		for n: String in names:
			var rx := RegEx.create_from_string("(^|[^\\p{L}])" + n + "($|[^\\p{L}])")
			_expect(rx.search(low) == null, "a real name (%s) in: %s" % [n, l[side]])


func _adult_words(l: Array) -> void:
	var child := RegEx.create_from_string("(?i)(^|[^\\p{L}])(mam[oaę]|tat[oaę]|rodzic\\p{L}*|szko\\p{L}*|bibliotek\\p{L}*|młody|nastolat\\p{L}*|mum|mom|dad|parent[s]?|school|library|kid[s]?|teenager[s]?)([^\\p{L}]|$)")
	for j in 2:
		_expect(child.search(str(l[j])) == null, "a child's line: %s" % l[j])


# 4.-6. ----------------------------------------------------------------------------------------

func _check_city(nb: Notebook, data: Dictionary) -> void:
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var graph := LaneGraph.new(data["graph"], map)
	var world := Node3D.new()
	root.add_child(world)
	var jobs: Jobs = Jobs.new()
	jobs.graph = graph
	jobs.map = map
	for p: Dictionary in data.get("pois", []):
		if str(p["k"]) == "kebab":
			jobs.call("_add_stand", p, null, world)
	var stands: Array = jobs.stand_frames()
	var dlg := Fakes.Dialogue.new()
	dlg.say_words = ["…", "…"]
	root.add_child(dlg)
	var walkers := Fakes.Walkers.new()
	root.add_child(walkers)
	var radio := Fakes.Radio.new()
	root.add_child(radio)
	var life := CityLife.new()
	var flags := CityLife.DevFlags.new()
	var game: Node = load("res://scripts/main.gd").new()
	flags.m = game
	flags.parse_with(PackedStringArray(["--gangs=off", "--gang-now=toward"]))
	game.free()
	life.use_flags(flags)
	_expect(not life._gangs_on and life._gang_now.is_empty(), "the off switch must also turn off the forced gang")
	life.dialogue = dlg
	life.walkers = walkers
	life.radio = radio
	life.graph = graph
	life.stands = stands
	life.clock = func() -> Dictionary: return now
	life.calendar = func() -> Dictionary: return cal
	life.focus = func() -> Vector3: return eye
	life.vehicle = func() -> Array: return veh
	life.trend_day_flag = 3
	root.add_child(life)
	life.set_process(false)
	life.setup(nb.places, data, 7311)
	var waited := 0
	while life.get("_index_task") >= 0 and waited < 6000:
		if WorkerThreadPool.is_task_completed(life.get("_index_task")):
			break
		await process_frame
		waited += 1
	life._process(0.001)
	_expect(bool(life.get("_ready")), "the index never finished")
	# 4. 17:00 by a stand with room: the rule's riders near the view, drawn.
	var si := 0
	while si < stands.size() - 1 and (life.call("_gang_spots_of", si) as Array).size() < 2:
		si += 1
	var st: Vector3 = stands[si][0]
	eye = st
	now = {"hour": 17.0, "weekday": 3}
	life.set("_enc_t", 1000.0)
	for k in 30:
		life.tick(0.5)
	var scoots: Array = life.get("_scoots")
	_expect(scoots.size() == CityLife.scoot_count(17.0), "riders at 17:00: %d (want %d)" % [scoots.size(), CityLife.scoot_count(17.0)])
	var kerb := 0
	for m in scoots:
		_expect((m.p2 as Vector2).distance_to(Vector2(st.x, st.z)) <= CityLife.NEAR_R, "a rider %.0f m from the view" % (m.p2 as Vector2).distance_to(Vector2(st.x, st.z)))
		_expect(float(m.v) >= CityLife.SCOOT_V.x - 0.01 and float(m.v) <= CityLife.SCOOT_V.y + 0.01, "a rider at %.1f m/s" % m.v)
		kerb += int(int(m.ke) >= 0)
	life.call("_move", CityLife.MOVE_TICK)
	var mm: MultiMesh = life.get("_sc_mm")
	_expect(mm.visible_instance_count == mini(scoots.size(), CityLife.KUK_CAP), "the Kukuryznik MultiMesh draws %d (want %d)" % [
			mm.visible_instance_count, scoots.size()])
	# The walkers ahead leap (the fake says one did every time): the shouts at most every SHOUT_GAP s.
	walkers.leap_answer = 1
	var shouts0: int = life.scoot_shouts
	for k in 120:
		life.t = 100.0 + k * 0.5
		life.tick(0.5)
	_expect(walkers.leaps > 0 and life.scoot_leaps > 0, "no walker leapt (%d asks)" % walkers.leaps)
	var shouts: int = life.scoot_shouts - shouts0
	_expect(shouts >= 1 and shouts <= ceili(60.0 / CityLife.SHOUT_GAP) + 1, "%d shouts in 60 s (want 1 to %d)" % [shouts, ceili(60.0 / CityLife.SHOUT_GAP) + 1])
	_expect(dlg.count("kukuryznik_walker", "") + dlg.count("kukuryznik_walker", "zone") >= 1, "no walker's shout said")
	walkers.leap_answer = 0
	# An encounter: one rider stops (wipeout or call), still, in its shape, then rides on.
	life.on_screen = func(_p: Vector3, _h: float) -> bool: return true
	var enc_ok := false
	for m in life.get("_scoots"):
		m.vis = true
	# The beat (road_rules.gd): none in a race or a chase, none while a peer's small moment waits.
	var rules := preload("res://scripts/road_rules.gd")
	var other := rules.Recency.new()
	other.reset_action()
	for case: String in ["quiet", "peer"]:
		life.hushed = func() -> bool: return case == "quiet"
		var peers: Array[Callable] = []
		if case == "peer":
			peers.append(func() -> Dictionary: return other.status(false, true))
		life.peers = peers
		life.set("_enc_t", 0.0)
		life.tick(0.5)
		_expect(life.scoot_glebas + life.scoot_mamas == 0, "an encounter against the beat (%s)" % case)
	life.hushed = Callable()
	life.peers.clear()
	life.set("_enc_t", 0.0)
	life.tick(0.5)
	var stopped: Variant = null
	for m in life.get("_scoots"):
		if float(m.stun) > 0.0:
			stopped = m
	var enc_note := "none in range"
	if stopped != null:
		var p0: Vector2 = stopped.p2
		var sh: int = stopped.shape
		_expect(sh == CityLife.SC_GLEBA or sh == CityLife.SC_PHONE, "a stopped rider in shape %d" % sh)
		_expect(life.scoot_glebas + life.scoot_mamas == 1, "%d encounters (want 1)" % (life.scoot_glebas + life.scoot_mamas))
		_expect(dlg.count("kukuryznik", "gleba") + dlg.count("kukuryznik", "mama") >= 1, "the encounter's line not asked")
		for k in 30:
			life.call("_move", CityLife.MOVE_TICK)
		_expect((stopped.p2 as Vector2).distance_to(p0) < 0.01, "a stopped rider moved %.2f m" % (stopped.p2 as Vector2).distance_to(p0))
		for k in 200:
			life.call("_move", CityLife.MOVE_TICK)
		_expect(float(stopped.stun) <= 0.0 and int(stopped.shape) == int(stopped.base), "the rider never got up (stun %.1f)" % stopped.stun)
		enc_ok = true
		var kind: StringName = CityLife.WIPEOUT if sh == CityLife.SC_GLEBA else CityLife.PHONE_STOP
		life.tick(1.0)
		_expect(life._moment.is_empty() and life.moment_status()["small_waiting"] == false, "an encounter that is over still holds the street")
		life._recency = rules.Recency.new()
		life._recency.observe(true, 1.0, kind, Vector2.ZERO, false)
		life._recency.advance(rules.Recency.KIND_GAP - 1.0, true)
		_expect(not life._room_for(kind) and life._room_for(CityLife.MOB), "a scooter moment the player has just seen may repeat")
		enc_note = "a %s" % ("wipeout" if sh == CityLife.SC_GLEBA else "phone call")
	_expect(enc_ok, "no rider for an encounter in %d riders" % (life.get("_scoots") as Array).size())
	_summary["city"] = "stand %d at 17:00: %d riders (%d on kerbs), %d leap asks, %d shouts in 60 s, %s" % [si, scoots.size(), kerb,
			walkers.leaps, shouts, enc_note]
	# 5. The overtake: a kerb rider, the car 8 m ahead of him on his line at 8 m/s.
	_check_overtake(life, dlg, graph)
	# 7. Lane C: the car drives at a rider (a Kukuryźnik, then a Pędzik).
	_check_bumps(life, dlg)
	# 8. How they all ride.
	_check_ride(life)
	# Nobody is born in the picture, so the driver looks away while the mob forms.
	life.on_screen = func(_p: Vector3, _h: float) -> bool: return false
	# 6. 23:30: the mob and the gang.
	now = {"hour": 23.5, "weekday": 5}
	var day: int = life.days_now()
	var gi := -1
	for i in stands.size():
		if CityLife.gang_on(i, day, 23.5) and (life.call("_gang_spots_of", i) as Array).size() >= 2:
			gi = i
			break
	_expect(gi >= 0, "no stand with the gang tonight")
	if gi >= 0:
		eye = stands[gi][0]
	life.set("_mob_t", -10000.0)
	life.t = 20000.0
	var mob: Array = []
	for k in 40:
		life.t += 10.0
		life.tick(0.5)
		mob = life.get("_mob")
		if not mob.is_empty():
			break
	_expect(mob.size() >= CityLife.MOB_N.x and mob.size() <= CityLife.MOB_N.y, "the mob of %d (want %d-%d)" % [mob.size(), CityLife.MOB_N.x, CityLife.MOB_N.y])
	var spread := 0.0
	if not mob.is_empty():
		var e0: int = mob[0].ke
		for m in mob:
			_expect(int(m.ke) == e0, "the mob starts on more than one road")
		for k in 300:
			life.call("_move", CityLife.MOVE_TICK)
		for m in mob:
			spread = maxf(spread, (m.p2 as Vector2).distance_to(mob[0].p2))
		_expect(spread <= (mob.size() - 1) * CityLife.MOB_GAP_M + 15.0, "the mob split up: %.0f m between the first and another" % spread)
		_expect(dlg.count("kukuryznik", "mob") >= 1, "the mob's line not asked")
	_summary["mob"] = "%d riders, %.0f m from first to last after 20 s" % [mob.size(), spread]
	# The gang at stand gi: drawn standing after the riders; a car rolling by gets a line.
	var gang: Array = life.get("_gang")
	var at_gi := 0
	for g: Array in gang:
		at_gi += int((g[0] as Vector3).distance_to(stands[gi][0]) < 8.0) if gi >= 0 else 0
	_expect(at_gi >= 2, "the gang at stand %d: %d (want 2 or more)" % [gi, at_gi])
	life.call("_write_all", Vector2(eye.x, eye.z), Vector2.INF)
	var movers: int = (life.get("_scoots") as Array).size() + (life.get("_mob") as Array).size()
	var buf: PackedFloat32Array = life.get("_sc_buf")
	if movers < CityLife.KUK_CAP and not gang.is_empty():
		_expect(roundi(buf[movers * 16 + 15]) % 4 == CityLife.SC_PHONE, "the gang drawn in shape %.1f (want the stop's)" % buf[movers * 16 + 15])
	if not gang.is_empty():
		var gp: Vector3 = gang[0][0]
		veh = [gp + Vector3(3, 0, 0), 10.0, false, 0.0, 0.0, Vector3(2.8, 0, 0)]
		life.set("_gang_t", -1000.0)
		life.tick(0.5)
		_expect(dlg.count("kukuryznik", "gang") >= 1, "no gang line for a car rolling by")
		veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	_summary["gang"] = "%d at stand %d" % [at_gi, gi]
	# KEBAB FM: the radio on, the mob seen, its gap passed: the mob's line.
	radio.station = 0
	dlg.line_notes["radio_host:kukuryznik_mob"] = {"only": "kukuryznik_mob"}
	dlg.line_notes["radio_host:kukuryznik"] = {"only": "kukuryznik"}
	life.set("_seen_mob", true)
	life.set("_sc_radio_t", -100000.0)
	var said0 := radio.said.size()
	life.tick(0.5)
	_expect(radio.said.size() == said0 + 1 and life.scoot_radio >= 1, "KEBAB FM said nothing on the mob")
	_expect(dlg.count("radio_host", "kukuryznik_mob") >= 1, "KEBAB FM didn't ask for the mob's line")
	life.tick(0.5)
	_expect(radio.said.size() == said0 + 1, "KEBAB FM spoke twice inside its gap")
	_summary["radio"] = "%d line(s)" % (radio.said.size() - said0)
	# The cost: 20 ticks and 200 moves (10 game seconds) at the busy hour.
	now = {"hour": 17.0, "weekday": 3}
	eye = st
	var t0 := Time.get_ticks_usec()
	for i in 20:
		life.tick(0.5)
		for k in 10:
			life.call("_move", CityLife.MOVE_TICK)
	_summary["cost"] = "%.0f µs per game second for all of city life" % ((Time.get_ticks_usec() - t0) / 10.0)
	_check_day_gang(life, graph)
	_check_flights(life, dlg)
	_check_corn_cost(life)
	if verbose:
		print("kukuryznik: %s" % life.scoot_summary())
	life.queue_free()
	dlg.queue_free()
	walkers.queue_free()
	radio.queue_free()
	world.queue_free()
	map.queue_free()
	jobs.free()
	await process_frame


## A wall holds one side of a flat road, so both the rendered underside and arc clipping can be sampled.
class CornWall extends Fakes.FlatMap:
	var wall_x := INF
	func roof_height(x: float, _z: float) -> float:
		return 10.0 if x > wall_x else -INF


func _gang_check_edge(graph: LaneGraph) -> int:
	var best := -1
	var length := 0.0
	for e in graph.e_a.size():
		var s0 := graph.e_s0[e]
		var s1 := graph.e_s1[e]
		if graph.e_bridge[e] != 0 or graph.e_tn[e] >= 0 or graph.e_access[e] != 0 or graph.e_class[e] > 2:
			continue
		if s1 - s0 > length and graph.direction(e, s0).dot(graph.direction(e, s1)) > 0.995:
			length = s1 - s0
			best = e
	return best


func _check_day_gang(life: CityLife, graph: LaneGraph) -> void:
	var dt := CityLife.MOVE_TICK
	life._mob.clear()
	life._gangs_on = true
	life._hour = 13.0
	var e := _gang_check_edge(graph)
	_expect(e >= 0, "no straight kerb for the 60-second gang drive")
	if e < 0:
		return
	var s := lerpf(graph.e_s0[e], graph.e_s1[e], 0.40)
	var at := graph.point_at(e, s)
	var dir := graph.direction(e, s)
	var car := at - dir * 45.0
	var vp := Vector3(car.x, 0, car.y)
	var yaw := atan2(-dir.x, -dir.y)
	var flags := CityLife.DevFlags.new()
	var game: Node = load("res://scripts/main.gd").new()
	flags.m = game
	flags.parse_with(PackedStringArray(["--gang-now=along"]))
	game.free()
	life.use_flags(flags)
	life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
	_expect(life._mob.size() >= 4 and life._mob.size() <= 6, "the test flag did not stage a day gang")
	if not life._mob.is_empty():
		var mean := Vector2.ZERO
		for m in life._mob:
			mean += m.b2
		mean /= life._mob.size()
		_expect(absf((mean - car).dot(dir) - 45.0) < 6.0, "the test gang was %.1f m ahead" % (mean - car).dot(dir))
		var when := life._gang_test_at
		var before := life.scoot_mobs
		life.t = when - 0.01
		life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
		_expect(life.scoot_mobs == before, "the test gang repeated before 25 s")
		life.t = when
		life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
		_expect(life.scoot_mobs == before + 1, "the test gang did not repeat")
	life.use_flags(CityLife.DevFlags.new())
	life._mob.clear()
	life.on_screen = func(_p: Vector3, _h: float) -> bool: return true
	_expect(not life._birth_gang(e, s, 5, 4.9, false, false) and life._mob.is_empty(), "a natural gang was born in view")
	_check_gang_sight(life, e, s, at, dir)
	life.on_screen = func(_p: Vector3, _h: float) -> bool: return false
	life._recency = CityLife.Rules.Recency.new()
	life._gang_try_at = 0.0
	life._gang_toward = false
	life._gang_drive = 179.1
	life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
	_expect(life._mob.is_empty(), "a natural gang was born before three minutes of driving")
	life.hushed = func() -> bool: return true
	life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
	_expect(life._mob.is_empty(), "a natural gang ignored the street's beat")
	life.hushed = Callable()
	life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
	_expect(not life._mob.is_empty() and life._gang_toward, "the natural day gang did not start along the kerb")
	var born := life.scoot_mobs
	life._gang_drive = 180.0
	life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
	_expect(life.scoot_mobs == born, "more than one natural gang was allowed")
	life._mob.clear()
	life.t += 5.0
	life._recency = CityLife.Rules.Recency.new()
	life._gang_tick_road(vp, car, dir * 8.0, yaw, 28.8, 0.5)
	_expect(not life._mob.is_empty() and not life._gang_toward, "the next natural gang did not ride toward the car")
	_check_standing_car(life, graph, e, s)
	_check_gang_works(life, graph, e, s)
	var most_acc := 0.0
	var most_turn := 0.0
	var rounds := 0
	var passes := 0
	var day_us := PackedFloat32Array()
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	for toward: bool in [false, true]:
		life._mob.clear()
		_expect(life._birth_gang(e, s, 5, 4.9, toward, false), "no gang on the test kerb")
		if life._mob.is_empty():
			continue
		var lead := life._mob[0]
		_expect(lead.udir.dot(dir) * (-1.0 if toward else 1.0) > 0.9, "the gang rode the wrong direction for the flag")
		var wheelies := 0
		var duos := 0
		for m in life._mob:
			wheelies += int(m.wheelie)
			duos += int(m.base == CityLife.SC_DUO)
		_expect(wheelies == 1 and duos in [1, 2], "the gang did not have its wheelie and duos")
		var velocities := PackedVector2Array()
		var previous := PackedVector2Array()
		var headings := PackedFloat32Array()
		var circular := PackedByteArray()
		for m in life._mob:
			velocities.append(m.gang_ride.velocity)
			previous.append(m.b2)
			headings.append(m.byaw)
			circular.append(0)
		var passed := false
		for frame in ceili(60.0 / dt):
			var begin := Time.get_ticks_usec()
			life._move(dt)
			day_us.append(Time.get_ticks_usec() - begin)
			for k in life._mob.size():
				var m := life._mob[k]
				var velocity := (m.b2 - previous[k]) / dt
				if frame > 1:
					var acceleration := velocity.distance_to(velocities[k]) / dt
					if verbose and acceleration > maxf(2.5, most_acc):
						print("gang sample: frame %d slot %d, accel %.3f, circle %.3f, v %s -> %s" % [
								frame, k, acceleration, m.gang_ride.circle_angle, velocities[k], velocity])
					most_acc = maxf(most_acc, acceleration)
				most_turn = maxf(most_turn, absf(angle_difference(headings[k], m.byaw)) / dt)
				previous[k] = m.b2
				headings[k] = m.byaw
				velocities[k] = velocity
				var circling := m.gang_ride.circle_angle >= 0.0
				rounds += int(circular[k] != 0 and not circling)
				circular[k] = int(circling)
				passed = passed or (k > 0 and m.s > life._mob[k - 1].s + 0.1)
		passes += int(passed)
	_expect(most_acc < 2.5 and most_turn < 1.6, "gang motion reached %.3f m/s² and %.3f rad/s" % [most_acc, most_turn])
	_expect(rounds >= 1 and passes == 2, "gang ride had %d full circles and overtook in %d directions" % [rounds, passes])
	day_us.sort()
	_summary["day_gang"] = "day gang, 60 s each way: %.3f m/s², %.3f rad/s, %d circles, passing both ways; %.0f µs city-life step at p95" % [
			most_acc, most_turn, rounds, day_us[int(day_us.size() * 0.95)] if not day_us.is_empty() else 0.0]


## A car left at the kerb, one that crawls just under the speed that knocks them over, and the
## town's own cars are ridden round, never through (films and code read, 2027-01-01).
## A gang starts past the clear depth of the picture, and the radio hears of it once it was seen.
func _check_gang_sight(life: CityLife, e: int, s: float, at: Vector2, dir: Vector2) -> void:
	var old: Node = life.view
	var dice := life._rng.state  # the rides below keep their own throws
	var town := CityLife.Traffic.new()
	town._lens = true
	town.street_view = true
	town._cam_forward = Vector3(dir.x, 0, dir.y)
	town._cam_x = Vector3(-dir.y, 0, dir.x)
	town._cam_y = Vector3.UP
	town._tan_y = 0.6
	town._aspect = 2.0
	town._lens_birth = 180.0
	life.view = town
	for far: float in [140.0, 205.0]:
		life._mob.clear()
		var eye := at - dir * far
		town._cam_o = Vector3(eye.x, 3.0, eye.y)
		_expect(life._birth_gang(e, s, 5, 4.9, false, false) == (far > 180.0), "a gang's birth %.0f m ahead with a clear depth of 180 m" % far)
	life.view = old
	town.free()
	life._seen_mob = false
	life._stage_moment(CityLife.MOB, life._mob)
	for m in life._mob:
		m.vis = false
	life._watch_moment(Vector3.ZERO, 0.5)
	_expect(not life._seen_mob, "the radio heard of a gang nobody saw")
	life._mob[0].vis = true
	life._watch_moment(Vector3(at.x, life._mob[0].p3.y, at.y), 0.5)
	_expect(life._seen_mob, "the radio missed a gang in view")
	life._seen_mob = false
	life._mob.clear()
	life._rng.state = dice


func _check_standing_car(life: CityLife, graph: LaneGraph, e: int, s: float) -> void:
	var was_kmh := life._car_kmh
	var was_level := life._car_level
	var was_v := life._car_v
	var town := CityLife.Traffic.Driver.new()
	for toward: bool in [false, true]:
		for km_h: float in [0.0, 11.9, -40.0, -50.0]:  # below 0: a town car
			life._mob.clear()
			if not life._birth_gang(e, s, 5, 4.9, toward, true):
				_expect(false, "no gang for the car at the kerb")
				continue
			var lead := life._mob[0]
			var side := Vector2(-lead.udir.y, lead.udir.x)
			var along := lead.udir * (-1.0 if toward else 1.0)
			var v := along * absf(km_h) / 3.6
			var gap := 20.0 if km_h == 0.0 else (40.0 if toward else -30.0)
			var car := lead.p2 - side * lead.off + lead.udir * gap + side * signf(lead.gang_ride.lane) * (1.1 if km_h >= 0.0 else 1.2)
			var half := life._car_half
			life._gang_cars.clear()
			life._car_kmh = maxf(km_h, 0.0)
			life._car_v = v
			life._car_level = lead.p3.y
			if km_h < 0.0:
				town.size = Vector3(1.8, 1.5, 4.3)
				town.length = 4.3
				town.v = v.length()
				town.yaw = atan2(-along.x, -along.y)
				life._gang_cars.append(town)
				half = Vector2(0.9, 2.15)
			for m in life._mob:
				m.gang_ride.circle_wait = INF
			var inside := 0
			for k in int(9.0 / CityLife.MOVE_TICK):
				car += v * CityLife.MOVE_TICK
				town.pos = Vector3(car.x, lead.p3.y, car.y)
				for m in life._mob:
					life._gang_ride_step(m, CityLife.MOVE_TICK, car if km_h >= 0.0 else Vector2.INF)
					var rel := m.b2 - car
					if absf(rel.dot(m.udir)) < half.y and absf(rel.dot(side)) < half.x:
						inside += 1
			_expect(inside == 0, "the gang rode through a car at %.1f km/h for %d steps (toward %s)" % [km_h, inside, toward])
	# No circle beside a car, or before one that comes up the lane; one that has passed is no reason.
	life._mob.clear()
	if life._birth_gang(e, s, 5, 4.9, false, true):
		var last := life._mob[-1]
		var inward := Vector2(-last.udir.y, last.udir.x) * last.gang_ride.circle_side
		town.v = 0.0
		town.yaw = atan2(-last.udir.x, -last.udir.y)
		life._gang_cars.assign([town])
		for gap: float in [0.0, -30.0, 12.0]:
			var q := last.b2 + inward * 1.6 + last.udir * gap
			town.pos = Vector3(q.x, last.p3.y, q.y)
			_expect(life._gang_circle_busy(last) == (gap <= 0.0), "a circle with a car %.0f m ahead" % gap)
		# On a bend each rider looks along his own street.
		var streets := CityLife.Traffic.new()
		var was_view: Node = life.view
		life.view = streets
		var beside := last.b2 - last.udir * 30.0 + inward * 1.6
		town.pos = Vector3(beside.x, last.p3.y, beside.y)
		streets._active.assign([town])
		life._mob[0].udir = last.udir.rotated(deg_to_rad(40.0))
		life._find_gang_cars()
		_expect(life._gang_cars.size() == 1, "the last rider on a bend misses the car behind him")
		life.view = was_view
		streets._active.clear()
		streets.free()
	life._gang_cars.clear()
	life._mob.clear()
	life._car_kmh = was_kmh
	life._car_level = was_level
	life._car_v = was_v


## Works close the kerb lane after the gang is out: nobody rides into them, and nobody stands in another.
func _check_gang_works(life: CityLife, graph: LaneGraph, e: int, s: float) -> void:
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	for toward: bool in [false, true]:
		life._mob.clear()
		if not life._birth_gang(e, s, 5, 4.9, toward, true):
			_expect(false, "no gang for the closed lane")
			continue
		var lane := graph.e_lanes[e] - 1
		var at := s + (-30.0 if toward else 30.0)
		var span: Array[float] = [minf(at, at + (-14.0 if toward else 14.0)), maxf(at, at + (-14.0 if toward else 14.0))]
		_expect(graph.close_lane(e, lane, span[0], span[1]), "the check could not close the lane")
		var inside := 0
		for k in int(14.0 / CityLife.MOVE_TICK):
			life._move(CityLife.MOVE_TICK)
			for m in life._mob:
				inside += int(graph.works_at(m.b2))
		var least := INF
		for i in life._mob.size():
			for j in i:
				least = minf(least, life._mob[i].b2.distance_to(life._mob[j].b2))
		_expect(inside == 0 and least > 0.6, "at the closed lane the gang was inside for %d steps, two stood %.2f m apart (toward %s)" % [inside, least, toward])
		life._mob.clear()
		_expect(not life._birth_gang(e, at + (10.0 if toward else -10.0), 5, 4.9, toward, true), "a gang was born at the closed lane")
		graph.reopen_lane(e, lane, span[0], span[1])
	life._mob.clear()
	life._look_for_works()


## The rider of a police scooter keeps his colours when he stops, and his phone.
func _check_stopped_rider() -> void:
	var shapes: Array = KerbModels.prop_shapes()
	var riding: Models.Shape = shapes[0]
	var stopped: Models.Shape = shapes[1]
	_expect(riding.pos.size() == stopped.pos.size() and riding.col == stopped.col and riding.uv == stopped.uv,
			"the stopped scooter rider's colours lie on other parts than the riding one's")
	var own := PeopleModels._corn(3)
	var drawn := 0
	for solid in stopped.solid:
		drawn += solid
	_expect(drawn == own.pos.size() / 3, "the stopped rider shows %d of %d triangles" % [drawn, own.pos.size() / 3])


func _check_flights(life: CityLife, dlg: Fakes.Dialogue) -> void:
	var map := CornWall.new()
	root.add_child(map)
	life.map = map
	life._mob.clear()
	life._scoots.clear()
	life._gang.clear()
	var metrics: Array[String] = []
	for kmh: float in [15.0, 40.0, 70.0]:
		var m := _check_scooter(Vector2.ZERO, kmh != 15.0)
		life._scoots.assign([m])
		var speed := kmh / 3.6
		var car := Vector2(-0.20, 3.0)
		veh = [Vector3(car.x, 0, car.y), kmh, false, 0.0, 0.0, Vector3(0, 0, -speed)]
		var said := dlg.count("kukuryznik", "fly_apart")
		life._move(CityLife.MOVE_TICK)
		var c := m.corn_crash
		_expect(c != null, "%.0f km/h did not hit the scooter" % kmh)
		if c == null:
			continue
		var span := c.from.distance_to(c.slide)
		_expect(c.height >= 0.8 and c.height <= 2.401 and span >= 2.0 and span <= 9.001, "the flight size at %.0f km/h is %.2f/%.2f" % [kmh, c.height, span])
		_expect(c.sit >= 1.0 and c.sit <= 1.5, "the rider sat %.2f s" % c.sit)
		var air_parts := 0
		var recover := 0.0
		var worst_low := 0.0
		for k in 120:
			recover += CityLife.MOVE_TICK
			var pos := car + Vector2(0, -speed * recover)
			veh[0] = Vector3(pos.x, 0, pos.y)
			life.t += CityLife.MOVE_TICK
			life._move(CityLife.MOVE_TICK)
			if m.corn_crash == null:
				break
			for slot in life._sc_mm.visible_instance_count:
				var o := slot * 16
				var buf := life._sc_buf
				var xf := Transform3D(Basis(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]),
						Vector3(buf[o + 2], buf[o + 6], buf[o + 10])), Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))
				worst_low = minf(worst_low, _corn_bottom(xf, roundi(buf[o + 15])))
				if c.e > c.air * 0.4 and c.e < c.air * 0.6 and xf.origin.y > 0.5:
					air_parts |= 1 << slot
				if c.e >= c.air and c.e < CityLife._corn_stand(c):
					_expect(absf(xf.origin.x - pos.x) > 1.0 or absf(xf.origin.z - pos.y) > 2.0,
							"a %.0f km/h landing went under the car" % kmh)
		_expect(worst_low >= -0.025, "a %.0f km/h flight sank %.3f m into the ground" % [kmh, -worst_low])
		_expect(air_parts == (3 if m.base == CityLife.SC_SOLO else 7), "the scooter and each rider must be in the air at %.0f" % kmh)
		var spoken := dlg.count("kukuryznik", "fly_apart") - said
		_expect(m.corn_crash == null and recover <= 8.0 and spoken == 1,
				"at %.0f km/h the cast didn't shout and remount in 8 s" % kmh)
		metrics.append("%.0f km/h: %.2f m high, %.2f m far, %.2f s recovery" % [kmh, c.height, span, recover])
	_check_down(life)
	_check_stopped_rider()
	# A bubble that finds no room is tried again, and their hello doesn't use up the grumble after a hit.
	var words := dlg.say_words
	dlg.say_words = []
	var mute := _check_scooter(Vector2.ZERO, false)
	life._scoots.assign([mute])
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	life._corn_launch(mute, Vector2(-0.2, 3.0), 30.0, false)
	var tried := dlg.count("kukuryznik", "fly_apart")
	for k in 120:
		if mute.corn_crash != null:
			life._corn_step(mute, CityLife.MOVE_TICK, Vector2.INF, Vector2.ZERO)
	_expect(dlg.count("kukuryznik", "fly_apart") - tried >= 2, "a shout without room was not tried again")
	dlg.say_words = words
	var talk := Chatter.new()
	talk.tick(60.0)
	_expect(talk.take(Chatter.REACTION, 0, "kukuryznik_gang"), "the gang's hello had no room")
	talk.tick(6.0)
	_expect(talk.allows(Chatter.REACTION, 0, "kukuryznik_fly_apart"), "the gang's hello used up the grumble after a hit")
	# The side with a wall still has room for a short landing.
	map.wall_x = 2.65
	var clipped := life._corn_end(Vector3.ZERO, Vector2(9, 0), 0.64)
	_expect(clipped.x < map.wall_x - 0.1 and clipped.x > 0.0, "the flight was not shortened before a wall")
	# The car stands on his place and the pavement beside it is walled off: he sets off past its end.
	var barred := _check_scooter(Vector2.ZERO, false)
	barred.gang_ride = CityLife.GangRide.new()
	barred.gang_ride.lane = -CityLife.GANG_IN
	life._car_kmh = 0.0
	life._car_way = Vector2.UP
	var c := CityLife.CornCrash.new()
	c.home_checked = true
	c.bike = Vector3(0.4, 0, 4.0)
	map.wall_x = 1.2
	life._corn_clear_home(barred, c, Vector2(-0.2, 0.0))
	_expect(c.home.x < map.wall_x and (absf(c.home.z) > life._car_half.y or not c.home_checked),
			"he was sent home through a wall, to %s" % c.home)
	map.wall_x = INF
	life._scoots.clear()
	for j in 5:
		var m := _check_scooter(Vector2(0, -j * 2.6), j % 2 == 0)
		m.gang_ride = CityLife.GangRide.new()
		m.gang_ride.velocity = Vector2(0, -4.0)
		m.gang_ride.bowl = 0.0
		life._mob.append(m)
	veh = [Vector3(0, 0, 4.5), 40.0, false, 0.0, 0.0, Vector3(0, 0, -40.0 / 3.6)]
	var bumps0 := life.bumps
	life._move(CityLife.MOVE_TICK)
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	var count := 0
	var elapsed := 0.0
	var laid := {}
	while elapsed < 2.0:
		elapsed += CityLife.MOVE_TICK
		life.t += CityLife.MOVE_TICK
		life._move(CityLife.MOVE_TICK)
		var down := 0
		for m in life._mob:
			down += int(m.corn_crash != null)
			if m.corn_crash != null:
				laid[m.corn_crash] = m.base == CityLife.SC_DUO
		count = maxi(count, down)
	_expect(count >= 3 and life.bumps == bumps0 + 1, "bowling hit %d of 5 after only the last scooter met the car" % count)
	for k in 90:
		life.t += CityLife.MOVE_TICK
		life._move(CityLife.MOVE_TICK)
	_expect(life._corn_crashes == 0 and life._sc_mm.visible_instance_count == 5, "the bowling cast did not all remount")
	# Each person and each scooter comes to rest clear of all the others.
	var rest := PackedVector3Array()
	for fell: CityLife.CornCrash in laid:
		rest.append_array([fell.slide, fell.bike])
		if laid[fell]:
			rest.append(fell.slide2)
	var tight := INF
	for a in rest.size():
		for b in a:
			tight = minf(tight, rest[a].distance_to(rest[b]))
	_expect(tight >= 1.0, "two of the fallen gang lie %.2f m apart" % tight)
	# A fence along the flight: the plan's ray ahead passes beside it, and the scooter's bar must not reach through.
	var fence := StaticBody3D.new()
	var box := CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	(box.shape as BoxShape3D).size = Vector3(0.1, 2.0, 40.0)
	fence.add_child(box)
	fence.position = Vector3(1.0, 1.0, 0.0)
	root.add_child(fence)
	var beside := life._corn_spot(Vector3(0.7, 0, 0), Vector2(0, -3.0), 0.52, PackedVector3Array(), Vector3.LEFT * CityLife.CORN_BAR, true)
	_expect(beside.x <= 0.95 - CityLife.CORN_BAR + 0.02 and beside.z < -1.5, "a scooter's bar reaches through a fence, its middle at %s" % beside)
	# The same at a fence's corner: the grips lie at the front, so a ray straight across passes beside it.
	fence.free()
	fence = StaticBody3D.new()
	box = CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	(box.shape as BoxShape3D).size = Vector3(4.0, 2.0, 0.1)
	fence.add_child(box)
	fence.position = Vector3(2.3, 1.0, -2.7)
	root.add_child(fence)
	var corner := life._corn_spot(Vector3.ZERO, Vector2(0, -3.0), 0.52, PackedVector3Array(), Vector3.LEFT * CityLife.CORN_BAR, true)
	var grip := corner + Vector3(CityLife.CORN_BAR, 0, 0.5)
	var crossing := corner.lerp(grip, clampf(inverse_lerp(corner.z, grip.z, -2.7), 0.0, 1.0))
	_expect(signf(corner.z + 2.7) == signf(grip.z + 2.7) or crossing.x < 0.3, "a scooter's bar reaches round a fence's corner, its middle at %s" % corner)
	fence.free()
	metrics.append("bowling %d/5 in 2 s, %.2f m apart" % [count, tight])
	_summary["flights"] = " · ".join(metrics)
	life.map = null
	map.queue_free()


## Worst sustained step with a full cast and the legacy daytime cast on the same straight road.
## Knocked down, they keep out of a car that stands on them (a brush of its edge, up to 0.1 m, or 0.2 s each as they run passes), run round it, and fly again when it drives on.
func _check_down(life: CityLife) -> void:
	for duo: bool in [false, true]:
		for spot: Vector2 in [Vector2(0.2, 0.0), Vector2(1.2, 0.5), Vector2(2.6, 0.0)]:
			var m := _check_scooter(Vector2.ZERO, duo)
			life._scoots.assign([m])
			veh = [Vector3(-0.2, 0, 3.0), 15.0, false, 0.0, 0.0, Vector3(0, 0, -15.0 / 3.6)]
			life._move(CityLife.MOVE_TICK)
			var c := m.corn_crash
			var placed := false
			var car := Vector2.ZERO
			var steps := PackedInt32Array([0, 0])
			var late := 0.0
			for k in 200:
				if not placed and c.e >= c.air + CityLife.CORN_SLIDE:
					placed = true
					car = Vector2(c.slide.x, c.slide.z).lerp(Vector2(c.bike.x, c.bike.z), 0.5) + Vector2(spot.x - 1.2, spot.y)
				veh = [Vector3(car.x, 0, car.y) if placed else Vector3.INF, 0.0, false, 0.0, 0.0, Vector3.ZERO]
				life.t += CityLife.MOVE_TICK
				life._move(CityLife.MOVE_TICK)
				if m.corn_crash == null:
					break
				late += CityLife.MOVE_TICK if placed else 0.0
				for who in (2 if duo else 1):
					var at := c.passenger_at if who == 1 else c.speaker
					steps[who] += int(late > 0.5 and absf(at.x - car.x) < life._car_half.x - 0.1 and absf(at.z - car.y) < life._car_half.y - 0.1)
			var inside := maxi(steps[0], steps[1])
			_expect(inside <= 3 and m.corn_crash == null, "knocked down by a standing car (%s, duo %s), they were inside it %d steps" % [spot, duo, inside])
	var again := _check_scooter(Vector2.ZERO, true)
	life._scoots.assign([again])
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	life._corn_launch(again, Vector2(-0.2, 3.0), 30.0, false)
	var first := again.corn_crash
	while first.e < first.stand_at:
		life.t += CityLife.MOVE_TICK
		life._move(CityLife.MOVE_TICK)
	veh = [Vector3(first.speaker.x - 0.3, 0, first.speaker.z + 2.5), 25.0, false, 0.0, 0.0, Vector3(0, 0, -25.0 / 3.6)]
	var was := first.speaker
	life._move(CityLife.MOVE_TICK)
	var second := again.corn_crash
	_expect(second != first and second != null and second.from.distance_to(was) < 0.5 and life._corn_crashes == 1,
			"driven at while getting up, he didn't fly again from where he was")
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	for k in 200:
		life.t += CityLife.MOVE_TICK
		life._move(CityLife.MOVE_TICK)
	_expect(again.corn_crash == null and life._corn_crashes == 0, "after a second hit they did not ride on")


func _check_corn_cost(life: CityLife) -> void:
	life._mob.clear()
	for group: Array[CityLife.Mover] in [life._dogs, life._riders, life._runners, life._pedziks, life._kerbers]:
		group.clear()
	life._gang.clear()
	life._scoots.clear()
	life._gangs_on = false
	for j in 4:
		var m := _check_scooter(Vector2(0, -j * 2.6), false)
		m.vis = true
		life._scoots.append(m)
	life._full = true
	var legacy := _corn_time(life, 120)
	life._gangs_on = true
	for j in 6:
		var m := _check_scooter(Vector2(0, -j * 2.6), true)
		m.mob = true
		m.gang_ride = CityLife.GangRide.new()
		m.gang_ride.lane = -CityLife.GANG_IN
		m.gang_ride.rate = 2.0
		m.gang_ride.amplitude = 0.45
		m.gang_ride.phase = j * 0.6
		m.gang_ride.velocity = Vector2(0, -4.0)
		life._mob.append(m)
	life._full = true
	var riding := _corn_time(life, 120)
	var start := Time.get_ticks_usec()
	for m in life._mob:
		life._corn_launch(m, m.b2 + Vector2(-1.0, 1.0), 70.0, true)
	var planning := Time.get_ticks_usec() - start
	var air := _corn_time(life, 16, 0)
	_expect(life._sc_mm.visible_instance_count == 22, "four singles and six flying duos need 22 existing mesh slots")
	var settling := _corn_time(life, 100, 0)
	_expect(life._corn_crashes == 0, "the full six-duo cast did not remount within 8 s")
	_summary["corn_cost"] = "step µs (median / p95 / max): off %s, riding %s, 6 duos airborne %s, recovery %s; six forced launches %d µs" % [
			legacy, riding, air, settling, planning]


func _corn_time(life: CityLife, samples: int, warm := 8) -> String:
	var times := PackedInt32Array()
	for j in samples + warm:
		var start := Time.get_ticks_usec()
		life._move(CityLife.MOVE_TICK)
		if j >= warm:
			times.append(Time.get_ticks_usec() - start)
	times.sort()
	return "%d / %d / %d" % [times[samples / 2], times[mini(samples - 1, int(samples * 0.95))], times[-1]]


func _check_scooter(at: Vector2, duo: bool) -> CityLife.Mover:
	var m := CityLife.Mover.new()
	m.kd = CityLife.SCOOT_K
	m.shape = CityLife.SC_DUO if duo else CityLife.SC_SOLO
	m.base = m.shape
	m.pset = "kerb"
	m.ke = 0
	m.cached = true
	m.pts = PackedVector2Array([at, at + Vector2(0, -120)])
	m.cum = PackedFloat32Array([0, 120])
	m.h = PackedFloat32Array([0, 0])
	m.length = 120.0
	m.p2 = at
	m.b2 = at
	m.p3 = Vector3(at.x, 0, at.y)
	m.b3 = m.p3
	m.udir = Vector2.UP
	m.trailed = true
	m.go = 4.0
	m.v = 4.0
	return m


## Use the actual box pose and apply the same look filter as the actor shader.
var _corn_family: Array = []


func _corn_bottom(xf: Transform3D, alpha: int) -> float:
	if _corn_family.is_empty():
		_corn_family = CityLife.kukuryznik_family()
	var parts: Array = _corn_family[0]
	var pose: Array = _corn_family[1][alpha % 4]
	var low := INF
	for j in parts.size():
		var tag := int(parts[j][2])
		var with := tag < 40
		var bit := tag - (20 if with else 40)
		if (((alpha >> (4 + bit)) & 1) != 0) != with:
			continue
		var size: Vector3 = pose[j][1]
		if size != Vector3.ZERO:
			low = minf(low, xf.origin.y - CityLife.BikeRiders.box_reach(xf.basis, pose[j][0], size * 0.5))
	return low


## A kerb rider, the car 8 m ahead of him on his line going his way at 8 m/s (29 km/h): he goes
## for it, passes it, says his line; with the car stopped he is back to his own speed.
func _check_overtake(life: Node3D, dlg: Fakes.Dialogue, graph: LaneGraph) -> void:
	var m: Variant = null
	for k in 400:
		m = life.call("_spawn_kerb", Vector2(eye.x, eye.z), "scoot")
		if m != null and float(m.length) > 140.0:
			break
		m = null
	_expect(m != null, "no kerb road for the overtake")
	if m == null:
		return
	m.s = 5.0
	m.vis = true
	life.call("_place_mover", m)
	(life.get("_scoots") as Array).append(m)
	var own: float = m.v
	var car_s: float = 13.0
	var passed := false
	var top := 0.0
	for k in 300:
		var pts: PackedVector2Array = m.pts
		var cum: PackedFloat32Array = m.cum
		if car_s > float(m.length) - 2.0:
			break
		var car2: Vector2 = CityLife._point(pts, cum, car_s, -2.6)
		var dir: Vector2 = (CityLife._point(pts, cum, car_s + 1.0, -2.6) - car2).normalized()
		veh = [Vector3(car2.x, 0, car2.y), 28.8, false, 0.0, 0.0, Vector3(dir.x, 0, dir.y) * 8.0]
		life.call("_overtake", m, car2, dir * 8.0, 28.8)
		top = maxf(top, float(m.go))
		if verbose and k % 10 == 0:
			print("  overtake: s %.1f car %.1f v %.1f boost %.1f" % [m.s, car_s, m.v, m.boost])
		if float(m.s) > car_s + 5.0:
			passed = true
			break
		life.call("_move", CityLife.MOVE_TICK)
		car_s += 8.0 * CityLife.MOVE_TICK
	_expect(top > 8.0 and top <= CityLife.SCOOT_TOP, "the overtake's top speed %.1f m/s (want over the car's 8)" % top)
	_expect(passed, "the rider never got past the car (%.0f m of road)" % m.length)
	_expect(bool(m.said) and dlg.count("kukuryznik", "overtake") >= 1, "no overtake line")
	life.call("_overtake", m, m.p2 - Vector2(3, 0), Vector2.ZERO, 0.0)
	_expect(absf(float(m.v) - own) < 0.01 and float(m.boost) == 0.0, "back to %.1f m/s after the car stopped (want %.1f)" % [m.v, own])
	# The car speeds up before he is past it: he gives up instead of riding behind it at full boost.
	var way: Vector2 = m.udir * m.dir
	life.call("_overtake", m, m.p2 + way * 8.0, way * 8.0, 28.8)
	_expect(float(m.boost) > 0.0, "no second overtake to give up")
	life.call("_overtake", m, m.p2 + way * 8.0, way * 11.0, 39.6)
	_expect(float(m.boost) > 0.0, "gave up on a car he can still pass")
	life.call("_overtake", m, m.p2 + way * 8.0, way * 14.0, 50.4)
	_expect(absf(float(m.v) - own) < 0.01 and float(m.boost) == 0.0, "still at %.1f m/s behind a car at 50 (want %.1f)" % [m.v, own])
	(life.get("_scoots") as Array).erase(m)
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	_summary["overtake"] = "%.0f km/h past a car at 29" % (top * 3.6)


## 8. A pose change uploads once, then only while a row is sliding, turning or leaning.
func _check_glide_uploads() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.instance_count = 1
	var glide := RiderGlide.new(mm)
	var row := PackedFloat32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0])
	var step := CityLife.MOVE_TICK
	glide.to(row, 1, step)
	_expect(not glide.frame(step * 0.5), "a new rider's slot uploaded again between steps")
	row[12] = 1.0
	glide.to(row, 1, step)
	_expect(glide.shown()[12] == 1.0 and not glide.frame(step * 0.5), "a stationary rider's data needs one upload")
	row[3] = 1.0
	glide.to(row, 1, step)
	_expect(glide.frame(step * 0.5) and is_equal_approx(glide.shown()[3], 0.5), "a moving rider uploads its halfway pose")
	_expect(glide.frame(step * 0.5) and glide.shown()[3] == 1.0, "a moving rider uploads its final pose")
	_expect(not glide.frame(step * 0.5), "a completed glide uploaded again")
	row[2] = 0.5
	glide.to(row, 1, step)
	_expect(glide.frame(step * 0.5) and is_equal_approx(glide.shown()[2], 0.25), "a turn in place still uploads")
	# A rider starting a step at 2.0 m/s and accelerating at 2.0 m/s² draws on the quadratic path.
	row[3] = 1.0 + (2.0 + step) * step
	glide.to(row, 1, step, 0, PackedVector2Array([Vector2(2.0 + 2.0 * step, 0.0)]))
	_expect(glide.frame(step * 0.5) and is_equal_approx(glide.shown()[3], 1.0 + step + 0.25 * step * step),
			"a gang rider's drawn speed must change continuously")


## Every rider as he is drawn (the glides' rows), frame by frame, no car about.
func _check_ride(life: Node3D) -> void:
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	life.set("_enc_t", 10000.0)
	for name: String in ["_riders", "_pedziks", "_kerbers", "_scoots"]:
		(life.get(name) as Array).clear()
	life.set("_full", true)
	# Nobody is born in the picture: the driver looks away while they arrive, then watches them all.
	var watching: Callable = life.on_screen
	life.on_screen = func(_p: Vector3, _h: float) -> bool: return false
	life.tick(0.5)
	life.on_screen = watching
	life.tick(0.5)  # who is in the picture is read here; the unseen ride in longer steps
	# What each kind may do at most (m/s).
	var tops := {"_riders": 6.0, "_pedziks": CityLife.PEDZIK_V.y, "_kerbers": CityLife.PEDZIK_V.y, "_scoots": CityLife.SCOOT_V.y}
	var was := {}
	var worst := {"turn": 0.0, "jump": 0.0, "gain": 0.0, "over": 0.0}
	var rounds := 0
	var watched := 0.0
	var dt := 1.0 / RIDE_FPS
	for f in int(RIDE_S * RIDE_FPS):
		life._process(dt)
		var shown := {}
		for mm: MultiMesh in life.get("_glides"):
			shown[mm] = life.get("_glides")[mm]
		for name: String in tops:
			var list: Array = life.get(name)
			var mm: MultiMesh = life.get("_bike_mm" if name == "_riders" else ("_sc_mm" if name == "_scoots" else "_ped_mm"))
			var first := int(life.get("_dock_n")) if name == "_riders" else ((life.get("_pedziks") as Array).size() if name == "_kerbers" else 0)
			if not shown.has(mm):
				continue
			var rows: PackedFloat32Array = shown[mm].shown()
			for i in list.size():
				var m: Variant = list[i]
				var b := (first + i) * 16
				if b + 16 > rows.size() or first + i >= mm.visible_instance_count:
					continue
				var at := Vector2(rows[b + 3], rows[b + 11])
				var id: int = m.get_instance_id()
				var slot := first + i
				if was.has(id) and int(was[id][2]) == slot and int(was[id][4]) == f - 1:
					var before: Array = was[id]
					# His row is his own once he has kept the slot for a step (the rows follow the lists then).
					if int(before[6]) > 8:
						worst["jump"] = maxf(worst["jump"], at.distance_to(before[0]) - (float(tops[name]) + CityLife.TRAIL_GAIN) * dt)
					worst["turn"] = maxf(worst["turn"], absf(angle_difference(before[1], m.byaw)))
					if float(m.v) > 0.0:  # else his kerb has ended: he stands and goes
						worst["gain"] = maxf(worst["gain"], absf(float(m.pace()) - float(before[3])))
					worst["over"] = maxf(worst["over"], float(m.go) - float(tops[name]))
					rounds += int(float(m.turn) > 0.0 and not bool(before[5]))
					watched += dt
				var kept := int(was[id][6]) + 1 if was.has(id) and int(was[id][2]) == slot else 0
				was[id] = [at, m.byaw, slot, m.pace(), f, float(m.turn) > 0.0, kept]
	# A step can be a frame longer than MOVE_TICK.
	var step := CityLife.MOVE_TICK + dt
	# Nobody new arrives under the driver's eyes, so the first few riders are the whole sample.
	_expect(watched > RIDE_S * 3.0, "only %.0f rider seconds watched" % watched)
	_expect(worst["turn"] <= CityLife.TRAIL_TURN * step + 0.01, "a rider turned %.0f degrees in one step (want %.0f at most)" % [
			rad_to_deg(worst["turn"]), rad_to_deg(CityLife.TRAIL_TURN * step)])
	_expect(worst["jump"] <= RIDE_SLACK, "a rider jumped %.2f m further than he rides between two frames" % worst["jump"])
	_expect(worst["gain"] <= CityLife.RIDE_BRAKE * 1.5 * step + 0.01, "a rider's speed changed by %.1f m/s in one step" % worst["gain"])
	_expect(worst["over"] <= 0.01, "a rider %.1f m/s over his kind's top speed" % worst["over"])
	_expect(rounds > 0, "nobody turned round at a path's end in %.0f s" % RIDE_S)
	# The bus (5.5 m from its middle to its nose): a body beside its nose is kept as clear as beside its middle.
	var nose := Vector2(0.0, -3.5)
	for z: float in [-5.0, -2.0, 0.0, 4.0]:
		var q := CityLife.clear_of_car(Vector2(0.4, z), Vector2.ZERO, Vector2.ZERO, nose)
		_expect(absf(q.x) >= 1.25 + CityLife.BODY_R or absf(q.y) >= 5.5 + CityLife.BODY_R, "a body at %.1f m along the bus is still in it (%s)" % [z, q])
	_summary["ride"] = "%.0f rider seconds, %d turned round, at most %.0f degrees a step" % [watched, rounds, rad_to_deg(worst["turn"])]


## Rider `m` on his way with room ahead, not at a path's end or turning round there.
func _room_ahead(life: Node3D, m: Variant) -> void:
	if float(m.turn) <= 0.0 and (float(m.length) - float(m.s) if float(m.dir) > 0.0 else float(m.s)) >= 6.0:
		return
	m.turn = 0.0
	m.s = float(m.length) * 0.5
	m.shove = Vector2.ZERO
	life.call("_place_mover", m)
	m.trailed = false
	life.call("_trail", m, 0.0)


## 7. Lane C: the car 3 m behind a rider on his line at 30 km/h, coming at him: he is bumped once,
## carried on a little, kept clear of the car, says his line, rides on; a car beside him bumps
## nobody. Phase B: a solo Kukuryźnik goes down in his wipeout and up; a duo stays up (only wobbles
## and hops, never the wipeout); a Pędzik steps down, checks his bag while down, steps back on.
func _check_bumps(life: Node3D, dlg: Fakes.Dialogue) -> void:
	var notes: Array[String] = []
	var reactions := [0]
	var hear := func(): reactions[0] += 1
	life.person_disturbed.connect(hear)
	for kind: String in ["scoot", "duo", "pedzik"]:
		var list: Array = life.get("_pedziks" if kind == "pedzik" else "_scoots")
		if list.is_empty():
			_expect(kind == "pedzik", "no Kukuryźnik to bump")
			continue
		var m: Variant = list[0]
		m.bump = 0.0
		m.bump_t = -INF
		m.stun = 0.0
		m.boost = 0.0
		_room_ahead(life, m)
		if kind != "pedzik":
			m.shape = CityLife.SC_DUO if kind == "duo" else CityLife.SC_SOLO
			m.base = m.shape
		var dir: Vector2 = (m.udir as Vector2) * float(m.dir)
		var car2: Vector2 = (m.p2 as Vector2) - dir * 3.0
		var bumps0: int = life.bumps
		veh = [Vector3(car2.x, m.p3.y, car2.y), 30.0, false, 0.0, 0.0, Vector3(dir.x, 0, dir.y) * 8.33]
		var before := int(reactions[0])
		var closest := INF
		var rolled := 0.0
		var down := false
		var shapes := {}
		var bag_down := true
		var hop := 0.0
		var group := "pedzik" if kind == "pedzik" else "kukuryznik"
		var tag := "bump_duo" if kind == "duo" else "bump"
		var words0 := dlg.count(group, tag)
		var steps := ceili((CityLife.BUMP_T + 0.5) / CityLife.MOVE_TICK)
		for k in steps:
			life.t += CityLife.MOVE_TICK
			life.call("_move", CityLife.MOVE_TICK)
			closest = minf(closest, (m.p2 as Vector2).distance_to(car2))
			if float(m.bump) > 0.0:
				var e: float = float(m.bump_all) - float(m.bump)
				var slot: int = list.find(m)
				var b: PackedFloat32Array = life.get("_ped_buf" if kind == "pedzik" else "_sc_buf")
				var shape := roundi(b[slot * 16 + 15])
				if kind != "pedzik":
					shape %= 4
				shapes[shape] = true
				hop = maxf(hop, b[slot * 16 + 7] - float(m.p3.y))
				if CityLife.bump_down(e):
					down = down or (kind == "pedzik" or shape == CityLife.SC_GLEBA)
					if kind == "pedzik" and shape != int(Props.PEDZIK_BAG):
						bag_down = false
				rolled = maxf(rolled, acos(clampf(b[slot * 16 + 5], -1.0, 1.0)))
		_expect(reactions[0] > before, "actual bump reaches the safety observer")
		_expect(int(life.bumps) - bumps0 == 1, "%s: %d bumps (want 1)" % [kind, int(life.bumps) - bumps0])
		_expect(closest >= CityLife.CLEAR - 0.05, "%s: %.2f m from the car in his bump (want %.1f)" % [kind, closest, CityLife.CLEAR])
		match kind:
			"scoot":
				_expect(down, "a solo Kukuryźnik never lay down in his wipeout")
			"duo":
				_expect(not shapes.has(CityLife.SC_GLEBA) and shapes.keys() == [CityLife.SC_DUO], "a duo turned into %s in his bump" % str(shapes.keys()))
				_expect(rolled > 0.1 and rolled < 0.5, "a duo's wobble %.2f rad (want a wobble, not a fall)" % rolled)
				_expect(hop > 0.1, "a duo hopped only %.2f m" % hop)
			"pedzik":
				_expect(shapes.has(int(Props.PEDZIK_DISMOUNT)) and shapes.has(int(Props.PEDZIK_BAG)), "a Pędzik's bump showed shapes %s (want dismount and bag)" % str(shapes.keys()))
				_expect(down and bag_down, "a Pędzik down but not over his bag")
				_expect(rolled > 0.1, "a Pędzik's wobble only %.2f rad" % rolled)
		_expect(float(m.bump) <= 0.0 and int(m.shape) == int(m.base), "%s never got up" % kind)
		_expect(dlg.count(group, tag) == words0 + 1, "%s: no %s line" % [kind, tag])
		# Once per BUMP_AGAIN s: the car still at him, no second bump.
		life.call("_move", CityLife.MOVE_TICK)
		_expect(int(life.bumps) - bumps0 == 1, "%s bumped again at once" % kind)
		# A car passing beside him in the next lane bumps nobody.
		m.bump_t = -INF
		var side := Vector2(-dir.y, dir.x)
		var beside: Vector2 = (m.p2 as Vector2) - dir * 3.0 + side * 2.8
		veh = [Vector3(beside.x, 0, beside.y), 30.0, false, 0.0, 0.0, Vector3(dir.x, 0, dir.y) * 8.33]
		var b1: int = life.bumps
		life.call("_move", CityLife.MOVE_TICK)
		_expect(int(life.bumps) == b1, "%s bumped by a car passing beside him" % kind)
		# The carry alone (no car left to clear him from): on along his way, as far as `carry` says.
		m.bump = 0.0
		m.shape = m.base
		veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
		life.set("_car_kmh", 30.0)
		_room_ahead(life, m)
		var p0: Vector2 = m.p2
		var d0: Vector2 = (m.udir as Vector2) * float(m.dir)
		life.call("_bump", m, p0 - d0 * 3.0)
		for k in ceili((CityLife.CARRY_T + 0.3) / CityLife.MOVE_TICK):
			life.t += CityLife.MOVE_TICK
			life.call("_move", CityLife.MOVE_TICK)
		var want := CityLife.carry(CityLife.CARRY_T, minf(CityLife.CARRY_SHARE * 30.0 / 3.6, CityLife.CARRY_MOST))
		var carried := ((m.p2 as Vector2) - p0).dot(d0)
		_expect(want > 0.5 and carried > want * 0.7 and carried < want * 1.3, "%s: carried %.2f m by a 30 km/h bump (want %.2f)" % [kind, carried, want])
		for k in ceili(CityLife.BUMP_T / CityLife.MOVE_TICK):
			life.t += CityLife.MOVE_TICK
			life.call("_move", CityLife.MOVE_TICK)
		notes.append("%s %.1f m off the car" % [kind, closest])
	# Everyone bumped at once (the audit's crowd): the steps still slide their instances, a full
	# rewrite only as the bumps end (one step), not every step.
	var all: Array = []
	for name: String in ["_scoots", "_mob", "_pedziks", "_kerbers"]:
		all.append_array(life.get(name))
	var car0: Vector2 = (all[0].p2 as Vector2) + Vector2(40, 0) if not all.is_empty() else Vector2.ZERO
	for m in all:
		m.stun = 0.0
		life.call("_bump", m, car0)
	life.call("_move", CityLife.MOVE_TICK)
	var fw0: int = life.full_writes
	var steps := ceili((CityLife.BUMP_T + 0.5) / CityLife.MOVE_TICK)
	for k in steps:
		life.t += CityLife.MOVE_TICK
		life.call("_move", CityLife.MOVE_TICK)
	var fw: int = life.full_writes - fw0
	_expect(fw <= 2, "%d riders bumped at once: %d full rewrites in %d steps (want 2 at most)" % [all.size(), fw, steps])
	notes.append("%d at once: %d full rewrites in %d steps" % [all.size(), fw, steps])
	veh = [Vector3.INF, 0.0, false, 0.0, 0.0]
	_summary["bump"] = ", ".join(notes)


class DryMap extends Fakes.FlatMap:
	func shore_distance(_x: float, _z: float) -> float:
		return -100.0  # far from any water (positive: in it)


## 7. Lane C: walkers on a real pedestrians.gd: one footway along x (3 m wide), one across it at
## x = 100. The car drives at 36 km/h along the first, then across the second's line; each walker
## dives clear (the car's footprint grown by a body never reaches him), lies, gets up, walks back onto
## his footway. A slow car or one 5 m up makes nobody dive.
func _check_dives() -> void:
	var map := DryMap.new()
	root.add_child(map)
	var people: Pedestrians = Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	var reactions := [0]
	people.person_disturbed.connect(func(): reactions[0] += 1)
	var data := {"areas": [], "paths": [
		{"k": "foot", "p": [0.0, 0.0, 200.0, 0.0], "w": 3.0},
		{"k": "foot", "p": [100.0, -30.0, 100.0, 30.0], "w": 3.0}]}
	await people.setup(map, null, null, data)
	var half := Vector2(CityLife.CAR_HALF.x + CityLife.BODY_R, CityLife.CAR_HALF.y + CityLife.BODY_R)
	var notes: Array[String] = []
	for c in 2:
		for k in Pedestrians.MAX:
			if people._alive[k] == 1:
				people._kill(k)
		people.is_wet(c)
		people._spawn_on(c, 50.0 if c == 0 else 27.0, Vector2(100, 0), Vector2(1, 0), Vector2(0, 1), Vector2(500, 500), true, 1.0)
		var n := people._alive.find(1)
		people._off[n] = 0.15
		people._speed[n] = 1.2
		var car := Vector3(20.0, 0.0, 0.0) if c == 0 else Vector3(70.0, 0.0, 0.0)
		var vel := Vector2(10.0, 0.0)
		var dives0 := people.dives
		var worst := INF
		var dt := 1.0 / 60.0
		var alpha0: float = people._buf[n * 16 + 15]
		var swung := false
		for f in 600:
			car.x += vel.x * dt
			if f % 4 == 0:
				people.dive(car, vel, CityLife.CAR_HALF.x)
			people._walk(n, dt)
			swung = swung or (people._dive[n] > 0.0 and people._buf[n * 16 + 15] < 2.0)
			var q := Vector2(people._pos[n].x, people._pos[n].z) - Vector2(car.x, car.z)
			if absf(q.x) < half.y:
				worst = minf(worst, absf(q.y) - half.x)
		_expect(people.dives - dives0 == 1, "walker %d: %d dives (want 1)" % [c, people.dives - dives0])
		_expect(worst > 0.0, "walker %d: inside the car's footprint by %.2f m" % [c, -worst])
		_expect(people._dive[n] == 0.0 and absf(people._buf[n * 16 + 5] - 1.0) < 0.01, "walker %d never got up" % c)
		_expect(not swung, "walker %d: legs swung (walk alpha) mid-dive" % c)
		_expect(absf(people._buf[n * 16 + 15] - alpha0) < 0.0001, "walker %d: alpha %.3f after the dive (was %.3f): walk or trousers lost" % [c, people._buf[n * 16 + 15], alpha0])
		_expect(c == 1 or absf(people._off[n]) <= 3.0 * 0.45 + 0.05, "walker %d still %.2f m off his footway's middle" % [c, people._off[n]])
		notes.append("%s %.1f m clear" % ["along" if c == 0 else "across", worst])
	# A slow car, and a car on a bridge 5 m over him: nobody dives.
	var n2 := people._alive.find(1)
	var at := people._pos[n2]
	var d0 := people.dives
	people.dive(at - Vector3(3, 0, 0), Vector2(2.5, 0), CityLife.CAR_HALF.x)
	people.dive(at + Vector3(-3, 5, 0), Vector2(10, 0), CityLife.CAR_HALF.x)
	_expect(reactions[0] == 2, "muted dives emit exactly two safety reactions")
	_expect(people.dives == d0, "a walker dived for a slow car or one on another level")
	_summary["dives"] = ", ".join(notes)
	people.queue_free()
	map.queue_free()
	await process_frame
