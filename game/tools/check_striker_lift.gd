extends SceneTree
## The late striker (striker_lift.gd, striker.gd, stadium_match.gd; docs/design/heli-striker.md) on the activity
## kit, the real director, the real helicopter and the shared rope, over a flat world with the club's tower; the
## places on the committed map:
##  1. the words: every tag the script asks for is in dialogue.json in both languages, each talker has lines for
##     each moment, and what is said on a phone's screen stays short;
##  2. the rules: starts, bench and stoppage time by the clock, all paid, starting best; the clock's text;
##  3. the places: the sofa stands on THE WJU's deck clear of its furniture; the whole pitch lies inside the
##     stadium; the straight flight at full speed fits the kick-off with a few seconds to spare, not many;
##  4. a whole run flown with the stick: the call only with the helicopter open, take-off, the hook over the
##     roof without ▼, no landing with a load, the set-down on the pitch, paid once, the goal, the card, GOLD;
##  5. late and wild: still paid, SILVER, and the match has begun without him; ✕ with a load pays nothing and
##     leaves nothing behind, and ✕ does nothing once he is paid;
##  6. nothing of it is left drawn after a run, once the player has gone.
##  7. the life round it: the party is on the club's real deck, big, and nobody stands on the sofa's rug or in the
##     furniture; the police stand off every road and out of every wall.
##  8. the opening holds take-off, a resume skips it, and the pickup film holds the load until the live lift;
##     at set-down each entry shows its own goal once and pays once. All three films pause the clock.
##  9. the optional beer stop: one side card after the club, the street and its airspace, both
##     answers and the timeout, flying past, safe hovering, the match clock, quitting and resuming.
##   godot --headless --path game --script res://tools/check_striker_lift.gd -- --nosave
const Fakes := preload("res://tools/fakes.gd")
const DialogueScript := preload("res://scripts/dialogue.gd")
const Activity := preload("res://scripts/activity.gd")
const Activities := preload("res://scripts/activities.gd")
const GameCtx := preload("res://scripts/game_ctx.gd")
const DevFlags := preload("res://scripts/dev_flags.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Heli := preload("res://scripts/heli.gd")
const Sling := preload("res://scripts/sling.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Striker := preload("res://scripts/striker.gd")
const StadiumMatch := preload("res://scripts/stadium_match.gd")
const StrikerLift := preload("res://scripts/striker_lift.gd")
const Beer := preload("res://scripts/striker_beer.gd")

const ClubParty := preload("res://scripts/club_party.gd")
const MatchPolice := preload("res://scripts/match_police.gd")

const DT := 1.0 / 60.0
const SCRATCH := "user://check_striker_lift.cfg"
## A bubble and a hint stay under this many letters, the offer
## in two lines, the row in QUESTS in one (F: "there is too much text").
const SHORT := 62
const OFFER := 84
const ROW := 41


## Flat ground with the club's tower on it.
class TowerMap extends Fakes.FlatMap:
	var close_street := false

	func top_height(x: float, z: float, _r := 0.0) -> float:
		var p := Vector2(x, z)
		if p.distance_to(StrikerLift.CLUB) < 20.0:
			return StrikerLift.CLUB_DECK
		return Heli.CRUISE + 5.0 if close_street and p.distance_to(Vector2(-780, -40)) < 35.0 else 0.0


class StrikerDialogue extends Fakes.Dialogue:
	func line(group: String, tag := "", prefer := false) -> Array:
		var recorded := super(group, tag, prefer)
		return DialogueScript.words(group, tag) if group == "striker_lift" else recorded


var bad: Array[String] = []
var _hud: Fakes.Hud
var _wallet: Wallet
var _dialogue: Fakes.Dialogue
var _sfx: Fakes.Sfx
var _heli: Heli
var _director: Activities
var _lift: StrikerLift
var _flying := false
var _takeoffs := 0
var _scene_up: Callable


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
	_life(data)
	_make(data)
	_beer_place(data)
	await _interrupt_and_resume()
	_lift.set("_scene_up", Callable())
	_whole_run()
	_late_run()
	_lift.set("_scene_up", _scene_up)
	await _filmed_run("oskar_goal", 0.0)
	await _filmed_run("oskar_goal_bench", 50.0)
	await _filmed_run("oskar_goal_stoppage", 120.0)
	_unfilmed_run(true)
	_unfilmed_run(false)
	_lift.set("_scene_up", Callable())
	_beer_choices(data)
	_beer_flight()
	_beer_cancel_and_resume()
	_given_up()
	_wallet.free()
	if FileAccess.file_exists(SCRATCH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH))
	if bad.is_empty():
		print("check_striker_lift: OK")
	for b in bad:
		print("check_striker_lift: " + b)
	quit(0 if bad.is_empty() else 1)


func _words() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var tags := {}
	for g: String in ["striker_lift", "striker_lift_halina", "striker_lift_oskar"]:
		for l: Array in d.get(g, []):
			var t := str((l[2] as Dictionary).get("only", "") if l.size() > 2 else "")
			tags[g + "/" + t] = true
			_ok(str(l[0]) != "" and str(l[1]) != "" and str(l[0]).count("{") == str(l[1]).count("{"), "%s: both languages, the same blanks: %s" % [g, l[0]])
			for k in 2:
				_ok(str(l[k]).length() <= {"offer_body": OFFER, "blurb": ROW}.get(t, SHORT), "too long (%d): %s" % [str(l[k]).length(), l[k]])
	var want := ["entry_1", "entry_2"]
	for n in 3:
		want.append_array(["done_%d_title" % n, "done_%d_body" % n])
	for m: RegExMatch in RegEx.create_from_string("\"(hint_[a-z]+)\"|_w\\(\"([a-z_]+)\"").search_all(FileAccess.get_file_as_string("res://scripts/striker_lift.gd")):
		want.append(m.get_string(1) + m.get_string(2))
	for t: String in ["beer_ask", "beer_place", "beer_yes", "beer_no", "beer_hover", "beer_skipped"]:
		want.append(t)
	_ok(want.size() > 24, "the script's word tags were read (%d)" % want.size())
	for t: String in want:
		_ok(t in ["entry_", "done_"] or tags.has("striker_lift/" + t), "dialogue.json striker_lift has no line tagged %s" % t)
	for t: String in ["late", "stoppage"]:
		_ok(tags.has("striker_lift_halina/" + t), "Halina has no line for '%s'" % t)
	for t: String in ["hello", "hook", "swing", "palace", "stadium", "beer_handover"]:
		_ok(tags.has("striker_lift_oskar/" + t), "Oskar has no line for '%s'" % t)


func _rules() -> void:
	var k := StrikerLift.KICKOFF
	var best := StrikerLift.pay(0.0, k - 1.0)
	var rough := StrikerLift.pay(999.0, k - 1.0)
	var bench := StrikerLift.pay(0.0, k + 5.0)
	var last := StrikerLift.pay(999.0, 9999.0)
	_ok(best[2] == 3 and rough[2] == 2 and bench[2] == 2 and last[2] == 1, "stars: in time and smooth 3, one missed 2, both missed 1")
	_ok(best[0] > rough[0] and best[0] > bench[0] and bench[0] > last[0] and last[0] >= 200, "the starting eleven pays best, stoppage time is still paid well")
	_ok(StrikerLift.clock_text(k - 61.0) == "1:01" and StrikerLift.clock_text(k + 0.5) == "1'" and StrikerLift.clock_text(k + 95.5) == "90+6'",
			"the clock reads %s, %s, %s" % [StrikerLift.clock_text(k - 61.0), StrikerLift.clock_text(k + 0.5), StrikerLift.clock_text(k + 95.5)])
	var rig := Striker.build()
	var n := (rig["root"] as Node3D).find_children("*", "MeshInstance3D", true, false).size()
	_ok(n <= 7, "Oskar and his sofa are %d draw calls, not 7" % n)
	(rig["root"] as Node3D).free()


static func _inside(p: Vector2, ring: Array) -> bool:
	var pts := PackedVector2Array()
	for i in ring.size() / 2:
		pts.append(Vector2(ring[i * 2], ring[i * 2 + 1]))
	return Geometry2D.is_point_in_polygon(p, pts)


func _places(data: Dictionary) -> void:
	var club := Landmarks.spektrum_plan(data)
	_ok(not club.is_empty(), "THE WJU is not on the map")
	if club.is_empty():
		return
	_ok(absf(float(club["deck_h"]) - StrikerLift.CLUB_DECK) < 0.3, "the club's deck is %.1f m up, the sofa %.1f" % [club["deck_h"], StrikerLift.CLUB_DECK])
	# The sofa's corners stay on the deck, and nothing of the club's stands in it.
	var turn := Transform2D(-StrikerLift.CLUB_YAW, StrikerLift.CLUB)
	var half := Vector2(1.6, 0.65) * Striker.SIZE
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_ok((turn * (c * half)).distance_to(club["centre"]) < float(club["rc"]) - 0.3, "a corner of the sofa hangs over the railing")
	var lay: Dictionary = club["layout"]
	var things: Array = [[lay["dj"], 1.6]]
	for p: Vector2 in lay["palms"]:
		things.append([p, 0.6])
	for g: Array in lay["groups"]:
		things.append([g[0], 1.7])
	for t: Array in things:
		var q := (turn.affine_inverse() * (t[0] as Vector2)).abs() - half
		var gap := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
		_ok(gap >= float(t[1]), "the sofa stands in the club's furniture at %s (%.1f m)" % [t[0], gap])
	var bowl: Array = data["buildings"].filter(func(b: Dictionary) -> bool: return _inside(StadiumMatch.CENTRE, b["p"]))
	_ok(not bowl.is_empty(), "the pitch's middle is not in the stadium")
	var f := StadiumMatch.frame(0.0)
	for c in StadiumMatch.tier_ring(1.0):
		var q := f * Vector3(c.x, 0, c.y)
		_ok(bowl.any(func(b: Dictionary) -> bool: return _inside(Vector2(q.x, q.z), b["p"])), "a corner of the stands is outside the stadium")
	# The frame is the one the stadium is modelled in (ujazdow.gd `_find_legia`): its walls' half sizes fit the
	# mapped outline from the middle, both ways (a wrong axis put the match across the stands).
	var half_box := Vector2.ZERO
	var lop := Vector2.ZERO
	for b: Dictionary in bowl.slice(0, 1):
		var lo := Vector2(INF, INF)
		var hi := -lo
		for i in (b["p"] as Array).size() / 2:
			var q := f.affine_inverse() * Vector3(b["p"][i * 2], 0, b["p"][i * 2 + 1])
			lo = lo.min(Vector2(q.x, q.z))
			hi = hi.max(Vector2(q.x, q.z))
		half_box = (hi - lo) * 0.5
		lop = (hi + lo) * 0.5
	_ok(half_box.distance_to(Vector2(76.4, 96.5)) < 1.5 and lop.length() < 1.0, "the match is not laid along the stadium: %s, off by %s" % [half_box, lop])
	_ok(absf(f.basis.determinant() - 1.0) < 0.001, "the match's frame is turned inside out")


func _life(data: Dictionary) -> void:
	var club := Landmarks.spektrum_plan(data)
	if not club.is_empty():
		_ok((club["centre"] as Vector2).distance_to(ClubParty.CENTRE) < 0.1 and absf(float(club["rc"]) - ClubParty.RADIUS) < 0.1, "the party is not on the club's deck")
	var rug := StrikerLift.CLUB - ClubParty.CENTRE
	var plan := ClubParty.places(rug, StrikerLift.PARTY_OFF)
	_ok(plan["dancers"].size() >= 20 and plan["guests"].size() >= 15, "a thin party: %d dance, %d talk" % [plan["dancers"].size(), plan["guests"].size()])
	for g: Array in plan["dancers"] + plan["guests"]:
		var p: Vector2 = g[0]
		_ok(p.length() < ClubParty.RADIUS - 1.0 and p.distance_to(rug) > StrikerLift.PARTY_OFF, "a guest on the railing or on Oskar's rug: %s" % p)
	var f := StadiumMatch.frame(0.0)
	var spots: Array[Vector2] = []
	for c: Array in MatchPolice.CARS:
		for k: float in [-2.6, 0.0, 2.6]:
			spots.append(Vector2(c[0] + sin(c[2]) * k, c[1] + cos(c[2]) * k))
	for o in MatchPolice.OFFICERS:
		spots.append(Vector2(o.x, o.y))
	for s in spots:
		var q := f * Vector3(s.x, 0, s.y)
		var at := Vector2(q.x, q.z)
		_ok(not data["buildings"].any(func(b: Dictionary) -> bool: return _inside(at, b["p"])), "the police stand in a wall at %s" % s)
		for r: Dictionary in data["roads"]:
			var pts: Array = r["p"]
			for i in range(0, pts.size() - 3, 2):
				var a := Vector2(pts[i], pts[i + 1])
				var b := Vector2(pts[i + 2], pts[i + 3])
				if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < float(r.get("w", 6.0)) * 0.5 and str(r.get("k", "")) not in ["footway", "path", "steps", "pedestrian"]:
					_ok(false, "the police stand on a road at %s (%s, %s wide)" % [s, r.get("k"), r.get("w")])


func _make(data: Dictionary) -> void:
	var world := Node3D.new()
	root.add_child(world)
	_hud = Fakes.Hud.new()
	_wallet = Wallet.new()
	_wallet.path = SCRATCH
	_dialogue = StrikerDialogue.new()
	_sfx = Fakes.Sfx.new()
	_heli = Heli.new()
	_heli.bounds = Rect2(-9000, -9000, 18000, 18000)
	var map := TowerMap.new()
	for n: Node in [_hud, _dialogue, _sfx, _heli, map]:
		world.add_child(n)
	_heli.top_height = map.top_height
	_heli.set_physics_process(false)
	_heli.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_director = Activities.new()
	_director.wallet = _wallet
	_director.world_free = func() -> bool: return true
	var ctx := GameCtx.new()
	ctx.data = data
	ctx.flags = DevFlags.new()
	ctx.world = world
	ctx.hud = _hud
	ctx.wallet = _wallet
	ctx.dialogue = _dialogue
	ctx.sfx = _sfx
	ctx.pause = GameCtx.PauseReasons.new(self)
	_scene_up = ctx.scene_up
	ctx.map = map
	ctx.heli = _heli
	ctx.tod = Fakes.Clock.new()
	world.add_child(ctx.tod)
	ctx.vehicle = func() -> Array: return [_heli.global_position, _heli.speed() * 3.6, _flying, _heli.speed()]
	ctx.hour = func() -> float: return 15.0
	ctx.take_off = func() -> void:
		_takeoffs += 1
		_flying = true
		_heli.place(Vector3(StrikerLift.CLUB.x - 200.0, 2.0, StrikerLift.CLUB.y + 60.0), 0.0, Heli.CRUISE)
	_lift = StrikerLift.new()
	_ok(_lift.install(ctx), "the mission installs")
	world.add_child(_lift)
	_lift.setup_in(ctx)
	_lift.set_process(false)
	_director.add(_lift)
	_lift.joined(ctx)
	_lift.invites["striker"] = ["x", "x"]
	_lift.resume_rings["striker"] = _lift.ring


## Leave a taken run before the hook, then give a fresh activity its saved run mark.
func _interrupt_and_resume() -> void:
	_wallet.persistent = false
	_hud.vehicle_shown = true
	_ok(_lift.ring() and _lift.answer_now(), "Halina's call starts the run")
	var intro: Dictionary = _wallet.intro.duplicate()
	_ok(Activity.QuestBook.cut_short(intro, "striker"), "the accepted flight survives process exit")
	var go: String = _lift._w("go")[1]
	var hints := _hud.toasts_en.count(go)
	_ok(not _flying and _takeoffs == 0, "the opening must come before take-off")
	await _film("oskar_intro")
	_ok(_flying and _takeoffs == 1 and _hud.toasts_en.count(go) == hints + 1,
			"skipping the opening takes off once and gives the go hint")
	_ok(_hud.status_title != "" and _hud.hint_en != "", "the accepted flight immediately names the mission and its next action")
	_lift.drop(true)
	_ok(not Activity.QuestBook.cut_short(_wallet.intro, "striker"), "an explicit quit clears the resume mark")
	_wallet.intro = intro
	_flying = false
	_lift._resume_seen = false
	for i in int((Activity.RESUME_SETTLE + 1.0) / DT):
		_lift._process(DT)
	_ok(_lift.stage == StrikerLift.Stage.FLY and _flying and _takeoffs == 2 and not _hud.card_showing() and _lift.pixel_scenes == null,
			"the saved flight restarts at pickup through the kit without an opening film")
	if _lift.phase == Activity.Phase.RUN:
		_heli.place(_lift.club_at + Vector3(-55.0, -45.0, 0.0), 0.0, 80.0)
		_lift._fly(0.1)
		_ok("▲" in _hud.status and "▲" in _hud.hint_en and not _lift.sling.attached,
				"below the roof: keep the mission title and tell the pilot to climb in both languages")
		_lift.drop(true)
	_flying = false


## Frames of flight: the stick towards `to` as a player holds it, `side` a sideways wobble. Stops when `done` says so.
func _fly(to: Vector2, secs: float, side := 0.0, done := Callable(), brake_at := 30.0, ease_in := 0.0) -> bool:
	for i in int(secs / DT):
		var p := _heli.global_position
		var d := to - Vector2(p.x, p.z)
		var push := clampf(d.length() / brake_at, 0.0, 1.0)
		if ease_in > 0.0:
			push *= minf(1.0, (i + 1) * DT / ease_in)
		var dir := d.normalized() * push + d.normalized().orthogonal() * side * signf(sin(i * DT * 0.8)) * push
		_heli.input_dir = Vector3(dir.x, 0, dir.y).limit_length(1.0)
		_heli.climb = 0.0
		_heli._step(DT)
		_lift._process(DT)
		if done.is_valid() and bool(done.call()):
			return true
	return false


func _hook() -> void:
	_ok(_fly(StrikerLift.CLUB, 60.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.CARRY),
			"hovering over the club the sofa does not hook on: %s" % _heli.global_position)
	_ok(_dialogue.line_asks.has("sling:release") and _dialogue.line_asks.has("sling:hold"), "near the sofa the status does not say what is missing")


func _whole_run() -> void:
	_hud.vehicle_shown = false
	_ok(not _lift.ring() and _lift.phase == Activity.Phase.IDLE, "Halina rings while the helicopter is locked")
	_hud.vehicle_shown = true
	_ok(_lift.ring(), "Halina does not ring")
	_hud.press(0)
	_hud.press(0)
	_ok(StrikerLift.GameTime.in_hours(_lift.clock_node.hour, StrikerLift.HOURS), "taking the striker at night waits until the club opens")
	_ok(_lift.phase == Activity.Phase.RUN and _flying and _lift.stage == StrikerLift.Stage.FLY, "taking the job does not take off")
	_ok(_lift.party != null, "nobody parties on the roof")
	_ok(_director.load_words().is_empty(), "before the pickup landing is not free")
	_hook()
	_ok(_director.load_words().size() == 2 and str(_director.load_words()[0]) != "", "the helicopter may land with a sofa under it")
	var goal := StadiumMatch.CENTRE
	var offers := _beer_offers()
	_ok(not _lift.has_target(), "a new target at the hook sends the camera away from the lift")
	_fly(goal, 3.0)
	_ok(_lift._at.y > StrikerLift.CLUB_DECK - 0.1, "the sofa left the roof through it: %.0f m" % _lift._at.y)
	_fly(goal, 1.5)
	_ok(_lift.has_target(), "the stadium is never marked")
	_ok(_hud.status_title.contains("Oskar") and _hud.count != "" and _hud.hint_en != "",
			"the status line names Oskar, the clock and the next action")
	_ok(_fly(goal, 200.0, 0.0, func() -> bool: return _lift.sling.lowering), "over the pitch the rope does not pay out")
	_ok(_beer_offers() == offers + 1 and not _hud.card_showing() and not _lift.beer.active()
			and _at_target(goal), "ignoring one beer offer keeps the stadium and the normal landing")
	_ok(_lift.match_scene != null, "the stadium is empty")
	_ok(_lift.match_scene != null and _lift.match_scene.has_node("MatchPolice"), "no police at the stadium")
	_ok(_lift.party == null, "the party is still drawn from the stadium")
	_ok(absf(_heli.global_position.y - Heli.CRUISE) < 4.0, "past the club the helicopter stays at %.0f m" % _heli.global_position.y)
	_ok(_director.tilted(-30.0) < -48.0 and _director.tilted(-70.0) == -70.0, "over the stadium the camera does not look down into it: %.0f" % _director.tilted(-30.0))
	var zl := _wallet.zl
	_ok(_fly(goal, 20.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.SHOW), "he never touches down in the ring")
	print("check_striker_lift: a straight flight: %s" % _lift.last)
	var spare := StrikerLift.KICKOFF - float(_lift.last.get("secs", 0.0))
	_ok(spare > 8.0 and spare < 45.0, "a straight flight leaves %.0f s of the clock" % spare)
	_ok(_wallet.zl == zl + int(_lift.last["pay"]) and int(_wallet.jobs.get("striker_lift", 0)) == 1, "the pay is not in the wallet once")
	_ok(_heli.sling == 0.0 and not _lift.sling.visible, "set down: the rope is still there or the helicopter still heavy")
	_ok(_hud.status_title.contains("Oskar") and _hud.hint_en != "" and not _lift.has_target(),
			"after set-down: keep the mission and next action visible through the goal")
	_ok(not _lift.takes_abort(), "he is paid, and the ✕ can still give the run up")
	_ok(_fly(goal, 10.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.RESULT), "no result card after the goal")
	_ok(_lift._scored and _lift.match_scene.act == StadiumMatch.Act.GOAL, "he does not score")
	_ok(_lift.last.get("stars") == 3 and _lift.result == Activity.Result.GOLD, "a smooth straight flight is not three stars: %s" % _lift.last)
	_hud.press(0)
	_ok(_lift.phase == Activity.Phase.IDLE and _lift.match_scene != null, "the match goes with the card still in the air")
	_ok(_director.tilted(-30.0) == -30.0, "the run is over, the camera is not back")
	_fly(StrikerLift.CLUB, 30.0)
	_ok(_lift._rig.is_empty() and _lift.match_scene == null, "the player is gone, the match is not")


func _late_run() -> void:
	_heli.place(Vector3(StrikerLift.CLUB.x - 60.0, 140.0, StrikerLift.CLUB.y), 0.0, 140.0)
	_lift.start()
	_hook()
	_lift.sling.secs = StrikerLift.KICKOFF - 60.0
	var goal := StadiumMatch.CENTRE
	_ok(_fly(goal, 260.0, 0.8, func() -> bool: return _heli.global_position.distance_to(_lift.pitch_at) < 200.0), "a weaving flight never gets there")
	_ok(_lift.match_scene != null and _lift.match_scene.act == StadiumMatch.Act.PLAY, "after the kick-off they do not play")
	_ok(_fly(goal, 60.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.RESULT), "the late flight never lands")
	print("check_striker_lift: a late, wild flight: %s" % _lift.last)
	_heli.alt_target = 3.0  # ▼ still held
	_fly(goal, 0.2)
	_ok(_heli.alt_target >= Heli.CRUISE, "the helicopter stays low over Oskar and hides the goal")
	_ok(_lift.last.get("entry") != StrikerLift.Entry.STARTS and int(_lift.last.get("pay", 0)) >= 200 and _lift.result == Activity.Result.SILVER,
			"a late flight is not paid off the bench: %s" % _lift.last)
	_ok(_dialogue.count("striker_lift_oskar", "swing") > 0 and _dialogue.count("striker_lift_halina", "late") == 1, "nobody says a word about the swing or the whistle")
	_hud.press(0)


func _film(id: String, tap := true) -> void:
	var film := _lift.pixel_scenes
	_ok(film != null and film.id == id and paused and not _hud.visible, "%s must pause and cover the game" % id)
	if film == null:
		return
	var secs := _lift.sling.secs
	var run_t := _lift._run_t
	var show_t := _lift._show_t
	_lift.set_process(true)
	await create_timer(0.2).timeout
	_lift.set_process(false)
	_ok(film.frame > 0 and _lift.sling.secs == secs and _lift._run_t == run_t and _lift._show_t == show_t,
			"%s must play while the flight and match clocks stand" % id)
	if tap:
		film._age = 1.0
		var touch := InputEventScreenTouch.new()
		touch.pressed = true
		root.push_input(touch)
	else:
		for i in 240:
			if _lift.pixel_scenes == null:
				break
			film._process(0.1)
	_ok(_lift.pixel_scenes == null and not paused and _hud.visible, "%s must return to the game once" % id)
	await process_frame


func _filmed_run(goal_film: String, delay: float) -> void:
	_heli.place(Vector3(StrikerLift.CLUB.x - 60.0, 140.0, StrikerLift.CLUB.y), 0.0, 140.0)
	_lift.intent = "play_now"
	_ok(_lift.ring() and _lift.open_offer_now(), "QUESTS opens Halina's offer")
	_hud.press(0)
	await _film("oskar_intro")
	_hook()
	_ok(_lift.sling.attached and _lift.sling.resting and _lift.sling.secs == 0.0, "pickup must play at the hook on the deck")
	_ok(_lift.party != null and _lift.party._wave_until > _lift.party._t, "the rooftop dancers wave as the sofa lifts")
	var pos := _heli.global_position
	var load := _lift.sling.p
	var offers := _beer_offers()
	_ok(not _hud.card_showing() and _lift.beer.state == Beer.Stop.WAITING, "no beer offer during the pickup film")
	await _film("oskar_pickup", goal_film != "oskar_goal")
	_ok(_beer_offers() == offers and not _hud.card_showing(), "ending the film still requires clearing the club")
	_ok(_lift.sling.attached and _lift.sling.resting and _lift.sling.secs == 0.0
			and _heli.global_position == pos and _lift.sling.p == load and _lift.sling.churn == 0.0,
			"the hook position, load, clock and churn must hold until the film ends")
	var goal := StadiumMatch.CENTRE
	_ok(_fly(goal, 15.0, 0.0, func() -> bool:
		return StrikerLift._flat(_lift.sling.p, _lift.club_at) > StrikerLift.CLUB_CLEAR or _lift.pixel_scenes != null),
			"the sofa never leaves the roof under the live rope")
	_ok(_lift.pixel_scenes == null and not _lift.sling.resting and _lift.sling.visible
			and _lift.sling.secs > 0.0 and _lift.sling.churn < Sling.CAREFUL and _lift.party != null
			and is_equal_approx(Sling.anchor_of(_heli).distance_to(_lift.sling.p), _lift.sling.length),
			"departure must lift the sofa smoothly in gameplay, with the party still on the roof")
	_ok(_fly(goal, 2.0, 0.0, func() -> bool: return _beer_offers() > offers) and _beer_offers() == offers + 1,
			"after the pickup film and club clearance Oskar asks once")
	_lift.sling.secs += delay  # leave the flight alone and exercise each match entry
	var zl := _wallet.zl
	var jobs := int(_wallet.jobs.get("striker_lift", 0))
	var cheers := _sfx.played.count(["crowd_cheer", Vector3.INF])
	_ok(_fly(goal, 260.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.SHOW), "the filmed flight never lands")
	_ok(not _lift._scored, "the pitch starts the goal behind the ending")
	await _film(goal_film, goal_film != "oskar_goal_bench")
	_ok(_lift._scored and _lift.match_scene.act == StadiumMatch.Act.GOAL and _lift.match_scene.ball_at.is_equal_approx(StrikerLift.TOP_CORNER),
			"the pitch must start at the cheering after " + goal_film)
	_ok(_fly(goal, 10.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.RESULT), "no result card after " + goal_film)
	_hud.press(0)
	_ok(_wallet.zl == zl + int(_lift.last.get("pay", 0)) and int(_wallet.jobs.get("striker_lift", 0)) == jobs + 1,
			"the filmed delivery pays once for " + goal_film)
	_ok(_sfx.played.count(["crowd_cheer", Vector3.INF]) == cheers + 1, "the stadium celebrates once after " + goal_film)


func _unfilmed_run(replay: bool) -> void:
	_flying = false
	_lift.intent = "replay" if replay else ""
	_lift.autopilot = not replay
	var offers := _beer_offers()
	_lift.start()
	_ok(_flying and _lift.pixel_scenes == null, "replay and autopilot take off without the opening")
	_hook()
	var goal := StadiumMatch.CENTRE
	_ok(_lift.sling.resting and _lift.pixel_scenes == null, "replay and autopilot hook on the deck without a scene")
	_ok(_fly(goal, 260.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.SHOW or _lift.pixel_scenes != null),
			"the unfilmed flight never lands")
	_ok(_lift.pixel_scenes == null and not _lift._scored and _lift.stage == StrikerLift.Stage.SHOW,
			"replay and autopilot start the pitch sequence before the goal")
	_ok(_beer_offers() == offers + (1 if replay else 0), "a player replay can get the offer, autopilot cannot")
	_ok(_fly(goal, 10.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.RESULT), "no result card without a scene")
	_ok(_lift._scored and _lift.match_scene.act == StadiumMatch.Act.GOAL, "the pitch scores its own goal without a film")
	_hud.press(0)
	_lift.autopilot = false


func _beer_place(data: Dictionary) -> void:
	var at := _lift.beer.at
	_ok(at.is_finite(), "THE TAPCZAN needs a usable street point")
	if not at.is_finite():
		return
	var p := Vector2(at.x, at.z)
	var extra := p.distance_to(StrikerLift.CLUB) + p.distance_to(StadiumMatch.CENTRE) - StrikerLift.CLUB.distance_to(StadiumMatch.CENTRE)
	_ok(extra > 100.0 and extra < 150.0, "THE TAPCZAN adds %.0f m of flight" % extra)
	for b: Dictionary in data["buildings"]:
		var points: Array = b["p"]
		_ok(not _inside(p, points), "THE TAPCZAN beer line starts inside a building")
		for i in range(0, points.size(), 2):
			var j := (i + 2) % points.size()
			var a := Vector2(points[i], points[i + 1])
			var c := Vector2(points[j], points[j + 1])
			var gap := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, c))
			_ok(gap > Beer.RING_R or float(b["h"]) < 1.0, "a building crosses the hover ring")
			_ok(gap > Beer.RING_R + Beer.HeliBody.BLADE_REACH or float(b["h"]) < Heli.CRUISE - Sling.ROPE - Striker.TALL,
					"a building is too close to the rotor or sofa at cruise")
	print("check_striker_lift: THE TAPCZAN at %s, %.1f m extra" % [p, extra])


func _beer_offers() -> int:
	return _hud.cards.count(_lift._w("beer_ask")[0])


func _at_target(p: Vector2) -> bool:
	var target := _lift.target_position()
	return Vector2(target.x, target.z).distance_to(p) < 0.01


func _beer_flag() -> void:
	var flags := DevFlags.new()
	var game: Node = load("res://scripts/main.gd").new()
	flags.m = game
	flags.parse_with(PackedStringArray(["--striker=beer", "--nosave"]))
	_lift._flag = flags.striker_flag
	game.free()
	_flying = true
	_lift._test_start(func(_at: Vector3) -> void: pass)
	_lift._flag = ""


func _beer_choices(data: Dictionary) -> void:
	var offer_count := _beer_offers()
	var goal := StadiumMatch.CENTRE
	_beer_flag()
	_ok(_lift.sling.attached and StrikerLift._flat(_heli.global_position, _lift.club_at) > StrikerLift.CLUB_CLEAR,
			"--striker=beer starts hooked on just clear of THE WJU")
	_hud.show_card("Other card", "", PackedStringArray(["OK"]), Color.WHITE)
	_fly(goal, 1.0)
	_ok(_hud.card == "Other card" and _beer_offers() == offer_count, "the beer offer must wait for the open card")
	_hud.hide_card()
	var secs := _lift.sling.secs
	_fly(goal, 1.0)
	_ok(_hud.side and not _hud.card_modal and not _lift.scene_on() and _hud.card_is(_lift)
			and _hud.button_words == PackedStringArray(["Dobra|Sure", "Na stadion|To the stadium"])
			and _at_target(goal) and _lift.sling.secs > secs + 0.9 and _director.holds_calls(),
			"the two-answer side card leaves flight and the clock running, with the stadium marked and 112 held")
	_hud.press(1)
	_ok(_at_target(goal) and not _hud.card_showing() and not _lift.beer.active(), "Na stadion keeps the route immediately")
	_fly(goal, Beer.OFFER_LIFE + 1.0)
	_ok(_beer_offers() == offer_count + 1 and _at_target(goal), "refusal is final for this run")
	_lift.drop(true)
	_ok(not _director.holds_calls(), "ending the run releases 112")

	offer_count = _beer_offers()
	for reason: String in ["late", "past", "blocked"]:
		_beer_flag()
		var at := _lift.beer.at
		if reason == "late":
			_lift.sling.secs = StrikerLift.KICKOFF - Beer.MIN_LEFT + 0.5
		elif reason == "past":
			var past := at.lerp(_lift.pitch_at, 0.15) + Vector3.UP * Heli.CRUISE
			_heli.place(past, 0.0, Heli.CRUISE)
		else:
			var map := _lift.map as TowerMap
			map.close_street = true
			var blocked := Beer.new()
			blocked.locate(data, map, null)
			_lift.beer.at = blocked.at
			map.close_street = false
			_ok(not blocked.at.is_finite(), "a roof over the street leaves no suitable beer point")
		_fly(goal, 1.5)
		_ok(_beer_offers() == offer_count and not _hud.card_showing() and _at_target(goal),
				"the beer offer must be skipped when %s" % reason)
		_lift.beer.at = at
		_lift.drop(true)

	_beer_flag()
	_fly(goal, 1.0)
	_hud.show_card("Replacement", "", PackedStringArray(["OK"]), Color.WHITE)
	_fly(goal, 1.0)
	_ok(_hud.card == "Replacement", "displacing Oskar's card must preserve the replacement")
	_hud.hide_card()
	_fly(goal, 1.0)
	_ok(_beer_offers() == offer_count + 1 and not _hud.card_showing() and _at_target(goal),
			"a displaced beer offer does not return or accept itself")
	_lift.drop(true)


func _beer_flight() -> void:
	var goal := StadiumMatch.CENTRE
	var at := _lift.beer.at
	var stop := Vector2(at.x, at.z)
	_heli.place(Vector3(StrikerLift.CLUB.x - 60.0, 140.0, StrikerLift.CLUB.y), 0.0, 140.0)
	_lift.start()
	_hook()
	_ok(_fly(stop, 10.0, 0.0, func() -> bool: return _hud.card_is(_lift)), "Oskar asks once clear of the club")
	_hud.press(0)
	_ok(_at_target(stop) and _lift.target_colour() == Beer.TINT and "THE TAPCZAN" in _lift.target_label(100),
			"Dobra marks THE TAPCZAN as the current flight target")
	var zl := _wallet.zl
	var jobs := int(_wallet.jobs.get("striker_lift", 0))
	var beers := _dialogue.count("striker_lift_oskar", "beer_handover")
	_ok(_fly(stop, 85.0, 0.0, func() -> bool: return _lift.beer._line != null, 88.0), "a clean cruise hover starts the beer line")
	_ok(_lift.sling.attached and not _lift.sling.lowering and _heli.alt_target >= Heli.CRUISE,
			"beer leaves the helicopter and the main sling at cruise")
	_ok(_fly(stop, 4.0, 0.0, func() -> bool: return _at_target(goal)), "the crate comes up and restores the stadium target")
	_ok(_dialogue.count("striker_lift_oskar", "beer_handover") == beers + 1 and _wallet.zl == zl
			and _lift.beer._line == null and _lift.beer._crate == null, "handover says one line, clears its props and pays nothing")
	_ok(_fly(goal, 140.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.SHOW, 30.0, 7.5), "the beer flight sets down on the pitch")
	var spare := StrikerLift.KICKOFF - float(_lift.last.get("secs", StrikerLift.KICKOFF))
	print("check_striker_lift: beer flight: %.2f s to kick-off at set-down, %s stars" % [spare, _lift.last.get("stars", 0)])
	_ok(_lift.last.get("entry") == StrikerLift.Entry.STARTS and spare >= 5.0 and _lift.last.get("stars") == 3,
			"a careful beer flight must leave at least 5 s to kick-off: %s" % _lift.last)
	_ok(_fly(goal, 10.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.RESULT), "the beer flight gets the normal result")
	_hud.press(0)
	_heli.place(at + Vector3.UP * Heli.CRUISE, 0.0, Heli.CRUISE)
	_fly(stop, 3.0)
	_ok(_wallet.zl == zl + int(_lift.last.get("pay", 0)) and int(_wallet.jobs.get("striker_lift", 0)) == jobs + 1,
			"only the pitch delivery is paid, once")
	_ok(_dialogue.count("striker_lift_oskar", "beer_handover") == beers + 1 and _lift.beer._line == null,
			"returning to the pub after delivery cannot repeat the handover")


func _beer_cancel_and_resume() -> void:
	var goal := StadiumMatch.CENTRE
	_beer_flag()
	_fly(goal, 1.0)
	_hud.press(0)
	var skipped: String = _lift._w("beer_skipped")[1]
	var skips := _hud.toasts_en.count(skipped)
	var beers := _dialogue.count("striker_lift_oskar", "beer_handover")
	_ok(_fly(goal, 100.0, 0.0, func() -> bool: return _at_target(goal)), "flying past the stop restores the stadium")
	_ok(StrikerLift._flat(_heli.global_position, _lift.pitch_at) > StrikerLift.MATCH_R,
			"moving on past the pub drops the detour before reaching the stadium")
	var at := _lift.beer.at
	var stop := Vector2(at.x, at.z)
	_heli.place(at + Vector3.UP * Heli.CRUISE, 0.0, Heli.CRUISE)
	_fly(stop, 3.0)
	_ok(_at_target(goal) and _hud.toasts_en.count(skipped) == skips + 1 and _lift.beer._line == null
			and _dialogue.count("striker_lift_oskar", "beer_handover") == beers,
			"returning to the pub after changing your mind does not reopen the detour")
	_ok(_fly(goal, 170.0, 0.0, func() -> bool: return _lift.stage == StrikerLift.Stage.RESULT),
			"the pitch accepts a delivery after an abandoned detour")
	_hud.press(0)

	_beer_flag()
	_fly(goal, 1.0)
	_hud.press(0)
	var intro: Dictionary = _wallet.intro.duplicate()
	var zl := _wallet.zl
	_heli.place(at + Vector3.UP * (Heli.CRUISE - 12.0), 0.0, Heli.CRUISE - 12.0)
	_fly(stop, 2.0)
	_ok(_lift.beer._line == null, "hovering below cruise does not start the beer line")
	_heli.place(at + Vector3.UP * (Heli.CRUISE + 15.0), 0.0, Heli.CRUISE + 15.0)
	var across := stop + Vector2(100.0, 0.0)
	_fly(across, 0.65)
	_ok(_lift.beer._line == null, "passing the ring at speed does not start the beer line")
	_ok(_fly(stop, 12.0, 0.0, func() -> bool: return _lift.beer._line != null), "a steady hover above cruise starts the line")
	_heli.place(at + Vector3(Beer.RING_R + 2.0, Heli.CRUISE, 0.0), 0.0, Heli.CRUISE)
	_fly(stop, 0.1)
	_ok(_lift.beer.active() and _lift.beer._line == null, "leaving the ring interrupts the handover")
	_ok(_fly(stop, 12.0, 0.0, func() -> bool: return _lift.beer._line != null), "returning to the ring permits a fresh hover")
	_director.abort()
	_ok(_lift.idle() and not _lift.has_target() and _lift.beer._line == null and _lift.beer._crate == null
			and not _lift.sling.attached and _wallet.zl == zl and not _hud.card_showing(), "quitting during the hoist clears the run and pays nothing")
	_wallet.intro = intro
	_flying = false
	_lift._resume_seen = false
	for i in int((Activity.RESUME_SETTLE + 1.0) / DT):
		_lift._process(DT)
	_ok(_lift.stage == StrikerLift.Stage.FLY and _at_target(StrikerLift.CLUB) and _lift.beer.state == Beer.Stop.WAITING
			and not _hud.card_showing() and _lift.beer._line == null, "a saved detour resumes at pickup with fresh beer state")
	_lift.drop(true)


func _given_up() -> void:
	_heli.place(Vector3(StrikerLift.CLUB.x - 60.0, 140.0, StrikerLift.CLUB.y), 0.0, 140.0)
	_lift.start()
	_hook()
	var zl := _wallet.zl
	_ok(_lift.takes_abort(), "the ✕ does not give the run up")
	_lift.drop(true)
	_ok(_wallet.zl == zl and _heli.sling == 0.0 and not _lift.sling.visible and _lift._rig.is_empty() and _lift.match_scene == null and _lift.party == null,
			"given up with a load: something of it is left, or it was paid")
	var rows := Activity.QuestBook.story_facts([_lift.story_def()], [15.0, 1], _wallet.intro, _wallet.jobs)
	_ok(bool(rows[0].get("can_call")) and _director.inbox().is_empty(),
			"after quitting, Halina can be called from QUESTS without a missed call")
	_ok(_lift.ring(), "Halina must be callable again after quitting")
	_lift._process(_lift.life_now() + 1.0)
	_ok(_lift.idle() and _lift.ring(), "ignoring Halina's call must not lose the mission")
	_hud.press(1)
	_ok(_lift.ring(), "declining Halina's call must not lose the mission")
	_lift.set_aside()
