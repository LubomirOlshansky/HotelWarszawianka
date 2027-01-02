extends SceneTree
## The place scenes (scripts/place_scenes.gd, docs/design/place-scenes.md), headless, from their files, the
## committed map data and data/dialogue.json:
##   1. every file reads: its things, clips, members, cues and lines exist, in Polish and English, bubbles under
##      BUBBLE characters; a surprise has begun to show within a second;
##   2. the clips: nobody jumps between two frames or where a loop closes, everybody keeps inside the scene's
##      radius and off the carriageway;
##   3. a car driven through every scene on many lines, fast and slow, never goes over anybody, and they are all
##      back in their part afterwards;
##   4. the owner: a scene wakes only out of sight, its surprise comes once, close to a driver who sees it, never
##      while the street is hushed, another small moment is fresh or it is out of view, and it sleeps unseen;
##   5. the queues (queue_cast.gd, data/place_scenes/queues.json): the same for each, a car once for each kind
##      and gag; the line stays on its pavement, nobody stands in anybody else, whoever is served comes back to
##      its end, and its hours run over midnight and go on in the rain;
##   6. the pavement it takes (pedestrians.gd `reserve`) holds no walker, and they walk there again after it.
## Prints "check_place_scenes: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_place_scenes.gd

const PlaceScenes := preload("res://scripts/place_scenes.gd")
const Cast := preload("res://scripts/scene_cast.gd")
const QueueCast := preload("res://scripts/queue_cast.gd")
const Props := preload("res://scripts/scene_props.gd")
const ScenePeople := preload("res://scripts/scene_people.gd")
const Models := preload("res://scripts/models.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const Rules := preload("res://scripts/road_rules.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Fakes := preload("res://tools/fakes.gd")

const BUBBLE := 70
const DT := 1.0 / 30.0
## The fastest anybody moves between two frames (m/s): a leap; a falling piano.
const FAST := 9.0
const FALL := 22.0
const HALF_CAR := Vector2(0.85, 2.0)

var problems: Array[String] = []


class WetOrDry extends Node:
	var wet := false

	func raining() -> bool:
		return wet


## The shared flat map, with a shore: every point is 10 m inland.
class InlandMap extends Fakes.FlatMap:
	func shore_distance(_x: float, _z: float) -> float:
		return -10.0


## The traffic's two questions: what the wide view holds, and the camera.
class View extends Node3D:
	var cam: Camera3D
	var shown := false

	func birth_visible(p: Vector3, h: float, _half := 0.0) -> bool:
		return on_screen(p, h)

	func on_screen(_p: Vector3, _h: float) -> bool:
		return shown


class Walkers extends Node3D:
	var kept := {}

	func reserve(id: StringName, at: Vector2, r: float) -> void:
		kept[id] = Vector3(at.x, at.y, r)

	func release(id: StringName) -> void:
		kept.erase(id)


## crowds.gd's part: who stands aside.
class Groups extends Node:
	var aside := {}

	func stand_aside(id: String, on: bool) -> void:
		aside[id] = on


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var scenes := 0
	# A pose names parts of the figure. When the arms were split in two, "arms up" kept the old names and every
	# cheering guest stood with the arms down.
	var parts := Models.PERSON.map(func(row: Array) -> String: return row[0]) + ["upper", "drop"]
	for pose: Dictionary in [Props.ARMS_UP, Models.PERSON_LEAP, Models.PERSON_CATCH, Models.PERSON_SIT]:
		for part: String in pose:
			_expect(part in parts, "a pose turns %s, which the figure does not have" % part)
	for place: String in PlaceScenes.PLACES:
		var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(PlaceScenes.DIR + place + ".json"))
		if not file is Dictionary:
			problems.append("%s.json does not read" % place)
			continue
		for entry: Dictionary in file["scenes"]:
			scenes += 1
			_file(entry, lines)
			if problems.is_empty():
				_clips(entry, city)
				_car(entry)
				await _owner(entry)
	var gags := {}
	for entry: Dictionary in QueueCast.entries():
		scenes += 1
		_file(entry, lines)
		# From behind the car a parked driver gets lines up to STREET_CHARS, a passing one only up to PASS_CHARS: what
		# is called out at the surprise's start has to have a cut for him.
		for gag: String in entry["gags"]:
			var first: Array = entry["gags"][gag]["cues"].filter(func(c: Array) -> bool: return c[1] == "say")[0]
			_expect(lines.get(entry["lines"], []).any(func(l: Array) -> bool:
				var cut: Array = l[2].get("short", [l[0], l[1]])
				return l[2].get("only") == first[3] and maxi(cut[0].length(), cut[1].length()) <= Chatter.PASS_CHARS),
					"%s: nobody driving past can read %s" % [entry["id"], first[3]])
		_expect(float(entry["look"][1]) + float(entry["wall"]) >= (load("res://scripts/map_builder.gd") as GDScript).get_script_constant_map()["ROOF_CELL"], "%s: its sight point lies under the house's own roof square" % entry["id"])
		for l: Array in lines.get(entry["lines"], []):
			_expect(maxi(l[0].length(), l[1].length()) <= Chatter.STREET_CHARS, "%s: too long for the street view: %s" % [entry["id"], l[0]])
		for gag: String in entry["gags"]:
			var one := entry.duplicate()
			one.merge(entry["gags"][gag], true)
			_file(one, lines)
		if not problems.is_empty():
			break
		# The look's bits mean other clothes to each figure: a queue once dressed by the walkers' bits wore berets.
		for row: Dictionary in entry["cast"]:
			_expect(row.has("thing") or ScenePeople.ROLES.has(row.get("role", row["id"])) or ScenePeople.TAG_ROLES.has(row["id"]), "%s: %s has no clothes" % [entry["id"], row["id"]])
		_queue(entry, city)
		for gag: String in entry["gags"]:
			if not gags.has(gag + entry["things"]):
				gags[gag + entry["things"]] = true
				_car(entry, [7.0], gag)
		await _owner(entry)
	_figures()
	await _pavement()
	if problems.is_empty():
		print("check_place_scenes: OK (%d scenes)" % scenes)
	else:
		for p in problems:
			print("check_place_scenes: ", p)
	quit(0 if problems.is_empty() else 1)


## The cast's own figures: who sits down after a fall touches the ground, and who walks keeps his arms down.
func _figures() -> void:
	var people := preload("res://scripts/scene_people.gd")
	var place: Array = people.POSES[people.Family.PLACE]
	_expect(absf(people.low(place[Props.POSES["down"]], Basis.IDENTITY)) < 0.03, "a figure sitting on the ground hovers or sinks")
	for look: Array in [[Pedestrians.POSE_CATCH, 0.0, 0.0], [Pedestrians.POSE_LEAP, 0.0, 0.0]]:
		var x := Pedestrians.dive_place(look, 0.0, true)
		_expect(absf(x.origin.y - maxf(0.0, people.low(place[look[0]], x.basis))) < 0.001, "a diving figure is lifted by another figure's feet")
	# Light trousers (0.625 and up) round to the next pose in the shader, arms up, unless it holds a walker at 0.
	var code := FileAccess.get_file_as_string("res://shaders/actor.gdshader")
	_expect("if (walk > 0.0 && mod(INSTANCE_CUSTOM.a, 16.0) < 2.0) {\n\t\t\tshape = 0;" in code, "actor.gdshader: a walker in light trousers takes the next pose")


func _expect(ok: bool, text: String) -> void:
	if not ok:
		problems.append(text)


func _file(e: Dictionary, lines: Dictionary) -> void:
	var id: String = e["id"]
	if not Props.SETS.has(e["things"]):
		problems.append("%s: no set of things called %s" % [id, e["things"]])
		return
	_expect((Props.SETS[e["things"]] as Array).size() <= 4, "%s: a mesh holds four things" % id)
	var ids := []
	for row: Dictionary in e["cast"]:
		_expect(not row.has("thing") or row["thing"] in Props.SETS[e["things"]], "%s: %s has no thing %s" % [id, row["id"], row.get("thing")])
		_expect(not row["loop"].is_empty(), "%s: %s has no loop" % [id, row["id"]])
		for key: String in Cast.CLIP_KEYS:
			var last := -1.0
			for k: Array in row.get(key, []):
				_expect(float(k[0]) > last, "%s: %s's %s goes back in time at %s" % [id, row["id"], key, k[0]])
				_expect(k.size() < 5 or k[4] in ["", "gone"] or Props.POSES.has(k[4]), "%s: %s has no pose %s" % [id, row["id"], k])
				last = float(k[0])
			# Nobody says goodbye in a place's scene (place_scenes.gd plays no "leave"): any keys there are too long.
			_expect(last <= {"loop": float(e["loop"]), "act": float(e["act"]), "after": Cast.AFTER_LOOP, "leave": 0.0}[key], "%s: %s's %s is too long" % [id, row["id"], key])
		_expect(not row.has("held") or row["held"] in ids, "%s: %s is held by nobody before it" % [id, row["id"]])
		ids.append(row["id"])
	var said: Array = [[e["talk"][0][0], "honk"], [e["talk"][0][0], "spoiled"]] + e["talk"] + e["talk_after"]
	var soon := INF
	for cue: Array in e["cues"]:
		soon = minf(soon, float(cue[0]))
		_expect(float(cue[0]) <= float(e["act"]), "%s: a cue after the act" % id)
		if cue[1] == "say":
			said.append([cue[2], cue[3]])
		else:
			_expect(ResourceLoader.exists("res://sounds/%s.wav" % cue[2]) or _known_sound(cue[2]), "%s: no sound called %s" % [id, cue[2]])
	_expect(soon < 1.0, "%s: its surprise starts with nothing to notice" % id)
	for row: Array in said:
		_expect(row[0] in ids, "%s: nobody called %s to say %s" % [id, row[0], row[1]])
		_expect(lines.get(e["lines"], []).any(func(l: Array) -> bool: return l.size() > 2 and l[2].get("only") == row[1]), "%s: no line for %s" % [id, row[1]])
	for l: Array in lines.get(e["lines"], []):
		_expect(l[0] != "" and l[1] != "" and maxi(l[0].length(), l[1].length()) <= BUBBLE, "%s: too long or empty: %s" % [id, l])


func _known_sound(id: String) -> bool:
	return preload("res://scripts/sfx.gd").SHOTS.has(id)


func _cast(e: Dictionary, gag := "") -> Cast:
	var c: Cast = QueueCast.new() if e.has("queue") else Cast.new()
	root.add_child(c)
	c.setup(e, func(_x: float, _z: float) -> float: return 0.0)
	c.wake()
	if gag != "":
		(c as QueueCast)._choose(gag)
	return c


## The line through two turns of everybody, and each gag in it.
func _queue(e: Dictionary, city: Dictionary) -> void:
	var id: String = e["id"]
	var n := int(e["queue"])
	var out := Vector2(-e["along"][1], e["along"][0])
	var roads := _roads_near(city, Vector2(e["at"][0], e["at"][1]), float(e["radius"]) + 12.0)
	# People pass each other in the doorway.
	var along := Vector2(e["along"][0], e["along"][1]).normalized()
	var door := Vector2(e["at"][0], e["at"][1]) - along * float(e["side"]) * float(e["half"]) + out.normalized() * 0.3
	for gag: String in e["gags"]:
		var c := _cast(e, gag) as QueueCast
		c.line_clock = 0.0
		c._posed = false
		var served := {}
		var turn := QueueCast.TURN
		for k in int((turn * n + float(e["act"])) / DT):
			if k == int(turn * 1.3 / DT):
				c.play(Cast.Clip.ACT)
			elif c.clip == Cast.Clip.ACT and c.clock >= c.length():
				c.play(Cast.Clip.AFTER)
			var last := c._pos.duplicate()
			var gone := c._pose.duplicate()
			c.pose(DT)
			for i in e["cast"].size():
				if c._pose[i] == Cast.GONE:
					served[i] = true
					continue
				var name_: String = e["cast"][i]["id"]
				if k > 0 and c._held[i] < 0 and gone[i] != Cast.GONE and last[i].distance_to(c._pos[i]) / DT > FAST:
					problems.append("%s, %s: %s jumps at %.1f s" % [id, gag, name_, k * DT])
				if c._phone[i] == 1:
					var arms_up: bool = c._pose[c._held[i]] == Props.POSES["up"]
					_expect((c._up[i] - c._up[c._held[i]] > 1.5) == arms_up, "%s: %s is not in its owner's hand" % [id, name_])
				var at := Vector2(c._pos[i].x, c._pos[i].z)
				for r: Array in roads:
					if Geometry2D.get_closest_point_to_segment(at, r[0], r[1]).distance_to(at) < r[2]:
						problems.append("%s, %s: %s stands on the road at %.1f, %.1f" % [id, gag, name_, at.x, at.y])
				_expect(at.distance_to(Vector2(c.middle.x, c.middle.z)) <= float(e["radius"]), "%s: %s leaves the scene's room" % [id, name_])
				for j in (i if k % 3 == 0 and at.distance_to(door) > 0.7 else 0):
					if c._is_person[i] == 1 and c._is_person[j] == 1 and c._pose[j] != Cast.GONE and c._pos[i].distance_to(c._pos[j]) < 0.3:
						problems.append("%s, %s: %s stands in %s at %.1f s" % [id, gag, name_, e["cast"][j]["id"], k * DT])
				if problems.size() > 4:
					c.free()
					return
		# In the rain they hold umbrellas and keep their clothes: the walkers' raised forearm is a beret here.
		c.visible = true
		c.wet = true
		c.pose(DT)
		_expect(c._umbrellas.visible and c._people.get_instance_shader_parameter("umbrella_up") != true, "%s: rain changes what its people wear" % id)
		for i in n:
			_expect(served.has(i) and (c._pos[i] - c.middle).dot(Vector3(out.x, 0, out.y)) < 3.5, "%s: %s never gets to the door" % [id, e["cast"][i]["id"]])
		c.free()


func _clips(e: Dictionary, city: Dictionary) -> void:
	var c := _cast(e)
	var roads := _roads_near(city, Vector2(c.middle.x, c.middle.z), float(e["radius"]) + 12.0)
	for clip: int in [Cast.Clip.LOOP, Cast.Clip.ACT, Cast.Clip.AFTER]:
		if clip != Cast.Clip.LOOP:
			c.play(clip)
		var last: Array[Vector3] = []
		for k in int(c.length() * 2.0 / DT if clip != Cast.Clip.ACT else c.length() / DT):
			c.pose(DT)
			for i in e["cast"].size():
				var row: Dictionary = e["cast"][i]
				var p := c.at(row["id"]) + Vector3.UP * c._up[i]
				if k > 0 and c._pose[i] != Cast.GONE:
					var v := p.distance_to(last[i]) / DT
					if v > (FALL if row.get("fall", false) else FAST):
						problems.append("%s: %s jumps at %.2f s of the %s (%.0f m/s)" % [e["id"], row["id"], c.clock, Cast.CLIP_KEYS[clip], v])
						c.free()
						return
				if i >= last.size():
					last.append(p)
				last[i] = p
				if row.has("thing") and row.get("escape", []).is_empty():
					continue
				var flat := Vector2(p.x, p.z)
				_expect(flat.distance_to(Vector2(c.middle.x, c.middle.z)) <= float(e["radius"]), "%s: %s leaves the scene's room" % [e["id"], row["id"]])
				for r: Array in roads:
					if Geometry2D.get_closest_point_to_segment(flat, r[0], r[1]).distance_to(flat) < r[2]:
						_expect(false, "%s: %s stands on the road at %.1f, %.1f" % [e["id"], row["id"], flat.x, flat.y])
						c.free()
						return
	c.free()


## The carriageways near `at` as [from, to, half width], those on the scene's level or not: a lower road under
## a bridge is not in the way, so roads that pass under one (no "dk") are left out where a deck's road is near.
func _roads_near(city: Dictionary, at: Vector2, reach: float) -> Array:
	var out := []
	var decks := false
	for pass_ in 2:
		for r: Dictionary in city["roads"]:
			var deck: bool = int(r.get("dk", -1)) >= 0
			if pass_ == 0 and not deck or pass_ == 1 and (deck or decks):
				continue
			var p: Array = r["p"]
			for i in range(0, p.size() - 3, 2):
				var a := Vector2(p[i], p[i + 1])
				var b := Vector2(p[i + 2], p[i + 3])
				if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < reach:
					out.append([a, b, float(r["w"]) * 0.5])
					decks = decks or deck
	return out


## A car on lines through the scene every 1.5 m and 30 degrees, at a town's pace and at a fast one.
func _car(e: Dictionary, speeds := [6.0, 14.0], gag := "") -> void:
	for speed: float in speeds:
		for turn in 12:
			var fwd := Vector2.RIGHT.rotated(turn * PI / 6.0)
			for off: float in [-3.0, -1.5, 0.0, 1.5, 3.0]:
				var c := _cast(e, gag)
				if gag != "":
					c.play(Cast.Clip.ACT)
				var side := Vector2(-fwd.y, fwd.x)
				var start := Vector2(c.middle.x, c.middle.z) - fwd * 25.0 + side * off
				var t := 0.0
				var tick := 0.0
				while t < 50.0 / speed:
					t += DT
					tick += DT
					var car := start + fwd * speed * t
					if tick >= PlaceScenes.TICK:
						tick = 0.0
						c.dodge(Vector3(car.x, 0, car.y), fwd * speed)
					c.pose(DT)
					for i in e["cast"].size():
						if c._escape[i].is_empty() or c._pose[i] == Cast.GONE:
							continue
						var d := Vector2(c._pos[i].x, c._pos[i].z) - car
						if absf(d.dot(fwd)) < HALF_CAR.y and absf(d.dot(side)) < HALF_CAR.x:
							problems.append("%s: a car at %.0f m/s from %d degrees, %.1f m off, goes over %s" % [e["id"], speed, turn * 30, off, e["cast"][i]["id"]])
							c.free()
							return
				var away := start + fwd * 80.0
				for k in int(20.0 / DT):
					if k % 3 == 0:
						c.dodge(Vector3(away.x, 0, away.y), Vector2.ZERO)
					c.pose(DT)
				for i in e["cast"].size():
					_expect(c._stand[i] == Cast.Stand.CLIP, "%s: %s does not come back after the car" % [e["id"], e["cast"][i]["id"]])
				c.free()
				if not problems.is_empty():
					return


func _owner(e: Dictionary) -> void:
	var id: String = e["id"]
	var view := View.new()
	root.add_child(view)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 40.0
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	view.add_child(cam)
	view.cam = cam
	var walkers := Walkers.new()
	var own := PlaceScenes.new()
	own.map = InlandMap.new()
	own.traffic = view
	own.walkers = walkers
	var groups := Groups.new()
	own.crowds = groups
	var group: String = e.get("instead", "")
	_expect(group == "" or [Crowds.MAZOWIECKA, Crowds.NOWOGRODZKA, Crowds.CHILL].any(func(d: Dictionary) -> bool: return d.has(group)),
			"%s: crowds.gd has no group %s" % [id, group])
	root.add_child(own)
	own.set_process(false)
	own._recency.vary(0.0)
	var show: PlaceScenes.Show = own.add(e)
	var m := show.cast.middle
	var fwd := Vector2(e["along"][0], e["along"][1]).normalized()
	var state := {"d": -150.0, "hush": false, "sees": true, "peer": false}
	var peer := Rules.Recency.new()
	own.peers = [func() -> Dictionary: return peer.status(false, bool(state["peer"]), {})] as Array[Callable]
	own.hushed = func() -> bool: return state["hush"]
	own.sees = func(_a: Vector3, _b: Vector3, _leaves: bool) -> bool: return state["sees"]
	state["hour"] = fposmod(float(e["hours"][1]) - 0.5, 24.0)
	own.hour = func() -> float: return state["hour"]
	var sky := WetOrDry.new()
	own.weather = sky
	own.vehicle = func() -> Array: return [m + Vector3(fwd.x, 0, fwd.y) * float(state["d"]), 36.0, false]
	# The camera goes with the car as in the game: 30 degrees down, along its way.
	var drive := func(from: float, to: float) -> void:
		state["d"] = from
		own._last = Vector3.INF
		while float(state["d"]) < to:
			state["d"] = float(state["d"]) + 1.0
			var car: Vector3 = own.vehicle.call()[0]
			cam.look_at_from_position(car - Vector3(fwd.x, 0, fwd.y) * 87.0 + Vector3.UP * 50.0, car)
			own.step(PlaceScenes.TICK)
			if show.stage != PlaceScenes.Stage.ASLEEP:
				own._advance(show, PlaceScenes.TICK)
	await process_frame
	view.shown = true
	drive.call(-150.0, -140.0)
	_expect(show.stage == PlaceScenes.Stage.ASLEEP, "%s wakes in the driver's sight" % id)
	view.shown = false
	var day: float = state["hour"]
	var closed := fposmod(float(e["hours"][1]) + 0.5, 24.0)
	for shut: Array in [[closed, false, "after its hours"]] + ([] if e.get("rain", false) else [[day, true, "in the rain"]]):
		state["hour"] = shut[0]
		sky.wet = shut[1]
		drive.call(-140.0, -120.0)
		_expect(show.stage == PlaceScenes.Stage.ASLEEP, "%s wakes %s" % [id, shut[2]])
	state["hour"] = day
	sky.wet = bool(e.get("rain", false))
	# A quest plays at its place (wedding.gd holds Karowa's wedding).
	own.hold(show.id, true)
	drive.call(-140.0, -120.0)
	_expect(show.stage == PlaceScenes.Stage.ASLEEP, "%s wakes while a quest holds it" % id)
	own.hold(show.id, false)
	drive.call(-140.0, -120.0)
	_expect(show.stage == PlaceScenes.Stage.LOOP and walkers.kept.has(StringName(id)), "%s does not wake out of sight" % id)
	_expect(group == "" or groups.aside.get(group, false), "%s: %s stand in the queue" % [id, group])
	view.shown = true
	for why: String in ["hush", "sees", "peer"]:
		state[why] = why != "sees"
		if why == "peer":
			peer.reset_action()
		drive.call(-120.0, 60.0)
		_expect(own.acts == 0, "%s: its surprise comes with %s" % [id, {"hush": "the street hushed", "sees": "a roof before it", "peer": "another moment waiting"}[why]])
		state[why] = why == "sees"
	drive.call(-120.0, -PlaceScenes.NEAR - 8.0)
	_expect(own.acts == 0, "%s: its surprise comes %.0f m away" % [id, absf(state["d"])])
	# The radio's news is on the screen: the surprise waits beside a standing car for its end, or nobody is heard.
	var talk := Fakes.Dialogue.new()
	talk.street_open = false
	own.dialogue = talk
	drive.call(state["d"], -18.0)
	for i in 30:
		own.step(PlaceScenes.TICK)
	_expect(own.acts == 0, "%s: its surprise comes while the radio's news holds the speaking place" % id)
	talk.street_open = true
	drive.call(state["d"], 60.0)
	# Everything is refused here, as just after another shout: the surprise's words are then tried as small talk.
	for i in talk.tags.size():
		_expect(talk.kinds[i] != Chatter.REACTION or i + 1 < talk.tags.size() and talk.kinds[i + 1] == Chatter.AMBIENT and talk.tags[i + 1] == talk.tags[i],
				"%s: %s is given up when the street has just reacted" % [id, talk.tags[i]])
	own.dialogue = null
	talk.free()
	_expect(own.acts == 1, "%s: no surprise on a drive past" % id)
	_expect(not own._recency.needs_observation(), "%s: the driver did not see the surprise" % id)
	_expect(show.stage == PlaceScenes.Stage.AFTER or show.stage == PlaceScenes.Stage.ACT, "%s: the surprise did not go on" % id)
	drive.call(-120.0, 60.0)
	_expect(own.acts == 1, "%s: the same surprise twice on one visit" % id)
	drive.call(60.0, 280.0)
	_expect(show.stage != PlaceScenes.Stage.ASLEEP, "%s: goes away in the driver's sight" % id)
	view.shown = false
	drive.call(280.0, 290.0)
	_expect(show.stage == PlaceScenes.Stage.ASLEEP and walkers.kept.is_empty() and not show.cast.visible, "%s does not sleep behind the driver" % id)
	_expect(group == "" or not groups.aside[group], "%s: %s do not come back" % [id, group])
	groups.free()
	own.map.free()
	own.free()
	sky.free()
	walkers.free()
	view.free()


func _pavement() -> void:
	var people := Pedestrians.new()
	root.add_child(people)
	people.set_process(false)
	var map := InlandMap.new()
	await people.setup(map, null, null, {"paths": [{"k": "foot", "w": 2.0, "p": [0, 0, 60, 0]}, {"k": "foot", "w": 2.0, "p": [60, 0, 60, 40]}]})
	for n in 30:
		people._look(0)
		people._place_walker(n, 0, n * 2.0, 0.0, Vector3(n * 2.0, 0, 0), 1.0 if n % 2 == 0 else -1.0, 1.4)
	people.reserve(&"here", Vector2(30, 0), 6.0)
	var inside := func() -> int:
		var count := 0
		for n in Pedestrians.MAX:
			if people._alive[n] == 1 and people._path[n] == 0 and absf(people._pos[n].x - 30.0) < 5.4:
				count += 1
		return count
	var most := 0
	for t in 1800:
		for n in Pedestrians.MAX:
			if people._alive[n] == 1:
				people._walk(n, DT)
		most = maxi(most, inside.call())
	_expect(most == 0, "%d walkers in the room a scene took" % most)
	people.release(&"here")
	var back := 0
	for t in 1800:
		for n in Pedestrians.MAX:
			if people._alive[n] == 1:
				people._walk(n, DT)
		back = maxi(back, inside.call())
	_expect(back > 0, "nobody walks there after the scene")
	people.free()
	map.free()
