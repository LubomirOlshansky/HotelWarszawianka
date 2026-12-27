extends "res://scripts/match_show.gd"
## The match day of both reels of Stadion Leguminy (still_reel.gd "match" with "flares" in it; F 2026-12-26: the opening
## ceremony, the fans' north stand burning flares, the police on guard as at a real match, police cars one sees, and the
## stadium's lore). Videos only. It is match_show.gd's ceremony, and over it: the north stand lets a giant banner down
## from the roof and lights its flares, riot police watch it from the pitch's edge, every police car of the reel flashes
## blue so that it shows from the city, and a sausage stall with its big lit sign stands outside.
##
## The reel file's line: match_show.gd's, and "flares": the second the first one is lit; "tricolor": the flares burn
## green, white and red instead of all red; "banner": {"art": a picture of data/still_reels/banners/legia.json, "at": the second it
## starts to come down}; "chased": "boar" for a wild boar instead of the courier on the pitch; "stall": {"at": [x, z],
## "yaw", "sign"}. The banners' pictures are drawn by reel/banners.py in the place's shared folder.

const BoarModels := preload("res://scripts/boar_models.gd")

## What it adds to the reel's cast (still_reel.gd `_mesh`): three links of a string of sausages.
const CAST := ["sausages"]

## The banner's top and bottom edge in the match's frame (y, z): under the roof's rim, and over the front rows. Its
## middle along the stand, one patch (m), and the seconds it needs to unroll.
const HANG: Array[Vector2] = [Vector2(19.8, -65.5), Vector2(6.6, -57.5)]
const BANNER_X := 7.0
const PATCH := 0.3
const UNROLL := 1.3
const FIRE := [Color("#ff2a12"), Color("#2cff5a"), Color("#f4f6ff")]
## The boar on the pitch, times life, and its speed in its own legs' eyes.
const BOAR := 3.6
const STEAM := 18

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
var _banner: MeshInstance3D
var _art: Array = []  # rows of the picture, a letter a patch
var _inks := {}
var _fires: Array = []  # where the banner burns, in patches from its top left corner
var _boar: MultiMesh
var _steam: MultiMesh
var _grill := Vector3.ZERO


func setup(d: Dictionary, map: Node) -> void:
	super(d, map)
	name = "MatchUltras"
	_riot = _many(RIOT, _riot_officer())
	for i in RIOT:
		var spot := _post(i)
		_put(_riot, i, Vector3(spot.x, 0.0, spot.y), spot.z, WHITE, 1.75)
	if spec.has("banner"):
		var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/still_reels/banners/legia.json"))
		var picture: Dictionary = all[spec["banner"]["art"]]
		_art = picture["rows"]
		_fires = picture["fires"]
		for k: String in all["inks"]:
			_inks[k] = Color(str(all["inks"][k]))
		_banner = _sheet()
	if spec.get("chased", "") == "boar":
		_boar = _many(1, BoarModels.mesh())
		_wear(_boar, BoarModels.material())
	if spec.has("stall"):
		_bring_stall(spec["stall"])
		_steam = _smoke(STEAM)
	_cores = _lights(FLARES + _fires.size(), _disc([0.0, 0.55, 1.0], [1.0, 1.0, 0.0]), Color("#fff0c8"), 3)
	_halos = _lights(FLARES + _fires.size(), _disc([0.0, 0.25, 1.0], [0.75, 0.42, 0.0]), WHITE, 2)
	for i in FLARES + _fires.size():
		_halos.set_instance_color(i, FIRE[_band(i)])
	_blue = _lights(BEACONS, _disc([0.0, 0.2, 1.0], [1.0, 0.6, 0.0]), Color("#1f5cff"), 2)
	_puffs = _smoke(PLUMES * PUFFS)


## The show at second `t` of the reel.
func pose(t: float) -> void:
	super(t)
	for stand: Node3D in _match.get("_stands"):
		stand.rotation.y = 0.0  # no guests in the Żyleta: they sit at the end the city does not see
	_pose_flares(t)
	_pose_smoke(t)
	_pose_beacons(t)
	if _banner:
		_pose_banner(t)
	if _boar:
		_pose_boar(t)
	if _steam:
		_pose_steam(t)


# --- the banner ---------------------------------------------------------------------------------

## A point of the cloth, `x` patches from its left edge and `y` from its top; it billows in the wind.
func _cloth(x: float, y: float, t: float) -> Vector3:
	var wide := str(_art[0]).length()
	var d := y / _art.size()
	var at := HANG[0].lerp(HANG[1], d)
	var wave := (0.5 * sin(x * 0.1 - t * 4.2) + 0.35 * sin(x * 0.045 + d * 5.0 + t * 2.6)) * (0.25 + sin(d * PI))
	return Vector3(BANNER_X + (x - wide * 0.5) * PATCH, at.x + wave * 0.55, at.y + wave * 0.8)


## How far the banner is down at second `t`, 0..1: it falls fast and slows at the end.
func _down(t: float) -> float:
	return 1.0 - pow(1.0 - clampf((t - float(spec["banner"]["at"])) / UNROLL, 0.0, 1.0), 2.0)


## The cloth as far as it has unrolled, and the roll that is still to come at its lower edge.
func _pose_banner(t: float) -> void:
	var down := _down(t)
	var st := _start()
	var shown := down * _art.size()
	for y in ceili(shown):
		var row := str(_art[y])
		var low := minf(y + 1.0, shown)
		for x in row.length():
			_quad(st, _cloth(x, y, t), _cloth(x + 1, y, t), _cloth(x + 1, low, t), _cloth(x, low, t), _inks[row[x]])
	if down < 0.995:
		var thick := 0.7 + 2.0 * (1.0 - down)
		var along := (_cloth(0, 1, t) - _cloth(0, 0, t)).normalized() * thick
		var lift := Vector3(0.0, 0.5, 0.85) * thick
		var wide := str(_art[0]).length()
		for x in range(0, wide, 8):
			var p := _cloth(x, shown, t)
			var q := _cloth(x + 8, shown, t)
			_quad(st, p, q, q + lift + along * 0.4, p + lift + along * 0.4, WHITE)
			_quad(st, p + lift + along * 0.4, q + lift + along * 0.4, q + along * 1.5, p + along * 1.5, Color("#cfd3cb"))
	_banner.mesh = st.commit()


# --- the boar on the pitch, the stall outside -----------------------------------------------------

## The boar runs the courier's way with the stewards after it.
func _pose_boar(t: float) -> void:
	var since := t - float(spec["rider"])
	var at := _spot(0, since)
	_rider.visible = false
	var gone := _gone(since)
	var hop := Vector3.UP * absf(sin(gone * 0.55)) * 0.5
	_boar.set_instance_transform(0, Transform3D(at.basis.scaled(Vector3.ONE * (0.001 if _hidden(at.origin) else BOAR)), at.origin + hop))
	_boar.set_instance_custom_data(0, BoarModels.custom(BoarModels.SOW, BoarModels.step(0.0, gone, SPEED, BOAR, BoarModels.SOW), BoarModels.gait(SPEED, BOAR, BoarModels.SOW), 0.0, true))


## A grill stall under a striped awning, and over it the big red sign on two posts. It faces -z before it is turned.
func _bring_stall(d: Dictionary) -> void:
	var x := float(d["at"][0])
	var z := float(d["at"][1])
	var parts := [[Vector3(0.0, 0.7, 0.0), Vector3(9.0, 1.4, 1.6), "#8c2f22"], [Vector3(0.0, 1.45, 0.0), Vector3(9.4, 0.14, 2.0), "#e9e2d2"],
			[Vector3(-2.2, 1.62, -0.1), Vector3(3.6, 0.2, 1.3), "#26282c"], [Vector3(0.0, 1.4, 2.6), Vector3(9.0, 2.8, 0.2), "#e9e2d2"]]
	for i in 6:  # what lies on the grill
		parts.append([Vector3(-3.7 + i * 0.6, 1.82, -0.1), Vector3(0.26, 0.2, 0.95), "#b8432a"])
	for i in 10:
		parts.append([Vector3(-4.5 + i, 3.35, 0.7), Vector3(1.0, 0.16, 4.4), "#dc2b3c" if i % 2 == 0 else "#fbf9f2"])
	for side: float in [-1.0, 1.0]:
		parts.append([Vector3(side * 4.7, 1.7, -1.3), Vector3(0.18, 3.4, 0.18), "#d9d4c6"])
		parts.append([Vector3(side * 7.6, 3.6, 2.9), Vector3(0.35, 7.2, 0.35), "#3b3f46"])
	var word := str(d["sign"])
	var px := 0.4
	var wide := PixelFont.width(word) * px
	parts.append([Vector3(0.0, 6.6, 3.0), Vector3(wide + 1.4, 4.4, 0.3), "#1d1a20"])
	PixelFont.each_pixel(word, 0, func(a: int, row: int) -> void:  # mirrored: the sign is read from -z
		parts.append([Vector3(wide * 0.5 - (a + 0.5) * px, 6.6 + (3.0 - row) * 0.5, 2.78), Vector3(px, 0.5, 0.2), "#ff3b2a"]))
	var n := MeshInstance3D.new()
	n.mesh = _boxes(parts)
	n.material_override = Models.material()
	n.top_level = true
	add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, -deg_to_rad(float(d["yaw"]))), Vector3(x, float(_map.call("terrain_height", x, z)), z))
	_grill = transform.affine_inverse() * (n.global_transform * Vector3(-2.2, 2.0, -0.4))


func _pose_steam(t: float) -> void:
	for k in STEAM:
		var age := fposmod(t / 2.4 - float(k) / STEAM, 1.0)
		var at := _grill + Vector3(sin(k * 2.1) * (0.6 + age), 4.0 * age, cos(k * 1.7) * 0.6)  # low: the sign over it has to be read
		_steam.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * (0.9 + 1.5 * age) * smoothstep(0.0, 0.1, age) + Vector3.ONE * 0.001), at))
		_steam.set_instance_color(k, Color(0.96, 0.95, 0.93, 0.55 * (1.0 - age)))


## Three links of the string a boar drags behind it, the string's way along z.
static func sausages() -> ArrayMesh:
	var parts := []
	for i in 3:
		var side := 0.12 if i % 2 == 0 else -0.12
		parts.append([Vector3(side, 0.16, (i - 1) * 0.72), Vector3(0.26, 0.26, 0.56), "#c8452c"])
		parts.append([Vector3(side, 0.2, (i - 1) * 0.72), Vector3(0.16, 0.24, 0.66), "#e2694a"])
		parts.append([Vector3(0.0, 0.14, (i - 1) * 0.72 + 0.36), Vector3(0.08, 0.08, 0.16), "#f1e3c8"])
	return _boxes(parts)


# --- the flares ---------------------------------------------------------------------------------

## Where flare `i` is held: along the stand and down it, as `_on` has it. With a banner most burn beside it and under it.
func _torch(i: int) -> Vector2:
	var u := (float(i * 37 % FLARES) + 0.7 * _roll(i, 3.0)) / FLARES
	if _art.is_empty() or i % 4 == 0:
		return Vector2(-3.0 + 66.0 * u, 0.02 + 0.9 * _roll(i, 4.0))
	if i % 4 == 1:
		return Vector2(8.0 + 50.0 * u, 0.82 + 0.16 * _roll(i, 4.0))
	return Vector2(-3.0 + 17.0 * u if i % 4 == 2 else 57.0 + 8.0 * u, 0.05 + 0.9 * _roll(i, 4.0))


## Which of the FIRE colours flare `i` has: with "tricolor" green, white and red from the stand's west end to its east.
func _band(i: int) -> int:
	if i >= FLARES or not spec.get("tricolor", false):
		return 0
	return _third(_torch(i).x)


static func _third(a: float) -> int:
	return 1 if a < 20.0 else (2 if a < 45.0 else 0)


## The second flare `i` is lit; those on the banner itself once it hangs.
func _lit(i: int) -> float:
	if i >= FLARES:
		return float(spec["banner"]["at"]) + UNROLL + 0.25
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
	ink.vertex_color_use_as_albedo = true
	ink.render_priority = over
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := _many(0, quad)
	mm.use_colors = true
	mm.instance_count = n
	for i in n:
		mm.set_instance_color(i, Color.WHITE)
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
	for i in FLARES + _fires.size():
		var burn := smoothstep(0.0, 0.25, t - _lit(i))
		var beat := 0.8 + 0.2 * sin(t * 31.0 + i * 2.7) + 0.16 * sin(t * 47.0 + i)
		var at := Vector3.ZERO
		if i < FLARES:
			var held := _torch(i)
			at = _on(false, held.x, held.y) + Vector3(sin(t * 4.0 + i * 1.3) * 0.9, absf(sin(t * 5.5 + i)) * 0.8 - 1.2, 0.0)
		else:
			at = _cloth(_fires[i - FLARES][0], _fires[i - FLARES][1], t) + Vector3(0.0, 0.5, 0.8)
		_cores.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(2.1 * burn * beat, 0.001)), at))
		_halos.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(8.5 * burn * beat, 0.001)), at))


## Soft puffs that face the camera.
func _smoke(n: int) -> MultiMesh:
	var ink := _disc([0.0, 0.45, 1.0], [0.85, 0.5, 0.0])
	ink.vertex_color_use_as_albedo = true
	ink.render_priority = 1
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 200, 400))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)
	_wear(mm, ink)
	return mm


## Smoke off the flares: red over the fire, grey higher up, over the roof and away.
func _pose_smoke(t: float) -> void:
	for p in PLUMES:
		var a := 2.0 + 56.0 * (p + 0.5) / PLUMES
		if not _art.is_empty():  # beside the banner, not before it
			a = 1.0 + 1.6 * p if p < PLUMES / 2 else 57.0 + 0.9 * (p - PLUMES / 2)
		var fire := Color("#ff5a3c")
		if spec.get("tricolor", false):
			fire = [Color("#ff5a3c"), Color("#4fd07a"), Color("#f2f3f5")][_third(a)]
		var root := _on(false, a, 0.1 + 0.55 * _roll(p, 8.0))
		var start := float(spec["flares"]) + 0.3 + 2.4 * _roll(p, 9.0)
		for k in PUFFS:
			var i := p * PUFFS + k
			var u := (t - start) / PUFF_LIFE - float(k) / PUFFS
			var age := fposmod(u, 1.0) if u > 0.0 else 0.0
			var size := (4.0 + 15.0 * age) * smoothstep(0.0, 0.1, age) if u > 0.0 else 0.0
			var at := root + Vector3(-20.0 * age * age + sin(k * 2.3 + p) * (1.0 + 3.0 * age), 34.0 * age, -9.0 * age + cos(k * 1.9 + p) * 2.0)
			_puffs.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(k, k * 2.0 + age, p)).scaled(Vector3.ONE * maxf(size, 0.001)), at))
			var ink := fire.lerp(Color("#aaa5a6"), smoothstep(0.1, 0.95, age))  # it keeps the fire's colour up over the roof
			ink.a = 0.8 * (1.0 - smoothstep(0.35, 1.0, age))
			_puffs.set_instance_color(i, ink)


## Only the clubs' and the city's flags in the stands (F found another reel had too many Polish ones), and fewer in the
## north, so that its flares show.
func _pose_waved(t: float, glad: bool) -> void:
	super(t, glad)
	for i in FLAGS:
		var along := 5.0 + 50.0 * _roll(i, 6.0)
		if (i % 9 < 7 and not _art.is_empty() and along > 15.0 and along < 56.0) or i % 3 == 2 or (i % 9 < 7 and i % 6 == 0):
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
