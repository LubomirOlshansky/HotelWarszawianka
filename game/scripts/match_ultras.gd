extends "res://scripts/match_show.gd"
## The match at Stadion Leguminy for a still-shot reel (still_reel.gd "match" with a "cloth" in it; F 2026-12-26:
## the first draft's cloths, but WARSZAWA, the Żyleta burning flares and the police on guard, as at a real match).
## Videos only. The north stand is the Żyleta: a cloth with a giant razor blade rolls down over it (the stand is named
## after a razor blade advert), then the fans pull it down and stand there in a wall of flares. The east stand unrolls
## WARSZAWA, the game goes on and the home team scores under the flares, riot police watch the stand from the pitch's edge.
##
## The reel file's line: "match": {"name": the stand's, on its cloth, "blade": second that cloth rolls down, "drop": it falls, "cloth": the east
## cloth rolls down, "goal": the ball is in the net, "plough": as in match_show.gd}.

const UNROLL := 1.7
const DROP := 0.7
## The cloths' own pixels: twice as fine as the cards of the show before kick-off.
const FINE := 2
## The shot flies this long before the goal, and the pass before it; in the pitch's frame.
const SHOT := 0.7
const PASS := 0.9
const SHOT_FROM := Vector3(3.0, 0.0, -8.0)
const SHOT_TO := Vector3(2.0, 0.0, -54.0)

const STEEL := Color("#c3cdd3")
const EDGE := Color("#ffffff")
const INK := Color("#14301f")

## The north cloth starts this many cards further on: the roof hides that stand's west end from the city.
const NORTH_ON := 3.0
## The rows of the stand's name over the blade's middle.
const NAME_UP := 4.5

const FLARES := 64
## Seconds from the first flare to the last.
const LIGHTING := 1.9
const PLUMES := 14
const PUFFS := 16
const PUFF_LIFE := 4.6
const RIOT := 26

var _name := {}
var _ball_step := 0
var _east: MeshInstance3D
var _north: MeshInstance3D
var _cores: MultiMesh
var _halos: MultiMesh
var _puffs: MultiMesh
var _riot: MultiMesh


func setup(d: Dictionary, map: Node) -> void:
	name = "MatchUltras"
	_map = map
	spec = d
	var g := float(map.call("terrain_height", StadiumMatch.CENTRE.x, StadiumMatch.CENTRE.y)) + StadiumMatch.GRASS
	transform = StadiumMatch.frame(g)
	_match = StadiumMatch.new()
	add_child(_match)
	_match.act = StadiumMatch.Act.PLAY
	(_match.get("_board") as Node3D).visible = false  # it stands before the cloth
	_match.clear_of = Vector3.INF
	_match.rotation.y = PI  # the home team plays towards the Żyleta
	_match.hero = Vector3(6.0, 0.0, 26.0)
	(_match.get("_ball") as Node3D).scale *= 2.0  # it must be seen from the city
	var police := MatchPolice.new()
	add_child(police)
	police.build(func(p: Vector2) -> float:
		var w := transform * Vector3(p.x, 0.0, p.y)
		return float(map.call("terrain_height", w.x, w.z)) - g, false)
	PixelFont.each_pixel(WORD, 0, func(x: int, row: int) -> void: _text[Vector2i(x, row)] = true)
	PixelFont.each_pixel(str(spec["name"]), 0, func(x: int, row: int) -> void: _name[Vector2i(x, row)] = true)
	_east = _sheet()
	_north = _sheet()
	for inks: Array in [[GREEN, WHITE], CITY, [WHITE, GREEN]]:
		_waved.append(_many(FLAGS / 3, _hand_flag(inks[0], inks[1])))
	var paper := Models.Shape.new()
	paper.box(Vector3.ZERO, Vector3(1.5, 0.08, 1.1), Models.fin(Color.WHITE, Models.PAINT))
	_papers = _many(PAPERS, paper.mesh())
	if spec.has("plough"):
		_bring_plough()
	_riot = _many(RIOT, _riot_officer())
	for i in RIOT:
		var spot := _post(i)
		_put(_riot, i, Vector3(spot.x, 0.0, spot.y), spot.z, WHITE, 1.75)
	_cores = _lights(FLARES, false)
	_halos = _lights(FLARES, true)
	_puffs = _smoke()


## The show at second `t` of the reel.
func pose(t: float) -> void:
	for stand: Node3D in _match.get("_stands"):
		stand.rotation.y = PI  # the teams changed ends, the guests did not
	var since := t - float(spec["goal"])
	_play(since)
	_match.joy = maxf(1.0 - since * 0.03, 0.6) if since >= 0.0 else 0.45
	_unroll(_east, true, t, clampf((t - float(spec["cloth"])) / UNROLL, 0.0, 1.0), 0.0)
	var fall := clampf((t - float(spec["drop"])) / DROP, 0.0, 1.0)
	_unroll(_north, false, t, clampf((t - float(spec["blade"])) / UNROLL, 0.0, 1.0), fall * fall)
	_pose_waved(t, since > 0.0)
	_pose_papers(since)
	_pose_flares(t, fall * fall)
	_pose_smoke(t)
	if spec.has("plough"):
		_pose_plough(t)


## The last pass, the shot and the goal; before that the two teams play on their own.
func _play(since: float) -> void:
	if _ball_step == 0 and since >= -SHOT - PASS:
		_ball_step = 1
		_kick(_match.ball_at, -SHOT_FROM, PASS)
	if _ball_step == 1 and since >= -SHOT:
		_ball_step = 2
		_kick(-SHOT_FROM, -SHOT_TO, SHOT)
	if _ball_step == 2 and since >= 0.0:
		_ball_step = 3
		_match.ball_at = -SHOT_TO
		_match.act = StadiumMatch.Act.GOAL
		_match.score(1)


## The ball flies from `a` to `b` (the match's frame) in `secs`.
func _kick(a: Vector3, b: Vector3, secs: float) -> void:
	_match.set("_from", a)
	_match.set("_to", b)
	_match.set("_pass_secs", secs)
	_match.set("_pass_t", 0.0)


# --- the cloths ---------------------------------------------------------------------------------

## A cloth's pixel, in the cards' own units from its top left corner.
func _dye(east: bool, a: float, r: float) -> Color:
	if r < 0.5 or r > ROWS - 0.5 or a < 0.5 or a > COLS - 0.5:
		return WHITE
	if east:
		return WHITE if _text.has(Vector2i(floori(a) - (COLS - PixelFont.width(WORD)) / 2, floori(r) - 2)) else DEEP
	return _blade(a - COLS * 0.5 - 1.5, r - ROWS * 0.5)


## The razor blade with the stand's name on it: `u`, `v` from its middle.
func _blade(u: float, v: float) -> Color:
	var x := absf(u)
	var y := absf(v)
	if not _in_blade(x, y, 0.0):
		return INK if _in_blade(x, y, 0.5) else GREEN
	if _name.has(Vector2i(floori(u + PixelFont.width(str(spec["name"])) * 0.5), floori(v + NAME_UP))) or Vector2(x - 21.7, y).length() < 1.3:
		return INK
	return EDGE if y > 4.0 else STEEL


static func _in_blade(x: float, y: float, grow: float) -> bool:
	return x < 25.0 + grow and y < 4.9 + grow and not (x > 22.0 + grow and y > 3.0 + grow)


## The cloth rolled down as far as `open`, and let go at the top as far as `fall`.
func _unroll(node: MeshInstance3D, east: bool, t: float, open: float, fall: float) -> void:
	node.visible = open > 0.0
	if open <= 0.0:
		return
	var down := 1.0 - pow(1.0 - open, 2.0)
	var from := 0.94 * fall
	var spot := func(a: float, r: float) -> Vector3:
		var d := lerpf(from, 1.0, r / ROWS)
		var wave := (0.55 * sin(a * 0.42 - t * 5.0) * sin(d * PI) + 0.35 * sin(a * 0.17 + d * 7.0 + t * 3.1)) * (0.4 if east else 0.7)
		return _on(east, a if east else a + NORTH_ON, d) + Vector3.UP * (wave - 0.2 + 2.5 * sin(fall * PI) * (1.0 - r / ROWS) - 3.5 * fall)
	var st := _start()
	var shown := down * ROWS
	for j in ROWS * FINE:
		var r0 := float(j) / FINE
		if r0 >= shown:
			break
		var r1 := minf(r0 + 1.0 / FINE, shown)
		for i in COLS * FINE:
			var a0 := float(i) / FINE
			var a1 := a0 + 1.0 / FINE
			_quad(st, spot.call(a0, r0), spot.call(a1, r0), spot.call(a1, r1), spot.call(a0, r1), _dye(east, a0 + 0.25, r0 + 0.25))
	if down < 0.995:  # the roll that is still to come
		var thick := 0.5 + 1.6 * (1.0 - down)
		for a in range(0, COLS, 4):
			var p: Vector3 = spot.call(a, shown)
			var q: Vector3 = spot.call(a + 4, shown)
			var toward := ((spot.call(a, shown + 0.5) as Vector3) - (spot.call(a, shown - 0.2) as Vector3)).normalized() * thick
			var lift := Vector3.UP * thick
			_quad(st, p, q, q + lift + toward * 0.3, p + lift + toward * 0.3, WHITE)
			_quad(st, p + lift + toward * 0.3, q + lift + toward * 0.3, q + toward * 1.4, p + toward * 1.4, Color("#d9dcd2"))
	node.mesh = st.commit()


# --- the flares ---------------------------------------------------------------------------------

## Where flare `i` is held: along the stand and down it, as `_on` has it. The first ones burn round the cloth's edge.
static func _torch(i: int) -> Vector2:
	if i % 4 == 0:
		return Vector2(-4.0 + 68.0 * _roll(i, 2.0), 0.02)
	return Vector2(1.0 + 58.0 * (float(i * 37 % FLARES) + 0.7 * _roll(i, 3.0)) / FLARES, 0.1 + 0.8 * _roll(i, 4.0))


## The second flare `i` is lit: most of them under the cloth, just before it falls.
func _lit(i: int) -> float:
	return float(spec["drop"]) + (-0.9 if i % 4 == 0 else -0.2) + LIGHTING * pow(_roll(i, 5.0), 1.5)


## A material for a disc that faces the camera, as thick as `alphas` at `stops` from its middle to its rim.
static func _disc(stops: Array[float], alphas: Array[float]) -> StandardMaterial3D:
	var fade := Gradient.new()
	var colors := PackedColorArray()
	for a in alphas:
		colors.append(Color(1.0, 1.0, 1.0, a))
	fade.offsets = PackedFloat32Array(stops)
	fade.colors = colors
	var disc := GradientTexture2D.new()
	disc.gradient = fade
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5, 0.5)
	disc.fill_to = Vector2(1.0, 0.5)
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	ink.billboard_keep_scale = true
	ink.albedo_texture = disc
	ink.disable_fog = true
	return ink


## The flares' white-hot cores, or the red light round them.
func _lights(n: int, halo: bool) -> MultiMesh:
	var ink := _disc([0.0, 0.25, 1.0], [0.75, 0.42, 0.0]) if halo else _disc([0.0, 0.55, 1.0], [1.0, 1.0, 0.0])
	ink.albedo_color = Color("#ff2a12") if halo else Color("#fff0c8")
	ink.render_priority = 2 if halo else 3
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := _many(n, quad)
	_wear(mm, ink)
	return mm


## Gives the node of `mm` (the last child) its own material, with no shadow.
func _wear(mm: MultiMesh, ink: Material) -> void:
	var node := get_child(get_child_count() - 1) as MultiMeshInstance3D
	assert(node.multimesh == mm)
	node.material_override = ink
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _pose_flares(t: float, fall: float) -> void:
	for i in FLARES:
		var held := _torch(i)
		var age := t - _lit(i)
		var free := held.y < 0.05 or held.y < 0.94 * fall
		var burn := smoothstep(0.0, 0.25, age) if free else 0.0
		var beat := 0.8 + 0.2 * sin(t * 31.0 + i * 2.7) + 0.16 * sin(t * 47.0 + i)
		var sway := Vector3(sin(t * 4.0 + i * 1.3) * 0.9, absf(sin(t * 5.5 + i)) * 0.8 - 1.2, 0.0)
		var at := _on(false, held.x, held.y) + sway
		_cores.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(2.1 * burn * beat, 0.001)), at))
		_halos.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(8.5 * burn * beat, 0.001)), at))


## Soft puffs that face the camera.
func _smoke() -> MultiMesh:
	var ink := _disc([0.0, 0.45, 1.0], [0.85, 0.5, 0.0])
	ink.vertex_color_use_as_albedo = true
	ink.render_priority = 1
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = PLUMES * PUFFS
	mm.custom_aabb = AABB(Vector3(-90, -5, -110), Vector3(180, 120, 220))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	_wear(mm, ink)
	return mm


## Smoke off the flares: red over the fire, grey higher up, over the roof and away.
func _pose_smoke(t: float) -> void:
	for p in PLUMES:
		var root := _on(false, 2.0 + 56.0 * (p + 0.5) / PLUMES, 0.1 + 0.55 * _roll(p, 8.0))
		var start := float(spec["drop"]) - 0.7 + 1.5 * _roll(p, 9.0)
		for k in PUFFS:
			var i := p * PUFFS + k
			var u := (t - start) / PUFF_LIFE - float(k) / PUFFS
			var age := fposmod(u, 1.0) if u > 0.0 else 0.0
			var size := (4.0 + 15.0 * age) * smoothstep(0.0, 0.1, age) if u > 0.0 else 0.0
			var at := root + Vector3(-6.0 * age + sin(k * 2.3 + p) * (1.0 + 3.0 * age), 34.0 * age, -9.0 * age + cos(k * 1.9 + p) * 2.0)
			_puffs.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(k, k * 2.0 + age, p)).scaled(Vector3.ONE * maxf(size, 0.001)), at))
			var ink := Color("#ff5a3c").lerp(Color("#aaa5a6"), smoothstep(0.0, 0.45, age))
			ink.a = 0.8 * (1.0 - smoothstep(0.35, 1.0, age))
			_puffs.set_instance_color(i, ink)


## Flags on poles in the Żyleta once its cloth is down, and at the east cloth's two ends all the time.
func _pose_waved(t: float, glad: bool) -> void:
	var up := smoothstep(0.3, 1.2, t - float(spec["drop"]))
	super(t, glad)
	for i in FLAGS:
		if i % 9 < 7:  # the ones in the north stand
			var mm := _waved[i % 3]
			var at := mm.get_instance_transform(i / 3)
			at.origin.y -= 14.0 * (1.0 - up) + (60.0 if i % 2 == 0 else 0.0)  # half of them: the flares come first
			mm.set_instance_transform(i / 3, at)


# --- the police inside --------------------------------------------------------------------------

## Officer `i`'s post: x, z and his turn. A line behind the goal that faces the Żyleta, and a few along the east side.
static func _post(i: int) -> Vector3:
	if i < 20:
		var x := -33.0 + 66.0 * i / 19.0
		return Vector3(x, -56.6 if absf(x) < 8.0 else -54.6, 0.0)
	return Vector3(36.6, -44.0 + (i - 20) * 9.0, -PI * 0.5)


## An officer in riot gear, facing -z: navy, a white helmet with its visor, a tall clear shield.
static func _riot_officer() -> ArrayMesh:
	return _boxes([[Vector3(-0.14, 0.42, 0.0), Vector3(0.22, 0.84, 0.26), "#1c2540"], [Vector3(0.14, 0.42, 0.0), Vector3(0.22, 0.84, 0.26), "#1c2540"],
			[Vector3(0.0, 1.14, 0.0), Vector3(0.62, 0.64, 0.4), "#26345c"], [Vector3(0.0, 1.24, 0.21), Vector3(0.5, 0.2, 0.03), "#f4f6f8"],
			[Vector3(-0.4, 1.12, -0.05), Vector3(0.18, 0.6, 0.24), "#1c2540"], [Vector3(0.4, 1.12, -0.05), Vector3(0.18, 0.6, 0.24), "#1c2540"],
			[Vector3(0.0, 1.68, 0.0), Vector3(0.44, 0.42, 0.46), "#f4f6f8"], [Vector3(0.0, 1.64, -0.22), Vector3(0.38, 0.22, 0.06), "#22303c"],
			[Vector3(-0.2, 1.0, -0.42), Vector3(0.72, 1.3, 0.06), "#a9cfe6"], [Vector3(-0.2, 1.15, -0.46), Vector3(0.6, 0.18, 0.02), "#26345c"]])
