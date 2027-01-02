extends SceneTree
## The crash scenes (scripts/crash_scenes.gd, 2026-11-01): their rules headless, from the
## committed map data (map/centrum.json: the lane graph) and data/dialogue.json; seeded:
##   1. the police family's mesh: one surface, four shapes (the patrol car, the guards' car, the ambulance and the patrol van; was: the patrol car, the guards' car and
##      the ambulance), so the ambulance adds no draw call;
##   2. the lines: every speaker's tag in `crash_scene` (drivers, officer, paramedic, onlookers),
##      Polish and English, bubbles under 70 characters, no real brand; KEBAB FM's `crash` lines
##      name {street} in both languages;
##   3. spots on the real lane graph from 60 seeded places and headings: most find one; every one
##      is on a main or secondary road of 2+ lanes off bridges and tunnels with room at both ends;
##      the four vehicles stand one behind the other in the kerb lane without overlapping, nobody
##      stands inside a vehicle, the onlookers are off the carriageway;
##   4. the real traffic on a straight two-lane road: a scene of wrecks stands in the kerb lane,
##      six cars driving that lane queue behind it and all go round it into the other lane, none
##      ever inside the scene; after clear() the wrecks are back in the pool;
##   5. the timer on that road: the first scene within FIRST s, placed ahead of the moving car
##      and out of sight; cleared after its life (not while seen); the next after GAP.
##      Long legs get a hazards van from a separate countdown, even as their road metres tick down;
##   6. beside the kerb (pavement_scenes.gd): the parcels stand on a one-lane street, only where the whole
##      stage is free; every box ends inside it, flat on the ground, the walkers' gap open; the player's car
##      and the traffic send boxes flying, never through a wall; nothing is left after clear().
##      The scooter stop and the clamp: everybody inside the stage, the turn only when watched, the clamp on
##      the wheel, the car on the pavement in no lane; with no room for one kind the others get their try.
## Prints "check_crash_scenes: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_crash_scenes.gd [-- --verbose]

const Bubbles := preload("res://scripts/bubbles.gd")
const Police := preload("res://scripts/police.gd")
const RoadLife := preload("res://scripts/road_life.gd")
const RouteAhead := preload("res://scripts/route_ahead.gd")
const RoadRules := preload("res://scripts/road_rules.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const CrashScenes := preload("res://scripts/crash_scenes.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Pavement := preload("res://scripts/pavement_scenes.gd")
const WetStreaks := preload("res://scripts/wet_streaks.gd")
const LooseBoxes := preload("res://scripts/loose_boxes.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const TargetRoute := preload("res://scripts/target_route.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const Main := preload("res://scripts/main.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Fakes := preload("res://tools/fakes.gd")
const BUBBLE := 70


var problems: Array[String] = []
var verbose := false


## Exercise Main's launch wiring with the same isolated road as the parser cases.
class StartupMain extends Main:
	var startup_ctx := GameCtx.new()

	func _ready() -> void:
		pass

	func _build_ctx() -> GameCtx:
		return startup_ctx


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(960, 540)
	await process_frame
	var digest := PackedStringArray()
	_check_exposure(digest)
	_check_exposure_boundaries()
	_check_exposure_participants()
	_check_bubble_exposure()
	_check_mesh(digest)
	_check_lines(digest)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	_check_curated_moments()
	_check_hazard_lines()
	_check_hazard_geometry()
	_check_failed_fine()
	_check_spots(g, digest)
	await _check_works(map, digest)
	await _check_street_view_depth(map)
	await _check_startup(map)
	await _check_minor(map, digest)
	await _check_arguments(map, digest)
	await _check_scene_departures(map, digest)
	await _check_owner_exposure(map)
	await _check_traffic(map, digest)
	await _check_bypass_drivers(map, digest, true)
	await _check_bypass_drivers(map, digest, true, false)
	await _check_bypass_drivers(map, digest, false)
	await _check_timer(map, digest)
	await _check_beat(map, digest)
	await _check_parcels(map, digest)
	if problems.is_empty():
		print("check_crash_scenes: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_crash_scenes: %d problems" % problems.size())
		quit(1)


func _check_failed_fine() -> void:
	var shop := Fakes.ShopWrite.new("breath_test", 100, 80)
	var scene := CrashScenes.new()
	var hud := Fakes.Hud.new()
	var dialogue := Fakes.Dialogue.new()
	dialogue.line_words = ["MANDAT {zl}", "FINE {zl}"]
	scene.wallet = shop.wallet
	scene.hud = hud
	scene.dialogue = dialogue
	scene.tipsy = func() -> float: return 2.0
	var test := func() -> void:
		scene.scene = {"kind": "sober", "sober": 2, "talk": 0.0, "people": [[Vector3.ZERO]]}
		scene._sober_result()
	shop.block()
	test.call()
	if not shop.failed() or shop.wallet.zl != 100 or shop.wallet.respect != 80 or scene.scene.sober != 3 \
			or not hud.toasts.is_empty() or not dialogue.said.is_empty():
		problems.append("failed breath-test fine: ends without taking cash, respect or announcing a fine")
	shop.unblock()
	test.call()
	var fine := mini(CrashScenes.SOBER_FINE, 100)
	if not shop.committed(100 - fine, -fine) or hud.toasts_en != ["FINE %d" % fine] \
			or shop.receipt.get_value("wallet", "respect", -1) != shop.wallet.respect or shop.wallet.respect >= 80:
		problems.append("next breath test: fine and respect loss land in one write")
	scene.free()
	hud.free()
	dialogue.free()
	shop.close()


func _check_exposure(digest: PackedStringArray) -> void:
	var exposure := Exposure.new()
	Exposure.active = exposure
	var cam := Camera3D.new()
	root.add_child(cam)
	var full := root.get_visible_rect()
	var view := full.grow(-full.size.y * 0.1)
	var centre := Vector3(0.0, -1.0, -10.0)
	var visible := func(p: Vector3) -> bool: return Exposure.projected(p, cam, view, 0.0)
	Exposure.report(&"fixture", &"crash", "offscreen", Exposure.Stage.ACTION, Vector3(200.0, 0.0, -10.0))
	Exposure.report(&"fixture", &"crash", "wrong_level", Exposure.Stage.ACTION, Vector3(0.0, Exposure.LEVEL_GAP + 0.1, -20.0))
	Exposure.report(&"fixture", &"crash", "waiting", Exposure.Stage.PLACED, centre)
	Exposure.report(&"fixture", &"crash", "readable", Exposure.Stage.ACTION, centre)
	exposure.sample(visible)
	for i in 2:
		exposure.advance(0.2, 25.0)
		exposure.sample(visible)
	if int(exposure.summary()["exposed"]) != 0:
		problems.append("street exposure counted at 0.4 s")
	exposure.advance(0.3, 25.0)
	exposure.sample(visible)
	var totals: Dictionary = exposure.summary()
	if int(totals["exposed"]) != 1 or not totals["instances"]["fixture/crash/readable"]["times"].has("exposed"):
		problems.append("street exposure must count only the readable, same-level action at 0.7 s")
	Exposure.report(&"fixture", &"crash", "readable", Exposure.Stage.CLEARED)
	Exposure.report(&"fixture", &"crash", "readable", Exposure.Stage.ACTION, centre)
	for i in 6:
		exposure.advance(0.2, 0.0)
		exposure.sample(visible)
	totals = exposure.summary()
	if int(totals["exposed"]) != 1:
		problems.append("street exposure counted an offscreen, unstarted, wrong-level or repeated instance")
	if not is_equal_approx(float(totals["longest_quiet_seconds"]["moving"]), 0.7) 			or not is_equal_approx(float(totals["longest_quiet_seconds"]["elapsed"]), 1.2):
		problems.append("street exposure dropped the leading moving gap or the trailing elapsed gap")
	Exposure.active = null
	cam.free()
	digest.append("street exposure threshold, projection, level, grouped identity and quiet gaps")


func _poll(exposure: Exposure, frames: int, visible: Callable) -> void:
	for i in frames:
		exposure.advance(1.0 / 30.0, 25.0)
		if exposure.sample_due():
			exposure.sample(visible)


func _check_exposure_boundaries() -> void:
	var window := Exposure.new()
	window.window_begin("fixture")
	var action := {"key": "fixture/one", "owner": "fixture"}
	window.window_sample(0.3, [], [action, action])
	window.window_sample(0.2, [], [])
	window.window_sample(0.3, [], [action])
	var measurement := window.window_report()
	if measurement["continuous"] != 0 or measurement["exposed"] != 1:
		problems.append("two interrupted 0.3 s spans should earn cumulative credit only")
	window.window_sample(0.3, [], [action])
	window.window_sample(1.0, [], [])
	measurement = window.window_report()
	if measurement["continuous"] != 1 or not is_equal_approx(measurement["longest_quiet_seconds"], 1.0):
		problems.append("continuous group credit or trailing quiet gap incorrect")
	var visible := func(_p: Vector3) -> bool: return true
	for phase in 6:
		var exposure := Exposure.new()
		_poll(exposure, 6 + phase, visible)
		var readable := exposure.record_pulse(&"fixture", &"short", "readable", Vector3.ZERO, 0.7, false, 0.0)
		var brief_id := exposure.record_pulse(&"fixture", &"short", "brief", Vector3.ZERO, 0.57, false, 1.0)
		exposure.record_pulse(&"fixture", &"short", "brief", Vector3.ONE, 0.57, false, 1.0)
		_poll(exposure, 15, visible)
		if exposure.summary()["exposed"] != 0:
			problems.append("street exposure reached 0.6 s too early at poll phase %d" % phase)
		_poll(exposure, 15, visible)
		var out := exposure.summary()
		if out["exposed"] != 1 or not out["instances"]["fixture/short/" + readable]["times"].has("exposed"):
			problems.append("street exposure lost a partial interval at poll phase %d" % phase)
		var brief: Dictionary = out["instances"]["fixture/short/" + brief_id]
		if not is_equal_approx(float(brief["seconds"]), 0.57):
			problems.append("overlapping participants did not share one clock at poll phase %d" % phase)


func _check_exposure_participants() -> void:
	var boundary := Exposure.place_person(Vector3(30, 0, 0), Vector3.ZERO, Vector2.RIGHT, false, Vector3.ZERO, 18)
	var outside := Exposure.place_person(Vector3(30.01, 0, 0), Vector3.ZERO, Vector2.RIGHT, true, Vector3.ZERO, 18)
	var other_level := Exposure.place_person(Vector3(1, 10, 0), Vector3.ZERO, Vector2.RIGHT, true, Vector3.ZERO, 18)
	if boundary != Vector4i(0, 1, 0, 0) or outside != Vector4i(1, 0, 0, 0) or other_level != Vector4i.ZERO:
		problems.append("place census miscounted the ahead boundary, intersection or road level")
	var exposure := Exposure.new()
	var positions := [Vector3.LEFT, Vector3.LEFT]
	var visible := func(p: Vector3) -> bool: return p.x >= 0.0
	_poll(exposure, 7, visible)
	exposure.record_pulse(&"fixture", &"divers", "pass", func() -> Vector3: return positions[0], 0.35, true, 1.25)
	exposure.record_pulse(&"fixture", &"divers", "expired", func() -> Vector3: return positions[0], 0.35, false, 1.25)
	_poll(exposure, 9, visible)
	exposure.record_pulse(&"fixture", &"divers", "pass", func() -> Vector3: return positions[1], 0.9, true, 1.25)
	exposure.record_pulse(&"fixture", &"divers", "expired", Vector3.LEFT, 0.9, false, 1.25)
	_poll(exposure, 5, visible)
	positions.assign([Vector3.RIGHT, Vector3.RIGHT])
	_poll(exposure, 35, visible)
	var out := exposure.summary()
	if out["instances"].size() != 2 or out["exposed"] != 1 or out["provoked"] != 1:
		problems.append("a merged encounter lost its late mover or kept its expired participant")


func _check_bubble_exposure() -> void:
	var exposure := Exposure.new()
	var bubbles := Bubbles.new()
	root.size = Vector2i(960, 540)
	root.add_child(bubbles)
	bubbles.set_process(false)
	var dialogue := Dialogue.new()
	dialogue.bubbles = bubbles
	var visible := func(_p: Vector3) -> bool: return true
	var anchor := Vector3.ZERO
	bubbles.say(anchor, "", "Watch this", "", 4.0)
	exposure.record_line(&"fixture", &"line", "evicted", dialogue, anchor, false, "evicted")
	bubbles._frame(0.5)
	exposure.advance(0.5, 25.0)
	bubbles.exposure_layout()  # It has typed, but there is no projected layout yet.
	exposure.sample(visible)
	bubbles.project = func(_p: Vector3) -> Vector2: return Vector2(480.0, 270.0)
	bubbles.exposure_layout()
	exposure.advance(0.35, 25.0)
	bubbles.hush(anchor)
	bubbles.say(anchor, "", "Replacement", "", 4.0)
	bubbles._frame(1.0)
	bubbles.exposure_layout()
	exposure.advance(1.0, 25.0)
	exposure.sample(visible)
	var out := exposure.summary()
	var evicted: Dictionary = out["instances"].get("fixture/line/evicted#1", {})
	if out["exposed"] != 0 or not is_equal_approx(float(evicted.get("seconds", -1.0)), 0.35):
		problems.append("waiting or replaced bubble time counted as displayed dialogue")
	exposure.record_line(&"fixture", &"line", "shown", dialogue, anchor)
	bubbles.exposure_layout()
	_poll(exposure, 20, visible)
	if exposure.summary()["exposed"] != 1:
		problems.append("a readable live bubble did not qualify")
	exposure.record(&"fixture", &"line", "cancelled", Exposure.Stage.PREPARED)
	exposure.record(&"fixture", &"line", "cancelled", Exposure.Stage.CLEARED)
	exposure.record_line(&"fixture", &"line", null, dialogue, anchor, false, "late", "cancelled")
	_poll(exposure, 20, visible)
	if exposure.summary()["exposed"] != 1:
		problems.append("a late visible cue credited an already cancelled parent")
	bubbles.clear()
	bubbles.chatter.clock += 100.0
	if not bubbles.say_reaction(anchor, "", "Chase!", "", 4.0):
		problems.append("could not start the chase bubble fixture")
	exposure.record_line(&"fixture", &"line", "chase", dialogue, anchor)
	bubbles._frame(0.5)
	bubbles.exposure_layout()
	exposure.advance(0.35, 25.0)
	bubbles.chatter.context = 2
	bubbles._frame(1.0 / 30.0)
	_poll(exposure, 30, visible)
	if bubbles.count() != 0 or exposure.summary()["exposed"] != 1:
		problems.append("a chase-evicted bubble remained eligible")
	bubbles.free()
	dialogue.free()


func _check_mesh(digest: PackedStringArray) -> void:
	var costs := PackedInt32Array()
	for rich in [false, true]:
		var m := Models.police_mesh(rich)
		if m.get_surface_count() != 1:
			problems.append("police family: %d surfaces (want 1)" % m.get_surface_count())
			continue
		var index_count := m.surface_get_array_index_len(0)
		var count := index_count if index_count > 0 else m.surface_get_array_len(0)
		var cap := 780 if rich else 698
		var arrays := m.surface_get_arrays(0)
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var lamp_triangles := 0
		for i in range(0, indices.size(), 3):
			var tag := uv[indices[i]]
			if tag.x == Models.MORPH + Models.TRAFFIC_SIGNAL or (tag.x in [Models.MORPH + Models.HEAD_LAMP,
					Models.MORPH + Models.TAIL_LAMP] and tag.y == Models.ROAD_LAMP_LIP):
				lamp_triangles += 1
		if count <= 0 or count % 3 != 0 or count / 3 - lamp_triangles > cap or lamp_triangles != 40:
			problems.append("police family: %d body triangles (cap %d), %d added lamp triangles (want 40)" % [
					count / 3 - lamp_triangles, cap, lamp_triangles])
		var custom := Mesh.ARRAY_FORMAT_CUSTOM0 | Mesh.ARRAY_FORMAT_CUSTOM1 | Mesh.ARRAY_FORMAT_CUSTOM2
		if m.surface_get_format(0) & custom != custom:
			problems.append("police family: missing morph channels")
		costs.append(count / 3)
	for shape in 4:
		if Traffic.body_alpha(Traffic.Kind.POLICE, shape, false) != shape + 4 \
				or Traffic.body_alpha(Traffic.Kind.POLICE, shape, true) != shape + 8:
			problems.append("police shape %d: packed light mode changed" % shape)
		var model := Models._police(shape, false)
		var lenses := {}
		var aux_front := false
		var aux_rear := false
		for i in range(0, model.pos.size(), 3):
			if model.uv[i].x != Models.BLINK or model.pos[i] == model.pos[i + 1]:
				continue
			var phase := model.uv[i].y
			lenses[phase] = model.col[i]
			if phase >= 2.0 and phase < 3.0:
				aux_front = aux_front or model.pos[i].z < -1.0
				aux_rear = aux_rear or model.pos[i].z > 1.0
		if shape == 1:
			if lenses.get(0.0) != Models.BEACON_AMBER or lenses.get(4.0) != Models.BEACON_AMBER or aux_front or aux_rear:
				problems.append("guard: expected a single amber beat and no auxiliary strips")
		else:
			var right := Models.BEACON_BLUE if shape == 2 else Models.BEACON_RED
			if lenses.get(0.0) != Models.BEACON_BLUE or lenses.get(0.5) != right or not lenses.has(4.0) \
					or not lenses.has(4.5) or not (aux_front and aux_rear and lenses.has(2.0) and lenses.has(2.5)):
				problems.append("police shape %d: missing roof core, grille or rear strip" % shape)
	for label in ["POLICJA", "AMBULANS"]:
		var mask := {}
		Models.PixelFont.each_pixel(label, 0, func(x: int, y: int) -> void: mask[Vector2i(x, y)] = true)
		for rect in Models._text_rects(label):
			for x in range(rect.position.x, rect.end.x):
				for y in range(rect.position.y, rect.end.y):
					if not mask.erase(Vector2i(x, y)):
						problems.append("%s lettering: extra or overlapping pixel at %s" % [label, Vector2i(x, y)])
		if not mask.is_empty():
			problems.append("%s lettering: %d missing pixels" % [label, mask.size()])
	digest.append("police family 4 shapes, 1 surface, %s lean/rich triangles" % [costs])
	for rich in [false, true]:
		for kind in [Traffic.Kind.CAR, Traffic.Kind.TAXI, Traffic.Kind.VAN, Traffic.Kind.BUS]:
			_check_lamp_mesh(Models.traffic_mesh(kind, rich), Models.TRAFFIC[kind].size(), kind)
		_check_lamp_mesh(Models.police_mesh(rich), 4, Traffic.Kind.POLICE)
		_check_lamp_mesh(Traffic.night_bus_mesh(rich), Models.TRAFFIC[Traffic.Kind.BUS].size(), Traffic.Kind.BUS)
	digest.append("traffic lamp families: one morph surface, four wraparound corners and head/tail lenses on every shape")


func _check_lamp_mesh(mesh: ArrayMesh, shapes: int, kind: int) -> void:
	if mesh.get_surface_count() != 1:
		problems.append("traffic family %d lost its single surface" % kind)
		return
	# family() falls back to the base mesh without custom arrays when vertex counts differ.
	var arrays := mesh.surface_get_arrays(0)
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for shape in shapes:
		var at := pos
		if shape > 0:
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0 + shape - 1]
			if custom.size() != pos.size() * 4:
				problems.append("traffic family %d shape %d has mismatched morph positions" % [kind, shape])
				return
			at = PackedVector3Array()
			at.resize(pos.size())
			for j in pos.size():
				at[j] = Vector3(custom[j * 4], custom[j * 4 + 1], custom[j * 4 + 2])
		var top_corners := 0
		var side_corners := 0
		var top_lamps := 0
		for j in range(0, indices.size(), 3):
			var i := indices[j]
			var n := (at[indices[j + 2]] - at[i]).cross(at[indices[j + 1]] - at[i])
			if n.length_squared() < 1e-10:
				continue
			var part := uv[i].x - Models.MORPH
			if part == Models.TRAFFIC_SIGNAL:
				var corner := int(absf(uv[i].y)) - 1
				var centre := (at[i] + at[indices[j + 1]] + at[indices[j + 2]]) / 3.0
				if corner < 0 or corner > 3 or (uv[i].y < 0.0) != (kind == Traffic.Kind.VAN) \
						or (centre.x < 0.0) != (corner % 2 == 0) or (centre.z < 0.0) != (corner < 2):
					problems.append("traffic family %d shape %d has a mislabelled corner" % [kind, shape])
					return
				if n.y > 0.01:
					top_corners |= 1 << corner
				if absf(n.x) > 0.01:
					side_corners |= 1 << corner
			elif uv[i].y == 1.0 and n.y > 0.01:
				if part == Models.HEAD_LAMP:
					top_lamps |= 1
				elif part == Models.TAIL_LAMP:
					top_lamps |= 2
		if top_corners != 15 or side_corners != 15 or top_lamps != 3:
			problems.append("traffic family %d shape %d lacks top/side lamp faces (%d/%d/%d)" % [kind, shape, top_corners, side_corners, top_lamps])


func _check_lines(digest: PackedStringArray) -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var banned: Array = []
	for k in ["names", "rejected"]:
		banned.append_array(deny.get(k, []))
	var by_tag := {}
	for l: Array in all.get("crash_scene", []):
		var only: String = (l[2] as Dictionary).get("only", "") if l.size() > 2 else ""
		by_tag[only] = int(by_tag.get(only, 0)) + 1
		_line_ok("crash_scene", l, banned)
	for tag: String in ["driver", "officer", "medic", "gawker"]:
		if int(by_tag.get(tag, 0)) < 3:
			problems.append("crash_scene: %d lines for %s (want 3+)" % [int(by_tag.get(tag, 0)), tag])
	if by_tag.has(""):
		problems.append("crash_scene: %d lines without a speaker's tag" % by_tag[""])
	for i in CrashScenes.PEOPLE.size():
		if not by_tag.has(CrashScenes.PEOPLE[i][0]):
			problems.append("crash_scene: no lines for person %d (%s)" % [i, CrashScenes.PEOPLE[i][0]])
	for kind: String in Pavement.KINDS:
		var cast: Dictionary = Pavement.CAST[kind]
		var said := {}
		for l: Array in all.get(cast["lines"], []):
			_line_ok(cast["lines"], l, banned)
			said[l[2]["only"]] = int(said.get(l[2]["only"], 0)) + 1
		for row: Array in cast["before"] + cast["after"]:
			if int(said.get(row[1], 0)) < 3:
				problems.append("%s: %d lines for %s (want 3+)" % [cast["lines"], int(said.get(row[1], 0)), row[1]])
	var argument: Array = all.get(CrashScenes.ARGUMENT_LINES, [])
	var tags := {}
	for l: Array in argument:
		_line_ok(CrashScenes.ARGUMENT_LINES, l, banned)
		if l.size() > 2:
			tags[l[2].get("only", "")] = true
	if argument.size() != 8 or not tags.has_all(["argue", "hug"]):
		problems.append("crash_argument: expected eight lines for the argument and the hug")
	var radio := 0
	for l: Array in all.get("radio_host", []):
		if l.size() > 2 and (l[2] as Dictionary).get("only", "") == CrashScenes.RADIO_TAG:
			radio += 1
			if not String(l[0]).contains("{street}") or not String(l[1]).contains("{street}"):
				problems.append("radio crash line without {street}: %s" % l[0])
			_line_ok("radio_host", l, banned, 200)
	if radio < 2:
		problems.append("radio_host: %d crash lines (want 2+)" % radio)
	var crew: Array = all.get("works_scene", [])
	var works_radio := 0
	for l: Array in crew:
		_line_ok("works_scene", l, banned, 32)
	for l: Array in all.get("radio_host", []):
		if l.size() > 2 and (l[2] as Dictionary).get("only") == "works":
			works_radio += 1
			_line_ok("radio_host works", l, banned, 200)
			_line_ok("radio_host works short", (l[2] as Dictionary).get("short", []), banned)
	if crew.size() != 10 or works_radio != 4:
		problems.append("works: expected ten crew lines and four tagged radio lines")
	digest.append("lines %s, radio %d" % [by_tag, radio])


func _line_ok(group: String, l: Array, banned: Array, most := BUBBLE) -> void:
	if l.size() < 2 or String(l[0]).strip_edges() == "" or String(l[1]).strip_edges() == "":
		problems.append("%s: a line without its Polish or English: %s" % [group, l])
		return
	if maxi(String(l[0]).length(), String(l[1]).length()) >= most:
		problems.append("%s: line exceeds %d characters: %s" % [group, most - 1, str(l)])
	for text: String in [String(l[0]).to_lower(), String(l[1]).to_lower()]:
		for b in banned:
			var rx := RegEx.create_from_string("(^|[^\\p{L}])" + _escape(String(b)) + "($|[^\\p{L}])")
			if rx.search(text) != null:
				problems.append("%s: a real brand (%s): %s" % [group, b, l[0]])


static func _escape(s: String) -> String:
	var out := ""
	for c in s:
		out += "\\" + c if c in ".+*?^$()[]{}|\\" else c
	return out


## Build 20 plan v3: scenes aim along the road route, not the car's heading; no route, the heading.
func _check_curated_moments() -> void:
	var exposure := Exposure.new()
	var positions := PackedVector3Array([Vector3.LEFT, Vector3.RIGHT, Vector3.ONE, Vector3.ONE, Vector3.ONE])
	var visible := func(p: Vector3) -> bool: return p.x >= 0.0
	exposure.record(&"fixture", &"convoy", 1, Exposure.Stage.ACTION,
			func() -> PackedVector3Array: return positions, false, "", "", Exposure.Moment.MAJOR, 2)
	exposure.record(&"fixture", &"unseen", 2, Exposure.Stage.PREPARED,
			null, false, "", "", Exposure.Moment.SMALL)
	exposure.record(&"fixture", &"unseen", 2, Exposure.Stage.CLEARED)
	_poll(exposure, 21, visible)
	var first := exposure.summary()
	if first["exposed"] != 1 or first["curated"]["exposed"] != 0:
		problems.append("S2a can see one actor, but a curated group requires its lead actors")
	positions[0] = Vector3.RIGHT
	_poll(exposure, 12, visible)
	if exposure.summary()["curated"]["exposed"] != 0:
		problems.append("five participants multiplied exposure time")
	_poll(exposure, 18, visible)
	exposure.record(&"fixture", &"convoy", 1, Exposure.Stage.RESPONDED, null, false, "horn")
	exposure.record(&"fixture", &"convoy", 1, Exposure.Stage.RESPONDED, null, false, "shout")
	var final := exposure.summary()
	if final["curated"]["exposed"] != 1 or final["instances"].size() != 2 \
			or final["instances"]["fixture/unseen/2"]["moment_times"].has("exposed"):
		problems.append("unseen preparations or multiple cues credited an extra parent occurrence")
	exposure.advance(1.0, 5.0)
	if exposure.moving <= exposure.pacing_moving:
		problems.append("the S2a and pacing clocks should distinguish 5 km/h")
	var state := RoadRules.Recency.new()
	state.advance(60.0, true)
	state.observe(false, 1.0, &"tow", Vector2.ZERO, true)
	if not state.rested(&"tow") or state.status(false)["major_age"] < INF:
		problems.append("cancelling an unseen action must leave recency available")
	var a := RoadRules.prepare_site("a", 7, Vector2.ZERO, 2.0)
	var b := RoadRules.prepare_site("b", 8, Vector2.ZERO, 2.0)
	var peer := RoadRules.Recency.new()
	if not RoadRules.may_activate(a, state, [peer.status(false, false, b)]) \
			or RoadRules.may_activate(b, state, [peer.status(false, false, a)]) \
			or RoadRules.may_activate(a, state, [peer.status(true)]):
		problems.append("peer activation must respect stable tie-breaking and the occupied slot")
	peer.observe(true, 1.0, &"tow", Vector2.ZERO, true)
	peer.advance(RoadRules.Recency.MAJOR_GAP.y + 1.0, true)
	state.advance(RoadRules.Recency.MAJOR_GAP.y + 1.0, true)
	if RoadRules.may_activate(a, state, [peer.status(false)]):
		problems.append("a neighbouring readable moment must spend site recency with reporting off")


func _check_hazard_lines() -> void:
	var f := FileAccess.open("res://data/dialogue.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var have := {}
	for l: Array in d.get(CrashScenes.HAZARD_LINES, []):
		have[String((l[2] as Dictionary).get("only", ""))] = true
	for night in [false, true]:
		for turn in 6:
			var tag := CrashScenes.hazard_tag(turn, night)
			if not have.has(tag):
				problems.append("hazard_driver has no line for tag %s" % tag)


func _check_hazard_geometry() -> void:
	for rich in [false, true]:
		for shape in 4:
			var van := Models._van(shape, rich)
			var corners := {}
			for i in range(0, van.pos.size(), 3):
				if van.uv[i].x != Models.TRAFFIC_SIGNAL or van.uv[i].y >= 0 or van.pos[i] == van.pos[i + 1]:
					continue
				var at := van.pos[i]
				var corner := Vector2i(int(signf(at.x)), int(signf(at.z)))
				corners[corner] = int(corners.get(corner, 0)) + 1
			if corners.size() != 4 or corners.values().count(10) != 4:
				problems.append("VAN shape %d: expected a tagged hazard lamp at each corner" % shape)


func _check_spots(g: LaneGraph, digest: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 87
	var found := 0
	var tries := 60
	for k in tries:
		var from := g.node_pos[rng.randi() % g.node_pos.size()]
		var heading := Vector2.UP.rotated(rng.randf_range(-PI, PI)) if k % 4 != 0 else Vector2.ZERO
		var spot := CrashScenes.pick_spot(g, from, heading, rng)
		if spot.is_empty():
			continue
		found += 1
		var e: int = spot["e"]
		var s0: float = spot["s0"]
		if not CrashScenes.fits(g, e):
			problems.append("spot %d: edge %d doesn't fit" % [k, e])
		if int(spot["lane"]) != g.e_lanes[e] - 1:
			problems.append("spot %d: lane %d, not the kerb lane" % [k, spot["lane"]])
		if s0 < g.e_s0[e] + CrashScenes.END_ROOM - 0.01 or s0 + CrashScenes.SPAN > g.e_s1[e] - CrashScenes.END_ROOM + 0.01:
			problems.append("spot %d: s %.1f-%.1f too near the ends of %.1f-%.1f" % [k, s0, s0 + CrashScenes.SPAN, g.e_s0[e], g.e_s1[e]])
		_check_layout(g, CrashScenes.layout(g, spot), k)
	if found < tries * 0.6:
		problems.append("spots: %d of %d tries found one (want 60 %%+)" % [found, tries])
	digest.append("spots %d/%d on the real graph" % [found, tries])
	_check_spans(g)


## A big scene and the van stand inside the length of road they ask for, or the queue has no room to go round.
func _check_spans(g: LaneGraph) -> void:
	var e := 0
	while not CrashScenes.fits(g, e):
		e += 1
	var s0 := g.e_s0[e] + CrashScenes.END_ROOM
	for kind: String in ["crash", "crash_tow", "taxi", "caught", "tow", "sober", "delivery", "minor_crash"]:
		var span := CrashScenes.scene_span(kind)
		for c: Array in CrashScenes.layout(g, {"e": e, "lane": g.e_lanes[e] - 1, "s0": s0}, kind)["cars"]:
			var at := g.project(e, Vector2(c[1].x, c[1].z)) - s0
			var half := 3.3 if c[0] in ["tow", "van"] else 2.6 if c[0] == "ambulance" else 2.35
			if at - half < -0.6 or at + half > span + 0.6:
				problems.append("%s: the %s stands at %.1f m of the %.0f m it asks for" % [kind, c[0], at, span])


## The vehicles' footprints don't overlap (the two wrecks may touch: 0.4 m), nobody inside one.
func _check_layout(g: LaneGraph, lay: Dictionary, k: int) -> void:
	var sizes := {"police": Vector2(1.85, 4.7), "hitter": Vector2(1.8, 4.65), "hit": Vector2(1.8, 4.65), "ambulance": Vector2(1.98, 5.2)}
	var boxes: Array = []
	for c: Array in lay["cars"]:
		var sz: Vector2 = sizes[c[0]]
		var p: Vector3 = c[1]
		boxes.append([Vector2(p.x, p.z), float(c[2]), sz])
	for a in boxes.size():
		for b in range(a + 1, boxes.size()):
			var pen := _overlap(boxes[a], boxes[b])
			if pen > 0.4:
				problems.append("spot %d: %s and %s overlap %.2f m" % [k, lay["cars"][a][0], lay["cars"][b][0], pen])
	for i in (lay["people"] as Array).size():
		var p: Vector3 = lay["people"][i][0]
		for bx: Array in boxes:
			if _inside(Vector2(p.x, p.z), bx, 0.25):
				problems.append("spot %d: person %d inside the %s" % [k, i, lay["cars"][boxes.find(bx)][0]])


## The two boxes' overlap along the road (each [centre, yaw, (width, length)]); 0 if clear.
func _overlap(a: Array, b: Array) -> float:
	# Corners of b inside a (and the other way): the deepest one.
	var worst := 0.0
	for pair: Array in [[a, b], [b, a]]:
		var host: Array = pair[0]
		var guest: Array = pair[1]
		var gc: Vector2 = guest[0]
		var gy: float = guest[1]
		var gs: Vector2 = guest[2]
		var fwd := Vector2(-sin(gy), -cos(gy))
		var right := Vector2(cos(gy), -sin(gy))
		for sx: float in [-0.5, 0.5]:
			for sz: float in [-0.5, 0.5]:
				var q := gc + right * gs.x * sx + fwd * gs.y * sz
				worst = maxf(worst, _depth(q, host))
	return worst


func _depth(q: Vector2, box: Array) -> float:
	var c: Vector2 = box[0]
	var y: float = box[1]
	var s: Vector2 = box[2]
	var rel := q - c
	var along := absf(rel.dot(Vector2(-sin(y), -cos(y))))
	var across := absf(rel.dot(Vector2(cos(y), -sin(y))))
	if along >= s.y * 0.5 or across >= s.x * 0.5:
		return 0.0
	return minf(s.y * 0.5 - along, s.x * 0.5 - across)


func _inside(q: Vector2, box: Array, grow: float) -> bool:
	var c: Vector2 = box[0]
	var y: float = box[1]
	var s: Vector2 = box[2]
	var rel := q - c
	return absf(rel.dot(Vector2(-sin(y), -cos(y)))) < s.y * 0.5 + grow and absf(rel.dot(Vector2(cos(y), -sin(y)))) < s.x * 0.5 + grow


## A straight one-way road 1.2 km long with two lanes (x 0..1200 at z 0), the real traffic on it,
## a camera far off (nothing on screen).
func _road(map: Node3D) -> Array:
	var gd := {"nodes": [0.0, 0.0, 1200.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 1200.0, 0.0], "k": "primary", "n": 2, "lw": 3.25, "o": 1.6,
				"v": 13.9, "s0": 1.0, "s1": 1199.0, "name": "Testowa"}]}
	var g := LaneGraph.new(gd, map)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 40.0
	root.add_child(cam)
	cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 50.0, 9000.0))
	var traffic: Node3D = Traffic.new()
	root.add_child(traffic)
	traffic.setup(g, map, cam, {})
	traffic.spawning = false
	traffic.player_on_road = false
	traffic.set_process(false)
	traffic.set_physics_process(false)
	return [g, traffic, cam]


func _check_owner_exposure(map: Node3D) -> void:
	var made := _road(map)
	var graph: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	await process_frame
	var exposure := Exposure.new()
	Exposure.active = exposure
	var police := Police.new()
	police.graph = graph
	police.traffic = traffic
	police.map = map
	var unit := Police.Unit.new(1)
	var d := traffic.add_police(0, 1, 45.0)
	var generation := d.generation
	var slot := d.slot
	unit.driver = d
	police._unit_of[d] = unit
	var at := Vector3(45.0, 0.0, 0.0)
	traffic.park(d, 0, 45.0, at, 0.0)
	var trap := {"unit": unit, "officer": Vector2(45.0, 0.0), "exposure_id": "trap"}
	police.traps.append(trap)
	police._trap_exposure(trap, Exposure.Stage.ACTION)
	var visible := func(_p: Vector3) -> bool: return true
	_poll(exposure, 9, visible)
	police.pull_out(unit)
	_poll(exposure, 27, visible)
	var out := exposure.summary()
	if trap["unit"] != null or d.parked or out["exposed"] != 0 or not out["instances"]["police/police/trap"]["times"].has("cleared"):
		problems.append("a trap was still eligible after its unit pulled out")
	# Reuse the pooled driver before the next observation without changing the stale owner.
	trap["unit"] = unit
	trap["exposure_id"] = "stale"
	traffic.park(d, 0, 45.0, at, 0.0)
	police._trap_exposure(trap, Exposure.Stage.ACTION)
	traffic.remove(d)
	var recycled := traffic.add_police(0, 1, 45.0)
	traffic.park(recycled, 0, 45.0, at, 0.0)
	_poll(exposure, 30, visible)
	if recycled != d or recycled.slot != slot or recycled.generation == generation or exposure.summary()["exposed"] != 0:
		problems.append("a recycled render slot could satisfy the old trap's exposure anchor")
	# Arrivals turn their lights off while the car is still on screen and the run still lingers.
	var road := RoadLife.new()
	road.traffic = traffic
	traffic._view = Rect2(-10000, -10000, 20000, 20000)
	for fire: bool in [false, true]:
		road.sent += 1
		road.run = {"d": recycled, "age": 0.0, "done": false, "fire": fire, "linger": 0.0, "goal": "fixture"}
		traffic.set_lights(recycled, true)
		road._run_exposure(Exposure.Stage.ACTION)
		_poll(exposure, 9, visible)
		recycled.arrived = true
		road._follow(1.0 / 30.0, [recycled.pos, 0.0, false, 0.0])
		_poll(exposure, 30, visible)
		var family := "fire_run" if fire else "ambulance_run"
		var times: Dictionary = exposure.summary()["instances"]["road_life/%s/%d" % [family, road.sent]]["times"]
		if road.run.is_empty() or recycled.lights or not times.has("cleared") or times.has("exposed"):
			problems.append("%s visibility outlived the lights and siren" % family)
	_check_elka_cues(road, traffic, recycled, exposure)
	Exposure.active = null
	unit.free()
	police.free()
	road.free()
	traffic.free()
	(made[2] as Camera3D).free()


func _check_elka_cues(road: RoadLife, traffic: Traffic, d: Traffic.Driver, exposure: Exposure) -> void:
	var bubbles := Bubbles.new()
	root.add_child(bubbles)
	bubbles.set_process(false)
	bubbles.project = func(_p: Vector3) -> Vector2: return Vector2(480.0, 270.0)
	var dialogue := Dialogue.new()
	dialogue.bubbles = bubbles
	road.dialogue = dialogue
	var anchor := func() -> Vector3: return d.pos
	d.dress = Traffic.DRESS_ELKA
	traffic.elka_count += 1
	road._report_elka_cue(d, "elka_instructor", anchor, false)
	var first_id: String = road._elka_encounters[d.generation][1]
	_poll(exposure, 210, func(_p: Vector3) -> bool: return false)
	bubbles.say(anchor, "", "Easy does it", "", 3.0)
	road._report_elka_cue(d, "elka_honked", anchor, true)
	bubbles._frame(0.5)
	bubbles.exposure_layout()
	_poll(exposure, 24, func(_p: Vector3) -> bool: return false)
	var generation := d.generation
	var slot := d.slot
	traffic.remove(d)
	var next := traffic.add_police(0, 1, 45.0)
	road._expire_elka_encounters([next.pos, 0.0, false])
	road._report_elka_cue(next, "elka_learner", anchor, false)
	var second_id: String = road._elka_encounters[next.generation][1]
	road._expire_elka_encounters([next.pos + Vector3.RIGHT * 50.0, 0.0, false])
	road._report_elka_cue(next, "elka_honked", anchor, false)
	var third_id: String = road._elka_encounters[next.generation][1]
	var events: Dictionary = exposure.summary()["instances"]
	var prefix := "road_life/elka/"
	var first: Dictionary = events.get(prefix + first_id, {})
	var cues: Array = first.get("cues", [])
	if cues.size() != 2 or cues[0]["cause"] != "tail" or cues[1]["cause"] != "honk" \
			or not first.get("provoked", false) or not first["times"].has("exposed"):
		problems.append("a later Elka honk lost its cue or inherited the earlier tailing cause")
	if next.slot != slot or next.generation == generation or first_id in [second_id, third_id] or second_id == third_id \
			or not events.has(prefix + second_id) or not events.has(prefix + third_id):
		problems.append("Elka spawn reuse or re-encounter did not get its own identity")
	bubbles.free()
	dialogue.free()


func _scenes(g: LaneGraph, traffic: Node3D, map: Node3D) -> CrashScenes:
	var cs := CrashScenes.new()
	cs.traffic = traffic
	cs.graph = g
	cs.map = map
	cs.walkers = Fakes.Walkers.new()
	root.add_child(cs.walkers)
	var dlg := Dialogue.new()
	dlg.bubbles = Fakes.Bubbles.new()
	root.add_child(dlg)
	root.add_child(dlg.bubbles)
	cs.dialogue = dlg
	cs.works_share = 0.0
	cs.taxi_share = 0.0  # the fender benders here; the taxi check and the tow are check_road_life's
	cs.tow_share = 0.0
	cs.wreck_tow_share = 0.0
	cs.minor_share = 0.0
	cs.set_process(false)
	root.add_child(cs)
	return cs


## Exercise the actual lazy load before any test can have cached the stage or kit.
func _check_works(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var graph: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	var cs := _scenes(graph, traffic, map)
	var hud := Fakes.Hud.new()
	root.add_child(hud)
	cs.hud = hud
	cs.setup(11)
	var player := [Vector3(400.0, 0.0, 1.6)]
	cs.vehicle = func() -> Array: return [player[0], 0.0, false]
	var from := Vector2(400.0, 1.6)
	var flag := "works,500,3.2"
	# The kit's shared shapes may be in use elsewhere; the stage itself starts cold.
	_want_beat(not ResourceLoader.has_cached(CrashScenes.WORKS_SCRIPT) and cs._works == null, "works were loaded before they were due")
	_scene_view(traffic, Vector3(900.0, 0.0, 0.0))
	cs.test_flag(flag, from, Vector2.RIGHT)
	for frame in 180:
		await process_frame
		cs._process(0.016)
		if not cs.scene.is_empty():
			break
	_want_beat(not cs.scene.is_empty() and cs.scene.get("kind") == CrashScenes.WORKS, "hidden works did not appear")
	_want_beat(graph.has_lane_works(0) and not cs.seen() and cs._works.kit.visible, "the hidden kit and lane closure did not start together")
	_want_beat(traffic.scene_hint.edge == -1, "the works also set a parked-car queue hint")
	_want_beat(cs.walkers.scenes.size() >= 4, "works opened without room for four crew members")
	if not cs.scene.is_empty():
		cs.step(CrashScenes.TICK)
		_want_beat(hud.scene_mark.is_finite(), "the works have no minimap mark")
		_want_beat(is_equal_approx((cs._anchor(0).call() as Vector3).y, cs._works.figure(0).y + CrashScenes.MOUTH), "a worker speaks from his feet")
		var lay: Dictionary = cs.scene["works_lay"]
		var mid: Vector2 = lay["mid"]
		var finish: float = float(lay["s0"]) + float(lay["span"])
		# Show only the far end, then stay beyond it with the camera still looking back.
		traffic.cam.size = 12.0
		_scene_view(traffic, Vector3(finish - 1.0, 0.0, mid.y))
		_want_beat(cs.seen(), "the far end did not count as visible")
		player[0] = Vector3(finish + 141.0, 0.0, mid.y)
		_scene_view(traffic, Vector3(900.0, 0.0, 0.0))
		cs.step(CrashScenes.WORKS_FORGOTTEN * 0.5)
		_want_beat(graph.has_lane_works(0), "the lane opened less than 150 m past the site")
		_scene_view(traffic, Vector3(finish - 1.0, 0.0, mid.y))
		player[0].x += 20.0
		cs.step(CrashScenes.TICK)
		_want_beat(graph.has_lane_works(0), "the site vanished with its far end still visible")
		_scene_view(traffic, Vector3(900.0, 0.0, 0.0))
		cs.step(CrashScenes.TICK)
		_want_beat(cs.scene.is_empty() and not graph.has_lane_works(0) and not hud.scene_mark.is_finite(),
				"the works did not reopen and clear together after passing")
	# A player who turned off before the works never passes them: out of sight and far away also ends them.
	player[0] = Vector3(from.x, 0.0, from.y)
	cs._recency = RoadRules.Recency.new()
	cs.test_flag(flag, from, Vector2.RIGHT)
	for i in 7:
		cs._works.animate(0.016, player[0])
	cs.step(CrashScenes.TICK)
	_want_beat(graph.has_lane_works(0), "no second works to turn off before")
	player[0] = Vector3(from.x, 0.0, -(cs._works.LEFT + 5.0))
	cs.step(CrashScenes.TICK)
	_want_beat(cs.scene.is_empty() and not graph.has_lane_works(0), "works the player turned away from kept the lane closed")
	# Nor does one who drives on near by: a minute out of the picture ends them, in the picture they stay.
	for watched: bool in [true, false]:
		cs.clear()
		player[0] = Vector3(from.x, 0.0, from.y)
		cs._recency = RoadRules.Recency.new()
		cs.test_flag(flag, from, Vector2.RIGHT)
		for i in 7:
			cs._works.animate(0.016, player[0])
		cs.step(CrashScenes.TICK)
		player[0] = Vector3(from.x, 0.0, -200.0)
		if watched:
			_scene_view(traffic, Vector3(500.0, 0.0, 3.2))
		for i in int(CrashScenes.WORKS_FORGOTTEN) + 2:
			cs.step(1.0)
		_want_beat(graph.has_lane_works(0) == watched, "works near a player who turned off: watched %s, closed %s" % [watched, graph.has_lane_works(0)])
		_scene_view(traffic, Vector3(900.0, 0.0, 0.0))
	cs.clear()

	# A driver in the through lane uses an ordinary reserved gap back into the kerb lane.
	graph.close_lane(0, 1, 480.0, 516.0)
	var passing := traffic.add_car(0, 0, 513.0, 0, Color.WHITE)
	if passing != null:
		passing.v = 12.0
		for i in 480:
			traffic._process(1.0 / 60.0)
			if passing.lane == 1 and passing.s > 520.0:
				break
		_want_beat(passing.lane == 1 and passing.s > 520.0, "traffic did not return to the kerb lane after works")
		traffic.remove(passing)
	graph.reopen_lane(0, 1, 480.0, 516.0)

	# A tree over the first yard moves the digger along the site; trees all the way leave a site without one.
	for trees: bool in [false, true]:
		map.tree_at = Vector2(493.0, 3.2)
		map.tree_m = 4.0
		map.under_crown = trees
		cs._recency = RoadRules.Recency.new()
		cs.test_flag(flag, from, Vector2.RIGHT)
		var layout: Dictionary = cs._works.kit._fittings
		_want_beat(not cs._pending.is_empty() and bool(layout.get("digger", true)) != trees,
				"trees %s: the digger's place is wrong" % ("all along" if trees else "over one place"))
		if not trees and not cs._pending.is_empty():
			_want_beat(float(layout["yard"]) > cs._works.kit.YARD_AT, "the digger stayed under a tree")
		cs.clear()
	map.tree_m = 0.0
	map.under_crown = false

	# From behind the car an open street shows its first 190 m, so the works are sought beyond that; and where no
	# street has room the beat goes to another scene instead of waiting for works for ever.
	var view := traffic.cam.projection
	traffic.cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	traffic.cam.look_at_from_position(Vector3(192.0, 3.0, 1.6), Vector3(300.0, 0.0, 1.6))
	traffic._update_view()
	player[0] = Vector3(198.0, 0.0, 1.6)
	cs.vehicle = func() -> Array: return [player[0], 45.0, false]
	cs.step(0.1)
	# The shown route's points lie 190 m apart, so its usual 180 m end before the first place works may stand.
	var pinned := Fakes.Hud.new()
	root.add_child(pinned)
	pinned.heading = Vector2.RIGHT
	var guide := TargetRoute.new(pinned, graph)
	root.add_child(guide)
	guide.set_process(false)
	for case: String in ["route", "free", "none"]:
		var room := case != "none"
		cs.guide = guide if case == "route" else null
		if case == "route":
			pinned.car_at = Vector2(player[0].x, player[0].z)
			pinned.markers.set_target(Vector2(1100.0, 1.6), Color.WHITE)
			var way := PackedVector2Array()
			for x: float in [198.0, 388.0, 578.0, 768.0, 1100.0]:
				way.append(Vector2(x, 1.6))
			pinned.set_minimap_route(way, Color.WHITE, "jobs")
			guide.tick(CrashScenes.TICK)
			_want_beat(not guide.route_snapshot().is_empty(), "the guided works case has no route")
		cs._recency = RoadRules.Recency.new()
		cs.entrance_near = Callable() if room else func(_p: Vector2, _reach: float) -> bool: return true
		cs._next_kind[true] = CrashScenes.WORKS
		var tries := 0
		while cs._pending.is_empty() and cs._next_kind[true] == CrashScenes.WORKS and tries < 40:
			tries += 1
			player[0].x += 1.0
			cs.wait = 0.0
			cs.small_wait = 99.0
			cs.step(4.0)
		if room:
			_want_beat(not cs._pending.is_empty(), "no works were found up an open street (%s)" % case)
			if not cs._pending.is_empty():
				_want_beat((cs._pending["lay"]["mid"] as Vector2).x - player[0].x > CrashScenes.WORKS_UNSEEN,
						"works would appear in plain sight")
		else:
			_want_beat(tries <= CrashScenes.WORKS_TRIES + 1, "works without room kept every other big scene waiting")
			cs.works_share = CrashScenes.WORKS_SHARE
			var turns: Array[String] = [cs._due_kind(true), cs._due_kind(true)]
			_want_beat(turns.count(CrashScenes.WORKS) == 1, "works without room don't take turns with another scene: %s" % [turns])
			cs._next_kind[true] = CrashScenes.WORKS
			cs.promise([Pavement.KINDS[0]])
			for i in 8:
				_want_beat(cs._due_kind(true) != CrashScenes.WORKS, "works start while a promised scene is still to come")
				cs._next_kind[true] = ""
			cs.promise([])
			cs._works_owed = false
			cs.works_share = 0.0
		cs.clear()
		cs._cancel_prepared()
	guide.free()
	cs.entrance_near = Callable()
	cs.vehicle = func() -> Array: return [player[0], 0.0, false]
	traffic.cam.projection = view
	_scene_view(traffic, Vector3(900.0, 0.0, 0.0))

	# A point beside the end is within 35 m of the site and outside 35 m of its centre.
	var door := Vector2(543.0, 3.2)
	cs.entrance_near = func(p: Vector2, reach: float) -> bool: return p.distance_to(door) < reach
	cs._works.entrance_near = cs.entrance_near
	cs.test_flag(flag, from, Vector2.RIGHT)
	_want_beat(cs._pending.is_empty() and not graph.has_lane_works(0), "works were prepared close to an entrance")
	cs.entrance_near = Callable()
	cs._works.entrance_near = Callable()
	var bus := traffic.add_bus(0, 0, 420.0)
	cs.test_flag(flag, from, Vector2.RIGHT)
	_want_beat(cs._pending.is_empty() and not graph.has_lane_works(0), "works appeared ahead of a bus already on this edge")
	if bus != null:
		traffic.remove(bus)
	cs.test_flag(flag, from, Vector2.RIGHT)
	_want_beat(not cs._pending.is_empty() and not graph.has_lane_works(0) and not cs._works.kit.visible,
			"failed placement test could not start with a hidden preparation")
	for i in 6:
		cs._works.animate(0.016, player[0])
	# A solid prop arriving between preparation and commit must leave the lane open.
	var pending: Dictionary = cs._pending.get("lay", {})
	if not pending.is_empty():
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		body.add_child(shape)
		var mid: Vector2 = pending["mid"]
		body.position = Vector3(mid.x, 0.5, mid.y)
		root.add_child(body)
		await physics_frame
		await process_frame
		_want_beat(not cs._place_prepared(cs._pending, from, CrashScenes.WORKS) and not cs._works.kit.visible \
				and not graph.has_lane_works(0), "a late solid prop failed to veto the closure")
		body.free()
		await physics_frame
		await process_frame
	cs.clear()
	_want_beat(not graph.has_lane_works(0), "a failed works placement left the lane closed")

	player[0] = Vector3(from.x, 0.0, from.y)
	for exits: bool in [false, true]:
		cs._recency = RoadRules.Recency.new()
		cs.test_flag("works" if exits else flag, from, Vector2.RIGHT)
		for i in 7:
			cs._works.animate(0.016, player[0])
		cs.step(CrashScenes.TICK)
		_want_beat(graph.has_lane_works(0), "works were missing before cleanup")
		if exits:
			print("check_crash_scenes: works first load peak %d us/frame" % cs._works_load_peak)
			cs.free()
		else:
			cs.enabled = false
			_want_beat(cs.scene.is_empty() and not cs._works.kit.visible, "disabling works kept its stage")
			cs.enabled = true
		_want_beat(not graph.has_lane_works(0), "disabling or freeing works kept its lane closure")
	digest.append("works: hidden placement, entrances, bus, atomic cleanup")
	traffic.queue_free()
	hud.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## Exercise the launch flags on a road that can place a scene at startup, with or without hush.
func _check_startup(map: Node3D) -> void:
	# The fixture builds these systems in isolation. Hold the same dependency in the city build.
	var source := FileAccess.get_file_as_string("res://scripts/main.gd")
	var build := source.get_slice("\nfunc _build_world(", 1).get_slice("\nfunc ", 0)
	var guide_at := build.find("\n\t_build_first10()")
	if guide_at < 0 or build.find("\n\t_build_crash_scenes()") <= guide_at:
		problems.append("N01a city startup must initialise the guide before forcing crash placement")
	# The beat (road_rules.gd `introduce`): the clubs and the scooters exist when the owners meet.
	for made_first: String in ["\n\t_build_packs(", "await _build_life("]:
		var first_at := build.find(made_first)
		if first_at < 0 or build.find("\n\t_build_crash_scenes()") <= first_at:
			problems.append("beat: city startup introduces the street's owners before %s)" % made_first.strip_edges())
	var made := _road(map)
	var traffic: Traffic = made[1]
	await process_frame
	var cs := _scenes(made[0], traffic, map)
	var ctx := GameCtx.new()
	ctx.traffic = traffic
	ctx.graph = made[0]
	ctx.map = map
	ctx.dialogue = cs.dialogue
	var start := Vector2(300.0, 1.6)
	var game := StartupMain.new()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(game)
	for share: float in [0.0, 1.0]:
		var flags := Main.DevFlags.new()
		flags.m = game
		flags.parse_with(PackedStringArray(["--crash=on", "--lane-works=%d" % int(share)]))
		ctx.flags = flags
		var switched := CrashScenes.new()
		switched.install(ctx)
		for draw in 12:
			switched._next_kind[true] = ""
			if (switched._due_kind(true) == CrashScenes.WORKS) != (share > 0.0):
				problems.append("--lane-works=%d is not obeyed" % int(share))
				break
		switched.free()
	for test: Array in [
		# A headless check is a test run (dev_flags `_crash_auto` false; only dev_flags.gd sets it), so
		# the third column records that and the empty flag is the N01 case: no forced scene.
		["repeatable test", "", false, false, false],
		["disabled", "0", false, false, false], ["timer only", "on", false, true, false],
		["now", "now", false, true, true], ["named", "taxi", false, true, true],
		["coordinates", "400,1.6", false, true, true], ["named coordinates", "taxi,400,1.6", false, true, true],
		["invalid coordinates", "taxi,400,where", false, true, false],
		["trailing comma", "taxi,", false, true, false],
		["overflow", "400,1e40", false, true, false],
		["unknown kind", "unknown,400,1.6", false, true, false],
		["hushed", "now", false, true, false],
	]:
		var flags := Main.DevFlags.new()
		flags.m = game
		var flag: String = test[1]
		if not flag.is_empty():
			flags.parse_with(PackedStringArray(["--crash=" + flag]))
		if flags._crash_auto != test[2]:
			problems.append("N01 %s launch: expected a test run (no auto timer)" % test[0])
		ctx.flags = flags
		cs.install(ctx)
		cs.setup(5)
		cs.hushed = func() -> bool: return test[0] == "hushed"
		cs.test_flag(flags.crash_flag, start, Vector2.RIGHT)
		if cs.enabled != test[3] or (not cs.scene.is_empty()) != test[4]:
			problems.append("N01 %s launch: enabled %s, placed %s" % [test[0], cs.enabled, not cs.scene.is_empty()])
		if test[4] and not cs.scene.is_empty():
			if flag.begins_with("taxi") and cs.scene["kind"] != "taxi":
				problems.append("N01 %s launch: requested taxi check, got %s" % [test[0], cs.scene["kind"]])
			if flag.contains(",") and absf(float(cs.scene["s0"]) + CrashScenes.scene_span(cs.scene["kind"]) * 0.5 - 400.0) > 1.0:
				problems.append("N01 %s launch: ignored requested position" % test[0])
		cs.clear()
	cs.queue_free()
	game.startup_ctx = ctx
	game.startup_ctx.flags = game.flags
	game.flags.m = game
	game.traffic = traffic
	game.car = Main.Car.new()
	game.add_child(game.car)
	game.car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(start.x, 0.0, start.y))
	game.police = Main.Police.new()
	game.add_child(game.police)
	ctx.police = game.police
	ctx.car = game.car
	game.police.phase = Main.Police.Phase.CHASE
	game.flags.parse_with(PackedStringArray(["--crash=now"]))
	game._build_crash_scenes()
	if game.crash_scenes == null or not game.crash_scenes.scene.is_empty():
		problems.append("N01 main startup: a forced scene ignored the active chase")
	if game.crash_scenes != null:
		game.crash_scenes.clear()
		game.crash_scenes.queue_free()
	if game.road_life != null:
		game.road_life.queue_free()
	game.police.phase = Main.Police.Phase.CALM
	game.wallet = Main.Wallet.new()
	game.wallet.persistent = false
	game.add_child(game.wallet)
	# The isolated context must pass the wallet to First10 just as Main's scene does.
	ctx.wallet = game.wallet
	game.flags.parse_with(PackedStringArray(["--first10", "--tajny=0", "--crash=now"]))
	game._build_first10()
	game._build_crash_scenes()
	if not game.first10.guide or not game.crash_scenes.scene.is_empty():
		problems.append("N01a a pending first10 guide did not prevent forced startup placement")
	game.first10.begin()
	if game.road_life == null or game.road_life.peers != ([game.crash_scenes.moment_status] as Array[Callable]) \
			or game.crash_scenes.peers != ([game.road_life.moment_status] as Array[Callable]):
		problems.append("beat: main did not introduce crash scenes and road life to each other")
	var markers: Variant = game.hud.markers if game.hud != null else null
	if markers != null and not game.crash_scenes.entrance_near.is_valid():
		problems.append("beat: main left crash scenes without the entrances")
	if not game.first10.guide_on() or not game.crash_scenes.hushed.call() \
			or game.road_life == null or not game.road_life.hushed.call():
		problems.append("N01a the active guide did not hush crash scenes and road life")
	game.first10.fired["done"] = game.first10.t
	if game.first10.guide_on() or game.crash_scenes.hushed.call() \
			or (game.road_life != null and game.road_life.hushed.call()):
		problems.append("N01a the finished guide still hushed crash scenes and road life")
	game.crash_scenes.clear()
	game.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## Both kinds of scenes stay visible through the clear stretch of road on High.
func _check_street_view_depth(map: Node3D) -> void:
	var made := _road(map)
	var traffic: Traffic = made[1]
	var cam: Camera3D = made[2]
	await process_frame
	var level := Tiers.level
	Tiers.level = Tiers.HIGH
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.global_position = Vector3(0.0, 2.0, 0.0)
	cam.look_at(Vector3(150.0, 2.0, 0.0))
	cam.make_current()
	await process_frame
	traffic.street_view = true
	traffic._update_view()
	var cs := CrashScenes.new()
	cs.traffic = traffic
	cs.map = map
	for dist: float in [150.0, 200.0]:
		var hidden := dist > 180.0
		var plain := {"cars": [["hit", Vector3(dist, 0.0, 0.0)]], "people": []}
		var skit := {"mid": Vector2(dist, 0.0), "along": Vector2.RIGHT, "out": Vector2.DOWN,
				"skit_room": Vector2(8.0, 4.0), "height": 3.0}
		var plain_hidden := cs._hidden(plain)
		var skit_hidden := cs._hidden(skit)
		if plain_hidden != hidden or skit_hidden != hidden:
			problems.append("High street view: at %.0f m (reach %.0f), crash hidden %s, skit hidden %s" % [dist, traffic.lens_birth(), plain_hidden, skit_hidden])
	# A straight open street offers a place past the clear stretch, guided or not, at any speed.
	var g: LaneGraph = made[0]
	var way := {"points": PackedVector2Array([Vector2.ZERO, Vector2(1200.0, 0.0)]), "edges": PackedInt32Array([0, 0]),
			"distances": PackedFloat32Array([0.0, 1200.0]), "along": 10.0, "off_route": 0.0}
	for speed: float in [3.0, 8.0, 14.0, 25.0]:
		for snapshot: Dictionary in [{}, way]:
			var request := RouteAhead.Request.new()
			request.arrival = CrashScenes.Rules.LOOKAHEAD
			cs._see_up_the_road(request, speed)
			var farthest := 0.0
			for c: Dictionary in RouteAhead.candidates(g, snapshot, Vector3(10.0, 0.0, 0.0), Vector2.RIGHT, speed, request):
				farthest = maxf(farthest, (c["point"] as Vector2).x - 10.0)
			if farthest <= traffic.lens_birth():
				problems.append("High street view: at %.0f m/s %s the search ends at %.0f m, inside the clear %.0f m" % [
						speed, "unguided" if snapshot.is_empty() else "guided", farthest, traffic.lens_birth()])
	Tiers.level = level
	cs.free()
	traffic.queue_free()
	cam.queue_free()
	await process_frame


## Speech follows the current figure and keeps the callable used to hush the line.
func _check_mouth(cs: CrashScenes, i: int, feet: Vector3) -> void:
	var anchor := cs._anchor(i)
	var mouth: Vector3 = anchor.call()
	if mouth.y - feet.y < 1.5 or mouth.y - feet.y > 2.5 or anchor != cs._anchor(i):
		problems.append("%s: speech anchor %.2f m above the figure" % [cs.scene["kind"], mouth.y - feet.y])


func _check_traffic(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	var cam: Camera3D = made[2]
	await process_frame
	var focus := Vector3(500.0, 0.0, 0.0)
	cam.size = 120.0
	cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 90.0, 65.0)).looking_at(focus, Vector3.UP)
	traffic.player_pos = focus + Vector3(0.0, 0.0, 14.0)
	traffic.player_on_road = true
	var cs := _scenes(g, traffic, map)
	cs.setup(5)
	var cars0: int = traffic.get("_counts")[0]
	# The scene: its rear at s 500 in the kerb lane (lane 1); no police here (the wrecks only).
	var spot := {"e": 0, "lane": 1, "s0": 500.0}
	var lay := CrashScenes.layout(g, spot)
	var wrecks: Array = []
	for c: Array in lay["cars"]:
		if c[0] in ["hitter", "hit"]:
			var s: float = 500.0 + (CrashScenes.AT_HITTER if c[0] == "hitter" else CrashScenes.AT_HIT)
			wrecks.append(traffic.add_parked_car(0, s, c[1], c[2], 1, 0, Color.RED))
	cs.scene = {"e": 0, "lane": 1, "s0": 500.0, "mid": lay["mid"], "drivers": wrecks, "people": lay["people"],
			"age": 0.0, "life": 100.0, "talk": 1.0, "turn": 0, "street": "Testowa",
			"kind": "crash", "important": wrecks}
	_check_mouth(cs, 0, lay["people"][0][0])
	# Six town cars in the kerb lane behind it, 25 m apart, driving on (node drivers: they come back in
	# at the start when they leave the far end).
	var cars: Array[Traffic.Driver] = []
	for i in 6:
		cars.append(traffic.add_car(0, 1, 330.0 + i * 25.0, 0, Color.WHITE))
	var passed := {}
	var inside := 0
	var lane_changes := 0
	var was_lane := {}
	var wreck_lo := 500.0 + CrashScenes.AT_HITTER - 2.6
	var wreck_hi := 500.0 + CrashScenes.AT_HIT + 2.6
	for f in 60 * 90:
		traffic.call("_process", 1.0 / 60.0)
		for d in cars:
			if was_lane.get(d, 1) == 1 and d.lane == 0:
				lane_changes += 1
			was_lane[d] = d.lane
			if d.s > wreck_hi + 5.0 and d.s < 700.0:
				passed[d] = true
			# Still on the kerb lane's line (not slid across) inside the wrecks' stretch.
			var off := absf(d.off - g.lane_offset(0, 1))
			if d.s + d.length * 0.5 > wreck_lo and d.s - d.length * 0.5 < wreck_hi and off < 1.2:
				inside += 1
		if passed.size() == cars.size():
			break
	if passed.size() < cars.size():
		problems.append("traffic: %d of %d cars got past the scene in 90 s" % [passed.size(), cars.size()])
	if inside > 0:
		problems.append("traffic: %d frames with a car inside the wrecks' stretch on their lane" % inside)
	if lane_changes < cars.size():
		problems.append("traffic: %d lane changes for %d cars" % [lane_changes, cars.size()])
	cs.clear()
	var cars1: int = traffic.get("_counts")[0]
	if cars1 != cars0 + cars.size():
		problems.append("traffic: %d cars in the pool's count after clear() (expected %d)" % [cars1, cars0 + cars.size()])
	for w in wrecks:
		if w.active:
			problems.append("traffic: a wreck still out after clear()")
	digest.append("traffic: %d/%d past the scene, %d lane changes, 0 inside" % [passed.size(), cars.size(), lane_changes])
	for d in cars:
		traffic.remove(d)
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## Exercise actual NODE drivers and the production town profiles on the same wrecks
## as the original add_car regression, with the same deadline and blocked corridor.
## `living`: with the living town on (traffic.gd TOWN_MANNERS); off, as the game ships, every town
## car still gets past, by the plain lane change.
func _check_bypass_drivers(map: Node3D, digest: PackedStringArray, town: bool, living := true) -> void:
	var made := _road(map)
	var graph: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	var cam: Camera3D = made[2]
	traffic.town_manners = living
	await process_frame
	var focus := Vector3(500.0, 0.0, 0.0)
	cam.size = 120.0
	cam.global_transform = Transform3D(Basis.IDENTITY, focus + Vector3(0.0, 90.0, 65.0)).looking_at(focus, Vector3.UP)
	traffic.player_pos = focus + Vector3(0.0, 0.0, 14.0)
	traffic.player_on_road = true
	var layout := CrashScenes.layout(graph, {"e": 0, "lane": 1, "s0": 500.0})
	for c: Array in layout["cars"]:
		if c[0] in ["hitter", "hit"]:
			var s: float = 500.0 + (CrashScenes.AT_HITTER if c[0] == "hitter" else CrashScenes.AT_HIT)
			traffic.add_parked_car(0, s, c[1], c[2], 1, 0, Color.RED)
	var cars: Array[Traffic.Driver] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = Manners.SEED
	for i in 6:
		var s := 330.0 + i * 25.0
		if town:
			var d := traffic.add_car(0, 1, s, 0, Color.WHITE)
			Manners.assign(d, rng)
			cars.append(d)
		else:
			var actor := Node3D.new()
			traffic.add_child(actor)
			cars.append(traffic.add_node_driver(actor, Vector3(1.8, 1.5, 4.2), 0, 1, s))
	var passed: Dictionary[Traffic.Driver, bool] = {}
	var signal_leads: Array[float] = []
	traffic.census_move_start = func(d: Traffic.Driver) -> void:
		if d.indicator != Traffic.Indicator.OFF and graph.clock > d.move_signalled_at:
			signal_leads.append(graph.clock - d.move_signalled_at)
	var inside := 0
	var elapsed := 0.0
	var wreck_lo := 500.0 + CrashScenes.AT_HITTER - 2.6
	var wreck_hi := 500.0 + CrashScenes.AT_HIT + 2.6
	for i in 60 * 90:
		traffic._process(1.0 / 60.0)
		for d in cars:
			if d.s > wreck_hi + 5.0 and d.s < 700.0 and d.lane == 0:
				passed[d] = true
			if d.s + d.length * 0.5 > wreck_lo and d.s - d.length * 0.5 < wreck_hi \
					and absf(d.off - graph.lane_offset(0, 1)) < 1.2:
				inside += 1
		elapsed = (i + 1) / 60.0
		if passed.size() == cars.size():
			break
	var label := ("profiled town" if living else "shipped town") if town else "NODE"
	if passed.size() != cars.size() or inside > 0 or (town and living and signal_leads.size() != cars.size()):
		problems.append("%s bypass: %d/6 past in %.1f s, %d signalled, %d incursions" %
				[label, passed.size(), elapsed, signal_leads.size(), inside])
	var summary := "%s bypass: %d/6 in %.1f s, %d signalled, %d incursions" % \
			[label, passed.size(), elapsed, signal_leads.size(), inside]
	if town and living and signal_leads.size() == cars.size():
		signal_leads.sort()
		var median := (signal_leads[2] + signal_leads[3]) * 0.5
		if median < 1.2 or median > 1.5:
			problems.append("profiled town bypass: median signal lead %.3f s" % median)
		summary += ", median lead %.3f s" % median
	digest.append(summary)
	traffic.queue_free()
	cam.queue_free()
	await process_frame


func _scene_view(traffic: Traffic, target: Vector3) -> void:
	traffic.cam.global_transform = Transform3D(Basis.IDENTITY, target + Vector3(0.0, 50.0, 40.0)).looking_at(target, Vector3.UP)
	traffic.cam.make_current()
	traffic.cam.reset_physics_interpolation()
	traffic._update_view()


func _check_minor(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var traffic: Traffic = made[1]
	await process_frame
	var cs := _scenes(made[0], traffic, map)
	cs.setup(29)
	var player := [Vector3(500.0, 0.0, 1.6)]
	cs.vehicle = func() -> Array: return [player[0], 0.0, false]
	_scene_view(traffic, player[0])
	var count := traffic.get_child_count()
	var car_pool: MultiMesh = traffic._mm[Traffic.Kind.CAR]
	var witness_car := traffic.add_car(0, 0, 492.0, 0, Color.WHITE)
	traffic._write()
	await process_frame
	var at := Vector2(515.0, 3.2)
	var start := Vector2(450.0, 1.6)
	cs.graph.e_lanes[0] = 1
	if cs.place(start, Vector2.RIGHT, true, at, "minor_crash"):
		problems.append("minor crash: a one-lane road without a bay was blocked")
	cs.graph.e_lanes[0] = 2
	cs.graph.bus_mask.resize(cs.graph.e_lanes.size())
	cs.graph.bus_mask[0] = 2
	if cs.place(start, Vector2.RIGHT, true, at, "minor_crash"):
		problems.append("minor crash: a dedicated bus lane was blocked")
	cs.graph.bus_mask[0] = 0
	cs.walkers.footway = false
	if cs.place(start, Vector2.RIGHT, true, at, "minor_crash"):
		problems.append("minor crash: people were placed without verified pavement")
	cs.walkers.footway = true
	if not cs.place(start, Vector2.RIGHT, true, at, "minor_crash"):
		problems.append("minor crash: a fitting two-lane road did not get a scene")
	else:
		var people: Dictionary = cs.walkers.scenes
		var cars: Array = cs.scene["drivers"].duplicate()
		if people.size() != 3 or people.size() > 7 or cars.size() != 2:
			problems.append("minor crash: two cars and three pooled figures are required")
		if cars.size() == 2:
			var sep: Vector3 = cars[1].pos - cars[0].pos
			if Traffic._boxes_overlap(cars[0], cars[1], Vector2(sep.x, sep.z)):
				problems.append("minor crash: the bumper poses put the cars deeply through each other")
		for d: Traffic.Driver in cars:
			if d.kind != Traffic.Kind.CAR or not d.parked or not d.hazard:
				problems.append("minor crash: a car did not use the hazard-equipped CAR pool")
		traffic._write()
		await process_frame
		for d: Traffic.Driver in cars:
			var alpha: float = traffic._buf[d.kind][d.slot * 16 + 15]
			var hazard_bits := int(Traffic.Indicator.HAZARDS) << Traffic.INDICATOR_SHIFT
			if int(alpha) != (d.shape | hazard_bits):
				problems.append("minor crash: the CAR pool did not submit the hazard bits (alpha %.0f)" % alpha)
		if traffic.get_child_count() != count or traffic._mm[Traffic.Kind.CAR] != car_pool:
			problems.append("minor crash: placement changed the pooled rendering objects")
		if cs.place(Vector2(450.0, 1.6), Vector2.RIGHT, true, Vector2(630.0, 3.2), "tow") or cs.placed != 1:
			problems.append("minor crash: another scene replaced a live occurrence")
		traffic.remove(witness_car)
		traffic.town_manners = true
		_check_minor_pass(traffic, cars, digest)
		traffic.town_manners = false
		_check_racer_squeeze(traffic)
		cs.step(CrashScenes.TICK)
		cs.step(CrashScenes.TICK)
		cs.scene["age"] = cs.scene["life"]
		cs.step(CrashScenes.TICK)
		if cs.scene.is_empty():
			problems.append("minor crash: an expired visible occurrence vanished")
		_scene_view(traffic, Vector3(900.0, 0.0, 0.0))
		cs.step(CrashScenes.TICK)
		if not cs.scene.is_empty() or not people.is_empty() or traffic.scene_hint.edge >= 0:
			problems.append("minor crash: expired offscreen figures or traffic hint stayed registered")
		for d: Traffic.Driver in cars:
			if d.active or d.near_occupant >= 0:
				problems.append("minor crash: a pooled car or its occupancy handle was retained")
		digest.append("minor crash: two hazard cars, three SCENE figures")
	traffic.remove(witness_car)
	cs.clear()
	cs.queue_free()
	traffic.cam.queue_free()
	traffic.queue_free()
	await process_frame


## Play the two endings through the real SCENE MultiMesh from the high chase camera.
func _check_arguments(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	var cs := _scenes(g, traffic, map)
	cs.set_process(false)
	cs.setup(23)
	cs.walkers.free()
	var people := Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	var foot := g.lane_offset(0, 1) + g.e_lw[0] * 0.5 + 1.1
	await people.setup(map, traffic.cam, traffic, {"paths": [{"k": "foot", "w": 2.0, "p": [0.0, foot, 1200.0, foot]}]})
	cs.walkers = people
	var hud := Fakes.Hud.new()
	cs.hud = hud
	var player := [Vector3(460.0, 0.0, 1.6)]
	cs.vehicle = func() -> Array: return [player[0], 50.0, false]
	var clear_view := [true]
	cs.pavement.sees = func(_at: Vector3, _from: Vector3) -> bool: return clear_view[0]
	var eye := Vector3(-11.5, 6.5, 0.0) + (player[0] as Vector3)
	var view := SubViewport.new()
	view.size = Vector2i(960, 540)
	root.add_child(view)
	var cam: Camera3D = traffic.cam
	cam.reparent(view)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 50.0
	var aim := eye + Vector3(cos(deg_to_rad(17.0)), -sin(deg_to_rad(17.0)), 0.0)
	cam.look_at_from_position(eye, aim)
	cam.make_current()
	cam.reset_physics_interpolation()
	traffic._update_view()
	var pool := people._mm
	var children := people.get_children()
	var own := cs.get_child_count()  # the skits' one shared stage
	var scene_batch := people._scene_mmi
	if scene_batch.visible or scene_batch.multimesh == null:
		problems.append("the scene batch should be built in the load and hidden before the first scene")
	for kind: String in ["minor_crash", "crash"]:
		cs.test_flag("%s,500,3.2" % kind, Vector2(460.0, 1.6), Vector2.RIGHT)
		if cs.scene.get("kind") != kind:
			problems.append("%s: coordinate flag did not place the argument" % kind)
			continue
		await process_frame
		var actors := CrashScenes.people_of(kind)
		var batch := scene_batch.multimesh
		if not scene_batch.visible or batch == null or batch.visible_instance_count != actors.size() \
				or batch.mesh.has_meta("figure") or batch.mesh.get_surface_count() != 1 \
				or pool.instance_count != Pedestrians.MAX + Pedestrians.FIXED + Pedestrians.GUESTS + Pedestrians.STOPS:
			problems.append("%s: the cast did not draw in its own batch" % kind)
		for i in actors.size():
			var tag: String = actors[i][0]
			var style := ScenePeople.role(tag)
			var look := int(people._scene_buf[i * 16 + 15] / 16.0)
			if not ScenePeople.ROLES.has(ScenePeople.TAG_ROLES.get(tag, tag)) or look != int(style[0]):
				problems.append("%s: %s lost its outfit" % [kind, tag])
		cs._report(false)
		if hud.scene_mark.is_finite() != (kind == "crash"):
			problems.append("%s: unexpected minimap mark" % kind)
		var arg: Dictionary = cs.scene["argument"]
		_check_mouth(cs, 0, arg["at"][0])
		var start: Array = arg["bases"]
		arg["hug"] = kind == "minor_crash"
		clear_view[0] = false
		cs._argument_step(0.25)
		if float(arg["time"]) > 0.0:
			problems.append("%s: drivers posed behind a roof" % kind)
		clear_view[0] = true
		cam.look_at_from_position(eye, eye + Vector3.LEFT)
		cam.reset_physics_interpolation()
		cs._argument_step(0.25)
		if float(arg["time"]) > 0.0:
			problems.append("%s: drivers posed offscreen" % kind)
		cam.look_at_from_position(eye, aim)
		cam.reset_physics_interpolation()
		player[0] = Vector3(410.0, 0.0, 1.6)
		cs._argument_step(0.25)
		if float(arg["time"]) > 0.0:
			problems.append("%s: drivers posed too far away" % kind)
		player[0] = Vector3(460.0, 0.0, 1.6)
		if not traffic.moment_visible(arg["middle"], 0.0):
			var focus: Vector3 = arg["middle"] + Vector3.UP
			problems.append("%s: the fixture drivers are outside the high chase frame (%s, projected %s in %s, frustum %s)" %
					[kind, cam.to_local(focus), cam.unproject_position(focus), cam.get_viewport().get_visible_rect(), cam.is_position_in_frustum(focus)])
		var max_move := 0.0
		var had_jump := false
		var had_back := false
		var updates := 0
		for i in 4 * 120:
			var before: float = arg["time"]
			cs._argument_step(1.0 / 120.0)
			updates += int(float(arg["time"]) > before)
			for k in 2:
				var slot := 16 * k
				var at := Vector3(people._scene_buf[slot + 3], people._scene_buf[slot + 7], people._scene_buf[slot + 11])
				max_move = maxf(max_move, at.distance_to(start[k]))
				had_jump = had_jump or (at.y > 0.3 and roundi(fposmod(people._scene_buf[slot + 15], 16.0)) == 4 + Pedestrians.POSE_LEAP)
			var forward := Vector3(-people._scene_buf[2], 0.0, -people._scene_buf[10])
			had_back = had_back or forward.dot(arg["axis"]) < -0.9
		var ends: Array = arg["at"]
		var close := (ends[0] as Vector3).distance_to(ends[1]) < 0.52
		if max_move > 1.001 or max_move < 0.8 or not had_jump or not had_back or close != arg["hug"] \
				or updates < 45 or updates > 91 or float(arg["time"]) < CrashScenes.ARGUMENT_END:
			problems.append("%s: argument moved %.2f m, jumped %s, turned away %s, hugged %s, %d poses" %
					[kind, max_move, had_jump, had_back, close, updates])
		if people._mm != pool or people.get_children() != children or cs.get_child_count() > own:
			problems.append("%s: the argument added a rendering object" % kind)
		cs.clear()
		await process_frame
		if scene_batch.visible or scene_batch.multimesh.visible_instance_count != 0:
			problems.append("%s: the scene batch stayed visible after clear" % kind)
		if hud.scene_mark.is_finite():
			problems.append("%s: the minimap mark stayed after clear" % kind)
	digest.append("both crash arguments in the SCENE pool, 30 Hz in view, under 1 m of movement")
	hud.free()
	people.queue_free()
	cs.queue_free()
	view.queue_free()
	traffic.queue_free()
	await process_frame


func _check_minor_pass(traffic: Traffic, wrecks: Array, digest: PackedStringArray) -> void:
	var hint: Manners.SceneHint = traffic.scene_hint
	traffic.player_on_road = true
	traffic.player_pos = Vector3(hint.span.x, 0.0, -12.0)
	var d := traffic.add_car(hint.edge, hint.lane, hint.span.x - 38.0, 0, Color.WHITE)
	var rng := RandomNumberGenerator.new()
	rng.seed = Manners.SEED
	Manners.assign(d, rng)
	d.v = 10.0
	var signalled: Array[int] = []
	traffic.census_move_start = func(driver: Traffic.Driver) -> void:
		if driver == d and driver.indicator != Traffic.Indicator.OFF and driver.move_signalled_at < traffic.graph.clock:
			signalled.append(driver.move_reason)
	var passed := false
	var returned := false
	var overlap := false
	for i in 60 * 30:
		traffic._process(1.0 / 60.0)
		for w: Traffic.Driver in wrecks:
			var sep := w.pos - d.pos
			if sep.length_squared() < 36.0 and Traffic._boxes_overlap(d, w, Vector2(sep.x, sep.z)):
				overlap = true
		if d.lane != hint.lane and d.s - d.length * 0.5 > hint.span.y:
			passed = true
		if passed and d.lane == hint.lane and d.move_state == Manners.Move.FOLLOW:
			returned = true
			break
	if not passed or not returned or overlap or not signalled.has(Manners.MoveReason.OBSTACLE) \
			or not signalled.has(Manners.MoveReason.SCENE_RETURN):
		problems.append("minor bypass: passed %s, returned %s, overlap %s, signalled %s" %
				[passed, returned, overlap, signalled])
	else:
		digest.append("minor bypass and return both signalled with no overlap")
	traffic.census_move_start = Callable()
	traffic.remove(d)


## A race can start with a scene still standing. A town car in its queue stays solid. A racer off the
## recovery ladder (Kebabulo's quick `race_knot`) keeps its squeeze; one on the ladder, whose
## squeezes only the ladder grants, changes lane and drives out past the wrecks within RACER_PAST_MOST s.
func _check_racer_squeeze(traffic: Traffic) -> void:
	const RACER_PAST_MOST := 45.0
	var hint: Manners.SceneHint = traffic.scene_hint
	var g := traffic.graph
	traffic.player_pos = Vector3(hint.span.x, 0.0, -12.0)
	traffic.player_on_road = true
	for racer: bool in [false, true]:
		var d := traffic.add_car(hint.edge, hint.lane, hint.span.x - 12.0, 0, Color.WHITE)
		if racer:
			d.race_accel = 4.0
			traffic.race_to(d, g.e_b[hint.edge], g.distances_to(g.e_b[hint.edge]))
			d.race_knot = 3.0
		d.squeeze = 2.0
		traffic._drive(d, 1.0 / 60.0)
		if racer and d.squeeze <= 0.0:
			problems.append("scene queue: a racer lost the squeeze that takes it past a live scene")
		elif not racer and d.squeeze > 0.0:
			problems.append("scene queue: a town car could drive through the queue behind a scene")
		traffic.remove(d)
	var r := traffic.add_car(hint.edge, hint.lane, hint.span.x - 12.0, 0, Color.WHITE)
	r.race_accel = 4.0
	traffic.race_to(r, g.e_b[hint.edge], g.distances_to(g.e_b[hint.edge]))
	var t := 0.0
	while t < RACER_PAST_MOST and r.edge == hint.edge and r.s <= hint.span.y:
		traffic._process(1.0 / 60.0)
		t += 1.0 / 60.0
	if r.edge == hint.edge and r.s <= hint.span.y:
		problems.append("scene queue: a racer still stands behind a live scene after %.0f s" % RACER_PAST_MOST)
	traffic.remove(r)


func _check_scene_departures(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var traffic: Traffic = made[1]
	await process_frame
	var cs := _scenes(made[0], traffic, map)
	cs.setup(7)
	for kind: String in ["delivery", "tow"]:
		if not cs.place(Vector2(450.0, 1.6), Vector2.RIGHT, true, Vector2(515.0, 3.2), kind):
			problems.append("%s release: could not place fixture" % kind)
			continue
		var d: Traffic.Driver = cs.scene["van"] if kind == "delivery" else cs.scene["tow_truck"]
		var advance: Callable
		if kind == "delivery":
			cs.scene["age"] = cs.scene["stay"]
			advance = cs._delivery_step
		else:
			cs._start_load()
			cs._load_step(CrashScenes.TOW_LOAD_TIME)
			cs.scene["tow_wait"] = 0.0
			advance = cs._tow_step.bind(0.0, 0.0)
		var pose := d.pos
		var heading := d.yaw
		traffic.player_pos = pose
		traffic.player_yaw = heading
		traffic.player_on_road = true
		advance.call()
		if not d.parked or d.hazard or d.indicator != Traffic.Indicator.LEFT:
			problems.append("%s release: hazards did not hand off to a stationary left signal" % kind)
		cs._clock += CrashScenes.RELEASE_SIGNAL - 0.05
		traffic.player_pos += Vector3(0.0, 0.0, -50.0)
		advance.call()
		if not d.parked:
			problems.append("%s release: left without the full signal lead" % kind)
		traffic.player_pos = pose
		cs._clock += 0.1
		advance.call()
		if not d.parked or d.pos != pose:
			problems.append("%s release: the parked vehicle emerged through the player" % kind)
		traffic.player_pos = pose - Vector3(12.0, 0.0, 0.0)
		traffic.player_vel = Vector3(13.0, 0.0, 0.0)
		advance.call()
		if not d.parked:
			problems.append("%s release: pulled out across the approaching player's swept path" % kind)
		traffic.player_pos = pose - Vector3(0.0, 0.0, 50.0)
		traffic.player_vel = Vector3.ZERO
		var front := traffic.add_car(d.edge, d.lane, d.s + 5.0, 0, Color.WHITE)
		advance.call()
		if not d.parked:
			problems.append("%s release: entered an occupied forward corridor" % kind)
		traffic.remove(front)
		advance.call()
		if d.parked or d.persistent or d.near_occupant >= 0 or d.pos.distance_to(pose) > 0.05:
			problems.append("%s release: the cleared lane did not take ownership at the parked pose" % kind)
		cs.clear()
		traffic.remove(d)
	digest.append("tow and delivery wait for signal, player and forward clearance")
	cs.queue_free()
	traffic.cam.queue_free()
	traffic.queue_free()
	await process_frame


func _check_timer(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	await process_frame
	var cs := _scenes(g, traffic, map)
	var pos := [Vector3(60.0, 0.0, 1.6)]
	var speed := [0.0]
	cs.vehicle = func() -> Array: return [pos[0], speed[0], false]
	cs.log_on = verbose
	cs.delivery_share = 0.0
	cs.setup(11)
	var initial := cs.wait
	for i in 200:
		cs.step(CrashScenes.TICK)
	if cs.wait != initial or not cs.scene.is_empty():
		problems.append("timer: stopped time spent an ordinary opportunity")
	speed[0] = 30.0
	var t := 0.0
	while t < CrashScenes.FIRST.y + 4.0 and cs.scene.is_empty():
		t += CrashScenes.TICK
		pos[0].x += 2.5 * CrashScenes.TICK
		cs.step(CrashScenes.TICK)
	if cs.scene.is_empty() or t < CrashScenes.FIRST.x:
		problems.append("timer: no scene in the first moving interval (%.1f s)" % t)
	else:
		var mid: Vector2 = cs.scene["mid"]
		var ahead: float = mid.x - pos[0].x
		var window := RoadRules.LOOKAHEAD * (30.0 / 3.6)
		if ahead < window.x - 3.0 or ahead > window.y + 3.0:
			problems.append("timer: the scene %.0f m ahead, outside %s" % [ahead, window])
		if cs.wait > 0.0:
			problems.append("timer: an unseen placement spent the ordinary opportunity")
		pos[0].x = mid.x
		_scene_view(traffic, pos[0])
		await process_frame
		cs.step(CrashScenes.TICK)
		cs.step(CrashScenes.TICK)
		if cs.wait < CrashScenes.GAP.x or cs.wait > CrashScenes.GAP.y:
			problems.append("timer: readable action did not start the ordinary gap")
		pos[0].x = mid.x + CrashScenes.PASSED_DISTANCE + 4.0
		_scene_view(traffic, pos[0])
		cs.step(CrashScenes.TICK)
		pos[0].x += 2.5
		cs.step(CrashScenes.TICK)
		if not cs.scene.is_empty():
			problems.append("timer: the passed scene kept the slot after leaving view")
		if cs.wait < CrashScenes.GAP.x - 2.0 or cs.wait > CrashScenes.GAP.y:
			problems.append("timer: clearing a witnessed scene reset its gap")
	digest.append("timer: first in %.0f moving s, ordinary wait starts at exposure" % t)

	# Snow (F 2026-12-11: "cars should crash more often"): the next scene comes sooner, never later.
	cs.snow = 1.0
	for i in 50:
		var w := cs.next_gap()
		if w > CrashScenes.GAP.y * (1.0 - CrashScenes.SNOW_SOONER) + 0.01 or w < CrashScenes.GAP.x * (1.0 - CrashScenes.SNOW_SOONER) - 0.01:
			problems.append("timer: on snow the next scene waits %.0f s (want %.0f-%.0f)" % [w, CrashScenes.GAP.x * 0.5, CrashScenes.GAP.y * 0.5])
			break
	cs.snow = 0.0
	cs.clear()
	_scene_view(traffic, Vector3(9000.0, 0.0, 0.0))
	await _check_van_countdown(cs, pos, digest)
	cs.clear()
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## The beat (docs/design/eventful-drives.md, step 1): a race, a chase, the lesson or a story scene
## takes an unseen scene away, nothing stands at an entrance, a seen kind rests, a missed one returns.
func _check_beat(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var traffic: Traffic = made[1]
	await process_frame
	var cs := _scenes(made[0], traffic, map)
	var pos := [Vector3(60.0, 0.0, 1.6)]
	var hush := [false]
	cs.vehicle = func() -> Array: return [pos[0], 40.0, false]
	cs.hushed = func() -> bool: return hush[0]
	cs.setup(11)
	var spot := Vector2(500.0, 1.6)
	var from := Vector2(400.0, 1.6)

	cs.place(from, Vector2.RIGHT, true, spot, "crash")
	hush[0] = true
	_scene_view(traffic, Vector3(spot.x, 0.0, spot.y))
	cs.step(CrashScenes.TICK)
	if cs.scene.is_empty():
		problems.append("beat: a scene vanished before the player's eyes when a race began")
	_scene_view(traffic, Vector3(9000.0, 0.0, 0.0))
	cs.step(CrashScenes.TICK)
	if not cs.scene.is_empty():
		problems.append("beat: an unseen scene stayed on the road when a race began")
	cs.clear()
	hush[0] = false

	# Entrances: every spot refused, then every spot free.
	for blocked: bool in [true, false]:
		cs.entrance_near = func(_at: Vector2, reach: float) -> bool: return blocked and reach >= CrashScenes.ENTRANCE_CLEAR
		cs._recency = RoadRules.Recency.new()
		cs.setup(11)
		pos[0].x = 60.0
		var ticks := 0
		while cs.scene.is_empty() and ticks < int((CrashScenes.FIRST.y + 10.0) / CrashScenes.TICK):
			ticks += 1
			pos[0].x = 60.0 + fmod(ticks * 2.5 * CrashScenes.TICK, 600.0)
			cs.step(CrashScenes.TICK)
		if cs.scene.is_empty() != blocked:
			problems.append("beat: %s" % ("a scene stands at an entrance" if blocked else "no scene with the entrances far away"))
		cs.clear()

	# The memory: what was seen is not drawn again, what was missed is.
	cs.taxi_share = 0.3
	cs.tow_share = 0.3
	cs.minor_share = 0.2
	cs.delivery_share = 0.1
	cs._recency = RoadRules.Recency.new()
	cs.setup(11)
	cs._recency.observe(true, 1.0, cs._exposure_family("taxi"), spot, true)
	var drawn := {}
	for i in 300:
		cs._next_kind = {true: "", false: ""}
		drawn[cs._due_kind(true)] = true
		drawn[cs._due_kind(false)] = true
	if drawn.has("taxi") or not drawn.has_all(["tow", "crash", "delivery", "minor_crash"]):
		problems.append("beat: after a seen taxi check the draws are %s" % [drawn.keys()])
	for kind: String in ["crash", "crash_tow", "tow"]:
		cs._recency.reset_action()
		cs._recency.observe(true, 1.0, cs._exposure_family(kind), spot, true)
	cs._next_kind = {true: "", false: ""}
	cs.sober_share = 0.0
	if cs._due_kind(true) != "" or cs._due_kind(false) == "":
		problems.append("beat: with every big kind seen a big one came, or no small one did")
	cs._recency.advance(RoadRules.Recency.KIND_GAP, false)
	if cs._due_kind(true) == "":
		problems.append("beat: the big kinds never came back")
	digest.append("beat: quiet, entrances and the memory of kinds")
	cs.clear()

	# The police chase the player saw go past: its end is the next big scene, for a while, in the same paint.
	cs._recency = RoadRules.Recency.new()
	cs._next_kind = {true: "tow", false: ""}
	var paint := Color(Traffic.PASAT_PAINT[2])
	var police := ScenePolice.new()
	police.traffic = traffic
	cs.police = police
	cs.caught_paint(paint)
	_want_beat(cs._due_kind(true) == CrashScenes.CAUGHT and cs._due_kind(false) != CrashScenes.CAUGHT, "the chase's end is not the next big scene")
	_want_beat(cs.place(from, Vector2.RIGHT, true, spot, CrashScenes.CAUGHT), "the chase's end found no place")
	if not cs.scene.is_empty():
		var held: Traffic.Driver = cs.scene["drivers"][1]
		_want_beat(held.kind == Traffic.Kind.TAXI and held.shape == Models.TAXI_PASAT and held.paint == paint, "another car was caught")
		_want_beat(cs.scene["people"].size() == CrashScenes.CAUGHT_PEOPLE.size(), "the caught car's people are missing")
		cs.clear()
		_want_beat(cs._due_kind(true) == CrashScenes.CAUGHT, "a missed end did not come again")
		cs.place(from, Vector2.RIGHT, true, spot, CrashScenes.CAUGHT)
		_scene_view(traffic, Vector3(spot.x, 0.0, spot.y))
		pos[0].x = spot.x - 15.0
		await process_frame
		for i in 8:
			cs.step(CrashScenes.TICK)
		_want_beat(cs._due_kind(true) != CrashScenes.CAUGHT, "the chase ends twice")
		cs.clear()
	cs.caught_paint(paint)
	cs._recency = RoadRules.Recency.new()
	cs._clock += CrashScenes.CAUGHT_LIFE
	_want_beat(cs._due_kind(true) != CrashScenes.CAUGHT, "the chase's end came long after it")
	cs.police = null
	police.free()
	digest.append("the chased car is found once, in its own paint")
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## police.gd's cars for a scene: a patrol car from the traffic's pool, and its leaving.
class ScenePolice extends Node:
	var traffic: Traffic

	func scene_car(e: int, lane: int, s: float, at: Vector3, yaw: float, shape: int) -> Traffic.Driver:
		var d := traffic.add_police(e, lane, s, shape)
		traffic.park(d, e, s, at, yaw, lane)
		return d

	func scene_leave(d: Traffic.Driver) -> void:
		traffic.remove(d)


func _want_beat(ok: bool, problem: String) -> void:
	if not ok:
		problems.append("beat: " + problem)


## The walkers' footway of the parcels' street: a band 2.2 to 4.2 m from its right kerb.
class BandWalkers extends Fakes.Walkers:
	var from := 0.0

	func on_footway(p: Vector2, margin := 1.0) -> bool:
		return footway and absf(p.y - (from + 3.2)) < 1.0 + margin


## Steps 3, 4 and 6: the scooter stop, the clamp, the dog, the two stalls and the dig, on the right kerb and (one-way) on the left: whole figures inside the
## stage, the turn only once somebody watches, the clamp on the car's wheel, the car in no lane, nothing left.
func _check_city_guard(cs: CrashScenes, g: LaneGraph, traffic: Traffic, walkers: Node3D, left: bool,
		digest: PackedStringArray) -> void:
	var stage := cs.pavement
	for kind: String in ["scooter_stop", "clamp", "dog", "tills", "dig", "manhole"]:
		var name := "%s (%s kerb)" % [kind, "left" if left else "right"]
		var lay := Pavement.layout(g, 0, 500.0, left, kind)
		var room: Vector2 = lay["room"]
		var spot := {"e": 0, "lane": 0, "s0": 500.0 - room.x, "span": room.x * 2.0, "lay": lay,
				"kind": kind, "route_generation": 0, "route_revision": 0}
		var free: int = traffic._free_slots[Traffic.Kind.CAR].size()
		cs._start_exposure(kind)
		if not cs._place_prepared(spot, Vector2(440.0, 1.6), kind):
			problems.append("%s: not placed" % name)
			continue
		if kind == "dog" and not left:
			_check_mouth(cs, 0, stage.figure(0))
		var inside := func(p: Vector3, deep: float) -> bool:
			var rel := Vector2(p.x, p.z) - (lay["kerb"] as Vector2)
			var v := rel.dot(lay["out"])
			return absf(rel.dot(lay["along"])) <= room.x and v >= 0.15 and v <= deep - 0.15
		var stray := false
		for i in 60 * 10:
			stage.animate(1.0 / 60.0, Vector3(486.0, 0.0, 1.6), 8.0, false)
			for k in walkers.scenes:
				stray = stray or not inside.call(walkers.scenes[k], room.y)
		if stage.beat != Pavement.Beat.WAIT:
			problems.append("%s: played with nobody watching" % name)
		var ran := false
		var pops := [0, 0]
		var raised := [false, false]
		var lift := 0.0
		var all_up := false
		for i in 60 * 12:
			stage.animate(1.0 / 60.0, Vector3(486.0, 0.0, 1.6), 8.0, true)
			for k in walkers.scenes:
				var in_gap: bool = not inside.call(walkers.scenes[k], room.y)
				ran = ran or in_gap
				stray = stray or not inside.call(walkers.scenes[k], room.y + Pavement.GAP)
				if in_gap and (kind != "clamp" or k != 1 or i > 60 * 6):
					stray = true
			if stage.beat == Pavement.Beat.ACT and kind == "manhole" and stage._t < Pavement.MANHOLE_TOGETHER:
				for k in 2:
					var p: Vector3 = walkers.scenes.get(k, Vector3.DOWN * 2.0)
					var chest := p.y >= -0.9
					pops[k] += int(chest and not raised[k])
					raised[k] = chest
			if stage.beat == Pavement.Beat.ACT and kind == "dig" and stage._draws:
				var buf := stage.props._buf
				lift = maxf(lift, buf[39] - buf[38] * Pavement.StageProps.STICK - 0.3)
				var up := 0
				for k in range(1, stage.crew):
					up += int(walkers.scenes[k].y > stage.figure(k).y + 0.05)
				all_up = all_up or up == stage.crew - 1
		if stray:
			problems.append("%s: somebody left the stage, or stands in the walkers' gap" % name)
		if stage.beat != Pavement.Beat.AFTER:
			problems.append("%s: nothing happened in front of the player" % name)
		if not stage.props.visible:
			problems.append("%s: no prop to see" % name)
		if kind == "tills":
			_check_tills(stage, lay, name)
		elif kind == "dog":
			_check_dog(stage, lay, name)
		elif kind == "dig":
			_check_dig(stage, lay, name)
			if absf(lift - 1.3) > 0.08 or not all_up or not stage._shown_loot:
				problems.append("%s: first lift %.2f m, crew reacted %s, find shown %s" % [name, lift, all_up, stage._shown_loot])
		elif kind == "manhole":
			_check_manhole(stage, lay, pops, name)
		if kind == "clamp":
			var d: Traffic.Driver = cs.scene["drivers"][0]
			var held := Vector3(stage.props._buf[3], 0.0, stage.props._buf[11])
			var fwd := Vector3(-sin(d.yaw), 0.0, -cos(d.yaw))
			var rel := held - Vector3(d.pos.x, 0.0, d.pos.z)
			if absf(rel.dot(fwd) - Pavement.CAR_AXLE) > 0.05 or absf(absf(rel.dot(fwd.cross(Vector3.UP))) - d.size.x * 0.5) > 0.1:
				problems.append("%s: the clamp is not on a wheel (%s from the car)" % [name, rel])
			if d.reg >= 0 or not traffic.lane_free(0, 0, 480.0, 520.0, 0.0):
				problems.append("%s: the car on the pavement blocks the lane" % name)
			for side: float in [-0.5, 0.5]:
				for end: float in [-0.5, 0.5]:
					var corner := d.pos + fwd * d.size.z * end + fwd.cross(Vector3.UP) * d.size.x * side
					var v := (Vector2(corner.x, corner.z) - (lay["kerb"] as Vector2)).dot(lay["out"])
					if v < 0.0 or v > Pavement.STRIP + 0.1:
						problems.append("%s: the car's corner is %.2f m from the kerb" % [name, v])
		cs.clear()
		if not stage._solid_box.disabled or stage.soft.boxes.active():
			problems.append("%s: a cleared scene left something to drive into" % name)
		if stage.props.visible or not walkers.scenes.is_empty() or traffic._free_slots[Traffic.Kind.CAR].size() != free:
			problems.append("%s: a cleared scene left its props, people or car" % name)
	digest.append("kerb scenes including dig and manhole %s" % ("left" if left else "right"))


## Through two of her rounds the lady is first at the second stall and then back in the first one's line, and
## whoever stands has room: no two of the seven in one place.
func _check_tills(stage: Pavement, lay: Dictionary, name: String) -> void:
	var first := false
	var back := false
	var tight := INF
	for i in 60 * 18:
		stage.animate(1.0 / 60.0, Vector3(486.0, 0.0, 1.6), 8.0, true)
		var x := func(k: int) -> float:
			var p := stage.figure(k)
			return (Vector2(p.x, p.z) - (lay["kerb"] as Vector2)).dot(lay["way"])
		first = first or (x.call(0) > x.call(4) + 0.4 and x.call(0) < Pavement.STALL.x)
		back = back or (first and x.call(0) < 0.0)
		for a in 7:
			for b in range(a + 1, 7):
				if a > 0:  # she squeezes past them
					tight = minf(tight, stage.figure(a).distance_to(stage.figure(b)))
	if not first or not back:
		problems.append("%s: the lady was %s" % [name, "never first at the second stall" if not first else "never back for seconds"])
	if tight < 0.4:
		problems.append("%s: two people stand %.2f m apart" % [name, tight])


## The bag is in the dog's mouth and not under a wheel or a wall, the courier never catches him.
func _check_dog(stage: Pavement, lay: Dictionary, name: String) -> void:
	var near := INF
	var lost := false
	var out_of := 0.0
	for i in 60 * 20:
		stage.animate(1.0 / 60.0, Vector3(486.0, 0.0, 1.6), 8.0, true)
		var buf := stage.props._buf
		var dog := Vector2(buf[3], buf[11])
		var bag := Vector2(buf[19], buf[27])
		near = minf(near, dog.distance_to(Vector2(stage.figure(0).x, stage.figure(0).z)))
		lost = lost or absf(dog.distance_to(bag) - Pavement.DOG_MOUTH.x) > 0.05
		var v := (bag - (lay["kerb"] as Vector2)).dot(lay["out"])
		out_of = maxf(out_of, maxf(-v, v - Pavement.STRIP))
	if lost or near < 0.65 or out_of > 0.35:
		problems.append("%s: bag %s, courier %.2f m from the dog, bag %.2f m off the stage" % [name,
				"dropped" if lost else "held", near, out_of])


## After the first lift the arm holds together, the bucket digs and tips, and one supervisor directs at a time.
func _check_dig(stage: Pavement, lay: Dictionary, name: String) -> void:
	var from_kerb := func(p: Vector3) -> float: return (Vector2(p.x, p.z) - (lay["kerb"] as Vector2)).dot(lay["out"])
	var low := INF
	var high := -INF
	var torn := 0.0
	var spilt := false
	var full := 0
	var crowd := 0
	for i in 60 * 14:
		stage.animate(1.0 / 60.0, Vector3(486.0, 0.0, 1.6), 8.0, true)
		if not stage._draws:
			continue  # it is drawn every other tick
		var buf := stage.props._buf
		# The stick hangs on the boom's end, the bucket on the stick's.
		var tip := func(k: int, length: float) -> Vector3:
			return Vector3(buf[k * 16 + 3] - buf[k * 16 + 2] * length, buf[k * 16 + 7] - buf[k * 16 + 6] * length,
					buf[k * 16 + 11] - buf[k * 16 + 10] * length)
		torn = maxf(torn, (tip.call(1, Pavement.StageProps.BOOM) as Vector3).distance_to(Vector3(buf[35], buf[39], buf[43])))
		var bucket: Vector3 = tip.call(2, Pavement.StageProps.STICK)
		var along := (Vector2(bucket.x, bucket.z) - (lay["kerb"] as Vector2)).dot(lay["way"])
		var wanted: Vector2 = Pavement.bucket_at(fposmod(stage._t / Pavement.ROUND_TIME, 1.0))[0]
		torn = maxf(torn, Vector2(along, bucket.y).distance_to(wanted))
		low = minf(low, bucket.y)
		high = maxf(high, bucket.y)
		var laden := absf(buf[2 * 16 + 12] - Pavement.StageProps.BUCKET_FULL.r) < 0.01
		full += int(laden)
		spilt = spilt or (laden and along > 2.0) or absf(from_kerb.call(bucket) - Pavement.DIGGER_AT.y) > 0.01
		var up := 0
		for k in range(1, stage.crew):
			up += int(stage.walkers.scenes[k].y > stage.figure(k).y + 0.05)
		crowd = maxi(crowd, up)
	if torn > 0.03 or spilt or full == 0:
		problems.append("%s: the arm is %.2f m off its hinges or its round, %d frames with earth%s" % [name, torn, full, ", spilt" if spilt else ""])
	if low < 0.15 or low > 0.4 or high < 1.5:
		problems.append("%s: the bucket goes from %.2f to %.2f m" % [name, low, high])
	if crowd != 1:
		problems.append("%s: %d direct at once" % [name, crowd])
	var boxes: Array = stage.soft.boxes.boxes
	if boxes.size() != Pavement.BARRIERS.size() + 1 or stage._solid_box.disabled:
		problems.append("%s: %d loose pieces, the digger %s" % [name, boxes.size(), "a ghost" if stage._solid_box.disabled else "solid"])
	var solid := stage._solid.global_transform
	for side: float in [-0.5, 0.5]:
		var v: float = from_kerb.call(solid * Vector3(Pavement.DIGGER_BOX.x * side, 0.0, 0.0))
		if v < 0.4 or v > Pavement.DIG_ROOM.y:
			problems.append("%s: the digger's side is %.2f m from the kerb" % [name, v])
	_check_loose_strip(boxes, lay, name)


func _check_manhole(stage: Pavement, lay: Dictionary, pops: Array, name: String) -> void:
	var boxes: Array = stage.soft.boxes.boxes
	if pops != [2, 2] or stage.walkers.scenes.size() != 2 or not stage._shown_loot:
		problems.append("%s: pops %s, workers up %d, find shown %s" % [name, pops, stage.walkers.scenes.size(), stage._shown_loot])
	if boxes.size() != Pavement.CONES.size() or not stage._solid_box.disabled:
		problems.append("%s: expected loose cones and no solid body" % name)
	_check_loose_strip(boxes, lay, name)
	var room: Vector2 = lay["room"]
	for p: Vector2 in Pavement.MANHOLES:
		var reach := Pavement.MANHOLE_RADIUS
		if absf(p.x) + reach > room.x or p.y - reach < 0.0 or p.y + reach > room.y:
			problems.append("%s: the opening crosses its strip" % name)
	if not is_equal_approx(Pavement.MANHOLES[0].distance_to(Pavement.MANHOLES[1]), 2.5):
		problems.append("%s: the workers should rise 2.5 m apart" % name)


func _check_loose_strip(boxes: Array, lay: Dictionary, name: String) -> void:
	var room: Vector2 = lay["room"]
	for b: LooseBoxes.Box in boxes:
		for x: float in [-0.5, 0.5]:
			for z: float in [-0.5, 0.5]:
				var p := b.at + b.turn * Vector3(b.size.x * x, 0.0, b.size.z * z)
				var rel := Vector2(p.x, p.z) - (lay["kerb"] as Vector2)
				var across := rel.dot(lay["out"])
				if across < 0.0 or across > room.y or absf(rel.dot(lay["along"])) > room.x or b.state != LooseBoxes.State.RESTING:
					problems.append("%s: loose furniture outside its strip" % name)
					return


## Where a street has no room for a van, every kind beside the kerb gets its try once, then the draw again.
func _check_beside_order(cs: CrashScenes) -> void:
	cs.hour = func() -> float: return 12.0
	# The order holds also in a build that ships with a kind switched off (its _SHARE at 0).
	for share: StringName in [&"parcels_share", &"scooter_stop_share", &"clamp_share", &"dog_share", &"tills_share", &"dig_share", &"manhole_share"]:
		cs.set(share, 0.25)
	var firsts := {}
	for round_no in 40:
		var tried := []
		var kind := cs._kind_without_a_lane("delivery")
		firsts[kind] = true
		while not kind.is_empty() and tried.size() < 9:
			tried.append(kind)
			kind = cs._kind_without_a_lane(kind)
		tried.sort()
		var all := Pavement.KINDS.duplicate()
		all.sort()
		if tried != all:
			problems.append("beside the kerb: tried %s of %s" % [tried, all])
			return
	if firsts.size() != Pavement.KINDS.size():
		problems.append("beside the kerb: the same kinds always come first (%s)" % [firsts.keys()])


## Works are separate weighted families in both the first draw and the fallback, with real off-switches.
func _check_works_draw(cs: CrashScenes, digest: PackedStringArray) -> void:
	cs._recency = RoadRules.Recency.new()
	cs.setup(12)
	cs.manhole_share = cs.dig_share  # it ships switched off; the rule for two kinds of works holds all the same
	var hour := [12.0]
	cs.hour = func() -> float: return hour[0]
	var draws := {}
	for i in 3000:
		cs._next_kind[false] = ""
		var kind := cs._due_kind(false)
		draws[kind] = int(draws.get(kind, 0)) + 1
	for kind: String in ["dig", "manhole"]:
		var ratio := float(draws.get(kind, 0)) / maxf(1.0, draws.get("parcels", 0))
		if ratio < 1.65 or ratio > 2.35:
			problems.append("%s: %.2f draws per ordinary family, expected about two" % [kind, ratio])
		var other := "manhole" if kind == "dig" else "dig"
		cs._recency = RoadRules.Recency.new()
		cs._recency.observe(true, 1.0, cs._exposure_family(kind), Vector2.ZERO, false)
		var works_only := {"dig": cs._small_shares()["dig"], "manhole": cs._small_shares()["manhole"]}
		if cs._draw_family(works_only, works_only.keys()) != other:
			problems.append("%s: its rest also put %s to rest" % [kind, other])
	for test: Array in [[6.99, false, false], [7.0, true, true], [21.5, true, true],
			[22.0, false, true], [23.99, false, true], [24.0, false, false], [0.0, false, false]]:
		hour[0] = test[0]
		var shares := cs._small_shares()
		if (shares["dig"] > 0.0) != test[1] or (shares["manhole"] > 0.0) != test[2]:
			problems.append("road works: wrong hours at %.2f" % test[0])
	hour[0] = 12.0
	cs.dig_share = 0.0
	cs.manhole_share = 0.0
	cs._next_kind[false] = "dig"
	if cs._due_kind(false) in ["dig", "manhole"] or cs._kind_without_a_lane("delivery") in ["dig", "manhole"]:
		problems.append("road works: a zero-share family was drawn")
	cs.dig_share = CrashScenes.DIG_SHARE
	cs.manhole_share = CrashScenes.MANHOLE_SHARE
	var stage := cs.pavement
	var schedule := cs._rng.state
	var choices := {}
	for i in 30:
		stage._loot = stage._next_find()
		stage._shown_loot = false
		var size := stage._loot_bag.size()
		stage._next_find()
		if stage._loot_bag.size() != size or choices.has(stage._loot):
			problems.append("road works: a missed find spent a ticket or a find repeated before the bag emptied")
			break
		choices[stage._loot] = true
		stage._reveal_find()
		stage._reveal_find()
		if stage._loot_bag.size() != size - 1:
			problems.append("road works: revealing a find should spend exactly one ticket")
		if choices.size() == Pavement.FINDS.size():
			choices.clear()
	if cs._rng.state != schedule:
		problems.append("road works: the find bag advanced the scheduling RNG")
	digest.append("works weights, separate rests, evening hours and five finds before repeat")


func _check_parcels(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	await process_frame
	g.e_lanes[0] = 1
	g.e_class[0] = 3
	var kerb := g.lane_offset(0, 0) + g.e_lw[0] * 0.5
	var cs := _scenes(g, traffic, map)
	cs.walkers.queue_free()
	var walkers := BandWalkers.new()
	walkers.from = kerb
	root.add_child(walkers)
	cs.walkers = walkers
	var soft := SoftThings.new()
	soft.set_physics_process(false)
	root.add_child(soft)
	var lamps := WetStreaks.new()
	var in_sight := [true]
	var in_shade := [false]
	cs.pavement.graph = g
	cs.pavement.map = map
	cs.pavement.join(walkers, soft, null, traffic, lamps, func(at: Vector3, from: Vector3) -> bool: return bool(in_sight[0]) or (at == from and not in_shade[0]))
	var player := [Vector3(440.0, 0.0, 1.6), 0.0]
	cs.vehicle = func() -> Array: return [player[0], player[1], false]
	cs.setup(7)
	# --parcels= compares a drive with and without the avalanche: no other kerb kind may fill its place.
	var bench := _scenes(g, traffic, map)
	var ctx := GameCtx.new()
	ctx.traffic = traffic
	ctx.graph = g
	ctx.map = map
	ctx.hour = func() -> float: return 12.0
	var game := StartupMain.new()
	ctx.flags = StartupMain.DevFlags.new()
	ctx.flags.m = game
	ctx.flags.parse_with(PackedStringArray(["--parcels=1"]))
	bench.pavement = cs.pavement
	bench.install(ctx)
	var shares := bench._small_shares()
	for kind: String in CrashScenes.Pavement.KINDS:
		if shares[kind] != (1.0 if kind == "parcels" else 0.0):
			problems.append("--parcels=1: the share of %s is %.2f" % [kind, shares[kind]])
	bench.queue_free()
	game.wet_streaks.free()
	game.free()

	var at := Vector2(500.0, kerb)
	var from := Vector2(440.0, 1.6)

	# The rules of the room, one broken at a time.
	var refuse := func(why: String) -> void:
		if cs.place(from, Vector2.RIGHT, true, at, "parcels"):
			problems.append("parcels: placed %s" % why)
			cs.clear()
	walkers.footway = false
	refuse.call("without a pavement")
	walkers.footway = true
	walkers.from = kerb - 1.2
	refuse.call("on the walkers' footway")
	walkers.from = kerb
	cs.pavement.standing_near = func(_at: Vector3, _reach: float) -> bool: return true
	refuse.call("where people stand")
	cs.pavement.standing_near = Callable()
	map.set("under_crown", true)
	refuse.call("under a tree")
	map.set("under_crown", false)
	in_sight[0] = false
	in_shade[0] = true
	refuse.call("behind a tree's crown")
	in_sight[0] = true
	in_shade[0] = false
	var lamp_root := Node3D.new()
	var heads := PackedFloat32Array()
	for x in range(300, 700, 6):  # a dense row: the placing tries other spots along the street
		heads.append_array([float(x), 7.0, kerb - 0.8, 0.0, 1.0, 1.0, 1.0])
	lamp_root.set_meta(&"wet_lamps", heads)
	lamps.add_sector(lamp_root)
	refuse.call("on a street lamp")
	lamps._on_root_gone(lamp_root.get_instance_id())
	lamp_root.free()
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(200.0, 6.0, 0.4)
	wall.add_child(shape)
	root.add_child(wall)
	wall.global_position = Vector3(500.0, 3.0, kerb + 2.6)
	await physics_frame
	await physics_frame
	refuse.call("with a wall in the walkers' gap")
	wall.global_position.z = kerb + 5.0
	await physics_frame
	await physics_frame

	if not cs.place(from, Vector2.RIGHT, true, at, "parcels"):
		problems.append("parcels: a free pavement on a one-lane street got no scene")
	elif traffic.scene_hint.edge >= 0:
		problems.append("parcels: the traffic was told of a blocked lane")
	else:
		var stage := cs.pavement
		var boxes: Array = soft.boxes.boxes
		_scene_view(traffic, Vector3(500.0, 0.0, 0.0))
		player[0] = Vector3(484.0, 0.0, 1.6)
		if not cs._lead_visible(player[0]):
			problems.append("parcels: a courier in plain view is not seen")
		in_sight[0] = false
		if cs._lead_visible(player[0]):
			problems.append("parcels: a courier behind the roofs counts as seen")
		in_sight[0] = true
		_scene_view(traffic, Vector3(9000.0, 0.0, 0.0))
		for i in 60 * 10:
			stage.animate(1.0 / 60.0, player[0], 8.0, false)
		if stage.beat != Pavement.Beat.WAIT:
			problems.append("parcels: the stack went over with nobody watching")
		player[1] = 8.0
		for i in 60 * 5:
			stage.animate(1.0 / 60.0, player[0], 8.0, true)
			soft.step(1.0 / 60.0)
		if stage.beat != Pavement.Beat.AFTER:
			problems.append("parcels: the stack never went over in front of the player")
		var in_gutter := 0
		for b: LooseBoxes.Box in boxes:
			var across := b.at.z - kerb
			var reach := 0.5 * Vector2(b.size.x, maxf(b.size.y, b.size.z)).length()
			var flat := maxf(absf(b.turn.x.y), maxf(absf(b.turn.y.y), absf(b.turn.z.y)))
			if b.state != LooseBoxes.State.RESTING or absf(b.at.y - b.half_height()) > 0.02 or flat < 0.999:
				problems.append("parcels: a box does not lie flat on the ground (%s, tilt %.3f)" % [b.at, flat])
			if absf(b.at.x - 500.0) > Pavement.ALONG or across + reach > Pavement.STRIP or across - reach < -Pavement.ROADSIDE:
				problems.append("parcels: a box left the stage (%.1f m along, %.1f m from the kerb)" % [b.at.x - 500.0, across])
			in_gutter += int(across < 0.0)
		if in_gutter < 2:
			problems.append("parcels: %d boxes in the gutter, nothing to drive through" % in_gutter)
		if stage.lead().z - kerb > Pavement.STRIP:
			problems.append("parcels: the courier stands in the walkers' gap")

		# The player's car along the kerb at 12 m/s, then a town car, then one box thrown at the wall.
		var car := Fakes.Car.new()
		root.add_child(car)
		car.vel = Vector3(12.0, 0.0, 0.0)
		for i in 60 * 3:
			var x := 490.0 + minf(12.0 * i / 60.0, 24.0)
			car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0.0, kerb - 1.2))
			soft.boxes.step(1.0 / 60.0, car if x < 514.0 else null, Vector2(0.9, 2.0))
		if soft.boxes.hits < 2:
			problems.append("parcels: the player's car sent %d boxes flying" % soft.boxes.hits)
		var b0: LooseBoxes.Box = boxes[0]
		b0.at = Vector3(560.0, b0.half_height(), kerb - 0.9)
		b0.state = LooseBoxes.State.RESTING
		var d := traffic.add_car(0, 0, 560.0, 0, Color.WHITE)
		soft.boxes.step(0.2, null, Vector2.ONE)
		if b0.state != LooseBoxes.State.FLYING:
			problems.append("parcels: a town car drove through a box")
		traffic.remove(d)
		soft.boxes._kick(b0, Vector2(0.0, 14.0), null)
		for i in 60 * 4:
			soft.boxes.step(1.0 / 60.0, null, Vector2.ONE)
		if b0.at.z > kerb + 4.8:
			problems.append("parcels: a box flew through the wall")
		for b: LooseBoxes.Box in boxes:
			if b.state != LooseBoxes.State.RESTING:
				problems.append("parcels: a box never came to rest")
		digest.append("parcels: %d boxes, %d in the gutter, %d sent flying" % [boxes.size(), in_gutter, soft.boxes.hits])
		car.queue_free()
		cs.clear()
		if soft.boxes.active() or not walkers.scenes.is_empty():
			problems.append("parcels: a cleared scene left boxes or its courier")
	if Pavement.open("parcels", 2.0) or not Pavement.open("parcels", 11.0):
		problems.append("parcels: couriers at night, or none by day")
	for left: bool in [false, true]:
		g.e_reverse[0] = -1
		_check_city_guard(cs, g, traffic, walkers, left, digest)
	_check_beside_order(cs)
	_check_works_draw(cs, digest)
	wall.queue_free()
	lamps.free()
	soft.queue_free()
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## Run the real route guide and scene clocks, with random delivery scenes disabled.
func _check_van_countdown(cs: CrashScenes, pos: Array, digest: PackedStringArray) -> void:
	var hud := Fakes.Hud.new()
	hud.heading = Vector2.RIGHT
	var guide := TargetRoute.new(hud, cs.graph)
	root.add_child(guide)
	guide.set_process(false)
	cs.guide = guide
	cs.delivery_share = 0.0
	cs.vehicle = func() -> Array: return [pos[0], 43.2, hud.flying]
	var hush := [false]
	cs.hushed = func() -> bool: return bool(hush[0])
	var delay_ticks := ceili(CrashScenes.VAN_DELAY / CrashScenes.TICK)
	var goal := Vector2(1100.0, 1.6)
	var start := Vector2(60.0, 1.6)

	# The main star stands in for a pin only while the guide runs, and the guide hushes scenes, so
	# every case here shows its pin.
	for owner: String in ["jobs", "", TargetRoute.OWNER]:
		_van_start(cs, guide, hud, goal, start, owner, pos)
		var ordinary := cs.wait
		_van_steps(cs, guide, hud, pos, delay_ticks)
		var leg := guide.leg()
		if leg["goal"] != goal or float(leg["left"]) < CrashScenes.LONG_LEG or hud.route_owner != owner:
			problems.append("R02: owner %s should report its long destination and road metres, got %s" % [str([owner]), leg])
		if not cs.scene.is_empty() or not is_equal_approx(cs.wait, ordinary - delay_ticks * CrashScenes.TICK):
			problems.append("R06: owner %s moved the ordinary countdown or placed the van early" % str([owner]))
		_van_steps(cs, guide, hud, pos, 2)
		_expect_van(cs, "R02 long leg for owner %s" % str([owner]))

	# Start at 850 m. The deadline passes during a hush, after the car is below 800 m.
	goal.x = 1030.0
	_van_start(cs, guide, hud, goal, goal - Vector2(850.0, 0.0), TargetRoute.OWNER, pos)
	hush[0] = true
	_van_steps(cs, guide, hud, pos, delay_ticks + 8, 12.0)
	if not cs.scene.is_empty():
		problems.append("R03: the van appeared during the hush")
	hush[0] = false
	hud.flying = true
	_van_steps(cs, guide, hud, pos, 1)
	if not cs.scene.is_empty():
		problems.append("R03: the van appeared during the temporary loss of the road route in flight")
	hud.flying = false
	_van_steps(cs, guide, hud, pos, 4, 12.0)
	_expect_van(cs, "R03: a leg starting at 850 m kept the van below 800 m")
	digest.append("850 m leg kept its van at %.0f m left" % guide.leg()["left"])

	# Cancelling or reaching the destination drops only the van, even if the guide is not reticked.
	for reached: bool in [false, true]:
		goal.x += 60.0
		_van_start(cs, guide, hud, goal, start, TargetRoute.OWNER, pos)
		var ordinary := cs.wait
		_van_steps(cs, guide, hud, pos, 4)
		if reached:
			hud.car_at = goal
		else:
			hud.markers.set_target(Vector2.INF, Color.WHITE)
			cs.step(CrashScenes.TICK)
		_van_steps(cs, guide, hud, pos, delay_ticks + 2)
		var ticks := delay_ticks + 6 + (0 if reached else 1)
		if not cs.scene.is_empty() or not is_equal_approx(cs.wait, ordinary - ticks * CrashScenes.TICK):
			problems.append("R06: %s a leg changed the ordinary countdown" % ("completing" if reached else "cancelling"))

	# A better road measurement can cross the threshold without changing the destination.
	var short_goal := Vector2(820.0, 1.6)
	_van_start(cs, guide, hud, short_goal, start, TargetRoute.OWNER, pos)
	_van_steps(cs, guide, hud, pos, delay_ticks + 2)
	var short_leg := guide.leg()
	if not cs.scene.is_empty() or float(short_leg["left"]) >= CrashScenes.LONG_LEG:
		problems.append("R06: the short first measurement should leave the scene empty")
	# The accepted route is corrected to a longer one (target_route.gd's one shared track).
	var longer := PackedVector2Array([start, Vector2(320.0, 1.6), Vector2(500.0, 250.0), Vector2(700.0, 1.6), short_goal])
	guide._main.set_route(longer, PackedInt32Array())
	hud.set_minimap_route(longer, Color.WHITE, TargetRoute.OWNER)
	_van_steps(cs, guide, hud, pos, delay_ticks + 2)
	if guide.leg().get("id") != short_leg.get("id") or float(guide.leg()["left"]) < CrashScenes.LONG_LEG:
		problems.append("R06: the route correction should measure longer on the same leg")
	_expect_van(cs, "R06: the corrected long route qualified on the same leg")

	# A tracked target moves far enough for another actual search, but has already had its van.
	goal.x = 1090.0
	_van_start(cs, guide, hud, goal, start, TargetRoute.OWNER, pos, "track:1")
	var ordinary := cs.wait
	_van_steps(cs, guide, hud, pos, delay_ticks + 2)
	_expect_van(cs, "R07: initial moving target")
	var id: int = guide.leg().get("id", 0)
	var searches := guide.searches
	if not cs.scene.is_empty():
		var van: Traffic.Driver = cs.scene["van"]
		pos[0] = van.pos
		_scene_view(cs.traffic, van.pos)
		await process_frame
		cs.step(CrashScenes.TICK)
		cs.step(CrashScenes.TICK)
		if cs._van_stage != CrashScenes.VanStage.EXPOSED:
			problems.append("R07: the visible van did not fulfil its promise")
		cs.clear()
		_scene_view(cs.traffic, Vector3(9000.0, 0.0, 0.0))
		await process_frame
		if cs._van_stage != CrashScenes.VanStage.FULFILLED or cs.wait < ordinary - (delay_ticks + 4) * CrashScenes.TICK:
			problems.append("R06: clearing the van shortened the ordinary wait")
	goal.x += 70.0
	hud.markers.set_target(goal, Color.WHITE, "track:1", true)
	_van_steps(cs, guide, hud, pos, delay_ticks + 2)
	if guide.searches <= searches or guide.leg().get("id") != id or not cs.scene.is_empty():
		problems.append("R07: a moving target must re-search without starting another van leg")
		cs.clear()
	cs._recency.advance(RoadRules.Recency.KIND_GAP, true)
	hud.markers.set_target(goal, Color.WHITE, "track:2", true)
	_van_steps(cs, guide, hud, pos, delay_ticks + 2)
	if guide.leg().get("id") == id:
		problems.append("R07: re-selecting the same destination must start a new leg")
	_expect_van(cs, "R07: re-selected destination")

	# An occupied scene slot holds a due van without evicting the ordinary scene.
	_van_start(cs, guide, hud, goal, start, "jobs", pos)
	if not cs.place(start, Vector2.RIGHT, true, Vector2(400.0, 1.6), "crash"):
		problems.append("van countdown: could not set up the ordinary scene")
	else:
		_van_steps(cs, guide, hud, pos, delay_ticks + 2)
		if cs.scene.get("kind", "") != "crash":
			problems.append("van countdown: the due van replaced an active scene")
		else:
			cs.scene["age"] = cs.scene["life"]
			_van_steps(cs, guide, hud, pos, 3)
			_expect_van(cs, "van countdown: the due van took the slot once it was free")
	_van_start(cs, guide, hud, goal, start, "jobs", pos)
	_van_steps(cs, guide, hud, pos, delay_ticks + 1)
	if cs._pending.is_empty():
		problems.append("a due van should prepare its road placement before spawning")
	hud.set_minimap_route(PackedVector2Array([start, Vector2(160.0, 2.0), goal]), Color.WHITE, "jobs")
	_van_steps(cs, guide, hud, pos, 1)
	if not cs._pending.is_empty() or not cs.scene.is_empty() or cs._van_stage != CrashScenes.VanStage.ELIGIBLE:
		problems.append("a same-destination reroute spent the pending van before it could be seen")
	_van_steps(cs, guide, hud, pos, ceili(CrashScenes.UNSEEN_RETRY.y / CrashScenes.TICK) + 2)
	_expect_van(cs, "same-destination van can retry against the new revision")

	if not cs.scene.is_empty():
		var original := cs.placed
		var leg_id := cs._van_leg
		# Measured again, the way still passes the van: it stays, on the new route.
		var before := int(cs.scene["route_revision"])
		hud.set_minimap_route(PackedVector2Array([start, Vector2(225.0, 5.0), goal]), Color.WHITE, "jobs")
		_van_steps(cs, guide, hud, pos, 1)
		if cs.scene.is_empty() or int(cs.scene["route_revision"]) == before or cs._van_stage != CrashScenes.VanStage.PLACED:
			problems.append("a reroute along the same street took an unseen van away")
		var guided := cs.guide
		cs.guide = null
		if not cs.scene.is_empty() and cs._off_route(cs.scene):
			problems.append("an unseen scene went while no route was measured")
		cs.guide = guided
		if not cs.scene.is_empty():
			var middle: Vector2 = cs.scene["mid"]
			cs.scene["route_revision"] = before
			hud.markers.destination = middle + Vector2(5.0, 0.0)
			guide._measured_goal = hud.markers.destination
			if not cs._off_route(cs.scene):
				problems.append("an unseen scene stayed on the new destination")
			hud.markers.destination = goal
			guide._measured_goal = goal
		hud.set_minimap_route(PackedVector2Array([start, start + Vector2(0.0, 150.0), goal + Vector2(0.0, 150.0), goal]), Color.WHITE, "jobs")
		_van_steps(cs, guide, hud, pos, 1)
		if not cs.scene.is_empty() or cs._van_stage != CrashScenes.VanStage.ELIGIBLE:
			problems.append("a placed offscreen van stayed on an invalidated route (stage %d, saved %d, current %d, seen %s)" %
					[cs._van_stage, cs.scene.get("route_revision", -1), guide.leg().get("revision", -1), cs.seen()])
		hud.set_minimap_route(PackedVector2Array([start, Vector2(225.0, 5.0), goal]), Color.WHITE, "jobs")
		_van_steps(cs, guide, hud, pos, ceili(CrashScenes.UNSEEN_RETRY.y / CrashScenes.TICK) + 2)
		if cs._van_leg != leg_id or cs.placed != original + 1 or cs._van_stage != CrashScenes.VanStage.PLACED:
			problems.append("a placed offscreen van did not retry on the same leg")

	_van_start(cs, guide, hud, goal, start, "jobs", pos)
	var peer := RoadRules.Recency.new()
	peer.reset_action()
	cs.peers = [func() -> Dictionary: return peer.status(false, true)] as Array[Callable]
	_van_steps(cs, guide, hud, pos, delay_ticks + 4)
	if not cs.scene.is_empty() or not cs._pending.is_empty():
		problems.append("a peer's small moment nobody has seen yet should keep a due van out of the road with reporting disabled")
	cs.peers = []
	_van_steps(cs, guide, hud, pos, ceili(CrashScenes.UNSEEN_RETRY.y / CrashScenes.TICK) + 2)
	_expect_van(cs, "a due van can use the slot after its peer clears")

	cs._van_attempts = CrashScenes.VAN_ATTEMPTS - 1
	cs._retry(true)
	if cs._van_wait < CrashScenes.UNSEEN_RETRY.x or cs._van_wait > CrashScenes.UNSEEN_RETRY.y:
		problems.append("the driving leg retry had no minimum spacing")
	cs._van_attempts += 1
	cs._retry(true)
	if cs._van_stage != CrashScenes.VanStage.ENDED or cs._van_wait < INF:
		problems.append("the driving leg did not stop retrying at its attempt limit")

	cs.guide = null
	guide.free()
	hud.free()


func _van_start(cs: CrashScenes, guide: TargetRoute, hud: Fakes.Hud, goal: Vector2, start: Vector2, owner: String, pos: Array, source := "") -> void:
	cs.clear()
	cs._recency = RoadRules.Recency.new()
	cs.setup(11)
	hud.markers.set_target(Vector2.INF, Color.WHITE)
	guide.tick(CrashScenes.TICK)
	hud.markers.set_target(goal, Color.WHITE, source, source != "")
	hud.clear_minimap_route(hud.route_owner)
	hud.car_at = start
	pos[0] = Vector3(start.x, 0.0, start.y)
	if owner != TargetRoute.OWNER:
		hud.set_minimap_route(PackedVector2Array([start, goal]), Color.WHITE, owner)


func _van_steps(cs: CrashScenes, guide: TargetRoute, hud: Fakes.Hud, pos: Array, ticks: int, speed := 0.0) -> void:
	for i in ticks:
		hud.car_at.x += speed * CrashScenes.TICK
		pos[0] = Vector3(hud.car_at.x, 0.0, hud.car_at.y)
		guide.tick(CrashScenes.TICK)
		cs.step(CrashScenes.TICK)


func _expect_van(cs: CrashScenes, detail: String) -> void:
	if cs.scene.get("kind", "") != "delivery":
		problems.append("%s, got %s" % [detail, cs.scene.get("kind", "no scene")])
		return
	var traffic := cs.traffic as Traffic
	var van := cs.scene["drivers"][0] as Traffic.Driver
	traffic._write()
	if van.kind != Traffic.Kind.VAN or not van.hazard or not van.active 			or traffic._buf[Traffic.Kind.VAN][van.slot * 16 + 15] != van.shape + 8:
		problems.append(detail + ": the live delivery van lost its hazard mode")
