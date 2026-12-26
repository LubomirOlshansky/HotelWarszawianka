extends "res://scripts/match_show.gd"
## The match day of both reels of Stadion Leguminy (still_reel.gd "match" with "flares" in it; F 2026-12-26: the opening
## ceremony, the Żyleta burning flares, the police on guard as at a real match, and police cars one sees). Videos only.
## It is match_show.gd's ceremony, and over it: the north stand (the Żyleta) lights its flares one after another and
## smokes, riot police watch it from the pitch's edge, and every police car of the reel flashes blue so that it shows
## from the city.
##
## The reel file's line: match_show.gd's, and "flares": the second the first one is lit.

const FLARES := 72
## Seconds from the first flare to the last.
const LIGHTING := 3.4
const PLUMES := 14
const PUFFS := 16
const PUFF_LIFE := 4.6
const RIOT := 26
## Police cars whose lights are drawn, and the flashes in a second.
const BEACONS := 40
const FLASHES := 2.5

var _cores: MultiMesh
var _halos: MultiMesh
var _puffs: MultiMesh
var _riot: MultiMesh
var _blue: MultiMesh


func setup(d: Dictionary, map: Node) -> void:
	super(d, map)
	name = "MatchUltras"
	_riot = _many(RIOT, _riot_officer())
	for i in RIOT:
		var spot := _post(i)
		_put(_riot, i, Vector3(spot.x, 0.0, spot.y), spot.z, WHITE, 1.75)
	_cores = _lights(FLARES, _disc([0.0, 0.55, 1.0], [1.0, 1.0, 0.0]), Color("#fff0c8"), 3)
	_halos = _lights(FLARES, _disc([0.0, 0.25, 1.0], [0.75, 0.42, 0.0]), Color("#ff2a12"), 2)
	_blue = _lights(BEACONS, _disc([0.0, 0.2, 1.0], [1.0, 0.6, 0.0]), Color("#1f5cff"), 2)
	_puffs = _smoke()


## The show at second `t` of the reel.
func pose(t: float) -> void:
	super(t)
	for stand: Node3D in _match.get("_stands"):
		stand.rotation.y = 0.0  # no guests in the Żyleta: they sit at the end the city does not see
	_pose_flares(t)
	_pose_smoke(t)
	_pose_beacons(t)


# --- the flares ---------------------------------------------------------------------------------

## Where flare `i` is held: along the stand and down it, as `_on` has it.
static func _torch(i: int) -> Vector2:
	return Vector2(-3.0 + 66.0 * (float(i * 37 % FLARES) + 0.7 * _roll(i, 3.0)) / FLARES, 0.02 + 0.9 * _roll(i, 4.0))


## The second flare `i` is lit.
func _lit(i: int) -> float:
	return float(spec["flares"]) + LIGHTING * pow(_roll(i, 5.0), 1.4)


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


## Discs of one colour that face the camera.
func _lights(n: int, ink: StandardMaterial3D, tint: Color, over: int) -> MultiMesh:
	ink.albedo_color = tint
	ink.render_priority = over
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := _many(n, quad)
	mm.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 200, 800))
	_wear(mm, ink)
	return mm


## Gives the node of `mm` (the last child) its own material, with no shadow.
func _wear(mm: MultiMesh, ink: Material) -> void:
	var node := get_child(get_child_count() - 1) as MultiMeshInstance3D
	assert(node.multimesh == mm)
	node.material_override = ink
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _pose_flares(t: float) -> void:
	for i in FLARES:
		var held := _torch(i)
		var burn := smoothstep(0.0, 0.25, t - _lit(i))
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
		var start := float(spec["flares"]) + 0.3 + 2.4 * _roll(p, 9.0)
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


## Only the clubs' and the city's flags in the stands (F found another reel had too many Polish ones), and fewer in the
## north, so that its flares show.
func _pose_waved(t: float, glad: bool) -> void:
	super(t, glad)
	for i in FLAGS:
		if i % 3 == 2 or (i % 9 < 7 and i % 6 == 0):
			_waved[i % 3].set_instance_transform(i / 3, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO))


# --- the police ---------------------------------------------------------------------------------

## A blue flash over every police car of the reel that has its lights on (the mesh's shapes from 8 up).
func _pose_beacons(t: float) -> void:
	var into := transform.affine_inverse()
	var n := 0
	for f: Array in get_parent().call("figures", t):
		if f[2] != "police" or n >= BEACONS or roundi((f[4] as Color).a) < 8:
			continue
		var car: Transform3D = f[3]
		var beat := fposmod(t * FLASHES + n * 0.37, 1.0)
		var size := 9.0 * (1.0 - smoothstep(0.1, 0.55, beat)) + 2.5
		_blue.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * size), into * (car * Vector3(0.0, 2.6, 0.0))))
		n += 1
	_blue.visible_instance_count = n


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
