extends "res://scripts/scene_cast.gd"
## A queue at a door, seen from behind the car (docs/design/street-queues.md): a place scene (place_scenes.gd)
## whose people keep moving up. The head of the line is served or turned away, walks back along it and joins
## the end, so the line goes on for as long as the driver looks. `entry` writes the whole scene from one short
## row of data/place_scenes/queues.json: the door, which way the line runs, how many, and its gags.
##
## A row of "queues": "id", "door" [x, z] on the pavement at the wall, "tail" [x, z] the way the line runs,
## "out" [x, z] from the wall to the road, "n" people, "kind" (of "kinds": its clothes, things, staff and lines),
## "hours", "gags" (one of them a visit), and now and then "wall" (m from the door point to the line), "surface",
## and "instead", the crowds.gd group on the same pavement that stands aside while the queue is there.
## Everything in "kinds" and "gags" is written in metres from the door: along the line, out from the wall; a
## turn of 0 faces the road, 90 looks down the line.

const FILE := "res://data/place_scenes/queues.json"
## Metres from one person to the next, and from the door to the first.
const GAP := 0.98
const FIRST := 1.15
## Nobody stands quite behind the next one: every other person is this far (m) towards the road or the wall.
const ASIDE := 0.15
## The right hand of a standing figure (scene_people.gd): a phone, an umbrella's stick.
const HAND := Vector3(0.3, 0.98, -0.11)
## The same hand with both arms up.
const HAND_UP := Vector3(0.405, 1.79, -0.1)
## Who queues (scene_people.gd ROLES): their hair, hats and coats. The colour is the kind's own.
const LOOKS := ["guest", "lady", "customer", "actor", "courier", "guest", "customer", "actor", "lady", "passenger"]
## The line moves up every TURN s, one after the other RIPPLE s apart, each step STEP_T s long.
const TURN := 5.5
const RIPPLE := 0.22
const STEP_T := 0.7
## Whoever was served is at the door this long (s), then out of sight (through it) until OUT.
const AT_DOOR := 1.0
const INSIDE := 1.7
const OUT := 3.4
const WALK := 1.5
## Nobody hurries back to the end faster than this (m/s).
const PACE_MOST := 1.75
## Radians a second a body turns at most.
const SPIN := 7.0
## They walk back this far outside the line (m).
const LANE := 1.15
## "Can the driver see it?" is asked this far towards the road (m): the map knows roofs by squares of 4 m, so the
## line itself, right by its wall, would count as hidden behind the house it stands at.
const SEEN_OUT := 4.0
## While something happens at the door the line waits: whoever was served stays inside, or has come out and is
## clear of it, HOLD s after his turn.
const HOLD := OUT + 2.0
const IDLE := 3
## The whole line throws its arms up one after the other, WAVE s a place.
const WAVE := 0.07

## Seconds of the line's own clock: it goes on through the surprise.
var line_clock := 0.0
## Umbrellas up (place_scenes.gd writes it).
var wet := false
var gag := ""
var _dt := 0.0
var _drawn := 0
## Member -> 1 when it never moves by itself (a rope post, the board).
var _still := PackedByteArray()
## The line waits for the surprise.
var _halted := false
## Member -> 1 when it is the phone in somebody's hand.
var _phone := PackedByteArray()
## Somebody has stood here since it woke.
var _posed := false

var _n := 0
## How many are on their way back at once.
var _away := 1
var _slots := PackedVector3Array()
var _back := PackedVector3Array()
var _back_len := PackedFloat32Array()
var _pace := WALK
## The last step of the way back, into the line (m).
var _leg := 0.0
var _head_turn := 0.0
var _road_turn := 0.0
var _chat_turn := 0.0
var _gags := {}
## Member -> the gag it belongs to ("" always there).
var _only := PackedStringArray()
var _react := Vector2(-1.0, -1.0)
var _umbrellas: MultiMeshInstance3D


static func data() -> Dictionary:
	var file: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return file if file is Dictionary else {}


## Every queue of the file as a place scene.
static func entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var file := data()
	for row: Dictionary in file.get("queues", []):
		out.append(entry(row, file))
	return out


## One queue as a place scene (scene_cast.gd's words). Its middle is the middle of the line.
static func entry(row: Dictionary, file: Dictionary) -> Dictionary:
	var kind: Dictionary = file["kinds"][row["kind"]]
	var n := int(row["n"])
	var tail := Vector2(row["tail"][0], row["tail"][1]).normalized()
	var out := Vector2(row["out"][0], row["out"][1]).normalized()
	# scene_cast.gd turns "along" a quarter to find the road; a line that runs the other way is its mirror.
	var side := 1.0 if Vector2(-tail.y, tail.x).dot(out) > 0.0 else -1.0
	var half := (FIRST + GAP * n) * 0.5
	var wall := float(row.get("wall", 0.55))
	var at := Vector2(row["door"][0], row["door"][1]) + tail * half
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(row["id"]))
	var rng_from := rng.randi() % LOOKS.size()
	var cast: Array = []
	var place := func(keys: Array) -> Array:
		return keys.map(func(k: Array) -> Array:
			var o: Array = k.duplicate()
			o[1] = side * (float(k[1]) - half)
			o[3] = side * float(k[3])
			return o)
	for k in n:
		var colours: Array = kind["clothes"]
		var a := FIRST + GAP * k
		cast.append({"id": "q%d" % k, "queue": true, "paint": colours[rng.randi() % colours.size()], "trousers": rng.randf_range(0.05, 0.7),
				"role": LOOKS[(k + rng_from) % LOOKS.size()],
				"size": rng.randf_range(0.93, 1.07), "loop": place.call([[0, a, wall + rng.randf_range(-0.08, 0.12), -90, "stand"]]),
				"escape": [[side * (a - half - 2.6), 0.15], [side * (a - half + 2.6), 0.15]]})
	var gags := {}
	var members: Array = kind["cast"].duplicate(true)
	for id: String in row["gags"]:
		var g: Dictionary = file["gags"][id]
		gags[id] = {"cues": g["cues"], "talk": kind["talk"] + g.get("talk", []), "talk_after": g["talk_after"], "react": g["react"]}
		for m: Dictionary in g["cast"]:
			var extra := m.duplicate(true)
			extra["only"] = id
			members.append(extra)
	for m: Dictionary in members:
		for clip: String in CLIP_KEYS:
			if m.has(clip):
				m[clip] = place.call(m[clip])
		if m.has("escape"):
			m["escape"] = (m["escape"] as Array).map(func(p: Array) -> Array: return [side * (float(p[0]) - half), p[1]])
		cast.append(m)
	# What stands all along the line: a post with its rope every few people.
	var row_of: Dictionary = kind.get("row", {})
	if not row_of.is_empty():
		var apart := float(row_of["every"])
		var k := 0
		while (k + 1) * apart < GAP * (n - 2):
			cast.append({"id": "row%d" % k, "thing": row_of["thing"], "loop": place.call([[0, FIRST + (k + 0.5) * apart, wall + float(row_of["out"]), 0]]),
					"escape": [[side * (FIRST + (k - 1.5) * apart - half), 0.1], [side * (FIRST + (k + 2.5) * apart - half), 0.1]]})
			k += 1
	for k: int in kind.get("phones", []):
		if k < n:
			cast.append({"id": "phone%d" % k, "thing": "phone", "held": "q%d" % k, "mount": [HAND.x, HAND.y, HAND.z - 0.05], "loop": [[0, 0, 0, 0]]})
	var first: Dictionary = gags[row["gags"][0]]
	return {"id": row["id"], "queue": n, "at": [at.x, at.y], "along": [tail.x * side, tail.y * side], "surface": row.get("surface", "ground"), "bubble_up": 3.4,
			"radius": half + 4.6, "look": [side * (1.2 - half), SEEN_OUT, 1.7], "far_look": [side * half, SEEN_OUT, 1.7], "hours": row["hours"], "rain": true,
			"things": kind["things"], "lines": kind["lines"], "loop": float(kind["loop"]), "act": float(file["act"]),
			"wall": wall, "side": side, "half": half, "gags": gags, "instead": row.get("instead", ""),
			"cues": first["cues"], "talk": first["talk"], "talk_after": first["talk_after"], "cast": cast}


func setup(scene: Dictionary, height := Callable()) -> void:
	_n = int(scene["queue"])
	_gags = scene["gags"]
	for m: Dictionary in scene["cast"]:
		_only.append(str(m.get("only", "")))
	super(scene, height)
	for m: Dictionary in scene["cast"]:
		_phone.append(int(m.get("thing", "") == "phone"))
	for i in _only.size():
		var moves: bool = _is_person[i] == 1 or _held[i] >= 0 or _clips[i][Clip.LOOP].size() > STRIDE or not _clips[i][Clip.ACT].is_empty()
		_still.append(0 if moves or _only[i] != "" else 1)
	_umbrellas = Models.umbrella_twin(_people, HAND)


func bind(at: Vector2, along: Vector2, height: Callable, across := Vector2.ZERO) -> void:
	var side := float(spec["side"])
	var half := float(spec["half"])
	var wall := float(spec["wall"])
	_origin = at
	_along = along.normalized()
	_across = across.normalized() if across != Vector2.ZERO else Vector2(-_along.y, _along.x)
	_slots.clear()
	for k in _n + 1:
		_slots.append(_spot(side * (FIRST + GAP * k - half), wall, height))
	# To the door, out of it again, round the head of the line and back along it to one step behind its end.
	_away = 1
	while true:
		_back = PackedVector3Array([_slots[0], _spot(side * (0.1 - half), 0.45, height), _spot(side * (-0.15 - half), 0.05, height),
				_spot(side * (-0.2 - half), 0.5, height), _spot(side * (0.35 - half), wall + LANE, height)])
		for k in range(2, _n - _away, 3):
			_back.append(_spot(side * (FIRST + GAP * k - half), wall + LANE, height))
		_back.append(_spot(side * (FIRST + GAP * (_n - _away + 0.9) - half), wall + LANE, height))
		_back.append(_slots[_n - _away])
		_back_len = PackedFloat32Array([0.0])
		for k in range(1, _back.size()):
			_back_len.append(_back_len[k - 1] + _back[k].distance_to(_back[k - 1]))
		# Just in time to step in behind the last one: two on their way never meet.
		_leg = _back_len[-1] - _back_len[-2]
		_pace = (_back_len[-2] - _back_len[2]) / (TURN * _away - _leg / WALK - OUT)
		if _pace <= PACE_MOST or _away >= _n - 3:
			break
		_away += 1
	var flat := _across
	_road_turn = atan2(-flat.x, -flat.y)
	var down := _along * side
	_head_turn = atan2(down.x, down.y)
	# A half turn to the one behind, over the shoulder on the road's side.
	_chat_turn = 2.5 * signf(angle_difference(_head_turn, _road_turn))
	super(at, along, height, across)


## Out of sight: another gag's turn, and the line starts at another moment.
func wake() -> void:
	var ids := _gags.keys()
	_choose(ids[randi() % ids.size()])
	line_clock = randf() * TURN * _n
	_posed = false
	super()


func _choose(id: String) -> void:
	gag = id
	for key: String in ["cues", "talk", "talk_after"]:
		spec[key] = _gags[id][key]
	_react = Vector2(_gags[id]["react"][0], _gags[id]["react"][1])


func pose(dt: float) -> void:
	var dt_line := dt
	var into := fposmod(line_clock, TURN)
	var stop := HOLD if into > OUT - 0.1 else OUT - 0.1
	_halted = clip == Clip.ACT and into <= stop and into + dt > stop
	if _halted:
		dt_line = 0.0
	line_clock += dt_line
	_dt = dt
	_drawn += 1
	super(dt)
	_posed = true
	Models.rain_sync(_umbrellas, _people, wet, _people_buf if wet else PackedFloat32Array(), false)


## The line moves, so its people leap from where they stand now: up or down the pavement, or along its edge,
## whichever is clear of the car's line by enough and nearest.
func _landing(i: int, c: Vector2, side: Vector2, lat: float, clear: float) -> Vector2:
	if i >= _n:
		return super(i, c, side, lat, clear)
	var from := Vector2(_pos[i].x, _pos[i].z)
	var wall := (from - _origin).dot(_across)
	var best := Vector2.INF
	var near := INF
	for a: float in [-5.0, -2.6, -1.4, 1.4, 2.6, 5.0]:
		for o: float in [0.3, 1.7, 3.2]:
			var p := from + _along * a + _across * (o - wall)
			if absf((p - c).dot(side)) >= clear + 0.3 and p.distance_to(from) < near:
				near = p.distance_to(from)
				best = p
	return best if best != Vector2.INF else super(i, c, side, lat, clear)


## Most of a queue only looks round: who stands in the line is drawn every third time, a rope post once. Whoever
## steps, walks, cheers or leaps is drawn every time.
func _step(i: int, dt: float, blend: float) -> void:
	if _phone[i] == 1:
		_mount[i] = (HAND_UP if _pose[_held[i]] == Props.POSES["up"] else HAND) + Vector3.FORWARD * 0.05
	if _posed and _stand[i] == Stand.CLIP:
		if _still[i] == 1:
			return
		var who := i if i < _n else _held[i]
		if clip != Clip.ACT and _hop <= 0.0 and blend >= 1.0 and who >= 0 and who < _n and _settled(who):
			if (_drawn + who) % IDLE != 0:
				return
			_dt = dt * IDLE
			super(i, dt, blend)
			_dt = dt
			return
	super(i, dt, blend)


## Whether `i` stands in the line between two steps.
func _settled(i: int) -> bool:
	var turn := floori(line_clock / TURN)
	var place := posmod(i - turn, _n) - _away
	var mine := line_clock - turn * TURN - RIPPLE * place
	return place >= 0 and (mine > STEP_T + 0.1 or mine < -0.1)


func _sample(i: int) -> Array:
	var out := _sample_member(i)
	# Nobody in the line spins on the spot in one frame.
	if i < _n and _posed and _pose[i] != GONE:
		out[1] = rotate_toward(_turn[i], out[1], SPIN * _dt)
	return out


func _sample_member(i: int) -> Array:
	if i >= _n:
		if _only[i] != "" and _only[i] != gag:
			return [_slots[0], 0.0, GONE, 0.0, 0.0]
		return super._sample(i)
	var turn := floori(line_clock / TURN)
	var u := line_clock - turn * TURN
	var place := posmod(i - turn, _n) - _away
	if place < 0:
		return _going_back((-1 - place) * TURN + u, i)
	# In the line: a step towards the door when the one in front has gone.
	var v := smoothstep(0.0, 1.0, (u - RIPPLE * place) / STEP_T)
	var at := _slots[place + 1].lerp(_slots[place], v) + _aside(i)
	# 1 while he stands, 0 through his own step.
	var mine := fposmod(u - RIPPLE * place, TURN)
	var still := smoothstep(STEP_T, STEP_T + 0.5, mine) * (1.0 - smoothstep(TURN - 0.5, TURN, mine))
	# Everybody stands in their own way: looks round, shifts, hops a little in the cold.
	var own := fposmod(i * 0.618, 1.0)
	var t := line_clock * (0.35 + 0.3 * own) + own * 20.0
	var look := sin(t) * sin(t * 0.37 + own * 6.0)
	var facing := _head_turn + 0.25 * (own - 0.5) + look * 0.9 * still
	# Friends came together: the first of them turns round to the second between two steps.
	if i % 3 == 0 and place < _n - _away - 1:
		facing = lerp_angle(facing, _head_turn + _chat_turn, still)
	var lean := 0.05 * sin(t * 1.7)
	var up := 0.0
	if clip == Clip.ACT:
		var since := clock - _react.x - place * WAVE
		if since > 0.0 and clock < _react.y:
			return _cheer(at, since)
	elif own > 0.72 and v >= 1.0:
		up = 0.07 * maxf(0.0, sin(line_clock * 6.0 + own * 9.0))
	return [at, facing, 0, up, lean]


## Both arms up, turned half to the road, hopping.
func _cheer(at: Vector3, since: float) -> Array:
	return [at, lerp_angle(_head_turn, _road_turn, 0.35), Props.POSES["up"], 0.12 * absf(sin(since * 7.0)), 0.0]


## Where `i` stands beside the line's middle.
func _aside(i: int) -> Vector3:
	return Vector3(_across.x, 0.0, _across.y) * (ASIDE if i % 2 == 0 else -ASIDE)


## `t` s after leaving the head of the line: at the door, inside, and back along the line to its end.
func _going_back(t: float, i: int) -> Array:
	if t < AT_DOOR:
		var go := smoothstep(0.0, AT_DOOR, t)
		return [_back[0].lerp(_back[1], go) + _aside(i) * (1.0 - go), _head_turn, 0, 0.0, 0.0]
	if t < INSIDE:
		return [_back[1].lerp(_back[2], (t - AT_DOOR) / (INSIDE - AT_DOOR)), _road_turn + PI, 0, 0.0, 0.0]
	if t < OUT:
		return [_back[2], _road_turn, GONE, 0.0, 0.0]
	var steps_in := maxf(0.0, (t - TURN * _away) * WALK + _leg)
	var gone := minf(_back_len[2] + (t - OUT) * _pace, _back_len[-2]) + steps_in
	var k := 3
	while k < _back.size() - 1 and _back_len[k] < gone:
		k += 1
	var way := _back[k] - _back[k - 1]
	var u := clampf((gone - _back_len[k - 1]) / maxf(_back_len[k] - _back_len[k - 1], 0.001), 0.0, 1.0)
	if clip == Clip.ACT and clock > _react.x and clock < _react.y and _halted:
		return _cheer(_back[k - 1].lerp(_back[k], u), clock - _react.x)
	var facing := atan2(-way.x, -way.z)
	return [_back[k - 1].lerp(_back[k], u) + _aside(i) * minf(1.0, steps_in / maxf(_leg, 0.001)), facing, 0, 0.0, 0.0]
