## Checks the 3D padel athletes in whole matches played by the computer, tick by tick:
## the racket face is on the ball when it is struck, a planted foot never slides, a foot never goes
## under the court, and no joint jumps between two ticks. Run:
##   godot --headless --path game --script res://tools/check_padel3d_athletes.gd -- --nosave
extends SceneTree

const Match3D := preload("res://scripts/padel3d/match3d.gd")
const Athlete := preload("res://scripts/padel3d/athlete.gd")
const CubeCast := preload("res://scripts/padel3d/cube_cast.gd")
const TICK := 1.0 / 120.0
const SEEDS := [3, 11, 27, 58]
const SECONDS := 60.0
const STORY := ["alex", "kuba", "prezes", "zbyszek"]
## A block person: the four on the court are drawn twice (the sun's shadow).
const MOST_TRIANGLES := 1600
## Metres. The ball itself is 3.35 cm in radius.
const ON_FACE := 0.05
const SLIDE := 0.0005
## How far each joint may move in one tick against the player's own place: what the original's do
## in all but one tick of ten thousand (11 cm for the body, 21 for the hands), and a little.
const JUMP := {"pelvis": 0.14, "chest": 0.14, "head": 0.14, "hand1": 0.25, "hand-1": 0.25, "ankle1": 0.2, "ankle-1": 0.2}

var _errors := PackedStringArray()


## The padel art in, the way padel_door.gd waits for it in the game: worker-thread loads through
## threaded_art.gd, so nothing here loads on the main thread (the 4.7.2 shader-lock deadlock).
func _art_in() -> void:
	var art := preload("res://scripts/threaded_art.gd")
	var files: PackedStringArray = preload("res://scripts/padel_door.gd").ART_3D
	art.request(files)
	while not art.ready(files):
		art.poll(files)
		await process_frame


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await _art_in()
	var worst_hit := 0.0
	var hits := 0
	var most := {}
	for visit in SEEDS.size() + 1:
		var story := visit == SEEDS.size()
		if story and hits < 60:
			_fail("only %d hits were seen in the four baseline matches" % hits)
		var seed_value: int = SEEDS[visit % SEEDS.size()]
		var game := Match3D.new()
		root.add_child(game)
		game.enter({"seed": seed_value, "level": 1, "auto_play": true, "stay_on": true,
			"mode": &"quick", "players": STORY if story else _players(visit),
			"settings": {"sound": false, "voices": false}})
		game.set_process(false)
		var bones: Array[Skeleton3D] = []
		for a: Athlete in game._athletes:
			bones.append(a.find_children("*", "Skeleton3D", true, false)[0])
		var was: Array[Dictionary] = [{}, {}, {}, {}]
		for n in int(SECONDS / TICK):
			var before: int = game.sim.tick
			var phase: StringName = game.sim.phase
			game._process(TICK)
			if game.sim.phase == &"over":
				break
			for i in 4:
				var a: Athlete = game._athletes[i]
				var now := {"place": a.place, "side": a.side}
				for joint: String in JUMP:
					now[joint] = _joint(a, bones[i], joint)
				for k in 2:
					now["planted%d" % k] = a._feet[k].step < 0.0 and a.hop < 0.0002
				var old := was[i]
				was[i] = now
				if phase == &"point" and game.sim.phase != phase or old.is_empty() or old["side"] != a.side or (old["place"] as Vector3).distance_to(a.place) > 0.3:
					continue
				for joint: String in JUMP:
					var moved: float = ((now[joint] as Vector3) - a.place).distance_to((old[joint] as Vector3) - old["place"])
					most[joint] = maxf(most.get(joint, 0.0), moved)
					if moved > JUMP[joint]:
						_fail("seed %d tick %d: player %d's %s jumped %.0f cm (%s, %.0f from contact)" % [seed_value, before, i, joint, moved * 100.0, a._key, a._ticks])
				for k in 2:
					var joint := "ankle1" if k == 0 else "ankle-1"
					if (now[joint] as Vector3).y < Athlete.ANKLE * a.size - 0.01:
						_fail("seed %d tick %d: player %d's %s is under the court" % [seed_value, before, i, joint])
					if now["planted%d" % k] and old["planted%d" % k] and (now[joint] as Vector3).distance_to(old[joint]) > SLIDE:
						_fail("seed %d tick %d: player %d's planted %s slid %.1f mm" % [seed_value, before, i, joint, (now[joint] as Vector3).distance_to(old[joint]) * 1000.0])
				# Drawing runs one tick behind the rules, so a hit is on screen the frame after.
				if a._struck and absf(a._ticks) < 0.5 and a._when != float(old.get("when", -1.0)):
					now["when"] = a._when
					var off := _face(a, bones[i]).distance_to(a._contact_world)
					worst_hit = maxf(worst_hit, off)
					hits += 1
					if off > ON_FACE:
						_fail("seed %d tick %d: player %d struck %s at %s, racket %.0f cm from the ball (before %s, swap %.2f, fade %.2f, weight %.2f)" % [seed_value, before, i, a._key, a._contact, off * 100.0, a._before, a._swap, a._fade, a._weight])
				elif old.has("when"):
					now["when"] = old["when"]
		if story:
			_check_story(game._athletes, bones)
		game.free()
	print("  %d hits, racket at most %.1f cm off the ball" % [hits, worst_hit * 100.0])
	for joint: String in most:
		print("  %s moves at most %.1f cm a tick" % [joint, most[joint] * 100.0])
	for e in _errors.slice(0, 25):
		print("  FAIL ", e)
	print("padel3d athletes: ", "OK" if _errors.is_empty() else "%d FAILED" % _errors.size())
	# The sound server lets go of the last sounds on its own clock.
	for i in 12:
		OS.delay_msec(25)
		await process_frame
	quit(0 if _errors.is_empty() else 1)


## The four plain bodies first, then your pair against pairs of the cup, with their hats and glasses on.
func _players(visit: int) -> Array:
	return ["alex", "mia", "leo", "ines"] if visit == 0 else Match3D.PLAYERS + (Match3D.Pairs.pair(visit)["players"] as Array)


func _check_story(athletes: Array[Athlete], bones: Array[Skeleton3D]) -> void:
	for i in STORY.size():
		var a := athletes[i]
		var b := bones[i]
		var triangles := _athlete_triangles(b)
		if triangles > MOST_TRIANGLES:
			_fail("%s has %d triangles, more than a block figure needs" % [STORY[i], triangles])
		var mesh := b.find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
		var parts := {}
		for uv: Vector2 in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV] as PackedVector2Array:
			parts[roundi(uv.x)] = true
		for part: int in range(CubeCast.EYES_OPEN, CubeCast.BROWS_SAD + 1):
			# A moustache hides the quiet mouths.
			var hidden: bool = part in [CubeCast.MOUTH_SMILE, CubeCast.MOUTH_FLAT, CubeCast.MOUTH_SAD] and (Match3D.Cast.PEOPLE[STORY[i]].get("on", {}) as Dictionary).has("moustache")
			if not parts.has(part) and not hidden:
				_fail("%s has no face part %d, so one of the moods shows no face" % [STORY[i], part])
		# Use the original recorded overhead contact with each story skeleton.
		a.put(Vector3.ZERO, 1)
		var contact := a.motion.swing(a.motion.find(&"smash", 1)).contact * a.size
		var reach := Vector3(contact.x, contact.y, -contact.z)
		for tick in range(-30, 0):
			a.aim(&"smash", 0.0, reach)
			a.move(TICK, float(tick))
		a.strike(&"smash", 0.0, contact)
		a.move(TICK, 0.0)
		if _face(a, b).distance_to(contact) > ON_FACE:
			_fail("%s overhead missed its contact by %.1f cm" % [STORY[i], _face(a, b).distance_to(contact) * 100.0])


func _athlete_triangles(bones: Skeleton3D) -> int:
	var mesh := bones.find_children("*", "MeshInstance3D", false, false)[0] as MeshInstance3D
	if mesh.mesh.get_surface_count() != 1:
		_fail("the skinned athlete should have one surface")
		return 0
	return mesh.mesh.surface_get_array_index_len(0) / 3


func _fail(text: String) -> void:
	_errors.append(text)


static func _joint(a: Athlete, b: Skeleton3D, joint: String) -> Vector3:
	return a.transform * (b.get_bone_global_pose(b.find_bone(joint)).origin)


static func _face(a: Athlete, b: Skeleton3D) -> Vector3:
	var hand := b.get_bone_global_pose(b.find_bone("hand1"))
	return a.transform * (hand * ((Athlete.FACE[a._hand] as Vector3) * a.size))
