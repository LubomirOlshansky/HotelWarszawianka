extends SceneTree
## Road life (scripts/road_life.gd, road_rules.gd, crash_scenes.gd's taxi check; F 2026-11-23,
## docs/design/road-life.md): its rules headless, from the committed map data and dialogue.json:
##   1. the rules (road_rules.gd): the respect floor keeps an opened ladder rung open; a hit costs
##      10 only at fault (not standing, not the ambulance into the back of the car); blocking
##      counts only moving, 4 s, with room to pull aside; giving way needs a lane change or a slow
##      car; the honk at a green;
##   2. the words: every taxi check speaker (officer, driver, passenger, onlooker) and Odholowanie
##      speaker (operator, guard, owner, onlooker) has 3+ lines,
##      every road_life tag its lines ({n} in the respect toasts), KEBAB FM's taxi_check, ambulance,
##      ambulance_hit and tow lines name {street}; Polish and English, bubbles under 70 characters, no
##      real brand;
##   3. the taxi check's layout on 60 seeded spots of the real lane graph: the patrol car behind
##      the taxi in the kerb lane without overlapping, nobody inside a car, the passenger and the
##      onlooker off the carriageway;
##   4. on a straight two-lane road with the real traffic: a taxi check (a TAXI from the pool, 0
##      draw calls of its own) is passed by six cars going round it, and the taxi is back in the
##      pool after clear();
##   5. the ambulance on that road (the police pool's shape 2, through a stand-in police): it
##      comes up behind the player's car and the toast warns; a player who moves to the kerb lane
##      is passed and gains 3; one who keeps on at 30 km/h on an empty road is gone round (no
##      thanks, no loss); one who keeps on while parked cars fill the kerb lane (no way round)
##      loses 3; it reaches the hospital at the road's end and goes back to the pool; a hit at
##      fault costs 10, near the floor what is left over it, at the floor nothing; its siren
##      follows it and stops at the end. Both emergency vehicles have a nearby toast and radio
##      announcement. The HUD has no emergency vehicle edge marker;
##   6. road life stage 2, the laweta: the VAN family's four shapes have the same parts (family()),
##      the shares add up; the Odholowanie's layout on 60 real-graph spots (the car behind the
##      laweta without overlapping, nobody inside either, the guard, the owner and the onlooker on
##      the footway); the lift's path starts at the car and ends where the loaded shape draws its
##      car; on the test road the player coming near starts the lift, the car goes back to its pool,
##      the laweta turns loaded, pulls out and drives off as traffic, the scene's pools come back;
##   7. stage 3, the wreck towed: a fender bender with a laweta in the ambulance's place (its
##      operator in the paramedic's) keeps the hit car and the laweta apart on 60 real spots, and
##      on the test road the laweta takes the hit car away the same way.
##   8. the police after someone else (street_pursuit.gd): on the test road the Pasatini and the patrol
##      come from behind and pass the player close together, the Pasatini slowed by no siren, with no
##      toast, radio or respect; both cars leave out of sight, the emergency slot is theirs alone, none
##      sets off without a spare police unit, and one over in view puts its lights off first.
##   9. boars and the column: lane braking and release, flee and timeout, both column endings,
##      yielding, quiet, the police pool, respite and bilingual lines.
## Prints "check_road_life: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_road_life.gd [-- --verbose]

const CrashScenes := preload("res://scripts/crash_scenes.gd")
const RoadLife := preload("res://scripts/road_life.gd")
const Pursuit := preload("res://scripts/street_pursuit.gd")
const BoarCrossing := preload("res://scripts/boar_crossing.gd")
const Motorcade := preload("res://scripts/motorcade.gd")
const RoofCargo := preload("res://scripts/roof_cargo.gd")
const Kamikaze := preload("res://scripts/kamikaze_taxi.gd")
const RoofModels := preload("res://scripts/roof_models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const Hud := preload("res://scripts/hud.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Ladder := preload("res://scripts/ladder.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Manners := preload("res://scripts/traffic_manners.gd")
const Sfx := preload("res://scripts/sfx.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Fakes := preload("res://tools/fakes.gd")
const Models := preload("res://scripts/models.gd")
const Tiers := preload("res://scripts/tiers.gd")
const BUBBLE := 70
## A road of 300 + 500 m, and one that turns off it at 300 m.
const PASS_NODES: Array[Vector2] = [Vector2(0, 0), Vector2(300, 0), Vector2(800, 0), Vector2(300, 700)]


## police.gd for the ambulance: its car from the pool, lights on; and its leaving.
class Police extends Node:
	var traffic: Node3D
	var phase := 0

	## police.gd's scene_car: a patrol car (or the ambulance) parked at a scene, lights on.
	func scene_car(e: int, lane: int, s: float, at: Vector3, yaw: float, shape: int):
		var d = traffic.add_police(e, lane, s, shape)
		if d != null:
			traffic.park(d, e, s, at, yaw, lane)
			traffic.set_lights(d, true)
		return d

	func ambulance_car(e: int, lane: int, s: float):
		var d = traffic.add_police(e, lane, s, 2)
		if d != null:
			traffic.set_lights(d, true)
		return d

	func scene_leave(d) -> void:
		if d != null and d.active:
			traffic.remove(d)

	## Units left for a chase of the player: false, and no pursuit sets off (police.gd PURSUIT_SPARE).
	var spare := true

	func pursuit_car(e: int, lane: int, s: float):
		var d = traffic.add_police(e, lane, s) if spare else null
		if d != null:
			traffic.set_lights(d, true)
		return d

	func pursuit_leave(d) -> void:
		scene_leave(d)


## What road_life.gd's install reads (game_ctx.gd's fields it uses).
class Ctx extends RefCounted:
	var data := {}
	var jobs: Node
	var tod: Node
	var traffic: Node3D
	var police: Node
	var graph: RefCounted
	var dialogue: Node
	var radio: Node
	var hud: CanvasLayer
	var wallet: Node
	var sfx: Node
	var car: Node3D
	var vehicle: Callable
	var bubbles: Control
	var missions: Node
	var flags: Variant
	var hour: Callable


var problems: Array[String] = []
var verbose := false


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	_check_rules(digest)
	_check_lines(digest)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	_check_taxi_spots(g, digest)
	await _check_taxi_traffic(map, digest)
	var real_hud := Hud.new()
	_want(not real_hud.has_method("ambulance_edge"), "the HUD still exposes an emergency vehicle edge marker")
	real_hud.free()
	await _check_ambulance(map, digest, "aside")
	await _check_ambulance(map, digest, "round")
	await _check_ambulance(map, digest, "blocked")
	await _check_blocking_interruptions(map)
	await _check_tunnel_block(map, g)
	await _check_tunnel_encounter(map, g)
	await _check_green_horn(map, true)
	await _check_green_horn(map, false)
	await _check_ambulance(map, digest, "fire")
	await _check_hit(map, digest)
	await _check_fire_hit(map, digest)
	_check_tow_shapes(digest)
	_check_tow_spots(g, digest)
	_check_wreck_tow_spots(g, digest)
	await _check_tow_traffic(map, digest, "tow")
	await _check_tow_traffic(map, digest, "crash_tow")
	_check_dress_shapes(digest)
	await _check_delivery(map, digest)
	await _check_sober(map, digest, 0.0, "stop")
	await _check_sober(map, digest, 0.5, "stop")
	await _check_sober(map, digest, 0.0, "past")
	await _check_sober(map, digest, 0.5, "stop", 120)
	await _check_pursuit(map, digest)
	await _check_pursuit_ends(map, digest)
	await _check_boar_crossing(map, digest)
	await _check_motorcade(map, digest)
	await _check_wedding(map, digest)
	await _check_elka(map, digest)
	await _check_elka_stall(map, digest)
	var slope := RoofSlope.new()
	root.add_child(slope)
	await _check_roof(slope, digest)
	slope.queue_free()
	await _check_kamikaze(map, digest)
	await _check_street_placements(map, digest)
	await _check_passes(map)
	if problems.is_empty():
		print("check_road_life: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_road_life: %d problems" % problems.size())
		quit(1)


# --- 1. the rules ------------------------------------------------------------------------------

func _check_rules(digest: PackedStringArray) -> void:
	var t0 := Ladder.threshold(0)
	var t1 := Ladder.threshold(1)
	_want(Rules.respect_floor(0) == 0, "floor at 0 respect is %d" % Rules.respect_floor(0))
	_want(Rules.respect_floor(t1 + 5) == t1, "floor at %d is %d (want rung 1's %d)" % [t1 + 5, Rules.respect_floor(t1 + 5), t1])
	_want(Rules.loss_from(t1 + 5, Rules.HIT_LOSS) == 5, "a hit at %d takes %d (want 5: rung 1 stays open)" % [t1 + 5, Rules.loss_from(t1 + 5, Rules.HIT_LOSS)])
	_want(Rules.loss_from(t1, Rules.HIT_LOSS) == 0, "a hit right at rung 1's respect takes %d (want 0)" % Rules.loss_from(t1, Rules.HIT_LOSS))
	_want(Rules.loss_from(t0 + 50, Rules.HIT_LOSS) == mini(Rules.HIT_LOSS, 50), "a hit 50 over rung 0 takes %d" % Rules.loss_from(t0 + 50, Rules.HIT_LOSS))
	var fwd := Vector2(1, 0)
	var ahead := Rules.relative(Vector2.ZERO, fwd, Vector2(20, 0.5))
	_want(Rules.in_way(ahead, fwd, fwd), "a car 20 m ahead in its lane is not in its way")
	_want(not Rules.in_way(Rules.relative(Vector2.ZERO, fwd, Vector2(20, 3.2)), fwd, fwd), "a car in the next lane is in its way")
	_want(not Rules.in_way(ahead, fwd, -fwd), "an oncoming car is in its way")
	_want(not Rules.in_way(Rules.relative(Vector2.ZERO, fwd, Vector2(-8, 0)), fwd, fwd), "a car behind it is in its way")
	# The hit: lost speed driving into it is the player's fault; standing, or it from behind, not.
	_want(Rules.at_fault(6.0, 8.0, Vector2(-5.0, 0.4), 10.0), "driving into the ambulance's back is not at fault")
	_want(not Rules.at_fault(6.0, 0.3, Vector2(-5.0, 0.4), 10.0), "a standing car is at fault")
	_want(not Rules.at_fault(4.0, 5.0, Vector2(4.0, 0.3), 14.0), "the ambulance into the car's back counts as the player's fault")
	_want(not Rules.at_fault(1.0, 8.0, Vector2(-5.0, 0.4), 10.0), "a brush under BUMP is at fault")
	_want(Rules.blocking_time(3.75, 0.25, true, 4.2, 2) >= Rules.BLOCK_TIME, "four seconds at 4.2 m/s must count")
	_want(Rules.blocking_time(3.75, 0.25, true, 4.19, 2) == 0.0, "going below 4.2 m/s must reset the hold")
	_want(Rules.blocking_time(3.75, 0.25, true, 8.0, 1) == 0.0, "one lane must reset the hold")
	_want(Rules.blocking_time(2.75, 0.25, true, 8.0, 2) < Rules.BLOCK_TIME, "three seconds must stay below the threshold")
	_want(Rules.gave_way(0, 1, 9.0) and Rules.gave_way(0, 0, 2.0) and not Rules.gave_way(0, 0, 9.0), "gave_way's three cases")
	# S7a one-slot rule: two owners' prepared moments never both activate, whatever their times.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711
	var both := 0
	var neither := 0
	for i in 400:
		var t := float(rng.randi_range(0, 3))
		var a := Rules.prepare_site("crash_scenes", rng.randi_range(0, 9), Vector2(i, 0.0), t)
		var b := Rules.prepare_site("road_life", rng.randi_range(0, 9), Vector2(i, 200.0), t + float(rng.randi_range(0, 1)))
		var ra := Rules.Recency.new()
		var rb := Rules.Recency.new()
		var a_ok := Rules.may_activate(a, ra, [rb.status(false, false, b)])
		var b_ok := Rules.may_activate(b, rb, [ra.status(false, false, a)])
		both += int(a_ok and b_ok)
		neither += int(not a_ok and not b_ok)
	_want(both == 0 and neither == 0, "prepared peers: %d pairs both activated, %d neither (want exactly one each)" % [both, neither])
	var quiet := Rules.Recency.new()
	_want(not Rules.may_activate(Rules.prepare_site("crash_scenes", 1, Vector2.ZERO, 0.0), Rules.Recency.new(), [quiet.status(true)]),
			"a big moment activated while a peer's big one is on")
	_beat_rules()
	_want(Rules.honk_at_green(3.0, 4.0, 7.0), "no honk 3 s into a green, 4 m from the line, a car 7 m behind")
	_want(not Rules.honk_at_green(1.0, 4.0, 7.0) and not Rules.honk_at_green(3.0, 30.0, 7.0) and not Rules.honk_at_green(3.0, 4.0, 20.0),
			"a honk too soon, too far from the line or with nobody behind")
	# Road life 2026-11-26, the sobriety check: waved in from behind, in its lane or the next; a stop
	# by the officer; passing on; what the breathalyser reads.
	_want(Rules.sober_near(-20.0, 1.0) and Rules.sober_near(-5.0, 3.5) and not Rules.sober_near(-40.0, 1.0) and not Rules.sober_near(-5.0, 7.0),
			"sober_near's zone")
	_want(Rules.sober_stopped(-6.0, 0.5) and not Rules.sober_stopped(-6.0, 4.0) and not Rules.sober_stopped(-20.0, 0.5), "sober_stopped's cases")
	_want(Rules.sober_passed(8.0, 2.0) and not Rules.sober_passed(-8.0, 2.0) and not Rules.sober_passed(8.0, 12.0), "sober_passed's cases")
	_want(Rules.promil(0.0) == 0.0 and Rules.promil(0.02) == 0.0 and Rules.promil(0.04) >= Rules.SOBER_MIN_PROMIL and is_equal_approx(Rules.promil(0.5), 0.7),
			"promil: 0 sober, a trace 0, half tipsy 0.7 (got %.2f)" % Rules.promil(0.5))
	_want(CrashScenes.is_night(22.0) and CrashScenes.is_night(3.0) and not CrashScenes.is_night(12.0) and not CrashScenes.is_night(20.5), "is_night's hours")
	digest.append("rules ok (floor %d at %d)" % [Rules.respect_floor(t1 + 5), t1 + 5])


## The beat (docs/design/eventful-drives.md, step 1): sizes space themselves, a seen kind rests, a
## missed one may come back, and a red light is no quiet road.
func _beat_rules() -> void:
	var me := Rules.Recency.new()
	var peer := Rules.Recency.new()
	_want(Rules.room_for(false, me, [peer.status(true)]), "a peer's big moment that is still on silences the small ones")
	peer.observe(true, 1.0, &"crash", Vector2.ZERO, true)
	_want(not Rules.room_for(false, me, [peer.status(true)]), "a small moment lands together with a big one")
	peer.advance(Rules.APART + 1.0, true)
	_want(Rules.room_for(false, me, [peer.status(true)]), "a small moment waits longer than APART for a big one")
	_want(not Rules.room_for(true, me, [peer.status(false)]), "two big moments inside MAJOR_GAP")
	peer.advance(Rules.Recency.MAJOR_GAP.y, false)
	_want(not Rules.room_for(true, me, [peer.status(false)]), "standing still counted towards MAJOR_GAP")
	peer.advance(Rules.Recency.MAJOR_GAP.y, true)
	_want(Rules.room_for(true, me, [peer.status(false)]), "no big moment after MAJOR_GAP moving seconds")

	# One small moment staged and unseen holds the others, but not for ever.
	peer = Rules.Recency.new()
	peer.reset_action()
	_want(not Rules.room_for(false, me, [peer.status(false, true)]), "two unseen small moments at once")
	peer.advance(Rules.WAITING_SECONDS + 1.0, true)
	_want(Rules.room_for(false, me, [peer.status(false, true)]), "an unseen small moment blocks the street for good")

	# The memory of kinds.
	peer.observe(true, Rules.VISIBLE_SECONDS * 0.5, &"van", Vector2.ZERO, false)
	peer.observe(false, 1.0, &"van", Vector2.ZERO, false)
	_want(peer.rested(&"van"), "a glimpse counted as seen, so a missed moment can not come back")
	peer.observe(true, 1.0, &"van", Vector2.ZERO, false)
	peer.advance(Rules.Recency.KIND_GAP - 1.0, true)
	_want(not peer.rested(&"van") and peer.rested(&"tow"), "a seen kind may repeat inside KIND_GAP, or another kind rests with it")
	peer.advance(2.0, false)
	_want(peer.rested(&"van"), "a seen kind never comes back")

	# Everyone asks everyone else, never themselves; a switched-off owner is no peer.
	var owners: Array = [PeerFake.new(), null, PeerFake.new(), PeerFake.new()]
	var quiet_test := func() -> bool: return true
	Rules.introduce(owners, quiet_test)
	for owner: PeerFake in owners.filter(func(o: Variant) -> bool: return o != null):
		_want(owner.peers.size() == 2 and not owner.peers.has(Callable(owner, "moment_status")) and owner.hushed == quiet_test,
				"introduce() left an owner alone, asking itself or without the quiet test")


class PeerFake:
	var hushed: Callable
	var peers: Array[Callable] = []

	func moment_status() -> Dictionary:
		return {}


func _want(ok: bool, problem: String) -> void:
	if not ok:
		problems.append("rules: " + problem)


# --- 2. the words ------------------------------------------------------------------------------

func _check_lines(digest: PackedStringArray) -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var banned: Array = []
	for k in ["names", "rejected"]:
		banned.append_array(deny.get(k, []))
	for group: String in ["boar_crossing", "motorcade"]:
		var lines: Array = all.get(group, [])
		_want(lines.size() >= 8, "%s needs at least eight bilingual lines" % group)
		for line: Array in lines:
			_line_ok(group, line, banned, 29 if group == "boar_crossing" else BUBBLE)
	var motorcade := {}
	for line: Array in all["motorcade"]:
		var tag: String = line[2].get("only", "") if line.size() > 2 else ""
		var fits: Array = motorcade.get(tag, [false, false])
		var moving := Dialogue.caption(line, true)
		for i in 2:
			fits[i] = fits[i] or str(moving[i]).length() <= Dialogue.Chatter.PASS_CHARS
		motorcade[tag] = fits
	for tag: String in motorcade:
		_want(motorcade[tag].all(func(fits: bool) -> bool: return fits), "LANG-03: motorcade %s needs a short caption in both languages" % tag)
	var counts := {}
	for group: String in ["taxi_check", "tow_scene", "road_life", "delivery_scene", "sober_check", "caught_scene"]:
		var by_tag := {}
		for l: Array in all.get(group, []):
			var only: String = (l[2] as Dictionary).get("only", "") if l.size() > 2 else ""
			by_tag[only] = int(by_tag.get(only, 0)) + 1
			_line_ok(group, l, banned)
			if only in ["amb_thanks", "amb_block", "amb_hit", "fire_thanks", "fire_block", "fire_hit", "wed_guest", "toast_sober", "toast_drunk", "toast_passed"] \
					and (not String(l[0]).contains("{n}") or not String(l[1]).contains("{n}")):
				problems.append("%s: a respect toast without {n}: %s" % [group, l[0]])
		if by_tag.has(""):
			problems.append("%s: %d lines without a tag" % [group, by_tag[""]])
		counts[group] = by_tag
	for tag: String in ["hail", "hail_thanks"]:
		if int(counts["taxi_check"].get(tag, 0)) < 2:
			problems.append("taxi_check: %d %s lines (want 2+)" % [int(counts["taxi_check"].get(tag, 0)), tag])
	for p: Array in CrashScenes.TAXI_PEOPLE:
		if int(counts["taxi_check"].get(p[0], 0)) < 3:
			problems.append("taxi_check: %d lines for %s (want 3+)" % [int(counts["taxi_check"].get(p[0], 0)), p[0]])
	for p: Array in CrashScenes.TOW_PEOPLE:
		if int(counts["tow_scene"].get(p[0], 0)) < 3:
			problems.append("tow_scene: %d lines for %s (want 3+)" % [int(counts["tow_scene"].get(p[0], 0)), p[0]])
	for p: Array in CrashScenes.CAUGHT_PEOPLE:
		if int(counts["caught_scene"].get(p[0], 0)) < 3:
			problems.append("caught_scene: %d lines for %s (want 3+)" % [int(counts["caught_scene"].get(p[0], 0)), p[0]])
	for tag: String in ["amb_behind", "amb_thanks", "amb_block", "amb_hit", "medic_block", "medic_hit", "medic_thanks", "green",
			"fire_behind", "fire_thanks", "fire_block", "fire_hit", "fireman_block", "fireman_hit", "fireman_thanks",
			"elka_instructor", "elka_learner", "elka_honked", "stall_learner", "stall_instructor", "wedding", "wedding_guest", "wed_guest",
			"roof_honked", "roof_bumped"] + RoofModels.kinds().map(func(kind: StringName) -> String: return "roof_" + kind):
		if not counts["road_life"].has(tag):
			problems.append("road_life: no line for %s" % tag)
	for p: Array in CrashScenes.DELIVERY_PEOPLE + [["honked"]]:
		if int(counts["delivery_scene"].get(p[0], 0)) < 3:
			problems.append("delivery_scene: %d lines for %s (want 3+)" % [int(counts["delivery_scene"].get(p[0], 0)), p[0]])
	for tag: String in ["officer", "waver", "wave", "blow", "sober", "drunk", "passed", "toast_wave", "toast_blow", "toast_sober", "toast_drunk", "toast_passed"]:
		if not counts["sober_check"].has(tag):
			problems.append("sober_check: no line for %s" % tag)
	var radio := {}
	for l: Array in all.get("radio_host", []):
		var only = (l[2] as Dictionary).get("only", "") if l.size() > 2 else ""
		if only in ["taxi_check", "ambulance", "ambulance_hit", "tow", "fire", "sober", "wedding", "caught"]:
			radio[only] = int(radio.get(only, 0)) + 1
			if not String(l[0]).contains("{street}") or not String(l[1]).contains("{street}"):
				problems.append("radio %s line without {street}: %s" % [only, l[0]])
			_line_ok("radio_host", l, banned, 200)
	for tag: String in ["taxi_check", "ambulance", "ambulance_hit", "tow", "fire", "sober", "wedding", "caught"]:
		if int(radio.get(tag, 0)) < 2:
			problems.append("radio_host: %d %s lines (want 2+)" % [int(radio.get(tag, 0)), tag])
	digest.append("lines taxi %d, tow %d, road %d, radio %s" % [all.get("taxi_check", []).size(), all.get("tow_scene", []).size(), all.get("road_life", []).size(), radio])


func _line_ok(group: String, l: Array, banned: Array, most := BUBBLE) -> void:
	if l.size() < 2 or String(l[0]).strip_edges() == "" or String(l[1]).strip_edges() == "":
		problems.append("%s: a line without its Polish or English: %s" % [group, l])
		return
	if String(l[0]).length() >= most or String(l[1]).length() >= most:
		problems.append("%s: over %d characters: %s" % [group, most, l[0]])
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


# --- 3. the taxi check's layout -----------------------------------------------------------------

func _check_taxi_spots(g: LaneGraph, digest: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var found := 0
	for k in 60:
		var from := g.node_pos[rng.randi() % g.node_pos.size()]
		var spot := CrashScenes.pick_spot(g, from, Vector2.UP.rotated(rng.randf_range(-PI, PI)), rng)
		if spot.is_empty():
			continue
		found += 1
		var lay := CrashScenes.layout(g, spot, "taxi")
		var cars: Array = lay["cars"]
		if cars.size() != 2 or cars[0][0] != "police" or cars[1][0] != "taxi":
			problems.append("taxi spot %d: vehicles %s" % [k, cars.map(func(c): return c[0])])
			continue
		var e: int = spot["e"]
		var d := g.direction(e, float(spot["s0"]))
		var gap := (Vector2(cars[1][1].x, cars[1][1].z) - Vector2(cars[0][1].x, cars[0][1].z)).dot(d)
		if gap < (4.7 + 4.6) * 0.5 + 0.5:
			problems.append("taxi spot %d: the patrol car and the taxi %.1f m apart (they overlap)" % [k, gap])
		var people: Array = lay["people"]
		if people.size() != CrashScenes.TAXI_PEOPLE.size():
			problems.append("taxi spot %d: %d people" % [k, people.size()])
			continue
		for i in people.size():
			var p: Vector3 = people[i][0]
			for c: Array in cars:
				var rel := Vector2(p.x - c[1].x, p.z - c[1].z)
				var fwd := Vector2(-sin(c[2]), -cos(c[2]))
				if absf(rel.dot(fwd)) < 2.35 and absf(rel.cross(fwd)) < 0.95:
					problems.append("taxi spot %d: %s stands inside the %s" % [k, CrashScenes.TAXI_PEOPLE[i][0], c[0]])
		# The passenger and the onlooker on the footway: past the kerb.
		var lo := g.lane_offset(e, int(spot["lane"]))
		var kerb := lo + g.e_lw[e] * 0.5
		for i in [3, 4]:
			var p: Vector3 = people[i][0]
			var s := g.project(e, Vector2(p.x, p.z))
			var side := (Vector2(p.x, p.z) - g.point_at(e, s)).dot(Vector2(-g.direction(e, s).y, g.direction(e, s).x))
			if absf(side) < kerb + 1.0:
				problems.append("taxi spot %d: the %s %.1f m from the centre line (kerb at %.1f)" % [k, CrashScenes.TAXI_PEOPLE[i][0], absf(side), kerb])
	if found < 30:
		problems.append("taxi spots: %d of 60 found one (want half)" % found)
	digest.append("taxi layout %d/60 spots" % found)


# --- 4. the taxi check in traffic ----------------------------------------------------------------

func _road(map: Node3D, extra := false, reverse := false) -> Array:
	var gd := {"nodes": [0.0, 0.0, 1200.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 1200.0, 0.0], "k": "primary", "n": 2, "lw": 3.25, "o": 1.6,
				"v": 13.9, "s0": 1.0, "s1": 1199.0, "name": "Testowa"}]}
	if extra:
		gd["nodes"] = [0.0, 0.0, 395.0, 0.0, 1200.0, 0.0, 395.0, 65.0]
		gd["scc"] = [1, 1, 1, 1]
		gd["edges"][0]["p"] = [0.0, 0.0, 395.0, 0.0]
		gd["edges"][0]["s1"] = 391.0
		gd["edges"].append({"a": 1, "b": 2, "p": [395.0, 0.0, 1200.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.25, "o": 1.6, "v": 13.9, "s0": 4.0, "s1": 804.0})
		gd["edges"].append({"a": 1, "b": 3, "p": [395.0, 0.0, 395.0, 65.0], "k": "secondary", "n": 1,
				"lw": 3.25, "o": 1.6, "v": 11.1, "s0": 4.0, "s1": 64.0})
	var city := {}
	if reverse:
		gd["edges"].append({"a": 1, "b": 0, "p": [1200.0, 0.0, 0.0, 0.0], "k": "primary", "n": 2,
				"lw": 3.25, "o": 1.6, "v": 13.9, "s0": 1.0, "s1": 1199.0, "name": "Testowa"})
		city = {"paths": [{"k": "zebra", "p": [402.0, -8.0, 402.0, 8.0], "w": 3.0}]}
	var g := LaneGraph.new(gd, map, city)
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
	traffic.set_meta(&"pool", _drivers(traffic))
	return [g, traffic, cam]


## Every driver the town can use: the waiting ones and the ones out on the road.
func _drivers(traffic: Node3D) -> int:
	return (traffic.get("_free") as Array).size() + (traffic.get("_active") as Array).size()


## A scene is over: no driver was lost on the way. A lost one never drives again, so the town thins
## out over a long session (DR21-G1's night meet, ARCH-1's fire engine). Looking at `active` alone
## cannot see it.
func _pool_whole(traffic: Node3D, what: String) -> void:
	var had: int = traffic.get_meta(&"pool")
	var now := _drivers(traffic)
	if now != had:
		problems.append("%s: %d traffic drivers after it, %d before (lost for good, or returned twice)" % [what, now, had])


func _dialogue() -> Node:
	var dlg := Dialogue.new()
	dlg.bubbles = Fakes.Bubbles.new()
	root.add_child(dlg)
	root.add_child(dlg.bubbles)
	return dlg


## "Pan wolny?!": no hail far off or fast; one near and slow (the ride offered at the passenger);
## never a second; once the ride is taken the passenger leaves the scene and says no more.
func _check_hail(cs, offered: Array, taken: Array, digest: PackedStringArray) -> void:
	if not cs.scene.has("hail"):
		problems.append("hail: a taxi check with hail_share 1 has no hail")
		return
	var p: Vector3 = cs.scene["people"][CrashScenes.PASSENGER][0]
	cs._hail_step([p + Vector3(40.0, 0.0, 0.0), 10.0, false])
	cs._hail_step([p + Vector3(5.0, 0.0, 0.0), 30.0, false])
	cs._hail_step([p + Vector3(5.0, 0.0, 0.0), 10.0, true])
	if cs.hails != 0:
		problems.append("hail: hailed a car far off, fast or flying")
	cs._hail_step([p + Vector3(6.0, 0.0, 2.0), 10.0, false])
	cs._hail_step([p + Vector3(6.0, 0.0, 2.0), 10.0, false])
	if cs.hails != 1 or offered.size() != 1 or cs.hail_offers != 1:
		problems.append("hail: %d hails, %d offers (want 1 each)" % [cs.hails, offered.size()])
	elif (offered[0] as Vector2).distance_to(Vector2(p.x, p.z)) > 0.5:
		problems.append("hail: the ride offered at %s, the passenger at %s" % [offered[0], p])
	var walkers = cs.walkers
	taken[0] = true
	cs._hail_step([p + Vector3(6.0, 0.0, 2.0), 0.0, false])
	if walkers.scenes.has(CrashScenes.PASSENGER) or not bool(cs.scene.get("gone", false)):
		problems.append("hail: the passenger still stands at the check after the ride was taken")
	for k in 24:
		cs.scene["turn"] = k
		cs._talk()
	digest.append("hail: 1 offer near and slow, passenger gone once taken")


func _check_taxi_traffic(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Node3D = made[1]
	await process_frame
	var cs := CrashScenes.new()
	cs.traffic = traffic
	cs.graph = g
	cs.map = map
	cs.walkers = Fakes.Walkers.new()
	root.add_child(cs.walkers)
	cs.dialogue = _dialogue()
	cs.set_process(false)
	root.add_child(cs)
	cs.setup(3)
	# Stage 3, "Pan wolny?!": the passenger always hails here; the ride's offer and its taking are
	# stand-ins (rides.gd's own check plays offer_stranded).
	var offered: Array = []
	var taken := [false]
	cs.hail_share = 1.0
	cs.stranded = func(at: Vector2) -> bool:
		offered.append(at)
		return true
	cs.stranded_on = func() -> bool: return taken[0]
	var taxis0: int = traffic.get("_counts")[1]
	if not cs.place(Vector2(440.0, 1.6), Vector2(1, 0), true, Vector2(520.0, 3.2), "taxi"):
		problems.append("taxi traffic: no taxi check placed on the test road")
		return
	if cs.scene.get("kind", "") != "taxi" or (cs.scene["drivers"] as Array).size() != 1:
		problems.append("taxi traffic: the scene is %s with %d vehicles (want a taxi; no police here)" % [cs.scene.get("kind", ""), (cs.scene["drivers"] as Array).size()])
	if (cs.walkers as Fakes.Walkers).scenes.size() != CrashScenes.TAXI_PEOPLE.size():
		problems.append("taxi traffic: %d people (want %d)" % [(cs.walkers as Fakes.Walkers).scenes.size(), CrashScenes.TAXI_PEOPLE.size()])
	var taxi = cs.scene["drivers"][0]
	if taxi.kind != 1:
		problems.append("taxi traffic: the taxi is of kind %d (want TAXI)" % taxi.kind)
	var lane: int = cs.scene["lane"]
	var cars: Array = []
	for i in 6:
		var n := Node3D.new()
		root.add_child(n)
		var d = traffic.add_node_driver(n, Vector3(1.8, 1.5, 4.4), 0, lane, taxi.s - 180.0 + i * 25.0)
		d.speed_factor = 1.0
		cars.append(d)
	var passed := {}
	var inside := 0
	for f in 60 * 90:
		traffic.call("_process", 1.0 / 60.0)
		for d in cars:
			if d.s > taxi.s + 8.0 and d.s < 1100.0:
				passed[d] = true
			if absf(d.s - taxi.s) < (d.length + taxi.length) * 0.5 and absf(d.off - g.lane_offset(0, lane)) < 1.2:
				inside += 1
		if passed.size() == cars.size():
			break
	if passed.size() < cars.size():
		problems.append("taxi traffic: %d of %d cars got past in 90 s" % [passed.size(), cars.size()])
	_check_hail(cs, offered, taken, digest)
	if inside > 0:
		problems.append("taxi traffic: %d frames with a car inside the taxi" % inside)
	cs.clear()
	if traffic.get("_counts")[1] != taxis0 or taxi.active:
		problems.append("taxi traffic: the taxi is not back in the pool after clear()")
	digest.append("taxi check passed by %d/%d cars" % [passed.size(), cars.size()])
	for d in cars:
		traffic.remove(d)
	_pool_whole(traffic, "taxi_traffic")
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


# --- 5. the ambulance ----------------------------------------------------------------------------

## A road life on the test road with stand-ins; [road life, traffic, player car, wallet, hud, sfx, cam].
func _life(map: Node3D, respect: int, branch := false, reverse := false) -> Array:
	var made := _road(map, branch, reverse)
	var traffic: Node3D = made[1]
	var police := Police.new()
	police.traffic = traffic
	root.add_child(police)
	var ctx := Ctx.new()
	ctx.traffic = traffic
	ctx.police = police
	ctx.graph = made[0]
	ctx.dialogue = _dialogue()
	ctx.hud = Fakes.Hud.new()
	root.add_child(ctx.hud)
	ctx.wallet = Fakes.Wallet.new()
	ctx.wallet.respect = respect
	root.add_child(ctx.wallet)
	ctx.sfx = Fakes.Sfx.new()
	root.add_child(ctx.sfx)
	var radio := Fakes.Radio.new()
	radio.station = 0
	ctx.radio = radio
	root.add_child(radio)
	var car := Node3D.new()
	root.add_child(car)
	ctx.car = car
	var speed := [0.0]
	ctx.vehicle = func() -> Array: return [car.global_position, speed[0] * 3.6, false, speed[0]]
	var life := RoadLife.new()
	if not life.install(ctx):
		problems.append("ambulance: install refused with traffic and police")
	life.hospitals = [{"name": "Szpital Testowy", "pos": Vector3(1195.0, 0.0, 0.0), "children": false}]
	life.honk_on = false
	life.pursuit.on = false  # its own checks send it
	life.crossing.on = false
	life.motorcade.on = false
	life._roof_on = false
	life.fire_share = 0.0
	life.log_on = verbose
	life.set_process(false)
	root.add_child(life)
	life.setup(7)
	return [life, traffic, car, ctx.wallet, ctx.hud, ctx.sfx, made[2], speed, radio]


## `living`: with the living town on (traffic.gd TOWN_MANNERS), or as the game ships.
func _check_green_horn(map: Node3D, living: bool) -> void:
	var bits := _life(map, 0)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	var sfx: Fakes.Sfx = bits[5]
	var g := life.graph
	traffic.town_manners = living
	life._honk_wait = 0.0
	var at := g.point_at(0, 180.0, g.lane_offset(0, 0))
	car.global_position = Vector3(at.x, 0.0, at.y)
	car.rotation.y = -PI * 0.5
	traffic.player_pos = car.global_position
	var driver := traffic.add_car(0, 0, 173.0, 0, Color.WHITE)
	driver.manner_profile = true
	driver.visible = true
	if living:
		Manners.observe(traffic, driver, null, 2.0, INF, 2.0, false, 0.1)

	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	g.e_stops[0] = PackedFloat32Array([185.0, 0.0, 0.0])
	g.clock = LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 0.5
	var stopped := [car.global_position, 0.0, false]
	life._green_step(Rules.GREEN_WAIT, stopped)
	_want(sfx.horns.is_empty(), "green: a road life horn sounded at red")

	g.clock = LaneGraph.CYCLE
	# Choose a deterministic successful joke roll, independent of other road life RNG calls.
	for seed_value in 100:
		life._rng.seed = seed_value
		var before := life._rng.state
		if life._rng.randf() <= RoadLife.HONK_CHANCE:
			life._rng.state = before
			break
	life._green_step(Rules.GREEN_WAIT, stopped)
	_want(sfx.horn_reasons == [Sfx.HornReason.GREEN_WAIT] and sfx.horns == [driver.pos],
			"green: road life did not request the direct follower's horn through SFX")
	if living:
		_want(driver.obstruction_horn_state == Manners.Horn.REQUESTED,
				"green: road life left the same obstruction eligible for another horn")
	else:
		_want(not Manners.claim_green_horn(traffic, driver), "green: a driver honked twice within its cooldown")
		g.clock = driver.horn_ready_at + 1.0
		g.ctrl_offset[0] = -g.clock
		_want(Manners.claim_green_horn(traffic, driver), "green: a driver never honks again with the living town off")
		var race := RefCounted.new()
		traffic.use_race_traffic(race, true)
		driver.horn_ready_at = 0.0
		_want(not Manners.claim_green_horn(traffic, driver), "green: a driver honked at a green during a race")
		traffic.use_race_traffic(race, false)
	_pool_whole(bits[1], "green_horn")
	_free(bits)
	await process_frame


## The player drives east at 30 km/h in the lane by the centre line; `mode` "aside": they move to
## the kerb lane once warned; "round": they keep on, the road empty; "blocked": they keep on, cars
## parked along the kerb lane from 230 to 560 m; "fire": as "aside" with the fire engine (stage 3).
func _check_ambulance(map: Node3D, digest: PackedStringArray, mode: String) -> void:
	var fire := mode == "fire"
	var aside := mode == "aside" or fire
	var t1 := Ladder.threshold(1)
	var bits := _life(map, t1 + 40)
	var life = bits[0]
	var traffic: Node3D = bits[1]
	var car: Node3D = bits[2]
	var wallet = bits[3]
	var hud = bits[4]
	var sfx = bits[5]
	var speed: Array = bits[7]
	var radio: Fakes.Radio = bits[8]
	if fire:
		life.fire_share = 1.0
	await process_frame
	var g: LaneGraph = traffic.graph
	if mode == "blocked":
		for k in 60:
			var s := 230.0 + k * 5.5
			var at := g.point_at(0, s, g.lane_offset(0, 1))
			traffic.add_parked_car(0, s, Vector3(at.x, 0.0, at.y), atan2(-1.0, 0.0), 1, 0, Color.GRAY)
	var x := 300.0
	var lane_off := g.lane_offset(0, 0)
	speed[0] = 8.3
	car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0.0, lane_off))
	traffic.player_on_road = true
	if not life.send(true):
		problems.append("ambulance (%s): send() found no start" % mode)
		return
	_want(radio.said.size() == 1 and "Testowa" in radio.said[0], "%s: missing radio announcement with the street" % mode)
	var d = life.run["d"]
	if fire and (d.kind != Traffic.Kind.BUS or d.shape != Models.BUS_FIRE or not d.lights or d.tag != "fire"):
		problems.append("fire engine: kind %d shape %d lights %s tag %s (want the BUS pool's fire engine, lights on)" % [d.kind, d.shape, d.lights, d.tag])
	elif not fire and (d.shape != 2 or d.kind != 4 or not d.lights):
		problems.append("ambulance: kind %d shape %d lights %s (want the police pool's ambulance, lights on)" % [d.kind, d.shape, d.lights])
	traffic._write()
	var lit_mode: float = traffic._buf[d.kind][d.slot * 16 + 15]
	d.lights = false
	traffic._write()
	var off_mode: float = traffic._buf[d.kind][d.slot * 16 + 15]
	d.lights = true
	_want(lit_mode == d.shape + 8 and off_mode == d.shape + 4,
			"%s: the moving family must submit both active and off lamp modes" % mode)
	var start_gap: float = x - d.pos.x
	var warned := false
	var t := 0.0
	var siren_heard := false
	var siren_fire := false
	var dt := 1.0 / 60.0
	var tick := 0.0
	while t < 120.0 and not life.run.is_empty():
		t += dt
		var p := car.global_position
		p.x = minf(p.x + speed[0] * dt, 1150.0)
		if aside and warned:
			lane_off = move_toward(lane_off, g.lane_offset(0, 1), 1.5 * dt)
		p.z = lane_off
		car.global_position = p
		traffic.player_pos = p
		traffic.player_vel = Vector3(speed[0], 0.0, 0.0)
		traffic.call("_process", dt)
		tick += dt
		if tick >= RoadLife.TICK:
			life.step(tick)
			tick = 0.0
		if not warned and (hud.toasts as Array).size() > 0:
			var gap := Vector2(d.pos.x - p.x, d.pos.z - p.z).length()
			_want(gap < RoadLife.BEHIND_TOAST, "%s: the behind-you toast appeared %.1f m away" % [mode, gap])
			warned = true
		if sfx.siren != Vector3.INF:
			siren_heard = true
			siren_fire = sfx.siren_fire
	var want: int = {"aside": Rules.THANKS_GAIN, "round": 0, "blocked": -Rules.BLOCK_LOSS, "fire": Rules.THANKS_GAIN}[mode]
	var got: int = wallet.respect - (t1 + 40)
	if got != want:
		problems.append("ambulance (%s): respect %+d (want %+d; toasts %s)" % [mode, got, want, hud.toasts])
	if not warned:
		problems.append("ambulance (%s): no KARETKA Z TYŁU toast" % mode)
	elif fire and not String((hud.toasts as Array)[0]).begins_with("STRAŻ"):
		problems.append("fire engine: first toast %s (want STRAŻ Z TYŁU)" % (hud.toasts as Array)[0])
	if siren_heard and siren_fire != fire:
		problems.append("%s: played the %s siren" % [mode, "fire engine's" if siren_fire else "ambulance's"])
	if not siren_heard or sfx.siren != Vector3.INF:
		problems.append("ambulance: the siren %s" % ("never played" if not siren_heard else "still plays after the run"))
	if not life.run.is_empty():
		problems.append("ambulance (%s): still out after %.0f s" % [mode, t])
	if d.active and (not fire or d.persistent or d.lights):
		problems.append("%s: not back in the pool (or let go) after its run" % ("fire engine" if fire else "ambulance"))
	if mode != "blocked" and not life.reached:
		problems.append("ambulance (%s): never reached the hospital" % mode)
	digest.append("%s: started %.0f m back, %+d respect, run %.0f s" % ["fire engine" if fire else "ambulance " + mode, start_gap, got, t])
	_pool_whole(bits[1], "ambulance (%s)" % mode)
	_free(bits)
	await process_frame


## A short sample after a stop or single lane cannot reuse time from before the interruption.
func _check_blocking_interruptions(map: Node3D) -> void:
	var respect := Ladder.threshold(1) + 40
	for interruption: String in ["stopped", "one lane", "out of the way"]:
		var bits := _life(map, respect)
		var life: RoadLife = bits[0]
		var traffic: Traffic = bits[1]
		var car: Node3D = bits[2]
		var wallet: Fakes.Wallet = bits[3]
		var g := traffic.graph
		await process_frame
		car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(300.0, 0.0, 1.6))
		if not life.send(true):
			problems.append("F03 %s: no ambulance sent" % interruption)
			_pool_whole(bits[1], "blocking_interruptions")
			_free(bits)
			continue
		var d: Traffic.Driver = life.run["d"]
		var amb := Vector2(d.pos.x, d.pos.z)
		var me := amb + Vector2(10.0, 0.0)
		var moving := [car.global_position, Rules.BLOCK_MOVING * 3.6, false, Rules.BLOCK_MOVING]
		var sample := moving.duplicate()
		var interrupted := me
		for k in int(Rules.BLOCK_TIME / RoadLife.TICK) - 2:
			life._rules(d, amb, me, moving, RoadLife.TICK)
		if interruption == "stopped":
			sample[3] = 0.0
		elif interruption == "one lane":
			g.e_lanes[d.edge] = 1
		else:
			interrupted.y += Rules.WAY_SIDE + 1.0
		for k in ceili(Rules.BLOCK_TIME / RoadLife.TICK) + 1:
			life._rules(d, amb, interrupted, sample, RoadLife.TICK)
		g.e_lanes[d.edge] = 2
		life._rules(d, amb, me, moving, RoadLife.TICK)
		_want(wallet.respect == respect, "F03 %s: first qualifying sample cost respect" % interruption)
		for k in ceili(Rules.BLOCK_TIME / RoadLife.TICK) - 2:
			life._rules(d, amb, me, moving, RoadLife.TICK)
		_want(wallet.respect == respect, "F03 %s: blocking cost respect before the full hold" % interruption)
		life._rules(d, amb, me, moving, RoadLife.TICK)
		life._rules(d, amb, me, moving, RoadLife.TICK)
		_want(wallet.respect == respect - Rules.BLOCK_LOSS and life.blocked == 1,
				"F03 %s: continuous blocking must cost respect once" % interruption)
		_pool_whole(bits[1], "blocking_interruptions")
		_free(bits)
	await process_frame


## Drive for the whole hold on a two-lane section of Tunel Wisłostrady.
func _check_tunnel_block(map: Node3D, g: LaneGraph) -> void:
	var bits := _life(map, 140)
	var life: RoadLife = bits[0]
	var wallet: Fakes.Wallet = bits[3]
	var car: Node3D = bits[2]
	life.graph = g
	const EDGE := 3
	_want(g.e_tn[EDGE] >= 0 and g.e_lanes[EDGE] == 2, "F03a tunnel fixture must have two lanes")
	var d := Traffic.Driver.new()
	d.edge = EDGE
	life.run = {"d": d, "fire": false, "block_t": 0.0, "warned": true, "was_in_way": true,
			"blocked": false, "hit": false, "thanked": false, "lane0": 0}
	for height in [6.0, 0.0]:
		for k in 18:
			var s := 120.0 + 2.0 * k
			var amb := g.point_at(EDGE, s, g.lane_offset(EDGE, 0))
			var me := g.point_at(EDGE, s + 10.0, g.lane_offset(EDGE, 0))
			var way := g.direction(EDGE, s)
			var player_way := g.direction(EDGE, s + 10.0)
			d.yaw = atan2(-way.x, -way.y)
			d.pos = Vector3(amb.x, g.height(EDGE, s), amb.y)
			car.global_transform = Transform3D(Basis(Vector3.UP, atan2(-player_way.x, -player_way.y)),
					Vector3(me.x, g.height(EDGE, s + 10.0) + height, me.y))
			life._rules(d, amb, me, [car.global_position, 28.8, false, 8.0], 0.25)
		if height > 0.0:
			_want(wallet.respect == 140, "F03a traffic above the tunnel must not count as blocking")
	_want(wallet.respect == 137 and life.blocked == 1, "F03a blocking in Tunel Wisłostrady did not cost -3 once")
	life.run.clear()
	_pool_whole(bits[1], "tunnel_block")
	_free(bits)
	await process_frame


## A stopped player above Tunel Wisłostrady is never part of the ambulance encounter below.
func _check_tunnel_encounter(flat_map: Node3D, flat_graph: LaneGraph) -> void:
	const EDGE := 3
	var map := flat_map
	var g := flat_graph
	if ResourceLoader.exists("res://map/index.res"):
		map = (load("res://map/index.res") as PackedScene).instantiate()
		map.data = map.index_data
		map.hydrate_heights()
		root.add_child(map)
		g = LaneGraph.new(map.data["graph"], map)
	var bits := _life(map, 140)
	var life: RoadLife = bits[0]
	var wallet: Fakes.Wallet = bits[3]
	var car: Node3D = bits[2]
	life.graph = g
	var d := Traffic.Driver.new()
	d.edge = EDGE
	var me := g.point_at(EDGE, 130.0, g.lane_offset(EDGE, 0))
	var player_way := g.direction(EDGE, 130.0)
	var basis := Basis(Vector3.UP, atan2(-player_way.x, -player_way.y))
	var lane_y := g.height(EDGE, 130.0)
	# On the hydrated map the street lies over the tunnel; the quick tier's flat map has no terrain,
	# so the player is put a storey above the tunnel road either way.
	var terrain_y: float = maxf(map.terrain_height(me.x, me.y), lane_y + LaneGraph.ROAD_LEVEL_GAP + 3.0)
	for above: bool in [true, false]:
		wallet.respect = 140
		car.global_transform = Transform3D(basis, Vector3(me.x, terrain_y if above else lane_y, me.y))
		life.run = {"d": d, "fire": false, "block_t": 0.0, "warned": false, "was_in_way": false,
				"blocked": false, "hit": false, "thanked": false, "lane0": -1}
		for s: float in [120.0, 125.0, 130.0, 135.0]:
			var amb := g.point_at(EDGE, s, g.lane_offset(EDGE, 0))
			var way := g.direction(EDGE, s)
			d.yaw = atan2(-way.x, -way.y)
			d.pos = Vector3(amb.x, g.height(EDGE, s), amb.y)
			life._rules(d, amb, me, [car.global_position, 0.0, false, 0.0], 0.25)
		_want(bool(life.run["warned"]) != above and bool(life.run["was_in_way"]) != above
				and (int(life.run["lane0"]) >= 0) != above, "F03b warning or lane recorded on the wrong level")
		_want(bool(life.run["thanked"]) != above and wallet.respect == (140 if above else 140 + Rules.THANKS_GAIN),
				"F03b reward for giving way on the wrong level")
	life.run.clear()
	_pool_whole(bits[1], "tunnel_encounter")
	_free(bits)
	if map != flat_map:
		map.queue_free()
	await process_frame


## The hit: at fault 10 taken (rung kept), at the floor nothing.
func _check_hit(map: Node3D, digest: PackedStringArray) -> void:
	var t1 := Ladder.threshold(1)
	for r: int in [t1 + 30, t1 + 4, t1]:
		var bits := _life(map, r)
		var life = bits[0]
		var traffic: Node3D = bits[1]
		var car: Node3D = bits[2]
		var wallet = bits[3]
		await process_frame
		car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(400.0, 0.0, traffic.graph.lane_offset(0, 0)))
		(bits[7] as Array)[0] = 9.0
		if not life.send(true):
			problems.append("hit: send() found no start")
			_pool_whole(bits[1], "hit")
			_free(bits)
			continue
		var d = life.run["d"]
		# The player's car drives into the ambulance's back: it is ahead of them.
		d.pos = Vector3(406.0, 0.0, traffic.graph.lane_offset(0, 0))
		d.v = 3.0
		traffic.last_bump_own = 7.0
		life._on_bumped(d, 7.0)
		life._on_bumped(d, 7.0)  # once per ambulance
		var want := mini(Rules.HIT_LOSS, r - Rules.respect_floor(r))
		if r - wallet.respect != want:
			problems.append("hit at %d respect: took %d (want %d)" % [r, r - wallet.respect, want])
		_pool_whole(bits[1], "hit")
		_free(bits)
		await process_frame
	digest.append("hits at fault take 10 / 4 / 0 above rung 1")


## Stage 3: the fire engine hit at fault, through traffic.gd's bumped_siren: 10 taken, once.
func _check_fire_hit(map: Node3D, digest: PackedStringArray) -> void:
	var r := Ladder.threshold(1) + 30
	var bits := _life(map, r)
	var life = bits[0]
	var traffic: Node3D = bits[1]
	var car: Node3D = bits[2]
	var wallet = bits[3]
	var hud = bits[4]
	life.fire_share = 1.0
	await process_frame
	car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(400.0, 0.0, traffic.graph.lane_offset(0, 0)))
	(bits[7] as Array)[0] = 9.0
	if not life.send(true):
		problems.append("fire hit: send() found no start")
		_pool_whole(bits[1], "fire_hit")
		_free(bits)
		return
	var d = life.run["d"]
	d.pos = Vector3(406.0, 0.0, traffic.graph.lane_offset(0, 0))
	d.v = 3.0
	traffic.last_bump_own = 7.0
	traffic.bumped_siren.emit(d, 7.0)
	traffic.bumped_siren.emit(d, 7.0)
	if r - wallet.respect != Rules.HIT_LOSS:
		problems.append("fire hit: took %d (want %d)" % [r - wallet.respect, Rules.HIT_LOSS])
	if not (hud.toasts as Array).any(func(x) -> bool: return String(x).begins_with("UDERZENIE W WÓZ")):
		problems.append("fire hit: no UDERZENIE W WÓZ STRAŻY toast (%s)" % [hud.toasts])
	_pool_whole(bits[1], "fire_hit")
	_free(bits)
	await process_frame
	digest.append("fire engine hit takes %d" % Rules.HIT_LOSS)


func _free(bits: Array) -> void:
	var life = bits[0]
	if not life.run.is_empty():
		life._end("test")
	for b in bits:
		if b is Node:
			(b as Node).queue_free()


# --- 6. the laweta and the Odholowanie -----------------------------------------------------------

func _check_tow_shapes(digest: PackedStringArray) -> void:
	var looks: Array = Models.TRAFFIC[2]
	if looks.size() != 4 or looks[Models.VAN_TOW]["name"] != "tow truck" or looks[Models.VAN_TOW_LOADED]["name"] != "tow truck loaded":
		problems.append("laweta: the VAN family's shapes are %s" % [looks.map(func(l): return l["name"])])
		return
	var share := 0.0
	for l: Dictionary in looks:
		share += float(l["share"])
	if absf(share - 1.0) > 0.001:
		problems.append("laweta: the VAN shares add up to %.2f" % share)
	if float(looks[2]["share"]) != 0.0 or float(looks[3]["share"]) != 0.0:
		problems.append("laweta: a random van share for the laweta (traffic.gd TOW_CHANCE picks them)")
	for rich in [false, true]:
		var loaded := Models._van(Models.VAN_TOW_LOADED, rich)
		var empty := Models._van(Models.VAN_TOW, rich)
		var truck_lamps := {}
		var cargo_lamps := {}
		var contact := {}
		for i in range(0, loaded.pos.size(), 3):
			if loaded.pos[i] == loaded.pos[i + 1]:
				continue
			var colour := loaded.col[i]
			var part := loaded.uv[i].x
			if loaded.pos[i] != empty.pos[i]:
				_want(empty.pos[i] == empty.pos[i + 1] and part == Models.FIXED,
						"laweta: cargo must collapse on the empty deck and carry no powered parts")
				if colour == Models.HEADLIGHT or colour == Models.TAIL:
					cargo_lamps[colour] = true
				if colour == Models.TYRE:
					for j in range(i, i + 3):
						var v := loaded.pos[j] - Models.TOW_LOAD_AT
						var wheel := Vector2i(int(signf(v.x)), int(signf(v.z)))
						contact[wheel] = minf(float(contact.get(wheel, INF)), v.y)
			elif colour == Models.HEADLIGHT or colour == Models.TAIL or colour == Models.TOW_BEACON:
				truck_lamps[part] = true
		_want(contact.size() == 4 and absf(float(contact.values().min())) < 0.001
				and absf(float(contact.values().max())) < 0.001, "laweta: all four cargo tyres must sit on the deck")
		_want(cargo_lamps.has(Models.HEADLIGHT) and cargo_lamps.has(Models.TAIL)
				and truck_lamps.has(Models.HEAD_LAMP) and truck_lamps.has(Models.TAIL_LAMP)
				and truck_lamps.has(Models.LIT_SIGN), "laweta: truck head/tail and steady amber, with fixed cargo lenses")
	digest.append("laweta: grounded cargo at both details, tow trucks %.0f %% of vans" % (100.0 * Traffic.TOW_CHANCE))


func _check_tow_spots(g: LaneGraph, digest: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var found := 0
	var worst := 0.0
	for k in 60:
		var from := g.node_pos[rng.randi() % g.node_pos.size()]
		var spot := CrashScenes.pick_spot(g, from, Vector2.UP.rotated(rng.randf_range(-PI, PI)), rng)
		if spot.is_empty():
			continue
		found += 1
		var lay := CrashScenes.layout(g, spot, "tow")
		var cars: Array = lay["cars"]
		if cars.size() != 2 or cars[0][0] != "car" or cars[1][0] != "tow":
			problems.append("tow spot %d: vehicles %s" % [k, cars.map(func(c): return c[0])])
			continue
		var e: int = spot["e"]
		var d := g.direction(e, float(spot["s0"]))
		var gap := (Vector2(cars[1][1].x, cars[1][1].z) - Vector2(cars[0][1].x, cars[0][1].z)).dot(d)
		if gap < (3.95 + 6.6) * 0.5 + 1.0:
			problems.append("tow spot %d: the car and the laweta %.1f m apart (they overlap)" % [k, gap])
		var people: Array = lay["people"]
		if people.size() != CrashScenes.TOW_PEOPLE.size():
			problems.append("tow spot %d: %d people" % [k, people.size()])
			continue
		var lens := {"car": 3.95, "tow": 6.6}
		for i in people.size():
			var p: Vector3 = people[i][0]
			for c: Array in cars:
				var rel := Vector2(p.x - c[1].x, p.z - c[1].z)
				var fwd := Vector2(-sin(c[2]), -cos(c[2]))
				if absf(rel.dot(fwd)) < float(lens[c[0]]) * 0.5 + 0.3 and absf(rel.cross(fwd)) < 1.35:
					problems.append("tow spot %d: the %s stands inside the %s" % [k, CrashScenes.TOW_PEOPLE[i][0], c[0]])
		var lo := g.lane_offset(e, int(spot["lane"]))
		var kerb := lo + g.e_lw[e] * 0.5
		for i in [1, 2, 3]:
			var p: Vector3 = people[i][0]
			var s := g.project(e, Vector2(p.x, p.z))
			var side := (Vector2(p.x, p.z) - g.point_at(e, s)).dot(Vector2(-g.direction(e, s).y, g.direction(e, s).x))
			if absf(side) < kerb + 1.0:
				problems.append("tow spot %d: the %s %.1f m from the centre line (kerb at %.1f)" % [k, CrashScenes.TOW_PEOPLE[i][0], absf(side), kerb])
		# The lift: from the car where it stands to where the loaded shape draws its car.
		var a: Array = CrashScenes.load_path(cars[0][1], cars[0][2], cars[1][1], cars[1][2], 0.0)
		var b: Array = CrashScenes.load_path(cars[0][1], cars[0][2], cars[1][1], cars[1][2], 1.0)
		var on: Vector3 = cars[1][1] + Basis(Vector3.UP, cars[1][2]) * Models.TOW_LOAD_AT
		worst = maxf(worst, maxf((a[0] as Vector3).distance_to(cars[0][1]), (b[0] as Vector3).distance_to(on)))
		if absf(angle_difference(float(b[1]), float(cars[1][2]))) > 0.001:
			problems.append("tow spot %d: the lifted car ends turned %.2f rad off the laweta" % [k, angle_difference(float(b[1]), float(cars[1][2]))])
	if worst > 0.01:
		problems.append("tow spots: the lift's path misses its ends by %.2f m" % worst)
	if found < 30:
		problems.append("tow spots: %d of 60 found one (want half)" % found)
	digest.append("tow layout %d/60 spots" % found)


func _check_wreck_tow_spots(g: LaneGraph, digest: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 43
	var found := 0
	for k in 60:
		var from := g.node_pos[rng.randi() % g.node_pos.size()]
		var spot := CrashScenes.pick_spot(g, from, Vector2.UP.rotated(rng.randf_range(-PI, PI)), rng)
		if spot.is_empty():
			continue
		found += 1
		var lay := CrashScenes.layout(g, spot, "crash_tow")
		var cars: Array = lay["cars"]
		if cars.size() != 4 or cars[2][0] != "hit" or cars[3][0] != "tow":
			problems.append("wreck tow spot %d: vehicles %s" % [k, cars.map(func(c): return c[0])])
			continue
		var d := g.direction(int(spot["e"]), float(spot["s0"]))
		var gap := (Vector2(cars[3][1].x, cars[3][1].z) - Vector2(cars[2][1].x, cars[2][1].z)).dot(d)
		if gap < (3.95 + 6.6) * 0.5 + 1.0:
			problems.append("wreck tow spot %d: the hit car and the laweta %.1f m apart (they overlap)" % [k, gap])
		var who := CrashScenes.people_of("crash_tow")
		if who[3][0] != "operator" or (lay["people"] as Array).size() != who.size():
			problems.append("wreck tow spot %d: people %s" % [k, who.map(func(p): return p[0])])
	digest.append("wreck tow layout %d/60 spots" % found)


func _check_tow_traffic(map: Node3D, digest: PackedStringArray, kind := "tow") -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Traffic = made[1]
	await process_frame
	var cs := CrashScenes.new()
	cs.traffic = traffic
	cs.graph = g
	cs.map = map
	cs.walkers = Fakes.Walkers.new()
	root.add_child(cs.walkers)
	cs.dialogue = _dialogue()
	var player := [Vector3(150.0, 0.0, 1.6)]
	cs.vehicle = func() -> Array: return [player[0], 0.0, false]
	cs.set_process(false)
	root.add_child(cs)
	cs.setup(5)
	var counts0: Array = (traffic.get("_counts") as Array).duplicate()
	if not cs.place(Vector2(440.0, 1.6), Vector2(1, 0), true, Vector2(520.0, 3.2), kind):
		problems.append("%s traffic: no scene placed on the test road" % kind)
		return
	var drivers: Array = cs.scene["drivers"]
	# (No police stand-in here: a crash_tow has the two wrecks and the laweta.)
	if cs.scene.get("kind", "") != kind or drivers.size() != (2 if kind == "tow" else 3) or cs.scene.get("tow_truck") == null:
		problems.append("%s traffic: the scene is %s with %d vehicles" % [kind, cs.scene.get("kind", ""), drivers.size()])
		return
	var car: Traffic.Driver = cs.scene["tow_car"]
	var tow: Traffic.Driver = cs.scene["tow_truck"]
	if car.kind != 0 or car.paint != Models.TOW_LOAD_PAINT or tow.kind != 2 or tow.shape != Models.VAN_TOW:
		problems.append(kind + " traffic: car kind %d paint %s, laweta kind %d shape %d" % [car.kind, car.paint.to_html(false), tow.kind, tow.shape])
	if (cs.walkers as Fakes.Walkers).scenes.size() != CrashScenes.people_of(kind).size():
		problems.append("%s traffic: %d people (want %d)" % [kind, (cs.walkers as Fakes.Walkers).scenes.size(), CrashScenes.people_of(kind).size()])
	# Far away nothing happens; near, the lift starts, ends on the platform, and the laweta goes.
	var dt := 1.0 / 60.0
	var start_s: float = tow.s
	var loaded_at := -1.0
	var left_at := -1.0
	var jump := 0.0
	# Enable the night beam pool so each tick sends the same live slot to both meshes.
	traffic._beam_mmi[Traffic.Kind.CAR].visible = true
	var car_base := car.slot * 16
	var last_frames := 0
	var bad_light_frames := 0
	for f in 60 * 40:
		var t := f * dt
		if t > 6.0:
			player[0] = Vector3(cs.scene["mid"].x - 30.0, 0.0, 1.6) if not cs.scene.is_empty() else player[0]
		var before: Vector3 = car.pos
		cs.call("_process", dt)
		traffic.call("_process", dt)
		if car.active and loaded_at < 0.0:
			jump = maxf(jump, before.distance_to(car.pos))
		var stage: int = cs.scene.get("tow_stage", 0)
		if t < 6.0 and stage != 0:
			problems.append(kind + " traffic: the lift started with the player %.0f m away" % player[0].distance_to(tow.pos))
			break
		if car.active and stage <= 1:
			var packed := traffic._buf[Traffic.Kind.CAR][car_base + 15]
			var expected := float(car.shape) if stage == 0 else -1.0 - float(car.shape)
			if packed != expected:
				bad_light_frames += 1
			if stage == 1 and float(cs.scene["load_t"]) >= CrashScenes.TOW_LOAD_TIME - 0.1:
				last_frames += 1
		if loaded_at < 0.0 and stage >= 2:
			loaded_at = t
			var van_packed := traffic._buf[Traffic.Kind.VAN][tow.slot * 16 + 15]
			_want(van_packed >= 0.0 and int(van_packed) % 4 == Models.VAN_TOW_LOADED,
					kind + " traffic: handoff must keep the laweta's road lights")
			_want(traffic._buf[Traffic.Kind.CAR][car_base + 5] == 0.0,
					kind + " traffic: handoff left the separate CAR slot visible")
		if left_at < 0.0 and cs.towed > 0:
			left_at = t
		if left_at > 0.0 and t > left_at + 8.0:
			break
	if loaded_at < 0.0:
		problems.append(kind + " traffic: the car never got onto the laweta")
	elif car.active or tow.shape != Models.VAN_TOW_LOADED:
		problems.append(kind + " traffic: loaded, but the car is %s and the laweta's shape %d" % ["still out" if car.active else "back", tow.shape])
	_want(last_frames >= 5 and bad_light_frames == 0,
			"%s traffic: checked %d final lift frames, wrong lamp/beam mode on %d frames" % [kind, last_frames, bad_light_frames])
	if jump > 0.5:
		problems.append(kind + " traffic: the lifted car jumped %.2f m in a frame" % jump)
	if left_at < 0.0:
		problems.append(kind + " traffic: the loaded laweta never left")
	elif tow.parked or tow.persistent or tow.s - start_s < 15.0:
		problems.append(kind + " traffic: the laweta left but is parked %s, persistent %s, %.0f m on" % [tow.parked, tow.persistent, tow.s - start_s])
	cs.clear()
	if tow.active:
		traffic.remove(tow)
	var counts1: Array = traffic.get("_counts")
	if counts1[0] != counts0[0] or counts1[2] != counts0[2]:
		problems.append(kind + " traffic: pools CAR %d → %d, VAN %d → %d after the scene" % [counts0[0], counts1[0], counts0[2], counts1[2]])
	digest.append("%s: %d final lift frames, loaded %.1f s in, left %.1f s later, %.0f m on" % [
			"Odholowanie" if kind == "tow" else "wreck towed", last_frames, loaded_at, left_at - loaded_at, tow.s - start_s])
	_pool_whole(traffic, "tow_traffic")
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


# --- 7. road life 2026-11-26: the dressings, the dostawczak, the sobriety check, the wedding, the Elka

## The CAR family's dressings (the Elka's box, the wedding's ribbons) and the vans' hazard lamps:
## every shape of a family has the same vertices (the morph needs it), each CAR shape has both
## dressings, each van shape four hazard lamps.
func _check_dress_shapes(digest: PackedStringArray) -> void:
	var cars: Array = []
	var parts := {}
	var shapes := Models._road_cars(false)
	for i in shapes.size():
		var sh: Models.Shape = shapes[i]
		var n: String = Models.TRAFFIC[Traffic.Kind.CAR][i]["name"]
		cars.append(sh.pos.size() / 3)
		for k in sh.uv.size():
			var part := roundi(sh.uv[k].x)
			if part == roundi(Models.DRESS_L) or part == roundi(Models.DRESS_WEDDING):
				parts["%s %d" % [n, part]] = int(parts.get("%s %d" % [n, part], 0)) + 1
	if cars.count(cars[0]) != 4:
		problems.append("dress: the CAR shapes have %s triangles (want the same)" % [cars])
	for n: String in ["hatch", "saloon", "estate", "suv"]:
		for part in [roundi(Models.DRESS_L), roundi(Models.DRESS_WEDDING)]:
			if int(parts.get("%s %d" % [n, part], 0)) == 0:
				problems.append("dress: the %s has no part %d" % [n, part])
	var hazards: Array = []
	for i in 4:
		var v := Models._van(i)
		# S5v: the hazards are the van's four amber corners (TRAFFIC_SIGNAL, negative ids -1..-4,
		# so the old mode-2 beat still flashes them): one lamp per distinct id.
		var ids := {}
		for k in v.uv.size():
			if roundi(v.uv[k].x) == roundi(Models.TRAFFIC_SIGNAL) and v.uv[k].y < -0.5:
				ids[roundi(v.uv[k].y)] = true
		hazards.append(ids.size())
	if hazards != [4, 4, 4, 4]:
		problems.append("dress: the vans' hazard lamps per shape %s (want 4 each)" % [hazards])
	digest.append("dress: CAR shapes %d triangles with the L box and the ribbons, vans 4 hazard lamps" % cars[0])


## The dostawczak on the test road: a van on its hazards (the alpha says so), two people, the
## courier answers a horn near (not far), and after its stay the van pulls out, hazards off.
func _check_delivery(map: Node3D, digest: PackedStringArray) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Node3D = made[1]
	await process_frame
	var cs := CrashScenes.new()
	cs.traffic = traffic
	cs.graph = g
	cs.map = map
	cs.walkers = Fakes.Walkers.new()
	root.add_child(cs.walkers)
	cs.dialogue = _dialogue()
	var player := [Vector3(150.0, 0.0, 1.6)]
	cs.vehicle = func() -> Array: return [player[0], 0.0, false]
	cs.set_process(false)
	root.add_child(cs)
	cs.setup(9)
	if not cs.place(Vector2(440.0, 1.6), Vector2(1, 0), true, Vector2(520.0, 3.2), "delivery"):
		problems.append("delivery: no scene placed on the test road")
		return
	var van = cs.scene.get("van")
	if van == null or van.kind != 2 or not van.hazard or van.shape > 1:
		problems.append("delivery: the van is %s" % ["missing" if van == null else "kind %d shape %d hazard %s" % [van.kind, van.shape, van.hazard]])
		return
	traffic.call("_write")
	var alpha: float = traffic.get("_buf")[2][van.slot * 16 + 15]
	if absf(alpha - (float(van.shape) + 8.0)) > 0.01:
		problems.append("delivery: the van's custom alpha is %.1f (want shape + 8: hazards flashing)" % alpha)
	if (cs.walkers as Fakes.Walkers).scenes.size() != CrashScenes.DELIVERY_PEOPLE.size():
		problems.append("delivery: %d people (want %d)" % [(cs.walkers as Fakes.Walkers).scenes.size(), CrashScenes.DELIVERY_PEOPLE.size()])
	cs.honk(van.pos + Vector3(80.0, 0.0, 0.0))
	cs.honk(van.pos + Vector3(12.0, 0.0, 0.0))
	cs.honk(van.pos + Vector3(12.0, 0.0, 0.0))
	if cs.honk_replies != 1:
		problems.append("delivery: %d answers to a far, a near and a quick second horn (want 1)" % cs.honk_replies)
	var start_s: float = van.s
	var dt := 1.0 / 60.0
	var left_at := -1.0
	for f in 60 * 90:
		cs.call("_process", dt)
		traffic.call("_process", dt)
		if left_at < 0.0 and cs.scene.get("van") == null:
			left_at = f * dt
		if left_at > 0.0 and f * dt > left_at + 6.0:
			break
	if left_at < 0.0:
		problems.append("delivery: the van never left")
	elif van.hazard or van.parked or van.persistent or van.s - start_s < 10.0:
		problems.append("delivery: the van left with hazards %s, parked %s, persistent %s, %.0f m on" % [van.hazard, van.parked, van.persistent, van.s - start_s])
	elif (cs.walkers as Fakes.Walkers).scenes.has(0):
		problems.append("delivery: the courier still stands there after the van left")
	cs.clear()
	if van.active:
		traffic.remove(van)
	digest.append("dostawczak: hazards on, 1 horn answered, left %.0f s in" % left_at)
	_pool_whole(traffic, "delivery")
	cs.queue_free()
	traffic.queue_free()
	(made[2] as Node).queue_free()
	await process_frame


## The sobriety check on the test road, the player in the kerb lane driving east: `how` "stop":
## they stop by the officer (a test: 0,00 at `tipsy` 0 is +2 respect; at 0.5 a fine and a floored
## loss); "past": they drive on (−3 respect, no more).
## `cash`: the player's money (a fine never takes more than they have: 120 zł pays 120, leaves 0).
func _check_sober(map: Node3D, digest: PackedStringArray, tipsy: float, how: String, cash := 2000) -> void:
	var made := _road(map)
	var g: LaneGraph = made[0]
	var traffic: Node3D = made[1]
	await process_frame
	var police := Police.new()
	police.traffic = traffic
	root.add_child(police)
	var cs := CrashScenes.new()
	cs.traffic = traffic
	cs.graph = g
	cs.map = map
	cs.police = police
	cs.walkers = Fakes.Walkers.new()
	root.add_child(cs.walkers)
	cs.dialogue = _dialogue()
	cs.hud = Fakes.Hud.new()
	root.add_child(cs.hud)
	var wallet := Fakes.Wallet.new()
	wallet.respect = Ladder.threshold(1) + 40
	wallet.money = cash
	root.add_child(wallet)
	cs.wallet = wallet
	cs.tipsy = func() -> float: return tipsy
	var player := [Vector3(0.0, 0.0, 0.0), 0.0]
	cs.vehicle = func() -> Array: return [player[0], player[1] * 3.6, false, player[1]]
	cs.set_process(false)
	root.add_child(cs)
	cs.setup(11)
	var tag := "sober %s%s%s" % [how, " tipsy" if tipsy > 0.0 else "", " with %d zł" % cash if cash < CrashScenes.SOBER_FINE else ""]
	if not cs.place(Vector2(440.0, 1.6), Vector2(1, 0), true, Vector2(520.0, 3.2), "sober"):
		problems.append(tag + ": no scene placed on the test road")
		return
	var drivers: Array = cs.scene["drivers"]
	if drivers.size() != 2 or drivers[0].kind != 0 or drivers[1].kind != 4:
		problems.append(tag + ": the scene's vehicles are %s" % [drivers.map(func(d): return d.kind)])
	var wave: Vector2 = cs.scene["wave"]
	var lane_z: float = g.lane_offset(0, int(cs.scene["lane"]))
	var r0: int = wallet.respect
	var m0: int = wallet.money
	# Up from 60 m behind the officer at 8 m/s; "stop": stand 8 m behind them for 4 s.
	var x := wave.x - 60.0
	var dt := 0.25
	for k in 200:
		var v := 8.0
		if how == "stop" and x >= wave.x - 8.0:
			v = 0.0
		x += v * dt
		player[0] = Vector3(x, 0.0, lane_z)
		player[1] = v
		cs.step(dt)
		if x > wave.x + 40.0 or (how == "stop" and int(cs.scene.get("sober", 0)) == 3):
			break
	var stage: int = cs.scene.get("sober", -1)
	var toasts: Array = (cs.hud as Fakes.Hud).toasts
	if stage != 3:
		problems.append(tag + ": the check ended at stage %d (want 3)" % stage)
	elif how == "past":
		if cs.sober_passed != 1 or r0 - wallet.respect != Rules.SOBER_PASS_LOSS or wallet.money != m0:
			problems.append(tag + ": passed %d, respect −%d, money −%d (want 1, −%d, 0)" % [cs.sober_passed, r0 - wallet.respect, m0 - wallet.money, Rules.SOBER_PASS_LOSS])
	elif tipsy <= 0.0:
		if cs.sober_tests != 1 or wallet.respect - r0 != Rules.SOBER_GAIN:
			problems.append(tag + ": tests %d, respect %+d (want 1, +%d)" % [cs.sober_tests, wallet.respect - r0, Rules.SOBER_GAIN])
	else:
		var due := mini(CrashScenes.SOBER_FINE, m0)
		if cs.sober_fines != 1 or m0 - wallet.money != due or wallet.money < 0 or r0 - wallet.respect != Rules.SOBER_DRUNK_LOSS:
			problems.append(tag + ": fines %d, money −%d (left %d), respect −%d (want 1, −%d, −%d)" % [cs.sober_fines, m0 - wallet.money, wallet.money, r0 - wallet.respect, due, Rules.SOBER_DRUNK_LOSS])
		elif not toasts.any(func(t: String) -> bool: return t.contains("0,70")):
			problems.append(tag + ": no toast with 0,70 per mille (%s)" % [toasts])
	if toasts.is_empty() or not String(toasts[0]).begins_with("KONTROLA"):
		problems.append(tag + ": the first toast is %s (want the wave-in)" % [toasts])
	digest.append("%s: %s" % [tag, toasts.back() if not toasts.is_empty() else "no toast"])
	cs.clear()
	_pool_whole(traffic, tag)
	for b in [cs, police, wallet, cs.hud, traffic, made[2]]:
		(b as Node).queue_free()
	await process_frame


## A road life whose player drives east at `speed` m/s by the centre line from x 300, the camera over them.
func _pursuit_life(map: Node3D, speed: float) -> Array:
	var bits := _life(map, Ladder.threshold(1) + 40)
	(bits[0] as RoadLife).ambulance_on = false
	(bits[7] as Array)[0] = speed
	(bits[1] as Traffic).player_on_road = true
	(bits[1] as Traffic).player_vel = Vector3(speed, 0.0, 0.0)
	_pursuit_frame(bits, 0.0)
	return bits


func _pursuit_frame(bits: Array, moved: float) -> void:
	var car: Node3D = bits[2]
	var x := 300.0 if moved == 0.0 else car.global_position.x + moved
	car.global_transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0.0, (bits[0] as RoadLife).graph.lane_offset(0, 0)))
	(bits[1] as Traffic).player_pos = car.global_position
	_pursuit_view(bits, x + 8.0)


func _pursuit_view(bits: Array, x: float) -> void:
	var cam: Camera3D = bits[6]
	cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 50.0, 40.0)).looking_at(Vector3(x, 0.0, 0.0), Vector3.UP)
	cam.make_current()
	cam.reset_physics_interpolation()
	(bits[1] as Traffic)._update_view()


func _check_pursuit(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _pursuit_life(map, 10.0)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	var sfx: Fakes.Sfx = bits[5]
	var paints: Array[Color] = []
	life.pursuit.seen = func(paint: Color) -> void: paints.append(paint)
	life.police.spare = false
	_want(not life.pursuit.send(false) and life.pursuit.out.is_empty(), "pursuit: it took a unit a chase of the player needs")
	life.police.spare = true
	life.graph.e_lanes[0] = 1
	_want(not life.pursuit.send(false), "pursuit: it set off where nobody can get past the player")
	life.graph.e_lanes[0] = 2
	var roaming := traffic.add_crazy(0, 1, 320.0, 3)
	_want(traffic.birth_visible(roaming.pos, roaming.size.y, roaming.length * 0.5), "pursuit: roaming taxi fixture is out of view")
	var rng_state := life._rng.state
	_want(not life.pursuit.send(false), "pursuit: it started while a Pasatini was visible")
	if not life.pursuit.out.is_empty():
		_free(bits)
		return
	life._rng.state = rng_state
	traffic.teleport(roaming, 0, 1, 900.0)
	_want(not traffic.birth_visible(roaming.pos, roaming.size.y, roaming.length * 0.5), "pursuit: roaming taxi fixture is in view")
	var generation := roaming.generation
	# A slow town car in their way, which only the siren may move.
	var town := traffic.add_car(0, 0, 420.0, 0, Color.WHITE)
	town.speed_factor = 0.6
	if not life.pursuit.send(false):
		problems.append("pursuit: none set off on the test road")
		_free(bits)
		return
	_want(not roaming.active or roaming.generation != generation, "pursuit: it left the unseen Pasatini on the road")
	var pasats := 0
	for d: Traffic.Driver in traffic.drivers():
		if d.kind == Traffic.Kind.TAXI and d.shape == Models.TAXI_PASAT:
			pasats += 1
	_want(pasats == 1, "pursuit: more than one Pasatini on the road")
	var runaway: Traffic.Driver = life.pursuit.out["runaway"]
	var patrol: Traffic.Driver = life.pursuit.out["patrol"]
	var paint: Color = life.pursuit.out["paint"]
	_want(runaway.kind == Traffic.Kind.TAXI and runaway.shape == Models.TAXI_PASAT and patrol.lights and not runaway.lights,
			"pursuit: it is not a Pasatini and a lit patrol car")
	_want(not life.send(false) and not life.send_convoy(false) and life.moment_status()["major_active"],
			"pursuit: an ambulance or a wedding set off beside it")
	var gaps: Array[float] = []
	var speeds: Array[float] = []
	var passed := -1.0
	var both_past := false
	var yielded := false
	var asked := false
	var t := 0.0
	while t < 90.0 and not life.pursuit.out.is_empty():
		t += 1.0 / 60.0
		_pursuit_frame(bits, 10.0 / 60.0)
		traffic.call("_process", 1.0 / 60.0)
		yielded = yielded or runaway.yield_t > 0.0
		asked = asked or town.yield_t > 0.0
		if passed < 0.0 and runaway.pos.x > car.global_position.x:
			passed = t
		if patrol.active:
			both_past = both_past or patrol.pos.x > car.global_position.x + 5.0
			if traffic.on_screen(runaway.pos, 1.5) or traffic.on_screen(patrol.pos, 1.5):
				gaps.append(runaway.pos.distance_to(patrol.pos))
				speeds.append(runaway.v)
		if roundi(t * 60.0) % 15 == 0:
			life.step(0.25)
			if not life.pursuit.out.is_empty():
				_want(sfx.siren_patrol and sfx.siren.distance_to(patrol.pos) < 3.0, "pursuit: no police siren at the patrol")
	_want(passed > 5.0 and passed < 25.0 and both_past, "pursuit: past the player after %.1f s (the patrol too: %s)" % [passed, both_past])
	if not gaps.is_empty():
		gaps.sort()
		_want(gaps[0] > 7.0 and gaps[gaps.size() / 2] < 28.0 and gaps[-1] < 40.0,
				"pursuit: the cars were %.0f-%.0f m apart in the picture" % [gaps[0], gaps[-1]])
	_want(asked and not yielded, "pursuit: the siren moved the town %s, the Pasatini %s" % [asked, yielded])
	_want(paints == ([paint] as Array[Color]), "pursuit: the player's sight of it was told %d times" % paints.size())
	_want(life.pursuit.out.is_empty() and not patrol.active and not runaway.active, "pursuit: still on the road after %.0f s" % t)
	_want((bits[4].toasts as Array).is_empty() and (bits[8] as Fakes.Radio).said.is_empty() and bits[3].respect == Ladder.threshold(1) + 40,
			"pursuit: a toast, the radio or respect came with it")
	_want(sfx.siren == Vector3.INF, "pursuit: its siren never stopped")
	digest.append("pursuit: past the player in %.0f s at %.0f km/h, %.0f-%.0f m apart, gone in %.0f s" % [passed,
			(speeds.max() if not speeds.is_empty() else 0.0) * 3.6, gaps.min() if not gaps.is_empty() else 0.0,
			gaps.max() if not gaps.is_empty() else 0.0, t])
	traffic.drop_parked(town)
	_pool_whole(traffic, "pursuit")
	_free(bits)
	await process_frame


## A race or a chase begins: unseen cars go at once, seen ones first drive out of the picture. A pursuit
## too old in view calms down, and its patrol never turns to the player.
func _check_pursuit_ends(map: Node3D, digest: PackedStringArray) -> void:
	for mode: String in ["hushed unseen", "stuck unseen", "hushed in view", "old in view", "parted in view"]:
		var bits := _pursuit_life(map, 0.0)
		await process_frame
		var life: RoadLife = bits[0]
		var traffic: Traffic = bits[1]
		var quiet := [false]
		life.hushed = func() -> bool: return quiet[0]
		if not life.pursuit.send(false):
			problems.append("pursuit (%s): none set off" % mode)
			_free(bits)
			continue
		var pursuit := life.pursuit
		var runaway: Traffic.Driver = pursuit.out["runaway"]
		var patrol: Traffic.Driver = pursuit.out["patrol"]
		if not mode.ends_with("unseen"):
			_pursuit_view(bits, runaway.pos.x - 7.0)
		if mode in ["old in view", "parted in view"]:
			if mode == "old in view":
				pursuit.out["age"] = Pursuit.LIFE
			else:
				# The player rammed the patrol: the Pasatini is long gone.
				pursuit.out["met"] = true
				pursuit.out["parted"] = Pursuit.PARTED_TIME
				_pursuit_view(bits, patrol.pos.x)
				runaway.pos.x += Pursuit.PARTED + 20.0
			life.step(0.25)
			_want(not pursuit.running() and patrol.active and not patrol.lights and patrol.route.is_empty() and not runaway.flees
					and patrol.race_accel == 0.0 and runaway.race_accel == 0.0,
					"pursuit (%s): it did not calm down" % mode)
		elif mode == "stuck unseen":
			pursuit.out["age"] = Pursuit.GIVE_UP
			life.step(0.25)
			_want(pursuit.out.is_empty() and life.wait >= RoadLife.GAP.x, "pursuit (%s): its siren goes on, or the next one comes at once" % mode)
		else:
			quiet[0] = true
			life.step(0.25)
			_want(pursuit.out.is_empty() == (mode == "hushed unseen"), "pursuit (%s): %s" % [mode, "gone before the player's eyes" if pursuit.out.is_empty() else "still there"])
		_pursuit_view(bits, 9000.0)
		life.step(0.25)
		_want(pursuit.out.is_empty() and not patrol.active, "pursuit (%s): its patrol stayed out of sight" % mode)
		if runaway.active:
			traffic.drop_parked(runaway)
		_pool_whole(traffic, "pursuit (%s)" % mode)
		_free(bits)
		await process_frame
	digest.append("pursuit leaves for a race and calms down in view")


## The wedding convoy just ahead of the player on the test road: WED_CARS dressed cars in one
## column in the kerb lane, all to one church, never through a red; near the player they honk and
## shout; the player's horn by them is a guest's (+1, once).
## A real traffic queue in both lanes, followed by a clean release. A player can flee the family
## with the horn or by driving at it. A hitch can never keep the stop plane past the deadline.
func _check_boar_crossing(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _life(map, 50, false, true)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	life.crossing.on = true
	life.crossing.setup(traffic.get_world_3d(), {"trams": [{"p": [437.0, -12.0, 437.0, 12.0]}]})
	_pursuit_frame(bits, 0.0)
	_want(life.crossing._site(0, 402.0).is_empty(), "boars: staged on a zebra")
	_want(life.crossing._site(0, 437.0).is_empty(), "boars: staged on the rails")
	# A tree by either kerb would stand where the family turns: refused, and taken again without the tree.
	var place := life.crossing._site(0, 370.0)
	_want(not place.is_empty(), "boars: no open place to try a tree at")
	for end: String in ["start", "finish"]:
		if place.is_empty():
			break
		map.tree_at = Vector2(place[end].x + 1.5, place[end].z)
		map.tree_m = 1.0
		_want(life.crossing._site(0, 370.0).is_empty(), "boars: they step up into a tree at the %s" % end)
		map.tree_m = 0.0
	var v: Array = life.vehicle.call()
	life.hushed = func() -> bool: return true
	life._boar_now = true
	life.step(0.25)
	_want(life.crossing.sent == 0, "boars: forced crossing started during the hush")
	life.hushed = Callable()
	var front: Array[Traffic.Driver] = []
	var back: Array[Traffic.Driver] = []
	for e in 2:
		for lane in 2:
			var at := 338.0 if e == 0 else 818.0
			var d := traffic.add_car(e, lane, at, 0, Color.WHITE)
			var follower := traffic.add_car(e, lane, at - 9.0, 0, Color.WHITE)
			d.v = 9.0
			follower.v = 9.0
			front.append(d)
			back.append(follower)
	life.step(1.0)
	if not life.crossing.active():
		problems.append("boars: no crossing staged on Testowa")
		_free(bits)
		return
	var stops := traffic.crossing_lines.duplicate()
	_want(stops.size() == 2, "boars: both directions must stop")
	var age := 0.0
	var saw_stop: Array[bool] = [false, false, false, false]
	var saw_queue: Array[bool] = [false, false, false, false]
	var safe := true
	var costs := 0
	while life.crossing.active() and age < BoarCrossing.HARD_END + 1.0:
		age += 1.0 / 60.0
		traffic.call("_process", 1.0 / 60.0)
		var start := Time.get_ticks_usec()
		life.crossing.frame(1.0 / 60.0)
		costs += Time.get_ticks_usec() - start
		if roundi(age * 60.0) % 15 == 0:
			life.step(0.25)
		for lane in front.size():
			var stop: float = stops.get(front[lane].edge, INF)
			saw_stop[lane] = saw_stop[lane] or (front[lane].v < 0.45 and front[lane].s > stop - 12.0)
			if front[lane].s < stop and stops.has(front[lane].edge) and not traffic.crossing_lines.is_empty() and stop - front[lane].s < 40.0:
				safe = safe and traffic.crossing_ahead(front[lane])  # so nobody swings out round the queue
			saw_queue[lane] = saw_queue[lane] or (saw_stop[lane] and back[lane].v < 0.8 and back[lane].s > stop - 26.0)
		for p in life.crossing.positions:
			if not p.is_finite():
				continue
			safe = safe and p.distance_to(car.global_position) > 3.0
			for d in front + back:
				if p.distance_to(d.pos) < d.length * 0.5 + 0.8:
					safe = false
	_want(safe and age <= BoarCrossing.UNATTENDED_END + 1.0 / 60.0 and traffic.crossing_lines.is_empty(),
			"boars: unattended crossing lasted %.2f s, bodies safe %s" % [age, safe])
	_want(life.crossing._leave_at - life.crossing._pause_at <= BoarCrossing.WAIT_MAX + 1.0 / 60.0,
			"boars: the unattended sow waited longer than six seconds")
	_want(not saw_stop.has(false) and not saw_queue.has(false),
			"boars: cars stopped %s and queued %s" % [saw_stop, saw_queue])
	_want(is_equal_approx(life.crossing.ready_at - life._clock, 480.0) or life.crossing.ready_at - life._clock > 479.5,
			"boars: crossing did not rest for eight minutes")
	_want(not life.crossing.send(v, true, []), "boars: a second family started during its rest")
	_want((bits[5].horns as Array).size() in [2, 3], "boars: the waiting drivers did not honk two or three times")
	for i in 420:
		traffic.call("_process", 1.0 / 60.0)
	for d in front + back:
		var stop: float = stops.get(d.edge, INF)
		_want(d.s > stop and d.v > 1.0, "boars: driver stalled after release at %.1f of %.1f m, %.1f m/s" % [d.s, stop, d.v])
		traffic.drop_parked(d)
	traffic.town_manners = false
	traffic.player_on_road = true
	_set_boar_player(bits, 340.0, 0.0)
	var follower := traffic.add_car(0, 0, 323.0, 0, Color.WHITE)
	follower.v = 5.0
	traffic.crossing_lines[0] = 370.0
	traffic._drive(follower, 1.0 / 60.0)
	_want(follower.lane == 0, "boars: a follower passed the player's car while the crossing was active")
	traffic.crossing_lines.clear()
	traffic._drive(follower, 1.0 / 60.0)
	_want(follower.lane == 1, "boars: a follower could not pass once the crossing cleared")
	traffic.drop_parked(follower)
	var arrivals := PackedFloat32Array()
	for kmh: float in [30.0, 50.0, 70.0]:
		arrivals.append(_check_boar_approach(bits, kmh))
	for kmh: float in [30.0, 50.0, 70.0, 90.0]:
		_check_boar_bolt(bits, kmh)
	_check_boar_runoff_stop(bits)
	_check_boar_horns(bits)
	_check_boar_wait_limit(bits)
	# A trunk on the line along the kerb: the run swings round it, on that side only.
	if _send_boars(bits, 0.0):
		var c: BoarCrossing = life.crossing
		var hit := c._on_run(life.graph, 1, 0.0, 9.0)
		c.end()
		c._trees = PackedFloat32Array([hit.x, hit.y, 6.0, 2.0, 2.0, 0.0])
		_want(_send_boars(bits, 0.0), "boars: no family for the tree test")
		for i in 40:
			c.frame(1.0 / 60.0)
		_want(float(c._run["aside"][1]) != 0.0 and float(c._run["aside"][0]) == 0.0 and c._tree_i == -1,
				"boars: the way off runs through a trunk: %s" % [c._run["aside"]])
		c.end()
		c._trees = PackedFloat32Array()
	_want(_send_boars(bits, 0.0), "boars: no family for the hitch test")
	life.crossing.frame(BoarCrossing.HARD_END)
	_want(not life.crossing.active() and traffic.crossing_lines.is_empty(), "boars: stop plane survived the hard deadline")
	digest.append("boars queue four lanes, arrival releases %s s, unattended %.2f s, %.1f µs/frame" % [arrivals,
			age, costs / (age * 60.0)])
	_pool_whole(traffic, "boars")
	_free(bits)
	await process_frame


## Reuse the installed owner and advance its rest just as the wall clock would.
func _send_boars(bits: Array, kmh: float) -> bool:
	var life: RoadLife = bits[0]
	life._clock = life.crossing.ready_at
	_pursuit_frame(bits, 0.0)
	_set_boar_player(bits, 300.0, kmh / 3.6)
	return life.crossing.send(life.vehicle.call(), true, [])


func _set_boar_player(bits: Array, x: float, speed: float) -> void:
	var car: Node3D = bits[2]
	var traffic: Traffic = bits[1]
	car.position.x = x
	traffic.player_pos = car.global_position
	traffic.player_vel = Vector3(speed, 0.0, 0.0)
	(bits[7] as Array)[0] = speed


func _check_boar_approach(bits: Array, kmh: float) -> float:
	var life: RoadLife = bits[0]
	var crossing: BoarCrossing = life.crossing
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	if not _send_boars(bits, kmh):
		problems.append("boars: no family for the %.0f km/h approach" % kmh)
		return INF
	var plane: float = crossing.site["mid"].x
	var lane: float = car.position.z
	var places: Dictionary = traffic.crossing_lines
	var span: float = crossing.site["span"]
	var tail := crossing._family.size() - 1
	var speed := kmh / 3.6
	var brake := 5.0
	var dt := 1.0 / 60.0
	var met := false
	var sat := false
	var doubled_back := false
	var apart := INF
	var bubbles: Fakes.Bubbles = life.dialogue.bubbles
	var speech_before := bubbles.said.size()
	var safe := true
	# Stop at 27 m on the gentle approach. The others stop at 22 m, inside the moving cue.
	var stop_at := 27.0 if kmh == 30.0 else 22.0
	var backwards := false
	var file := INF
	var dwarf := false
	var waiter := traffic.add_car(0, 0, plane - 8.0, 0, Color.WHITE)
	waiter.held = true
	for i in 720:
		if not crossing.active():
			break
		var gap := plane - car.position.x
		if gap <= stop_at + speed * speed / (2.0 * brake):
			speed = move_toward(speed, 0.0, brake * dt)
		_set_boar_player(bits, car.position.x + speed * dt, speed)
		var before := crossing._cursor[tail]
		crossing.frame(dt)
		if not crossing.active():
			break
		if i % 15 == 0:
			life.step(0.25)
		var sow := crossing.positions[0]
		met = met or (gap <= 30.0 and sow.is_finite() and absf(sow.z - lane) < 0.1 and not crossing.fleeing)
		if is_finite(crossing._pause_at) and not is_finite(crossing._leave_at) and crossing.age > crossing._pause_at + 0.7:
			var way: Vector3 = (crossing.site["finish"] - crossing.site["start"]).normalized()
			for k in crossing._mm.visible_instance_count:
				var ahead := Vector3(-crossing._buf[k * 16 + 2], 0.0, -crossing._buf[k * 16 + 10])
				backwards = backwards or ahead.normalized().dot(way) < 0.9
				dwarf = dwarf or ahead.length() < minf(BoarCrossing.PIGLET_SCALE, BoarCrossing.SOW_SCALE) * 0.9
		# As they are drawn: some may be off the lanes already, on their way round the bend.
		if crossing._mm.visible_instance_count == tail + 1 and is_finite(crossing._leave_at):
			for k in range(2, tail + 1):
				var one := (k - 1) * 16
				var two := k * 16
				file = minf(file, Vector2(crossing._buf[one + 3], crossing._buf[one + 11]).distance_to(
						Vector2(crossing._buf[two + 3], crossing._buf[two + 11])))
		if crossing.positions[tail].is_finite():
			sat = sat or (int(crossing._buf[(crossing._mm.visible_instance_count - 1) * 16 + 15]) & 4) != 0
		doubled_back = doubled_back or (is_finite(crossing._leave_at) and crossing._cursor[tail] < before)
		_want(speed <= 0.65 or bubbles.said.size() == speech_before, "boars: the driver spoke before the player stopped")
		for p in crossing.positions:
			safe = safe and (not p.is_finite() or p.distance_to(car.position) > 4.0)
		for k in range(1, tail + 1):
			for j in k:
				apart = minf(apart, crossing.positions[k].distance_to(crossing.positions[j]) if crossing.positions[k].is_finite()\
						and crossing.positions[j].is_finite() else INF)
	_want(not backwards and not dwarf, "boars: while the sow waits a piglet stands %s" % ("backwards" if backwards else "half grown"))
	_want(file > 1.0, "boars: a piglet %.2f m behind the one in front, its nose inside it" % file)
	_want(apart > 1.0, "boars: two of the family %.2f m apart, one inside the other" % apart)
	_want(met and sat and doubled_back and bubbles.said.size() == speech_before + 1 and safe and not crossing.fleeing,
			"boars: %.0f km/h met %s, sat %s, doubled back %s, lines %d, safe %s, fled %s" % [
				kmh, met, sat, doubled_back, bubbles.said.size() - speech_before, safe, crossing.fleeing])
	var release := crossing.age - crossing._arrive_at
	_want(release > 0.0 and release <= 4.0 + dt and not crossing.active() and traffic.crossing_lines.is_empty()
			and places.size() == 2 and crossing._cursor[tail] >= span - 0.05,
			"boars: %.0f km/h approach cleared in %.2f s, last piglet at %.2f of %.2f m" % [kmh, release, crossing._cursor[tail], span])
	traffic.drop_parked(waiter)
	if crossing.active():
		crossing.end()
	# Across and off the lanes, they run on along the pavement: nobody vanishes at the kerb.
	var last := PackedVector3Array()
	var loose := INF
	var behind_sow := INF
	for i in 90:
		crossing._look_t = 0.0  # there is no camera here: without this they are put away as unseen
		crossing.run_off(dt)
		var here := PackedVector3Array()
		for k in crossing._mm.visible_instance_count:
			here.append(Vector3(crossing._buf[k * 16 + 3], crossing._buf[k * 16 + 7], crossing._buf[k * 16 + 11]))
		if here.size() != tail + 1:
			problems.append("boars: %d of %d left on the pavement after the crossing" % [here.size(), tail + 1])
			break
		for k in last.size():
			if here[k].distance_to(last[k]) > 0.2:
				problems.append("boars: one jumped %.2f m on its way off" % here[k].distance_to(last[k]))
				break
		for k in range(1, here.size()):
			behind_sow = minf(behind_sow, here[k].distance_to(here[0]))
			for j in range(1, k):
				loose = minf(loose, here[k].distance_to(here[j]))
		last = here
	_want(loose > 1.06 and behind_sow > 1.42, "boars: they ran up on each other round the bend: piglets %.2f m, sow %.2f m apart" % [
			loose, behind_sow])
	return release


func _check_boar_bolt(bits: Array, kmh: float) -> void:
	var crossing: BoarCrossing = bits[0].crossing
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	if not _send_boars(bits, kmh):
		problems.append("boars: no family for the %.0f km/h bolt" % kmh)
		return
	_set_boar_player(bits, 300.0, 0.0)
	var dt := 1.0 / 60.0
	for i in 210:
		crossing.frame(dt)
	_want(is_finite(crossing._pause_at) and not is_finite(crossing._leave_at),
			"boars: sow wasn't standing in the lane before the bolt")
	var span: float = crossing.site["span"]
	var plane: float = crossing.site["mid"].x
	var escape := 0.0 if crossing._cursor[0] < span * 0.5 else span
	var speed := kmh / 3.6
	var bolted := 0.0
	var moved := false
	var safe := true
	# Exercise flight with the sow still sitting, even as the driver enters the normal release zone.
	_set_boar_player(bits, plane - 20.0, speed)
	(bits[0] as RoadLife).honk(car.position)
	for i in 270:
		if not crossing.active():
			break
		_set_boar_player(bits, car.position.x + speed * dt, speed)
		var old := crossing._cursor[0]
		crossing.frame(dt)
		if crossing.fleeing and bolted == 0.0:
			bolted = plane - car.position.x
		if crossing.active() and crossing.fleeing:
			moved = moved or absf(escape - crossing._cursor[0]) < absf(escape - old)
		for p in crossing.positions:
			safe = safe and (not p.is_finite() or p.distance_to(car.position) > 4.0)
	for i in 120:
		if traffic.crossing_lines.is_empty():
			break
		crossing.run_off(dt)
	_want(bolted >= 12.0 - speed * dt and moved and safe and traffic.crossing_lines.is_empty(),
			"boars: %.0f km/h bolt began %.1f m away, moved toward the nearer side %s, bodies safe %s" % [kmh, bolted, moved, safe])
	if crossing.active():
		crossing.end()


## A fast approach can end the encounter with the family still drawn between the kerbs.
func _check_boar_runoff_stop(bits: Array) -> void:
	var crossing: BoarCrossing = bits[0].crossing
	var traffic: Traffic = bits[1]
	if not _send_boars(bits, 0.0):
		problems.append("boars: no family for the emergency run-off")
		return
	const DT := 1.0 / 60.0
	for i in 210:
		crossing.frame(DT)
	var plane: float = crossing.site["mid"].x
	var from: Vector3 = crossing.site["start"]
	var across: Vector3 = crossing.site["finish"] - from
	var lines := traffic.crossing_lines.duplicate()
	_set_boar_player(bits, plane - 5.0, 25.0)
	crossing.frame(DT)
	_want(not crossing.active() and crossing.leaving(), "boars: the danger sweep did not start the emergency run-off")
	var occupied := false
	var protected := true
	for i in 120:
		for slot in crossing._mm.visible_instance_count:
			var off := slot * 16
			var at := Vector3(crossing._buf[off + 3], crossing._buf[off + 7], crossing._buf[off + 11])
			var along := (at - from).dot(across) / across.length_squared()
			if along > 0.001 and along < 0.999:
				occupied = true
				protected = protected and traffic.crossing_lines == lines
		crossing.run_off(DT)
	_want(occupied and protected and traffic.crossing_lines.is_empty(),
			"boars: both stop planes stay up through the rendered run-off and release at the kerbs")


func _check_boar_wait_limit(bits: Array) -> void:
	var crossing: BoarCrossing = bits[0].crossing
	if not _send_boars(bits, 0.0):
		problems.append("boars: no family for the six-second wait")
		return
	var plane: float = crossing.site["mid"].x
	var dt := 1.0 / 60.0
	for i in 720:
		if not crossing.active():
			break
		# A slow approach within 40 m that never stops or reaches the 24 m cue.
		_set_boar_player(bits, plane - 38.0 + float(i) * 0.8 * dt, 0.8)
		crossing.frame(dt)
	var waited := crossing._leave_at - crossing._pause_at
	_want(absf(waited - 6.0) <= dt * 1.1 and not crossing.active() and bits[1].crossing_lines.is_empty(),
			"boars: slow approach waited %.2f s and cleared at %.2f s" % [waited, crossing.age])
	if crossing.active():
		crossing.end()


func _check_boar_horns(bits: Array) -> void:
	var life: RoadLife = bits[0]
	var crossing: BoarCrossing = life.crossing
	if not _send_boars(bits, 0.0):
		problems.append("boars: no family for the two horns")
		return
	var dt := 1.0 / 60.0
	for i in 210:
		crossing.frame(dt)
	var plane: float = crossing.site["mid"].x
	_set_boar_player(bits, plane - 24.0, 0.0)
	var at: Vector3 = bits[2].position
	var held := crossing._cursor[0]
	life.honk(at)
	for i in 45:
		crossing.frame(dt)
	_want(not crossing.fleeing and not is_finite(crossing._leave_at) and crossing._cursor[0] == held,
			"boars: first horn interrupted the sow's pause")
	life.honk(at)
	crossing.frame(dt)
	_want(not crossing.fleeing and is_finite(crossing._leave_at) and crossing._cursor[0] > held,
			"boars: second horn did not send the family onward")
	for i in 240:
		if not crossing.active():
			break
		crossing.frame(dt)
	_want(not crossing.active() and bits[1].crossing_lines.is_empty(), "boars: horn left the lanes held")
	if crossing.active():
		crossing.end()

	# Preserve the immediate flee from the existing near-horn guard as well.
	if _send_boars(bits, 0.0):
		crossing.frame(2.4)
		life.honk(crossing.site["mid"])
		_want(crossing.fleeing, "boars: a horn in the crossing did not make the family bolt")
		crossing.end()
	else:
		problems.append("boars: no family for the close horn")


func _check_motorcade(map: Node3D, digest: PackedStringArray) -> void:
	for ending: int in [Motorcade.Ending.BUS, Motorcade.Ending.KEBAB]:
		var bits := _life(map, 50, true)
		await process_frame
		var life: RoadLife = bits[0]
		var traffic: Traffic = bits[1]
		var car: Node3D = bits[2]
		var v: Array = life.vehicle.call()
		var police_slots: int = traffic._free_slots[Traffic.Kind.POLICE].size()
		life.ambulance_on = false
		life.wedding_on = false
		life.motorcade.on = true
		life.motorcade._bag.assign([ending])
		life.motorcade.stands = PackedVector2Array([Vector2(390.0, 25.0)])
		_pursuit_frame(bits, 0.0)
		life.hushed = func() -> bool: return true
		life._column_now = true
		life.step(0.25)
		_want(life.motorcade.sent == 0, "motorcade: forced column started during the hush")
		life.hushed = Callable()
		var town := traffic.add_car(0, 0, 321.0, 0, Color.WHITE)
		life.step(1.0)
		if not life.motorcade.active():
			problems.append("motorcade: no column staged for ending " + str(ending))
			_free(bits)
			continue
		_want(int(life.motorcade._ending["kind"]) == ending, "motorcade: requested ending did not stage")
		var column := life.motorcade.cars.duplicate()
		var answered := false
		var yielded := false
		var passed := false
		var stopped := false
		var turns := false
		var speed := 0.0
		var costs := 0
		var t := 0.0
		while life.motorcade.active() and t < Motorcade.LIFE + 2.0:
			t += 1.0 / 60.0
			traffic.call("_process", 1.0 / 60.0)
			if roundi(t * 60.0) % 15 == 0:
				var start := Time.get_ticks_usec()
				life.step(0.25)
				costs += Time.get_ticks_usec() - start
			var lead: Traffic.Driver = column[0]
			var limo: Traffic.Driver = column[Motorcade.LAST_LIMO]
			var tail: Traffic.Driver = column[-1]
			answered = answered or life.motorcade._answered
			passed = passed or tail.pos.x > car.position.x
			yielded = yielded or town.yield_t > 0.0
			stopped = stopped or (lead.pos.x > car.position.x and lead.v < 0.6 and not answered)
			turns = turns or (limo.edge == 2 and limo.halting and limo.indicator == Traffic.Indicator.HAZARDS)
			speed = maxf(speed, lead.v)
			for d: Traffic.Driver in column:
				_want(not d.chase and d.kind == Traffic.Kind.CAR, "motorcade: a car counted as police or a chase")
		_want(passed and yielded and answered, "motorcade: pass %s, pulled over %s, ending %s" % [passed, yielded, answered])
		_want(stopped if ending == Motorcade.Ending.BUS else turns, "motorcade: ending %d did not play" % ending)
		_want(traffic._free_slots[Traffic.Kind.POLICE].size() == police_slots and life.police.phase == 0,
				"motorcade: the police pool or interest changed")
		var sounds: Array = (bits[5] as Fakes.Sfx).played
		_want(sounds.filter(func(cue: Array) -> bool: return cue[0] == "police_whoop").size() == 1 \
				and bits[5].siren == Vector3.INF, "motorcade: expected a single whoop and no siren loop")
		_want(bits[3].respect == 50 and (bits[4].toasts as Array).is_empty(), "motorcade: respect or HUD feedback changed")
		_want(life.motorcade.ready_at - life._clock > 719.5 and not life.motorcade.send(v, true),
				"motorcade: no 12 minute rest")
		for d: Traffic.Driver in column:
			if d.active:
				_want(not d.lights and d.route.is_empty() and not d.persistent, "motorcade: released car kept its scene state")
				traffic.drop_parked(d)
		traffic.drop_parked(town)
		_pool_whole(traffic, "motorcade")
		digest.append("kolumna %s %.1f m/s, %.1f µs/frame" % ["bus" if ending == Motorcade.Ending.BUS else "kebab",
				speed, costs / (t * 60.0)])
		_free(bits)
		await process_frame


func _check_wedding(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _life(map, Ladder.threshold(1) + 40)
	var life = bits[0]
	var traffic: Node3D = bits[1]
	var car: Node3D = bits[2]
	var wallet = bits[3]
	var sfx = bits[5]
	var speed: Array = bits[7]
	var cam: Camera3D = bits[6]
	car.global_position = Vector3(300.0, 0.0, 4.8)
	car.global_transform.basis = Basis(Vector3.UP, -PI * 0.5)  # facing +x
	life.wedding_on = true
	# Two cars left in the pool: the convoy can't fill its column, so it does not set off and its
	# first cars go back.
	var slots: Array = traffic.get("_free_slots")
	var spare: PackedInt32Array = slots[0].slice(2)
	slots[0] = slots[0].slice(0, 2)
	_want(not life.send_convoy(true) and life.convoy.is_empty(), "wedding: a convoy set off without all its cars")
	slots[0] = slots[0] + spare
	_pool_whole(traffic, "wedding with too few cars")
	if not life.send_convoy(true):
		problems.append("wedding: no convoy sent on the test road")
		_pool_whole(bits[1], "wedding")
		_free(bits)
		await process_frame
		return
	var cars: Array = life.convoy["cars"]
	var ok: bool = cars.size() == RoadLife.WED_CARS
	for d in cars:
		ok = ok and d.kind == 0 and d.dress == Traffic.DRESS_WEDDING and d.finish == cars[0].finish and not d.run_red and d.persistent
	if not ok:
		problems.append("wedding: %d cars, dress %s, finishes %s" % [cars.size(), cars.map(func(d): return d.dress), cars.map(func(d): return d.finish)])
	traffic.call("_write")
	var alpha: float = traffic.get("_buf")[0][cars[0].slot * 16 + 15]
	if absf(alpha - (float(cars[0].shape) + 16.0)) > 0.01:
		problems.append("wedding: the leader's custom alpha is %.1f (want shape + 16)" % alpha)
	# The view on the convoy; the player follows at 8 m/s.
	cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(cars[0].pos.x, 50.0, 0.0)).looking_at(Vector3(cars[0].pos.x, 0.0, 0.0), Vector3.FORWARD)
	speed[0] = 8.0
	var dt := 1.0 / 60.0
	for f in 60 * 12:
		traffic.call("_process", dt)
		car.global_position.x += speed[0] * dt
		cam.global_position.x = car.global_position.x + 20.0
		if f % 15 == 0:
			life.step(0.25)
	if life.wed_honks < 3 or life.wed_shouts < 1:
		problems.append("wedding: %d honks and %d shouts in 12 s near the player (want 3+, 1+)" % [life.wed_honks, life.wed_shouts])
	_want(sfx.horn_reasons.count(Sfx.HornReason.WEDDING) == life.wed_honks,
			"wedding: a convoy horn bypassed road horn admission")
	var r0: int = wallet.respect
	life.honk(car.global_position + Vector3(0.0, 0.0, 200.0))
	life.honk(cars[cars.size() - 1].pos + Vector3(-8.0, 0.0, 0.0))
	life.honk(cars[cars.size() - 1].pos + Vector3(-8.0, 0.0, 0.0))
	if life.guests != 1 or wallet.respect - r0 != RoadLife.WED_GUEST_GAIN:
		problems.append("wedding: %d guests, respect %+d after a far and two near horns (want 1, +%d)" % [life.guests, wallet.respect - r0, RoadLife.WED_GUEST_GAIN])
	var together := absf(cars[0].s - cars[cars.size() - 1].s)
	if together > RoadLife.WED_SPACING * (RoadLife.WED_CARS - 1) + 25.0:
		problems.append("wedding: the column spread to %.0f m in 12 s" % together)
	life._end_convoy("test")
	for d in cars:
		if d.persistent or not d.route.is_empty():
			problems.append("wedding: a car still persistent or routed after the end")
			break
	digest.append("wedding: %d cars, %d honks, %d shouts, a guest, the column %.0f m long" % [cars.size(), life.wed_honks, life.wed_shouts, together])
	for d in cars:
		if d.active:
			traffic.remove(d)
	_pool_whole(bits[1], "wedding")
	_free(bits)
	await process_frame


## An ambulance's or a fire engine's way runs past the player and on along their road.
func _check_passes(map: Node3D) -> void:
	var rows: Array = []
	for row: Array in [[0, 1, "Testowa"], [1, 2, "Testowa"], [1, 3, "Boczna"]]:
		var a := PASS_NODES[row[0]]
		var b := PASS_NODES[row[1]]
		rows.append({"a": row[0], "b": row[1], "p": [a.x, a.y, b.x, b.y], "k": "primary", "n": 2, "lw": 3.25, "o": 1.6,
				"v": 13.9, "s0": 1.0, "s1": a.distance_to(b) - 1.0, "name": row[2]})
	var nodes: Array = []
	for at in PASS_NODES:
		nodes.append_array([at.x, at.y])
	var bits := _life(map, 0)
	var life: RoadLife = bits[0]
	life.graph = LaneGraph.new({"nodes": nodes, "scc": [1, 1, 1, 1], "ctrl": [], "poles": [], "portals": [], "edges": rows}, map)
	var road := {"e": 1, "s": 60.0}  # the player, past the junction
	_want(life.passes(0, 250.0, life.graph.distances_to(2), road, RoadLife.PAST), "an ambulance's way past the player is refused")
	_want(not life.passes(0, 250.0, life.graph.distances_to(3), road, RoadLife.PAST),
			"an ambulance is sent the way that turns off behind the player")
	_want(not life.passes(0, 250.0, life.graph.distances_to(2), road, RoadLife.PAST, 3), "two lanes counted as three")
	_free(bits)
	await process_frame


## An Elka is put at a red light on the player's way, out of view and only in a free lane; it stands until the
## light is green and the player sees it, hops, and drives on as ordinary traffic within the same green.
## Waiting there it holds nobody back, and with another moment due at the green it just drives off.
func _check_elka_stall(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _life(map, 0)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	var cam: Camera3D = bits[6]
	var g := life.graph
	life.elka_on = true
	life.stall_on = true  # the rules hold also in a build that ships with it off (STALL_ON)
	var at := g.point_at(0, 100.0, g.lane_offset(0, 0))
	car.global_position = Vector3(at.x, 0.0, at.y)
	car.rotation.y = -PI * 0.5
	traffic.player_pos = car.global_position
	g.ctrl_groups.append(2)
	g.ctrl_offset.append(0.0)
	g.e_stops[0] = PackedFloat32Array([185.0, 0.0, 0.0])
	var look := func(x: float) -> void:
		cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 50.0, 0.0)).looking_at(Vector3(x, 0.0, 0.0), Vector3.FORWARD)
		cam.size = 40.0
		traffic._update_view()
	var driving := [car.global_position, 36.0, false, 10.0]
	look.call(100.0)
	g.clock = 1.0
	_want(not life._stall_place(driving), "elka stall: placed at a green light")
	g.clock = LaneGraph.GREEN_TIME + LaneGraph.AMBER_TIME + 0.5
	look.call(181.0)
	_want(not life._stall_place(driving), "elka stall: placed in plain view")
	look.call(100.0)
	life._recency.seen[RoadLife.STALL] = life._recency.clock
	life._stall_wait = 0.0
	life._stall_step(RoadLife.TICK, driving)
	_want(life.stall.is_empty(), "elka stall: twice within the kind's rest")
	life._recency.seen.clear()
	life._stall_wait = 0.0
	life._stall_step(RoadLife.TICK, driving)
	if life.stall.is_empty():
		problems.append("elka stall: none at a red light with a free lane")
	else:
		var d: Traffic.Driver = life.stall["d"]
		_want(traffic.elka_count == 1, "elka stall: not counted")
		_want(not bool(life.moment_status()["small_waiting"]), "elka stall: a learner at a red light holds the street's beat")
		_want(not life._stall_place(driving), "elka stall: a second car in the same place")
		var tick := func() -> void:
			for i in 15:
				traffic._process(1.0 / 60.0)
				await process_frame
			life._stall_step(RoadLife.TICK, driving)
		g.clock = LaneGraph.CYCLE + 0.5
		var from := d.pos
		for i in 8:
			await tick.call()
		_want(d.pos.distance_to(from) < 0.3 and float(life.stall["t"]) < 0.0, "elka stall: played with nobody watching")
		look.call(181.0)
		life.sees = func(_at: Vector3, _from: Vector3) -> bool: return false
		await tick.call()
		_want(float(life.stall["t"]) < 0.0, "elka stall: played behind a roof")
		life.sees = Callable()
		var near := g.point_at(0, 172.0, g.lane_offset(0, 0))
		car.global_position = Vector3(near.x, 0.0, near.y)
		traffic.player_pos = car.global_position
		driving[0] = car.global_position
		driving[1] = 0.0
		var again: Dictionary = life.stall.duplicate()
		await tick.call()
		_want(bool(life.moment_status()["small_waiting"]) or not life._recency.needs_observation(), "elka stall: the beat not told")
		_want(not life.stall.is_empty() and float(life.stall["t"]) >= 0.0 and d.indicator == Traffic.Indicator.HAZARDS,
				"elka stall: nothing happened at the green in front of the player")
		life.honk(car.global_position)
		life._clock += 10.0
		life.honk(car.global_position)
		_want(life.stall.is_empty() or int(life.stall["left"]) == RoadLife.STALL_HOPS + 1, "elka stall: the horn costs one hop, once")
		var ticks := 0
		var moved := from.distance_to(d.pos)
		while not life.stall.is_empty() and ticks < 60:
			await tick.call()
			ticks += 1
			if not life.stall.is_empty():
				moved = from.distance_to(d.pos)
		_want(life.stall.is_empty() and ticks * RoadLife.TICK < 9.0, "elka stall: it stood for %.1f s" % (ticks * RoadLife.TICK))
		_want(moved > 1.5 and moved < 9.0, "elka stall: it hopped %.1f m" % moved)
		_want(not life._recency.rested(RoadLife.STALL), "elka stall: seen and not remembered")
		_want(not d.active or (not d.persistent and d.stun <= 0.0 and d.indicator != Traffic.Indicator.HAZARDS),
				"elka stall: not let go as ordinary traffic")
		digest.append("elka stall: %.1f m in %.1f s" % [moved, ticks * RoadLife.TICK])
		# Somebody else's moment is due as the light goes green: this one drives off without a word.
		if d.active:
			life._recency = Rules.Recency.new()
			life.peers.assign([func() -> Dictionary:
				return Rules.Recency.new().status(false, false, Rules.prepare_site("other", 0, Vector2.ZERO, 0.0, false))])
			life.stall = again
			g.clock = LaneGraph.CYCLE + 0.5
			life._stall_step(RoadLife.TICK, driving)
			_want(life.stall.is_empty() and d.indicator != Traffic.Indicator.HAZARDS, "elka stall: played into another moment")
			life.peers.clear()
		if d.active:
			traffic.remove(d)
	_want(traffic.elka_count == 0, "elka stall: the count is off")
	_pool_whole(bits[1], "elka stall")
	_free(bits)
	await process_frame


## A pitched and banked stretch under the borrowed car, with flat road at the player's start.
class RoofSlope extends Fakes.FlatMap:
	func terrain_height(x: float, z: float) -> float:
		return clampf(x - 115.0, 0.0, 30.0) * 0.05 + z * 0.04


## The odd load on a roof: every one builds, in bounds and cheap; it waits for a quiet street, takes its place
## where nobody can read it, slows its car until it was seen, and leaves an ordinary car behind.
func _check_roof(map: Node3D, digest: PackedStringArray) -> void:
	var most := 0
	for kind: StringName in RoofModels.kinds():
		for shape: Models.Shape in RiderModels.keys(func(b: RiderModels.Body, k: int) -> void: RoofModels._draw(kind, b, TAU * k / 4.0)):
			most = maxi(most, shape.pos.size() / 3)
			for p: Vector3 in shape.pos:
				if not RoofModels.BOUNDS.has_point(p):
					problems.append("roof: %s leaves its bounds at %s" % [kind, p])
					break
	_want(most <= 1500, "roof: a load of %d triangles" % most)
	var bits := _life(map, 0)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	var cam: Camera3D = bits[6]
	var g := life.graph
	if life.roof == null:
		life.roof = RoofCargo.new(life)
	var roof: RoofCargo = life.roof
	var at := g.point_at(0, 60.0, g.lane_offset(0, 0))
	car.global_position = Vector3(at.x, 0.0, at.y)
	car.rotation.y = -PI * 0.5
	traffic.player_pos = car.global_position
	var look := func(x: float) -> void:
		cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(x, 50.0, at.y)).looking_at(Vector3(x, 0.0, at.y), Vector3.FORWARD)
		cam.size = 40.0
		cam.reset_physics_interpolation()
		traffic._update_view()
	var driving := [car.global_position, 36.0, false, 10.0]
	var d := traffic.add_car(0, 0, 130.0, 0, Color.WHITE)
	d.persistent = false
	d.speed_factor = 1.1
	d.manner_profile = true
	d.manner_base_speed = 0.9
	traffic._process(1.0 / 60.0)
	var ready := func() -> void:
		for i in 400:
			if roof._prepare():
				return
			await process_frame
	await ready.call()
	_want(roof._ready != null, "roof: no load was built")
	look.call(d.pos.x)
	life._recency.moving = 1000.0
	life._recency._small_at = 1000.0 - RoofCargo.QUIET + 1.0
	look.call(at.x)
	roof._wait = 0.0
	roof.step(RoadLife.TICK, driving)
	_want(not roof.active(), "roof: one within the quiet time of another moment")
	# A scene a mission asked for, with no place yet: the load steps back for it, for a while.
	life._recency._small_at = 1000.0 - RoofCargo.QUIET - 1.0
	_want(roof._room(), "roof: no room on a quiet street")
	var owes := Rules.Recency.new()
	owes.moving = 1000.0
	var held := life.peers
	life.peers = [func() -> Dictionary: return owes.status(false, false, {}, false, true)] as Array[Callable]
	_want(not roof._room(), "roof: a load takes the turn of a promised scene")
	life._recency._small_at -= RoofCargo.PATIENCE
	_want(roof._room(), "roof: a promised scene without a place keeps the street empty")
	life.peers = held
	life._recency._small_at = -INF
	_want(roof._town_car(car.global_position, Vector2.RIGHT) == d, "roof: a car out of the picture is skipped")
	look.call(d.pos.x)
	_want(roof._town_car(car.global_position, Vector2.RIGHT) == null, "roof: a car in plain view may take a load")
	look.call(at.x)
	roof._wait = 0.0
	roof.step(RoadLife.TICK, driving)
	if not roof.active():
		problems.append("roof: none on a quiet street with a car ahead")
	else:
		var kind: StringName = roof.out["kind"]
		var node: Node3D = roof.out["node"]
		_want(roof.out["d"] == d, "roof: not on the town's own car")
		## A hard brake tilts the body whatever the road does.
		d.brake_pitch = 0.06
		traffic._brake_visuals.append(d)
		traffic._write()
		d.brake_pitch = 0.0
		var body := traffic._buf[Traffic.Kind.CAR]
		var row := d.row * 16
		var up := Vector3(body[row + 1], body[row + 5], body[row + 9])
		var origin := Vector3(body[row + 3], body[row + 7], body[row + 11])
		_want(not up.is_equal_approx(Vector3.UP), "roof slope: fixture car is level")
		for flip: bool in [false, true]:
			roof.out["flip"] = flip
			roof.frame()
			_want(node.global_basis.y.is_equal_approx(up), "roof slope: up %s differs from body %s (flip %s)" % [node.global_basis.y, up, flip])
			_want(node.global_position.is_equal_approx(origin + up * (traffic.roof_height(d) - 0.01)), "roof slope: roof offset ignores the drawn pose (flip %s)" % flip)
		_want(d.persistent and d.pace().is_equal_approx(Vector2.ONE * RoofCargo.PACE), "roof: its car isn't held and slow")
		var scenes := Rules.Recency.new()
		scenes.vary(1.0)
		_want(Rules.room_for(false, scenes, [life.moment_status()]), "roof: a load on its way takes a real scene's turn")
		look.call(d.pos.x)
		await process_frame  # a camera answers from where it was last drawn
		for i in 5:
			roof.step(RoadLife.TICK, driving)
		_want(bool(roof.out["seen"]) and not roof._watch.rested(StringName("roof_" + kind)), "roof: seen and not remembered")
		_want(not Rules.room_for(false, scenes, [life.moment_status()]), "roof: a scene starts right on top of a load")
		life._recency.advance(Rules.APART + 0.01, true)
		_want(Rules.room_for(false, scenes, [life.moment_status()]), "roof: a filler costs the next real scene more than APART")
		life.honk(d.pos)
		_want(bool(roof.out["answered"]), "roof: the horn beside it has no answer")
		for i in ceili((RoofCargo.SHOWN + 1.0) / RoadLife.TICK):
			roof.step(RoadLife.TICK, driving)
		_want(roof.active() and d.pace().is_equal_approx(Vector2.ONE * RoofCargo.LEAVE), "roof: its car stays slow after it was seen")
		car.global_position.x = d.pos.x + 60.0
		driving[0] = car.global_position
		look.call(car.global_position.x + 30.0)
		roof.step(RoadLife.TICK, driving)
		await process_frame
		_want(not roof.active() and not d.persistent and d.pace().is_equal_approx(Vector2(1.1, 0.9)) and not is_instance_valid(node), "roof: not cleared behind the player")
		await ready.call()
		_want(roof._next != kind, "roof: the same load twice in a row")
		digest.append("roof: %s seen, %d triangles at most" % [kind, most])
	if d.active:
		traffic.remove(d)
	_pool_whole(bits[1], "roof")
	_free(bits)
	await process_frame


## The kamikaze taxi: never on a street that has just had its moment, acts only with room to brake, stands in its lane
## with the hazards on, a turn with no road back becomes a stop, and it is an ordinary taxi again after.
func _check_kamikaze(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _life(map, 0)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	var cam: Camera3D = bits[6]
	var g := life.graph
	life.roof = null
	life.kamikaze = Kamikaze.new(life)
	var it: Kamikaze = life.kamikaze
	var at_s := 60.0
	var at := g.point_at(0, 60.0, g.lane_offset(0, 0))
	car.global_position = Vector3(at.x, 0.0, at.y)
	car.rotation.y = -PI * 0.5
	traffic.player_pos = car.global_position
	cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(at.x + 30.0, 50.0, at.y)).looking_at(Vector3(at.x + 30.0, 0.0, at.y), Vector3.FORWARD)
	cam.size = 60.0
	cam.reset_physics_interpolation()
	traffic._update_view()
	await process_frame  # a camera answers from where it was last drawn
	var driving := [car.global_position, 50.0, false, 10.0]
	var d := traffic.add_car(0, 0, 150.0, 0, Color.WHITE, Traffic.DRESS_NONE, Traffic.Kind.TAXI)
	d.persistent = false
	d.v = 8.0
	# A driver of the town's own: with its manners off `_drive` reads the other pace (2027-01-01: the taxi flashed and drove on).
	d.manner_profile = true
	d.manner_base_speed = 1.0
	life._recency.moving = 1000.0
	life._recency._small_at = 1000.0 - Kamikaze.QUIET + 1.0
	it.step(RoadLife.TICK, driving)
	_want(not it.active(), "kamikaze: within the quiet time of another moment")
	life._recency._small_at = -INF
	_want(it._room(), "kamikaze: no room on a quiet street")
	var held := life.peers
	var crash := Rules.Recency.new()
	crash.moving = 1000.0
	life.peers = [func() -> Dictionary: return crash.status(true)] as Array[Callable]
	_want(not it._room(), "kamikaze: sent while a crash or road works stand on the street")
	life.peers = held
	it.forced = "turn"
	it._wait = 0.0
	life.free_drive = func() -> bool: return false
	it.step(RoadLife.TICK, driving)
	_want(not it.active(), "kamikaze: sent while the player has a job")
	life.free_drive = Callable()
	it._wait = 0.0
	it.step(RoadLife.TICK, driving)
	if not it.active():
		problems.append("kamikaze: none with a taxi ahead")
	else:
		_want(it.out["d"] == d and d.persistent and life.waits(), "kamikaze: not on the town's own taxi, or the beat not told")
		it.step(RoadLife.TICK, driving)
		_want(int(it.out["state"]) == 0, "kamikaze: it acts 90 m ahead")
		for i in 120:
			traffic._drive(d, 1.0 / 60.0)
		_want(d.v < g.e_speed[d.edge] * 0.6, "kamikaze: it doesn't wait for the player, %.1f m/s" % d.v)
		for metres: float in [22.0, 34.0]:
			d.pos = car.global_position + Vector3(metres, 0.0, 0.0)
			traffic._update_view()
			for i in ceili((Kamikaze.TURN_TRIES + 0.5) / RoadLife.TICK):
				it.step(RoadLife.TICK, driving)
			_want((int(it.out["state"]) == 1) == (metres > 28.0), "kamikaze: %.0f m ahead at 50 km/h it %s" % [metres, "acts" if metres < 28.0 else "does nothing"])
		_want(it.out["act"] == &"stop" and d.speed_factor == 0.0 and d.indicator == Traffic.Indicator.HAZARDS, "kamikaze: it doesn't stand with its hazards on")
		var sighting := Vector2(d.pos.x, d.pos.z)
		for i in 240:
			traffic._drive(d, 1.0 / 60.0)
		_want(d.v < 0.5, "kamikaze: the hazards flash and it drives on, %.1f m/s" % d.v)
		for i in ceili((Kamikaze.STOPS + 0.5) / RoadLife.TICK):
			it.step(RoadLife.TICK, driving)
		_want(d.speed_factor > 1.0 and d.indicator == Traffic.Indicator.OFF and not life.waits(), "kamikaze: it stands for good")
		d.pos = car.global_position - Vector3(40.0, 0.0, 0.0)
		it.step(RoadLife.TICK, driving)
		_want(not it.active() and not d.persistent and d.speed_factor <= 1.1 and d.manner_base_speed == 1.0, "kamikaze: not let go behind the player")
		_check_small_beat(life, sighting, "kamikaze")
		it.forced = ""
		it._wait = 0.0
		it.step(RoadLife.TICK, driving)
		_want(not it.active() and it._next_at > life._recency.moving + 60.0, "kamikaze: another at once")
		# A lane shut ahead: stopping in the other one would close the street, also where the turn finds no road back.
		var back: float = d.s
		d.s = at_s + 90.0
		d.pos = car.global_position + Vector3(90.0, 0.0, 0.0)
		it.forced = "turn"
		it._next_at = 0.0
		it._wait = 0.0
		it.step(RoadLife.TICK, driving)
		_want(it.active() and not it._works_near(d), "kamikaze: none for the road works' case")
		_want(g.close_lane(d.edge, d.lane + 1, d.s + 20.0, d.s + 40.0), "kamikaze: no lane to shut")
		_want(it._works_near(d) and not it._open_road(d), "kamikaze: the street with a lane shut counts as open")
		d.pos = car.global_position + Vector3(34.0, 0.0, 0.0)
		d.v = 8.0
		traffic._update_view()
		var acted := it.acted
		for i in ceili((Kamikaze.TURN_TRIES + 0.5) / RoadLife.TICK):
			it.step(RoadLife.TICK, driving)
		_want(not it.active() and it.acted == acted and d.speed_factor > 0.0, "kamikaze: it stops in the one open lane by the road works")
		d.s = back
		digest.append("kamikaze: one stop")
	if d.active:
		traffic.remove(d)
	_pool_whole(bits[1], "kamikaze")
	_free(bits)
	await process_frame


## High's clear stretch is longer than the old search. First make the whole reachable stretch visible,
## then open the road and count the births beyond it, including at a modest closing speed.
func _check_street_placements(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _life(map, 0)
	await process_frame
	var life: RoadLife = bits[0]
	var traffic: Traffic = bits[1]
	var car: Node3D = bits[2]
	var cam: Camera3D = bits[6]
	var graph: LaneGraph = life.graph
	var old_level := Tiers.level
	var old_blocks := Tiers.blocks
	Tiers.level = Tiers.HIGH
	Tiers.blocks = false
	var at := graph.point_at(0, 60.0, graph.lane_offset(0, 0))
	var me := Vector3(at.x, 0.0, at.y)
	car.global_position = me
	car.rotation.y = -PI * 0.5
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.global_transform = Transform3D(Basis.IDENTITY, me + Vector3(-7.0, 3.0, 0.0)).looking_at(me + Vector3(25.0, 1.0, 0.0))
	cam.reset_physics_interpolation()
	traffic.street_view = true
	traffic.player_pos = me
	traffic._update_view()
	_want(traffic.lens_birth() > 150.0 and traffic.birth_visible(me + Vector3(150.0, 0.0, 0.0), 3.4, 4.0), "street placements: fixture lacks High's clear stretch")
	var taxi := Kamikaze.new(life)
	taxi.forced = "stop"
	var roof := RoofCargo.new(life)
	var roof_mesh := RoofModels.build(&"piano")
	roof._next = &"piano"
	var driving := [me, 29.0, false, 29.0 / 3.6]
	graph.e_shut[0] = 60.0 + 150.0
	taxi._send(driving)
	var taxi_born_visible := taxi.active()
	if taxi_born_visible:
		var d: Traffic.Driver = taxi.out["d"]
		taxi._over("test")
		traffic.remove(d)
	var town := traffic.add_car(0, 0, 165.0, 0, Color.WHITE)
	town.persistent = false
	_want(roof._town_car(me, Vector2.RIGHT) == null, "street placements: borrowed car may take a load in sight")
	traffic.remove(town)
	roof._ready = roof_mesh
	var roof_born_visible := roof._send(driving)
	if roof_born_visible:
		var d: Traffic.Driver = roof.out["d"]
		roof.end("test")
		traffic.remove(d)
	_want(not taxi_born_visible and not roof_born_visible, "street placements: births on the visible-only stretch, taxi %s, roof %s" % [taxi_born_visible, roof_born_visible])
	graph.e_shut[0] = INF
	var safe_taxis := 0
	var safe_loads := 0
	for i in 3:
		taxi._send(driving)
		if taxi.active():
			var d: Traffic.Driver = taxi.out["d"]
			if not traffic.birth_visible(d.pos, 2.5, d.length * 0.5):
				safe_taxis += 1
				taxi._follow(0.25, driving)
				_want(taxi.active(), "street placements: newly sent taxi is already too far away")
				if taxi.active() and i == 0:
					var elapsed := Kamikaze.LIFE + 1.0
					d.pos.x -= elapsed * (float(driving[3]) - Kamikaze.PACE * Kamikaze.DAWDLE)
					taxi._follow(elapsed, driving)
					_want(taxi.active(), "street placements: approaching taxi expired at the old timeout")
			if taxi.active():
				taxi._over("test")
			traffic.remove(d)
		roof._ready = roof_mesh
		if roof._send(driving):
			var d: Traffic.Driver = roof.out["d"]
			if not traffic.birth_visible(d.pos, 3.4, 4.0):
				safe_loads += 1
			if i > 0:
				_check_street_roof_cleanup(roof, d, driving, i == 2)
			if roof.active():
				roof.end("test")
			traffic.remove(d)
	_want(safe_taxis > 0 and safe_loads > 0, "street placements: safe births on open road, %d taxis, %d loads" % [safe_taxis, safe_loads])
	roof.dispose()
	digest.append("High straight road: %d hidden taxi births, %d hidden roof births" % [safe_taxis, safe_loads])
	Tiers.level = old_level
	Tiers.blocks = old_blocks
	_free(bits)
	await process_frame


## Move the same car through the visibility boundary without recycling its driver generation.
func _check_street_roof_cleanup(roof: RoofCargo, d: Traffic.Driver, driving: Array, previous: bool) -> void:
	var life: RoadLife = roof.life
	var traffic: Traffic = life.traffic
	var me: Vector3 = driving[0]
	d.pos = me + Vector3(105.0, 0.0, 0.0)
	_want(traffic.birth_visible(d.pos, 3.4, 4.0), "street placements: cleanup fixture is out of sight")
	life.hushed = func() -> bool: return true
	if previous:
		roof.out["shown"] = RoofCargo.HOLD + 1.0
		roof.step(RoadLife.TICK, driving)
	roof.step(RoadLife.TICK, driving)
	_want(not roof.past.is_empty() if previous else roof.active(),
			"street placements: %s load removed in sight" % ("previous" if previous else "active"))
	d.pos.x = me.x + traffic.lens_birth() + 30.0
	roof.step(RoadLife.TICK, driving)
	_want(roof.past.is_empty() and not roof.active(), "street placements: load kept outside the clear stretch")
	life.hushed = Callable()


## Once the producer stops holding the street, another owner still waits the configured gap.
func _check_small_beat(life: RoadLife, at: Vector2, owner: String) -> void:
	var peer := Rules.Recency.new()
	peer.vary(1.0)
	_want(not Rules.site_free(at, false, peer, [life.moment_status()]), owner + ": the sighting site can be reused at once")
	life._recency.advance(peer.small_gap - 0.01, true)
	_want(not bool(life.moment_status()["small_waiting"]), owner + ": the temporary hold hides the shared spacing")
	_want(not Rules.room_for(false, peer, [life.moment_status()]), owner + ": another small scene can start before the full gap")
	life._recency.advance(0.02, true)
	_want(Rules.room_for(false, peer, [life.moment_status()]), owner + ": another small scene cannot start after the full gap")


## The Elka: with elka_share 1 the band's cars are Elkas (dressed, slow; none of the crazy ones),
## the release puts the count back; tailing one makes a line, a horn behind one another.
func _check_elka(map: Node3D, digest: PackedStringArray) -> void:
	var bits := _life(map, 100)
	var life = bits[0]
	var traffic: Node3D = bits[1]
	var car: Node3D = bits[2]
	traffic.elka_share = 1.0
	traffic.crazy_target = 0
	traffic.loud_target = 0
	var cam: Camera3D = bits[6]
	cam.global_transform = Transform3D(Basis.IDENTITY, Vector3(600.0, 50.0, 0.0)).looking_at(Vector3(600.0, 0.0, 0.0), Vector3.FORWARD)
	cam.size = 300.0
	traffic.call("_update_view")
	traffic.call("_count_target")
	var made := 0
	for k in 40:
		if traffic.call("_try_spawn", true):
			made += 1
	var elkas: Array = []
	for d in traffic.drivers():
		if d.kind == 0 and d.dress == Traffic.DRESS_ELKA and is_equal_approx(d.speed_factor, Traffic.ELKA_PACE):
			elkas.append(d)
	var cars_n: int = traffic.drivers().filter(func(d): return d.kind == 0).size()
	if elkas.is_empty() or elkas.size() != cars_n or traffic.elka_count != elkas.size():
		problems.append("elka: %d Elkas of %d cars, count %d" % [elkas.size(), cars_n, traffic.elka_count])
		_pool_whole(bits[1], "elka")
		_free(bits)
		await process_frame
		return
	var e = elkas[0]
	var fwd := Vector2(-sin(e.yaw), -cos(e.yaw))
	var behind := Vector2(e.pos.x, e.pos.z) - fwd * 10.0
	car.global_position = Vector3(behind.x, 0.0, behind.y)
	car.global_transform.basis = Basis(Vector3.UP, e.yaw)
	life.elka_on = true
	for k in 20:
		life._elka_step(0.25, [car.global_position, 20.0, false, 5.0])
	var tailed: int = life.elka_lines
	life.honk(car.global_position)
	if tailed != 1 or life.elka_lines != 2:
		problems.append("elka: %d lines after 5 s behind one, %d after a horn (want 1, 2)" % [tailed, life.elka_lines])
	for d in elkas:
		traffic.remove(d)
	if traffic.elka_count != 0:
		problems.append("elka: the count is %d after every Elka went (want 0)" % traffic.elka_count)
	digest.append("elka: %d of %d spawns, a line when tailed, one at a horn" % [elkas.size(), made])
	for d in traffic.drivers().duplicate():
		traffic.remove(d)
	_pool_whole(bits[1], "elka")
	_free(bits)
	await process_frame
