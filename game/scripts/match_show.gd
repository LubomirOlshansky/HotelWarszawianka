extends Node3D
## A match day at Stadion Leguminy for a still-shot reel (still_reel.gd "match", F 2026-12-22: "a match on and lots of
## police outside"; F 2026-12-24: other flags on the pitch and more going on inside). Videos only. It takes the stands
## of the late striker's match (stadium_match.gd) and its police (match_police.gd) and adds the minutes before kick-off:
## children carry a giant flag of Warsaw over the pitch, the teams stand in line, flags wave in the stands and the
## east stand's cards turn into WARSZAWA. Then a courier on a scooter rides in, under the flag and round the teams,
## with the stewards after him. The reel's clock drives it all: `pose(t)`.
##
## The reel file's line: "match": {"rider": second the courier comes onto the grass, "cards": the east stand turns its
## cards, "flag": "fans" for green, white and red on the pitch instead of Warsaw's flag with the Syrenka, "plough": {"at", "along", "half", "rows", "speed", "start"}: three tractors that clear a snowy training
## pitch, `start` m of it done at second 0}. A part that is not named is left out.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const StadiumMatch := preload("res://scripts/stadium_match.gd")
const MatchPolice := preload("res://scripts/match_police.gd")
const LegiaBowl := preload("res://scripts/legia_bowl.gd")

## The cards lie over the fans' heads; one card along the stand (m).
const OVER := 4.8
const COLS := 60
const ROWS := 12
const PX := 1.2
## Where the east stand's cards start, from the pitch's middle: the roof hides the south end from the city.
const EAST_FROM := -48.5
const WORD := "WARSZAWA"
## The seconds the turn needs to run along the stand.
const TURN := 0.9
## Plain cards past the word: they cover the seats of the stand that spell LEGUMINA, whose last letter stuck out as one
## more A (F 2026-12-26).
const PAST := 7

const GREEN := Color("#1f9a57")
const DEEP := Color("#14713f")
const CREAM := Color("#fbe3a0")
const CARAMEL := Color("#8c4619")
const WHITE := Color("#fbf9f2")
const CHERRY := Color("#dc2b3c")
## Warsaw's colours, yellow over red.
const CITY: Array[Color] = [Color("#f7c91e"), Color("#d8232f")]

## The giant flag on the pitch: its middle, half its size along and up the cloth (m), how high it is held. It is turned
## to the reel's camera, or its colours and the Syrenka would lie on their side in the picture.
const FLAG_AT := Vector2(4.4, -7.2)
const FLAG_HALF := Vector2(17.0, 18.0)
const FLAG_ALONG := Vector2(0.794, 0.607)
const FLAG_UP := Vector2(0.607, -0.794)
const FLAG_HIGH := 2.1
## The flag's patches, along and up; the game's own Syrenka (art/ui/syrenka.png) stands on it, so many patches big. She
## is drawn tall, because the camera sees the pitch at 28 degrees.
const PATCHES := Vector2i(136, 90)
const SYRENKA := Vector2i(47, 82)
const SYRENKA_LINE := Color("#1c1e34")
const CHILDREN := 80
## The teams' line before the goal.
const TEAM_Z := -42.0
## The courier's way: under the flag, a loop past the stewards at the near end, then to the teams' line. He is in the
## picture to the reel's last frame. m/s for a figure 1.8 times life.
const WAY: Array[Vector2] = [Vector2(-46, 2), Vector2(-34, 0), Vector2(-15, -4), Vector2(4, 0), Vector2(17, 6), Vector2(23, 15), Vector2(29, 16), Vector2(32, 6),
		Vector2(32.5, -12), Vector2(24, -29), Vector2(8, -36), Vector2(-14, -36), Vector2(-31, -33)]
const SPEED := 17.0
const STEWARDS := 7
## A player runs from whoever comes this near (m), and how fast and how far.
const FRIGHT := 9.0
const FLEE := 7.0
const FLED := 12.0

## Flags on poles over the two stands the city sees, a third of each kind.
const FLAGS := 54

const PAPERS := 420
const PAPER_FALL := 2.6

## What a match day adds to the reel's cast (still_reel.gd `_mesh`).
const IDS := ["coach", "mounted", "heli", "rotor", "balloon", "motorboat"]

var spec := {}
var _match: StadiumMatch
var _cards: MeshInstance3D
var _flag: MeshInstance3D
var _papers: MultiMesh
var _children: MultiMesh
var _teams: MultiMesh
var _stewards: MultiMesh
var _rider: MeshInstance3D
var _waved: Array[MultiMesh] = []
var _way := Curve3D.new()
var _frights := PackedFloat32Array()  # the second since the courier's start at which each player runs
var _text := {}
var _syrenka := {}  # patch -> colour, only where she covers the flag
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
	for part: String in ["_board", "_players", "_ball"]:  # the teams stand in line, there is no game yet
		(_match.get(part) as Node3D).visible = false
	var police := MatchPolice.new()
	add_child(police)
	police.build(func(p: Vector2) -> float:
		var w := transform * Vector3(p.x, 0.0, p.y)
		return float(map.call("terrain_height", w.x, w.z)) - g, false)
	PixelFont.each_pixel(WORD, 0, func(x: int, row: int) -> void: _text[Vector2i(x, row)] = true)
	_cards = _sheet()
	var even := StandardMaterial3D.new()  # the roof's shadow cuts the stand in two, and the word has to be read
	even.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	even.vertex_color_use_as_albedo = true
	even.vertex_color_is_srgb = true
	even.albedo_color = Color(0.86, 0.86, 0.86)
	even.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cards.material_override = even
	_flag = _sheet()
	_sew_syrenka()
	for i in WAY.size():
		var pull := (WAY[mini(i + 1, WAY.size() - 1)] - WAY[maxi(i - 1, 0)]) / 6.0
		var out := Vector3(pull.x, 0.0, pull.y)
		_way.add_point(Vector3(WAY[i].x, 0.0, WAY[i].y), -out, out)
	for i in 25:
		var s := _way.get_baked_length() * 0.4
		while s < _way.get_baked_length() and _way.sample_baked(s).distance_to(Vector3((i - 12) * 1.9, 0.0, TEAM_Z)) > FRIGHT:
			s += 0.25
		_frights.append((s - 12.0) / SPEED if s < _way.get_baked_length() else 1e6)
	_children = _many(CHILDREN, StadiumMatch._fan_mesh())
	_teams = _many(25, StadiumMatch._footballer_mesh())
	_stewards = _many(STEWARDS, StadiumMatch._footballer_mesh())
	for inks: Array in [[GREEN, WHITE], CITY, [WHITE, CHERRY]]:
		_waved.append(_many(FLAGS / 3, _hand_flag(inks[0], inks[1])))
	_rider = _sheet()
	_rider.mesh = _scooter()
	if spec.has("plough"):
		_bring_plough()
	var paper := Models.Shape.new()
	paper.box(Vector3.ZERO, Vector3(1.5, 0.08, 1.1), Models.fin(Color.WHITE, Models.PAINT))
	_papers = _many(PAPERS, paper.mesh())


func _bring_plough() -> void:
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


func _many(n: int, mesh_of: Mesh) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh_of
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(-90, -5, -110), Vector3(180, 90, 220))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = Models.material()
	add_child(node)
	return mm


func _sheet() -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.material_override = Models.material()
	n.custom_aabb = AABB(Vector3(-80, -5, -100), Vector3(160, 60, 200))
	add_child(n)
	return n


## The show at second `t` of the reel.
func pose(t: float) -> void:
	for stand: Node3D in _match.get("_stands"):
		stand.rotation.y = PI  # the guests sit where the city does not see them
	var since := t - float(spec.get("rider", 1e6))
	var out := since - _under(1.0)  # seconds since the courier came out from under the flag
	_match.joy = 0.95 if out > 0.0 else 0.4
	_pose_cards(t - float(spec.get("cards", 1e6)), t)
	_pose_flag(since, t)
	_pose_people(since, t)
	_pose_waved(t, out > 0.0)
	_pose_papers(out)
	if spec.has("plough"):
		_pose_plough(t)


## Metres along the way at which the courier is `since` seconds after he comes onto the grass.
func _gone(since: float) -> float:
	return clampf(12.0 + since * SPEED, 0.0, _way.get_baked_length())


## The second the courier goes under the flag (-1) or comes out on its other side (1).
func _under(side: float) -> float:
	var s := 0.0
	while _on_flag(_way.sample_baked(s)).x < FLAG_HALF.x * side:
		s += 0.5
	return (s - 12.0) / SPEED


## A spot on the grass in the flag's own metres from its middle: along and up the cloth.
static func _on_flag(at: Vector3) -> Vector2:
	var p := Vector2(at.x, at.z) - FLAG_AT
	return Vector2(p.dot(FLAG_ALONG), p.dot(FLAG_UP))


func _hidden(at: Vector3) -> bool:
	if not _flag.visible:
		return false
	var p := _on_flag(at).abs()
	return p.x < FLAG_HALF.x and p.y < FLAG_HALF.y


## Metres the chaser `i` (0 the courier) is behind him.
static func _behind(i: int) -> float:
	return 0.0 if i == 0 else 6.0 + i * 3.4


## The spot of the courier (0) or a steward, on the grass; the stewards do not run in one line.
func _spot(i: int, since: float) -> Transform3D:
	var s := maxf(_gone(since) - _behind(i), 0.0)
	var at := _way.sample_baked(s, true)
	var dir := (_way.sample_baked(s + 0.8, true) - _way.sample_baked(maxf(s - 0.8, 0.0), true)).normalized()
	at += dir.cross(Vector3.UP) * (0.0 if i == 0 else (i % 3 - 1) * 2.2)
	return Transform3D(Basis.looking_at(dir), at)


## The colour of a card: stripes that turn into the word, from the north end on.
func _card(c: int, r: int, turned: float) -> Color:
	if turned < 0.5:
		return GREEN if (c / 4) % 2 == 0 else WHITE
	return WHITE if _text.has(Vector2i(c - (COLS - PixelFont.width(WORD)) / 2, r - 3)) else DEEP


## A point over the east stand (or the north one): `a` cards along it, `d` 0 at the top row of the tier, 1 at the pitch.
func _on(east: bool, a: float, d: float) -> Vector3:
	var tier: Array = LegiaBowl.TIERS[0]
	var out := lerpf(tier[1][0].x if east else tier[1][0].y, tier[0][0].x if east else tier[0][0].y, d)
	var y := lerpf(tier[1][2], tier[0][2], d) - StadiumMatch.GRASS + OVER
	var along := (EAST_FROM if east else -COLS * PX * 0.5) + a * PX
	return Vector3(out, y, along) if east else Vector3(along, y, -out)


func _pose_cards(since: float, t: float) -> void:
	var st := _start()
	for c in COLS + PAST:
		var turned := clampf((since - TURN * c / COLS) / 0.35, 0.0, 1.0)
		var lift := Vector3.UP * (1.8 * sin(turned * PI) + 0.25 * sin(c * 0.5 - t * 4.0))
		for r in ROWS:
			var d0 := (r + 0.06) / ROWS
			var d1 := (r + 0.94) / ROWS
			_quad(st, _on(true, c + 0.05, d0) + lift, _on(true, c + 0.95, d0) + lift, _on(true, c + 0.95, d1) + lift, _on(true, c + 0.05, d1) + lift, _card(c, r, turned))
	_cards.mesh = st.commit()


## The colour of a patch of the giant flag: "flag": "fans" in the reel file is green, white and red, else Warsaw's.
func _flag_ink(i: int, j: int) -> Color:
	if spec.get("flag", "") == "fans":
		return [CHERRY, WHITE, GREEN][j * 3 / PATCHES.y]
	return _syrenka.get(Vector2i(i, j), CITY[0] if j * 2 >= PATCHES.y else CITY[1])


## Puts the Syrenka's picture on the flag in two colours, white with a dark line round her.
func _sew_syrenka() -> void:
	var pic: Image = (load("res://art/ui/syrenka.png") as Texture2D).get_image()
	if pic.is_compressed():
		pic.decompress()
	pic.convert(Image.FORMAT_RGBA8)
	pic.resize(SYRENKA.x, SYRENKA.y, Image.INTERPOLATE_LANCZOS)
	var first := Vector2i((PATCHES.x - SYRENKA.x) / 2, (PATCHES.y + SYRENKA.y) / 2 - 1)
	var body := {}
	for y in pic.get_height():
		for x in pic.get_width():
			var ink := pic.get_pixel(x, y)
			if ink.a > 0.5:
				body[first + Vector2i(x, -y)] = WHITE if ink.get_luminance() > 0.15 else SYRENKA_LINE
	for at: Vector2i in body:
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			_syrenka[at + step] = SYRENKA_LINE
	_syrenka.merge(body, true)


## The giant flag: it breathes in long waves, and whoever is under it makes a hump that travels.
func _pose_flag(since: float, t: float) -> void:
	var humps: Array[Vector3] = []  # along, up, height
	for i in STEWARDS + 1:
		var at := _on_flag(_spot(i, since).origin)
		humps.append(Vector3(at.x, at.y, 3.4 if i == 0 else 1.7))
	var nx := PATCHES.x
	var nz := PATCHES.y
	var at := PackedVector3Array()
	for j in nz + 1:
		for i in nx + 1:
			var u := Vector2(i * 2.0 / nx - 1.0, j * 2.0 / nz - 1.0)
			var p := u * FLAG_HALF
			var free := (1.0 - pow(absf(u.x), 6.0)) * (1.0 - pow(absf(u.y), 6.0))  # the rim stays in the children's hands
			var y := FLAG_HIGH + (0.3 + 0.7 * free) * (0.55 * sin(p.y * 0.42 - t * 4.2) + 0.4 * sin(p.x * 0.5 + p.y * 0.2 + t * 3.1)) - 0.5 * free
			for h in humps:
				y = maxf(y, 0.0) + (h.z * exp(-p.distance_squared_to(Vector2(h.x, h.y)) / (9.0 if h.z > 2.0 else 4.0)) if absf(h.x) < FLAG_HALF.x + 3.0 else 0.0)
			var on := FLAG_AT + p.x * FLAG_ALONG + p.y * FLAG_UP
			at.append(Vector3(on.x, maxf(y, 0.5), on.y))
	var st := _start()
	for j in nz:
		for i in nx:
			var k := j * (nx + 1) + i
			_quad(st, at[k], at[k + 1], at[k + nx + 2], at[k + nx + 1], _flag_ink(i, j))
	_flag.mesh = st.commit()


func _start() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_uv(Vector2(LegiaBowl.DRY, 0.0))
	return st


## A piece of cloth that is seen from above.
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: Color) -> void:
	var up := (c - a).cross(d - b).normalized()
	st.set_color(ink)
	st.set_normal(up if up.y > 0.0 else -up)
	for p: Vector3 in ([a, b, c, a, c, d] if up.y < 0.0 else [a, c, b, a, d, c]):
		st.add_vertex(p)


func _put(mm: MultiMesh, i: int, at: Vector3, yaw: float, ink: Color, size := StadiumMatch.SIZE) -> void:
	mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at))
	mm.set_instance_custom_data(i, ink)


## The children round the flag, the two teams with the referees, the courier and his stewards.
func _pose_people(since: float, t: float) -> void:
	var courier := _spot(0, since)
	_rider.transform = Transform3D(courier.basis.scaled(Vector3.ONE * 2.3), courier.origin)
	_rider.visible = not _hidden(courier.origin)
	var round_flag := 4.0 * (FLAG_HALF.x + FLAG_HALF.y)
	for i in CHILDREN:
		var s := round_flag * i / CHILDREN
		var p := Vector2.ZERO
		var side := 0
		for edge: float in [FLAG_HALF.x * 2.0, FLAG_HALF.y * 2.0, FLAG_HALF.x * 2.0, FLAG_HALF.y * 2.0]:
			if s <= edge:
				break
			s -= edge
			side += 1
		match side:
			0: p = Vector2(s - FLAG_HALF.x, -FLAG_HALF.y - 0.5)
			1: p = Vector2(FLAG_HALF.x + 0.5, s - FLAG_HALF.y)
			2: p = Vector2(FLAG_HALF.x - s, FLAG_HALF.y + 0.5)
			_: p = Vector2(-FLAG_HALF.x - 0.5, FLAG_HALF.y - s)
		# They let him through.
		var off := p - _on_flag(courier.origin)
		if side % 2 == 1:
			p.y += signf(off.y) * 3.0 * exp(-off.length_squared() / 30.0)
		p = FLAG_AT + p.x * FLAG_ALONG + p.y * FLAG_UP
		var inward := FLAG_AT - p
		_put(_children, i, Vector3(p.x, absf(sin(t * 5.0 + i * 0.9)) * 0.35, p.y), atan2(-inward.x, -inward.y), WHITE if i % 2 == 0 else GREEN, 1.45)
	for i in 25:
		var x := (i - 12) * 1.9
		var to := Vector2(courier.origin.x - x, courier.origin.z - TEAM_Z)
		var yaw := atan2(-to.x, -to.y) if since > _under(1.0) else PI
		var ink := Color("#26282e") if i in [11, 12, 13] else (StadiumMatch.LEGUMINA if i < 11 else StadiumMatch.KISIEL)
		var spot := Vector3(x, 0.0, TEAM_Z)
		var ran := (since - _frights[i]) * FLEE * (0.8 + 0.4 * _roll(i, 8.0))
		if ran > 0.0:  # the line breaks up: each one off his own way, towards the goal or past the courier
			var off := Vector3(1.6 * _roll(i, 9.0) - 0.8, 0.0, -0.45 if i % 3 > 0 else 0.9).normalized()
			ran = FLED * (1.0 - exp(-ran / FLED))
			spot += off * ran + Vector3.UP * absf(sin(ran * 1.5)) * 0.6
			yaw = atan2(-off.x, -off.z)
		_put(_teams, i, spot, yaw, ink)
	for i in STEWARDS:
		var run := _spot(i + 1, since)
		_put(_stewards, i, run.origin + Vector3.UP * (absf(sin(t * 9.0 + i * 1.7)) * 0.5 - (20.0 if _hidden(run.origin) else 0.0)), run.basis.get_euler().y, Color("#e6ee3a"))


## Flags on poles, swung from side to side over the heads of the north stand and the east one's ends.
func _pose_waved(t: float, glad: bool) -> void:
	for i in FLAGS:
		var north := i % 9 < 7
		var a := 5.0 + 50.0 * _roll(i, 6.0) if north else (-7.0 + 6.0 * _roll(i, 6.0) if i % 2 == 0 else COLS + PAST + 4.0 * _roll(i, 6.0))
		var at := _on(not north, a, 0.1 + 0.8 * _roll(i, 7.0)) - Vector3.UP * 2.0
		var beat := t * (5.2 if glad else 3.4) + i * 2.4
		var turn := Basis(Vector3.UP, 0.75 + 0.5 * sin(beat)) * Basis(Vector3.BACK, 0.55 * sin(beat + 0.6))
		var mm := _waved[i % 3]
		mm.set_instance_transform(i / 3, Transform3D(turn, at))
		mm.set_instance_custom_data(i / 3, WHITE)


## 0..1 for a number: the same every time.
static func _roll(i: int, k: float) -> float:
	return fposmod(sin(i * 12.9898 + k * 78.233) * 43758.5453, 1.0)


## Paper thrown up along both stands as the courier comes out, coming down over the pitch's edge.
func _pose_papers(since: float) -> void:
	_papers.visible_instance_count = PAPERS if since > 0.0 else 0
	if since <= 0.0:
		return
	for i in PAPERS:
		var east := i % 6 == 0
		var at := _on(east, _roll(i, 1.0) * COLS, lerpf(0.75, 1.0, _roll(i, 2.0)))
		var u := maxf(since - _roll(i, 3.0) * 1.6, 0.0)
		var up := 4.0 + 6.0 * _roll(i, 4.0)
		at.y += minf(up * (1.0 - exp(-u * 3.5)), up) - PAPER_FALL * u - (6.0 if u <= 0.0 else 0.0)
		var drift := 14.0 * (1.0 - exp(-u * 1.5)) * _roll(i, 5.0)
		at += (Vector3.LEFT if east else Vector3.BACK) * drift + Vector3(sin(u * 3.0 + i), 0.0, cos(u * 2.6 + i)) * 0.7
		var turn := Basis.from_euler(Vector3(u * 5.0 + i, i * 1.7, u * 4.0))
		_papers.set_instance_transform(i, Transform3D(turn, at))
		_papers.set_instance_custom_data(i, WHITE if i % 3 > 0 else CITY[0])


## A flag of two bands on an 8 m pole, 6.5 m long, in three bends so that it does not look like a board.
static func _hand_flag(top: Color, low: Color) -> ArrayMesh:
	var s := Models.Shape.new()
	s.box(Vector3(0.0, 4.0, 0.0), Vector3(0.16, 8.0, 0.16), Models.fin(Color("#d9d4c6")))
	var z := [0.0, 0.8, -0.4, 0.7]
	for k in 3:
		for band in 2:
			var y := 7.9 - band * 2.1
			var a := Vector3(k * 2.2, y, z[k])
			var b := Vector3((k + 1) * 2.2, y, z[k + 1])
			var drop := Vector3.DOWN * 2.1
			var face := Vector3(-(b.z - a.z), 0.0, b.x - a.x)
			for side: float in [-1.0, 1.0]:
				s.quad(a, b, b + drop, a + drop, Models.fin(low if band == 1 else top), face * side)
	return s.mesh()


## The courier on an electric scooter with a big orange box on his back, facing -z.
static func _scooter() -> ArrayMesh:
	return _boxes([[Vector3(0.0, 0.16, 0.0), Vector3(0.3, 0.12, 1.3), "#26282c"], [Vector3(0.0, 0.16, -0.72), Vector3(0.12, 0.32, 0.32), "#1b1c1f"],
			[Vector3(0.0, 0.16, 0.72), Vector3(0.12, 0.32, 0.32), "#1b1c1f"], [Vector3(0.0, 0.75, -0.62), Vector3(0.1, 1.1, 0.1), "#26282c"],
			[Vector3(0.0, 1.28, -0.6), Vector3(0.7, 0.09, 0.09), "#26282c"], [Vector3(0.0, 0.62, 0.1), Vector3(0.32, 0.8, 0.3), "#22304a"],
			[Vector3(0.0, 1.32, 0.05), Vector3(0.52, 0.65, 0.34), "#ff7a1a"], [Vector3(0.0, 1.82, 0.0), Vector3(0.32, 0.34, 0.36), "#f4f4f0"],
			[Vector3(-0.3, 1.38, -0.28), Vector3(0.13, 0.13, 0.62), "#ff7a1a"], [Vector3(0.3, 1.38, -0.28), Vector3(0.13, 0.13, 0.62), "#ff7a1a"],
			[Vector3(0.0, 1.45, 0.62), Vector3(0.85, 0.9, 0.75), "#ff7a1a"], [Vector3(0.0, 1.45, 1.0), Vector3(0.5, 0.5, 0.04), "#fbf9f2"]])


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
