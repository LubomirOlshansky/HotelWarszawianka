extends SceneTree
## F's scooter chaos (2026-11-19, docs/design/kukuryznik.md): the Kukuryźnik riders of
## scripts/city_life.gd and the walkers' leap (scripts/pedestrians.gd), headless, from the committed
## map data (map/centrum.json: the lane graph, the paths, the kebab pois placed as jobs.gd places them)
## and data/dialogue.json; seeded, no clock of its own (every hour is synthetic):
##   1. the rules: riders by the hour, two on one deck a quarter of the time, the gang at one stand in
##      three a night (none by day), the mob's hours and gap, who goes for an overtake; a wheelie keeps
##      its back wheel on the ground;
##   2. the mesh: four shapes, ≤ 204 triangles;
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
##   godot --headless --path game --script res://tools/check_kukuryznik.gd [-- --verbose]

const Models := preload("res://scripts/models.gd")
const Props := preload("res://scripts/props.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Notebook := preload("res://scripts/notebook.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Jobs := preload("res://scripts/jobs.gd")
const Fakes := preload("res://tools/fakes.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const RiderGlide := preload("res://scripts/rider_glide.gd")

## The rider situations and the radio's tags, each with at least this many lines.
const TAGS := ["overtake", "gleba", "mama", "mob", "gang", "near_miss", "bump"]
const RADIO_TAGS := ["kukuryznik", "kukuryznik_mob"]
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
	_expect(not CityLife.mob_due(1000.0, 0.0, 15.0), "the mob by day")
	_expect(not CityLife.mob_due(1000.0, 900.0, 23.0), "the mob inside its gap")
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
	for kind in 4:
		_expect(Pedestrians.dive_sample(0.0, kind)[0] == Pedestrians.POSE_STILL and Pedestrians.dive_sample(Pedestrians.DIVE_ALL - 0.01, kind)[0] == Pedestrians.POSE_STILL,
				"dive kind %d does not start and end standing" % kind)
		var peak := -INF
		var stand := -INF
		for q: Vector3 in Models.person_shape().pos:
			stand = maxf(stand, q.y)
		var shapes := [Models.person_shape().pos, Models.person_shape().pos, Models.person_shape(Models.PERSON_LEAP).pos, Models.person_shape(Models.PERSON_CATCH).pos]
		var at_e := 0.0
		while at_e < Pedestrians.DIVE_ALL:
			var look: Array = Pedestrians.dive_sample(at_e, kind)
			var x := Pedestrians.dive_place(look, 0.7)
			var low := INF
			for q: Vector3 in shapes[look[0]]:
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
	for u: Vector2 in Models.person_shape().uv:
		if u.y > 19.5:
			marks[int(u.y + 0.5)] = true
	_expect(marks.size() == 6 and marks.has(int(Models.NOT_LOOK) + Models.LOOK_PHONE), "look marks on the figure: %s" % [marks.keys()])
	# The walkers' family is the pedestrian figure (one builder): its walking shape is person_mesh's box.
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
	_expect(tris > 0 and tris <= 204, "the Kukuryźnik has %d triangles (want ≤ 204)" % tris)
	_summary["mesh"] = "%d tris, 4 shapes" % tris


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
		all.append(l)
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
	for tg: String in RADIO_TAGS:
		_expect(int(radio.get(tg, 0)) >= MIN_LINES, "radio_host %s: %d lines (want %d)" % [tg, int(radio.get(tg, 0)), MIN_LINES])
	for l: Array in all:
		_check_line(l, names, BUBBLE_MAX)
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
	var life: Node3D = CityLife.new()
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
		enc_note = "a %s" % ("wipeout" if sh == CityLife.SC_GLEBA else "call to mum")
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
		_expect(absf(buf[movers * 16 + 15] - CityLife.SC_PHONE) < 0.01, "the gang drawn in shape %.1f (want the stop's)" % buf[movers * 16 + 15])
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
