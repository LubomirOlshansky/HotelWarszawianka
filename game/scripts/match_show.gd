extends Node3D
## A match day at Stadion Leguminy for a still-shot reel (still_reel.gd "match", F 2026-12-22: "a match on and lots of
## police outside"; the Legia and Torwar reel). Videos only. It puts the late striker's match (stadium_match.gd) and
## its police (match_police.gd) in the stadium and adds the show in the stands: a giant cloth with SMACZNEGO ("enjoy
## your meal": the home team is called pudding) that unrolls down the east stand, a wobbling pudding on the north one,
## a goal, paper snow and coloured smoke. The reel's clock drives it all: `pose(t)`.
##
## The reel file's line: "match": {"cloth": second the east cloth starts to unroll, "pudding": the north one,
## "goal": second of the goal, "plough": {"at", "along", "half", "rows", "speed", "start"}: three tractors that clear a
## snowy training pitch, `start` m of it done at second 0}. A part that is not named is left out.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const StadiumMatch := preload("res://scripts/stadium_match.gd")
const MatchPolice := preload("res://scripts/match_police.gd")
const LegiaBowl := preload("res://scripts/legia_bowl.gd")

## Over the fans' heads, and the seconds a cloth takes to come down.
const OVER := 3.7
const UNROLL := 1.7
const COLS := 60
const ROWS := 12
## A cloth's pixel along the stand (m).
const PX := 1.2
## Where the east cloth starts, from the pitch's middle: the roof hides the stand's south end from the city.
const EAST_FROM := -48.5
const NORTH_FROM := -33.0

const GREEN := Color("#1f9a57")
const DEEP := Color("#14713f")
const CREAM := Color("#fbe3a0")
const SHADE := Color("#e9c070")
const CARAMEL := Color("#8c4619")
const WHITE := Color("#fbf9f2")
const CHERRY := Color("#dc2b3c")

const PAPERS := 420
const PAPER_FALL := 2.6
## Smoke pots at the fence of the two stands: [x, z] on the pitch's side, colour.
const POTS: Array[Array] = [[-34.0, -62.0, CREAM], [36.0, -64.0, WHITE], [43.0, -62.0, CREAM]]
const PUFFS := 16
## The shot flies this long before the goal, from here into the net under the pudding.
const SHOT := 0.7
## The pass before it.
const PASS := 0.9
const SHOT_FROM := Vector3(3.0, 0.0, -8.0)
const SHOT_TO := Vector3(2.0, 0.0, -54.0)

## What a match day adds to the reel's cast (still_reel.gd `_mesh`).
const IDS := ["coach", "mounted", "heli", "rotor", "balloon", "motorboat"]

var spec := {}
var _match: StadiumMatch
var _cloths := {}
var _papers: MultiMesh
var _smoke: MultiMesh
var _shot := 0
var _scored := false
var _text := {}
var _map: Node
var _tractors: Array[MeshInstance3D] = []
var _cleared: MeshInstance3D


func setup(d: Dictionary, map: Node) -> void:
	name = "MatchShow"
	_map = map
	spec = d
	var g := float(map.call("terrain_height", StadiumMatch.CENTRE.x, StadiumMatch.CENTRE.y)) + StadiumMatch.GRASS
	transform = StadiumMatch.frame(g)
	_match = StadiumMatch.new()
	add_child(_match)
	_match.act = StadiumMatch.Act.PLAY
	(_match.get("_board") as Node3D).visible = false  # it stands before the cloth
	_match.clear_of = Vector3.INF
	_match.rotation.y = PI  # the home team plays towards the pudding
	_match.hero = Vector3(6.0, 0.0, 26.0)
	(_match.get("_ball") as Node3D).scale *= 2.0  # it must be seen from the city
	var police := MatchPolice.new()
	add_child(police)
	police.build(func(p: Vector2) -> float:
		var w := transform * Vector3(p.x, 0.0, p.y)
		return float(map.call("terrain_height", w.x, w.z)) - g, false)
	PixelFont.each_pixel("SMACZNEGO!", 0, func(x: int, row: int) -> void: _text[Vector2i(x, row)] = true)
	for id: String in ["cloth", "pudding"]:
		if spec.has(id):
			var n := MeshInstance3D.new()
			n.material_override = Models.material()
			n.custom_aabb = AABB(Vector3(-80, -5, -100), Vector3(160, 60, 200))
			add_child(n)
			_cloths[id] = n
	if spec.has("plough"):
		_cleared = MeshInstance3D.new()
		_cleared.material_override = Models.material()
		_cleared.top_level = true
		add_child(_cleared)
		for i in 3:
			var n := MeshInstance3D.new()
			n.mesh = _tractor_mesh()
			n.material_override = Models.material()
			n.top_level = true
			add_child(n)
			_tractors.append(n)
	_papers = _many(PAPERS, Vector3(1.5, 0.08, 1.1))
	_smoke = _many(POTS.size() * PUFFS, Vector3.ONE)


func _many(n: int, size: Vector3) -> MultiMesh:
	var s := Models.Shape.new()
	s.box(Vector3.ZERO, size, Models.fin(Color.WHITE, Models.PAINT))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = s.mesh()
	mm.instance_count = n
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-90, -5, -110), Vector3(180, 90, 220))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = Models.material()
	add_child(node)
	return mm


## The show at second `t` of the reel.
func pose(t: float) -> void:
	for stand: Node3D in _match.get("_stands"):
		stand.rotation.y = PI  # the teams changed ends, the guests did not
	for id: String in _cloths:
		_cloth(_cloths[id], id == "cloth", t, clampf((t - float(spec[id])) / UNROLL, 0.0, 1.0))
	var since := t - float(spec.get("goal", 1e6))
	if _shot == 0 and since >= -SHOT - PASS:
		_shot = 1
		_kick(_match.ball_at, -SHOT_FROM, PASS)
	if _shot == 1 and since >= -SHOT:
		_shot = 2
		_kick(-SHOT_FROM, -SHOT_TO, SHOT)
	if since >= 0.0:
		if not _scored:
			_match.ball_at = -SHOT_TO
			_scored = true
			_match.act = StadiumMatch.Act.GOAL
			_match.score(1)
		_match.joy = maxf(1.0 - since * 0.03, 0.5)
	_pose_papers(since)
	_pose_smoke(since)
	if spec.has("plough"):
		_pose_plough(t)


## The ball flies from `a` to `b` (the match's frame) in `secs`.
func _kick(a: Vector3, b: Vector3, secs: float) -> void:
	_match.set("_from", a)
	_match.set("_to", b)
	_match.set("_pass_secs", secs)
	_match.set("_pass_t", 0.0)


## The colour of a cloth's pixel: `r` from the top.
func _pixel(east: bool, c: int, r: int, t: float) -> Color:
	if r == 0 or r == ROWS - 1 or c == 0 or c == COLS - 1:
		return WHITE
	if east:
		var wide := PixelFont.width("SMACZNEGO!")
		return WHITE if _text.has(Vector2i(c - (COLS - wide) / 2, r - 1)) else DEEP
	# The pudding: it wobbles, more at the top than on its plate.
	var x := c - 30 - roundi(sin(t * 7.0) * (9 - r) * (0.28 + 0.5 * _shake(t)))
	if r == 1 and absi(x) <= 1 or r == 2 and absi(x) <= 1:
		return CHERRY
	if r == 10:
		return WHITE if absi(c - 30) < 14 else GREEN
	if r >= 3 and r <= 9:
		var half := 6 + (r - 3) * 0.75
		if absf(x) <= half:
			var drip := 5 + (1 if posmod(x, 4) < 2 else 0)
			return CARAMEL if r < drip else (SHADE if x > half - 3 else CREAM)
	# A spoon either side.
	for side: int in [-1, 1]:
		var u := (c - 30) * side - 20
		if (u == 0 and r > 4 and r < 10) or (absi(u) <= 1 and r >= 2 and r <= 4):
			return WHITE
	return GREEN if (c / 5) % 2 == 0 else DEEP


## 1 at the goal, gone two seconds later: the whole stand jumps under the pudding.
func _shake(t: float) -> float:
	var since := t - float(spec.get("goal", 1e6))
	return 1.0 - smoothstep(0.8, 2.2, since) if since > 0.0 else 0.0


## A point of a cloth: `a` pixels along the stand, `d` 0 at the top row of the tier, 1 at the pitch.
func _on(east: bool, a: float, d: float, t: float) -> Vector3:
	var tier: Array = LegiaBowl.TIERS[0]
	var out := lerpf(tier[1][0].x if east else tier[1][0].y, tier[0][0].x if east else tier[0][0].y, d)
	var y := lerpf(tier[1][2], tier[0][2], d) - StadiumMatch.GRASS + OVER
	# The cloth with the word lies calmer: its letters are a few pixels wide.
	y += (0.55 * sin(a * 0.42 - t * 5.0) * sin(d * PI) + 0.35 * sin(a * 0.17 + d * 7.0 + t * 3.1)) * (0.4 if east else 1.0)
	var along := (EAST_FROM if east else NORTH_FROM) + a * PX
	return Vector3(out, y, along) if east else Vector3(along, y, -out)


func _cloth(node: MeshInstance3D, east: bool, t: float, open: float) -> void:
	node.visible = open > 0.0
	if open <= 0.0:
		return
	var down := 1.0 - pow(1.0 - open, 2.0)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: Color) -> void:
		var up := (b - a).cross(d - a).normalized()
		var flip := up.y < 0.0
		if flip:
			up = -up
		for p: Vector3 in ([a, b, c, a, c, d] if flip else [a, c, b, a, d, c]):
			v.append(p)
			n.append(up)
			col.append(ink)
			uv.append(Vector2(LegiaBowl.DRY, 0.0))
	for r in ROWS:
		var d0 := float(r) / ROWS
		if d0 >= down:
			break
		var d1 := minf(float(r + 1) / ROWS, down)
		for c in COLS:
			quad.call(_on(east, c, d0, t), _on(east, c + 1, d0, t), _on(east, c + 1, d1, t), _on(east, c, d1, t), _pixel(east, c, r, t))
	if down < 0.995:  # the roll that is still to come
		var thick := 0.5 + 1.6 * (1.0 - down)
		for c in range(0, COLS, 4):
			var a := _on(east, c, down, t)
			var b := _on(east, c + 4, down, t)
			var toward := (_on(east, c, minf(down + 0.08, 1.0), t) - _on(east, c, down - 0.02, t)).normalized() * thick
			var lift := Vector3.UP * thick
			quad.call(a, b, b + lift + toward * 0.3, a + lift + toward * 0.3, WHITE)
			quad.call(a + lift + toward * 0.3, b + lift + toward * 0.3, b + toward * 1.4, a + toward * 1.4, Color("#d9dcd2"))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	node.mesh = mesh


## 0..1 for a number: the same every time.
static func _roll(i: int, k: float) -> float:
	return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)


## Paper thrown up along both stands at the goal, coming down over the pitch's edge.
func _pose_papers(since: float) -> void:
	_papers.visible_instance_count = PAPERS if since > 0.0 else 0
	if since <= 0.0:
		return
	for i in PAPERS:
		var a := _roll(i, 1.0)
		var east := i % 5 < 3
		var at := _on(east, a * COLS, lerpf(0.6, 1.0, _roll(i, 2.0)), 0.0)
		var u := maxf(since - _roll(i, 3.0) * 0.8, 0.0)
		var up := 4.0 + 6.0 * _roll(i, 4.0)
		at.y += minf(up * (1.0 - exp(-u * 3.5)), up) - PAPER_FALL * u - (6.0 if u <= 0.0 else 0.0)
		var drift := 34.0 * (1.0 - exp(-u * 1.5)) * _roll(i, 5.0)
		at += (Vector3.LEFT if east else Vector3.BACK) * drift + Vector3(sin(u * 3.0 + i), 0.0, cos(u * 2.6 + i)) * 0.7
		var turn := Basis.from_euler(Vector3(u * 5.0 + i, i * 1.7, u * 4.0))
		_papers.set_instance_transform(i, Transform3D(turn, at))
		_papers.set_instance_custom_data(i, WHITE if i % 3 > 0 else CREAM)


## Low-poly smoke: puffs that rise off each pot, grow and go.
func _pose_smoke(since: float) -> void:
	_smoke.visible_instance_count = POTS.size() * PUFFS if since > 0.0 else 0
	if since <= 0.0:
		return
	const LIFE := 3.2
	for p in POTS.size():
		for k in PUFFS:
			var i := p * PUFFS + k
			var born := k * LIFE / PUFFS
			var u := (since - born) / LIFE
			var age := fposmod(u, 1.0) if u > 0.0 else 0.0
			var size := 6.5 * sin(PI * clampf(age, 0.0, 1.0)) if u > 0.0 else 0.0
			var at := Vector3(POTS[p][0], 1.0, POTS[p][1]) + Vector3(age * 7.0 + sin(k * 2.3) * 2.0, age * 13.0, cos(k * 1.9) * 2.0 - age * 5.0)
			_smoke.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(k, k * 2.0 + age, k * 0.7)) * Basis.from_scale(Vector3.ONE * maxf(size, 0.001)), at))
			_smoke.set_instance_custom_data(i, POTS[p][2])


## A small orange tractor with a snow blade across its nose (-z).
static func _tractor_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	for k: Array in [[Vector3(0.0, 1.5, -1.0), Vector3(1.5, 1.1, 2.6), "#e2571e"], [Vector3(0.0, 2.2, 0.9), Vector3(1.8, 2.3, 1.7), "#e2571e"],
			[Vector3(0.0, 2.6, 0.9), Vector3(1.86, 1.0, 1.5), "#22303c"], [Vector3(0.0, 3.45, 0.9), Vector3(2.0, 0.2, 1.9), "#f4f1ea"],
			[Vector3(0.0, 3.7, 0.9), Vector3(0.4, 0.35, 0.4), "#ffb21a"], [Vector3(0.0, 0.85, -3.2), Vector3(5.4, 1.5, 0.35), "#f2c230"],
			[Vector3(1.05, 1.0, 1.0), Vector3(0.5, 2.0, 2.0), "#1b1c1f"], [Vector3(-1.05, 1.0, 1.0), Vector3(0.5, 2.0, 2.0), "#1b1c1f"],
			[Vector3(0.95, 0.65, -1.7), Vector3(0.4, 1.3, 1.3), "#1b1c1f"], [Vector3(-0.95, 0.65, -1.7), Vector3(0.4, 1.3, 1.3), "#1b1c1f"]]:
		s.box(k[0], k[1], Models.fin(Color(str(k[2])), Models.FIXED))
	return s.mesh()


## Three tractors side by side, each a little behind the last, up and down the pitch: behind them the grass is green
## again, with the snow thrown up in a bank on its edge.
func _pose_plough(t: float) -> void:
	const WIDE := 5.2
	const STAGGER := 14.0
	const CELL := 4.0
	var d: Dictionary = spec["plough"]
	var at := Vector2(d["at"][0], d["at"][1])
	var along := Vector2(d["along"][0], d["along"][1]).normalized()
	var across := Vector2(-along.y, along.x)
	var half := Vector2(d["half"][0], d["half"][1])
	var done := maxf(float(d["start"]) + float(d["speed"]) * maxf(t, -3.0), 0.0)
	var rows := PackedFloat32Array()  # how far each strip is cleared; the strips go up and down in turn
	var full := half.y * 2.0
	var strips := int(d["rows"])
	for k in strips:
		var turn := k / 3
		rows.append(clampf(done - turn * full - (k % 3) * STAGGER, 0.0, full))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2(LegiaBowl.DRY, 0.0))
	for k in strips:
		var up := (k / 3) % 2 == 0
		var x := -half.x + (k + 0.5) * WIDE
		var y := 0.0
		while y < rows[k]:
			var to := minf(y + CELL, rows[k])
			var a := (-half.y + y) if up else (half.y - y)
			var b := (-half.y + to) if up else (half.y - to)
			_strip(st, at, across, along, x - WIDE * 0.5, x + WIDE * 0.5, a, b, 0.35, Color("#5b9a45") if k % 2 == 0 else Color("#4c8a3a"))
			if k == strips - 1 or rows[k + 1] < to:
				_strip(st, at, across, along, x + WIDE * 0.5 - 0.4, x + WIDE * 0.5 + 0.9, a, b, 1.0, Color("#f3f7fa"))
			y = to
	var turn_now := clampi(int(done / full), 0, ceili(strips / 3.0) - 1)
	for i in 3:
		var k := turn_now * 3 + i
		var up := turn_now % 2 == 0
		var run := rows[k] if k < strips else 0.0
		var v := (-half.y + run) if up else (half.y - run)
		var p := at + across * (-half.x + (k + 0.5) * WIDE) + along * v
		var fwd := along if up else -along
		var h := float(_map.call("terrain_height", p.x, p.y)) + 0.35
		_tractors[i].global_transform = Transform3D(Basis.looking_at(Vector3(fwd.x, 0.0, fwd.y)).scaled(Vector3.ONE * 1.25), Vector3(p.x, h, p.y) - Vector3(fwd.x, 0.0, fwd.y) * 4.0)
	_cleared.mesh = st.commit()
	_cleared.global_transform = Transform3D.IDENTITY


func _strip(st: SurfaceTool, at: Vector2, across: Vector2, along: Vector2, x0: float, x1: float, v0: float, v1: float, up: float, ink: Color) -> void:
	var c: Array[Vector3] = []
	for q: Vector2 in [Vector2(x0, v0), Vector2(x1, v0), Vector2(x1, v1), Vector2(x0, v1)]:
		var p := at + across * q.x + along * q.y
		c.append(Vector3(p.x, float(_map.call("terrain_height", p.x, p.y)) + up, p.y))
	st.set_color(ink)
	st.set_normal(Vector3.UP)
	var order: Array[int] = [0, 1, 2, 0, 2, 3]
	if (c[1] - c[0]).cross(c[2] - c[0]).y > 0.0:
		order = [0, 2, 1, 0, 3, 2]
	for i in order:
		st.add_vertex(c[i])


# --- the cast's meshes: a figure faces -z with the ground at y 0 ------------------------------------

static func mesh(id: String) -> ArrayMesh:
	match id:
		"coach": return _coach()
		"mounted": return _mounted()
		"heli": return _heli()
		"balloon": return _hot_air_balloon()
		"motorboat": return _motorboat()
	return _boxes([[Vector3.ZERO, Vector3(0.5, 0.3, 0.5), "#26282c"], [Vector3.ZERO, Vector3(0.45, 0.08, 10.6), "#2d2f33"], [Vector3.ZERO, Vector3(10.6, 0.08, 0.45), "#2d2f33"]])


## Boxes of [centre, size, colour] ("" takes the instance's paint).
static func _boxes(list: Array) -> ArrayMesh:
	var s := Models.Shape.new()
	for k: Array in list:
		s.box(k[0], k[1], Models.fin(Color.WHITE, Models.PAINT) if k[2] == "" else Models.fin(Color(str(k[2]))))
	return s.mesh()


## A tour coach, 12 m: its paint over a dark glass band, a white roof with its air conditioning.
static func _coach() -> ArrayMesh:
	var list := [[Vector3(0.0, 1.0, 0.0), Vector3(2.5, 1.3, 12.0), ""], [Vector3(0.0, 2.25, 0.05), Vector3(2.44, 1.2, 11.8), "#1c2630"],
			[Vector3(0.0, 3.05, 0.0), Vector3(2.5, 0.45, 12.0), ""], [Vector3(0.0, 3.32, 0.0), Vector3(2.2, 0.12, 11.4), "#f1f1ec"],
			[Vector3(0.0, 3.5, 1.5), Vector3(1.7, 0.3, 2.6), "#cfd3d2"], [Vector3(0.0, 3.45, -3.6), Vector3(0.9, 0.16, 0.9), "#5b6468"],
			[Vector3(0.0, 1.2, 0.0), Vector3(2.54, 0.28, 11.0), "#f4f3ee"]]
	for z: float in [-4.0, 2.6, 4.0]:
		list.append([Vector3(0.0, 0.5, z), Vector3(2.52, 1.0, 1.0), "#17181b"])
	return _boxes(list)


## A hot-air balloon, 14 m across, its basket at 0: red, white and yellow gores.
static func _hot_air_balloon() -> ArrayMesh:
	const GORES := 12
	var s := Models.Shape.new()
	var rings: Array[Vector2] = [Vector2(0.9, 5.0), Vector2(2.6, 7.0), Vector2(5.2, 10.5), Vector2(6.8, 14.5), Vector2(6.6, 18.0), Vector2(4.6, 21.2), Vector2(1.6, 22.8), Vector2(0.02, 23.1)]
	var inks: Array[Color] = [CREAM, CREAM, CARAMEL, CREAM, CREAM, CHERRY]
	for r in rings.size() - 1:
		for g in GORES:
			var a := Vector2.from_angle(TAU * g / GORES)
			var b := Vector2.from_angle(TAU * (g + 1) / GORES)
			var lo := rings[r]
			var hi := rings[r + 1]
			s.quad(Vector3(a.x * lo.x, lo.y, a.y * lo.x), Vector3(b.x * lo.x, lo.y, b.y * lo.x), Vector3(b.x * hi.x, hi.y, b.y * hi.x), Vector3(a.x * hi.x, hi.y, a.y * hi.x), Models.fin(inks[g % 6]), Vector3(a.x + b.x, (lo.x - hi.x) * 0.8, a.y + b.y))
	s.box(Vector3(0.0, 0.8, 0.0), Vector3(1.8, 1.5, 1.8), Models.fin(Color("#8a5a30")))
	for x: float in [-0.8, 0.8]:
		for z: float in [-0.8, 0.8]:
			s.box(Vector3(x, 3.3, z), Vector3(0.12, 3.8, 0.12), Models.fin(Color("#3a3028")))
	return s.mesh()


## A motorboat and its white wake.
static func _motorboat() -> ArrayMesh:
	var list := [[Vector3(0.0, 0.35, 0.6), Vector3(2.2, 0.9, 4.6), ""], [Vector3(0.0, 0.45, -2.2), Vector3(1.5, 0.8, 1.2), ""],
			[Vector3(0.0, 0.5, -3.0), Vector3(0.7, 0.7, 0.7), ""], [Vector3(0.0, 1.05, -0.5), Vector3(1.8, 0.7, 0.15), "#2f4357"],
			[Vector3(0.0, 0.85, 1.0), Vector3(1.6, 0.15, 2.6), "#c9ab7c"]]
	for i in 9:
		for x: float in [-1.0, 1.0]:
			list.append([Vector3(x * (1.2 + i * 0.55), 0.06, 1.5 + i * 1.9), Vector3(1.5 - i * 0.1, 0.12, 2.3), "#f3faf9"])
	return _boxes(list)


## A police horse and its rider in a yellow vest and a white helmet.
static func _mounted() -> ArrayMesh:
	var coat := "#5b3a24"
	var list := [[Vector3(0.0, 1.35, 0.1), Vector3(0.62, 0.72, 1.75), coat], [Vector3(0.0, 1.95, -0.85), Vector3(0.34, 0.95, 0.5), coat],
			[Vector3(0.0, 2.35, -1.2), Vector3(0.28, 0.34, 0.75), coat], [Vector3(0.0, 2.2, -0.62), Vector3(0.14, 0.8, 0.2), "#1d1511"],
			[Vector3(0.0, 1.3, 1.08), Vector3(0.16, 0.85, 0.18), "#1d1511"], [Vector3(0.0, 1.74, 0.15), Vector3(0.7, 0.1, 0.8), "#24335c"],
			[Vector3(0.0, 2.3, 0.1), Vector3(0.52, 0.75, 0.32), "#e6ee3a"], [Vector3(0.0, 2.83, 0.08), Vector3(0.32, 0.34, 0.34), "#f4f4f0"]]
	for x: float in [-0.2, 0.2]:
		list.append([Vector3(x * 1.8, 1.6, 0.0), Vector3(0.16, 0.8, 0.26), "#1f2740"])
		list.append([Vector3(x, 0.5, -0.6 + x), Vector3(0.17, 1.0, 0.19), coat])
		list.append([Vector3(x, 0.5, 0.8 - x), Vector3(0.17, 1.0, 0.19), coat])
	return _boxes(list)


## The police helicopter, blue and white; its blades are the mesh "rotor", 3.4 m up, on a "spin".
static func _heli() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 1.7, -0.3), Vector3(1.95, 1.5, 3.6), "#24439b"], [Vector3(0.0, 1.05, -0.3), Vector3(2.0, 0.5, 3.6), "#f1f1ec"],
			[Vector3(0.0, 1.5, -2.5), Vector3(1.6, 1.15, 1.1), "#24439b"], [Vector3(0.0, 2.05, -2.1), Vector3(1.62, 0.75, 1.0), "#2f4357"],
			[Vector3(0.0, 2.7, 0.3), Vector3(1.25, 0.6, 2.4), "#f1f1ec"], [Vector3(0.0, 3.05, -0.2), Vector3(0.24, 0.6, 0.24), "#26282c"],
			[Vector3(0.0, 2.2, 3.9), Vector3(0.6, 0.6, 4.8), "#24439b"], [Vector3(0.0, 2.52, 3.9), Vector3(0.62, 0.1, 4.6), "#f1f1ec"],
			[Vector3(0.0, 2.95, 6.7), Vector3(0.16, 1.7, 1.0), "#f1f1ec"], [Vector3(0.0, 2.3, 5.9), Vector3(2.3, 0.12, 0.6), "#24439b"],
			[Vector3(-1.15, 0.06, -0.2), Vector3(0.16, 0.14, 4.4), "#6b6f74"], [Vector3(1.15, 0.06, -0.2), Vector3(0.16, 0.14, 4.4), "#6b6f74"],
			[Vector3(0.0, 0.5, -0.2), Vector3(2.2, 0.7, 0.12), "#6b6f74"]])
