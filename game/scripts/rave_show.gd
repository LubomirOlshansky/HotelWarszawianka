extends Node3D
## A techno rave under a bridge for a still-shot reel (still_reel.gd "rave", F 2026-12-25: "a techno rave somewhere under
## a bridge, on the Praga side"). Videos only. A wall of loudspeakers stands against a stone pier, a DJ on a scaffold
## table before it, a crowd in black in front, lamps and lasers under the girders. The reel's clock drives it all:
## `pose(t)`, and every move sits on the music's beat, so the picture can be cut to the track.
##
## The reel file's line: "rave": {
##   "at": [x, z] and "facing": degrees the loudspeakers look (0 north, clockwise),
##   "bpm", "bars": how many bars of four beats the show has, "break": the bar (from 0) without a kick,
##   "crowd": how many dancers, "deep" and "wide": metres of the dance floor before the booth,
##   "roof": metres from the ground to the girders over the booth,
##   "lens": [[bar, right, up, back, yaw, pitch, fov, metres it rolls forward], ...]: from that bar on a real lens in the
##     rave's own metres (yaw 0 looks at the loudspeakers, + to the left) films, instead of the game's camera,
##   "far": ["s_X_Z", ...]: far map sectors shown in full (a landmark on the skyline),
##   "boat": [x, z, x, z]: the river police's way in the show's length}
## AW_LENS="r,u,b,yaw,pitch,fov,roll" tries another lens without touching the file.

const Models := preload("res://scripts/models.gd")
const RiderModels := preload("res://scripts/rider_models.gd")
const Body := RiderModels.Body
const River := preload("res://scripts/still_reel_river.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const NAME := "MOST WANTED"  # "most" is a bridge

const BLACK := Color("#17171a")
const CABINET := Color("#1c1c20")
const CONE := Color("#3b3b42")
const STEEL := Color("#6d7178")
const RED := Color("#ff2417")
const WHITE := Color("#fff4e6")
const GREEN := Color("#29ff6a")

## A move takes two beats and is baked in this many steps: at 150 BPM one step is one picture of a 30 fps film.
const STEPS := 24
enum Move { STOMP, KICK, NOD, FIST, SWAY, UP, PHONE, STILL, DJ }
const MOVES := 9
## How the crowd shares the moves out, before and after the drop.
const SHARE: Array[int] = [Move.STOMP, Move.STOMP, Move.KICK, Move.FIST, Move.STOMP, Move.NOD, Move.KICK, Move.SWAY, Move.FIST, Move.STOMP, Move.NOD, Move.KICK]

const CLOTHS := ["#17171a", "#1c1c20", "#141416", "#232327", "#1a1a1f", "#2b2b30", "#151518", "#38383d"]
## The sheet of sand lies this far over the drawn ground.
const SAND := 0.14
const LASERS := 22
const BEAMS := 8

var spec := {}
var beat := 0.4
var _map: Node
var _people: Array[Dictionary] = []
var _pools: Array[MultiMesh] = []
var _counts := PackedInt32Array()
var _cones: MultiMesh
var _cabinets: Array[Node3D] = []
var _rays: MultiMesh
var _shafts: MultiMesh
var _haze: MultiMesh
var _spots: Array[SpotLight3D] = []
var _washes: Array[OmniLight3D] = []
var _strobe: OmniLight3D
var _front: OmniLight3D
var _boat: Array[MeshInstance3D] = []
var _search: SpotLight3D
var _blue: OmniLight3D
var _phones: MultiMesh
var _lenses: Array[PackedFloat32Array] = []
var _t := 0.0
var _sign: StandardMaterial3D
var _sky: ShaderMaterial
var _far := false


func setup(d: Dictionary, map: Node) -> void:
	name = "RaveShow"
	process_priority = 1000  # after main.gd has set its own camera
	spec = d
	_map = map
	beat = 60.0 / float(d.get("bpm", 150))
	var at: Array = d["at"]
	var y := float(map.call("terrain_height", at[0], at[1]))
	transform = Transform3D(Basis(Vector3.UP, PI - deg_to_rad(float(d.get("facing", 0.0)))), Vector3(at[0], y, at[1]))
	for v: Array in d.get("lens", []):
		_lenses.append(PackedFloat32Array(v))
	if OS.has_environment("AW_LENS"):
		_lenses = [PackedFloat32Array([0.0] + Array(OS.get_environment("AW_LENS").split_floats(",")))]
	_build_stage()
	_build_lamps()
	_build_people()
	_build_boat()
	pose(0.0)
	if OS.has_environment("AW_LENS_MAP"):
		survey()


## The ground at a spot of the show's own floor, in the show's own height.
func _ground(x: float, z: float) -> float:
	var w := transform * Vector3(x, 0.0, z)
	var h := float(_map.call("terrain_height", w.x, w.z))
	if _map.has_method("_drawn_height"):
		h = maxf(h, float(_map.call("_drawn_height", w.x, w.z)))
	return h - position.y


# --- the stage ----------------------------------------------------------------------------------

func _build_stage() -> void:
	var b := Body.new()
	var box := Models.fin(CABINET)
	var steel := Models.fin(STEEL)
	# Two stacks each side: subs at the foot, tops over them, set down by people in a hurry.
	var cones: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for side: float in [-1.0, 1.0]:
		for col in 3:
			var x := side * (2.9 + col * 1.32)
			var g := _ground(x, 0.6)
			var tall := 4 if col < 2 else 3
			for row in tall:
				var h := 1.22
				var turn := Basis(Vector3.UP, rng.randf_range(-0.05, 0.05) - side * 0.1)
				var xf := Transform3D(turn, Vector3(x + rng.randf_range(-0.03, 0.03), g + row * h, 0.6))
				b.block(xf, Vector3(0, h * 0.5, 0), Vector3(1.24, h - 0.05, 1.1), box)
				if row < 2:
					cones.append(xf * Transform3D(Basis.from_scale(Vector3(0.5, 0.5, 0.5)), Vector3(0, h * 0.5, 0.56)))
				else:
					for i in 2:
						cones.append(xf * Transform3D(Basis.from_scale(Vector3(0.26, 0.26, 0.3)), Vector3(-0.29 + 0.58 * i, h * 0.32, 0.56)))
					b.block(xf, Vector3(0, h * 0.74, 0.55), Vector3(0.9, 0.3, 0.05), Models.fin(Color("#0b0b0d")))
	# The booth: a scaffold table with a cloth, two decks and a mixer; the lamps' bar over it on two stands.
	var g0 := _ground(0.0, 1.0)
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 0.35, 0.8), Vector3(4.2, 0.7, 2.2), Models.fin(Color("#2a241d")))
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 1.22, 1.45), Vector3(2.5, 1.06, 0.7), Models.fin(BLACK))
	for x: float in [-0.75, 0.0, 0.75]:
		b.block(Transform3D.IDENTITY, Vector3(x, g0 + 1.79, 1.45), Vector3(0.6, 0.09, 0.5), Models.fin(Color("#4a4a52")))
	for x: float in [-6.9, 6.9]:
		var g := _ground(x, 1.2)
		b.tube(Vector3(x, g, 1.2), Vector3(x, g0 + 5.9, 1.2), 0.07, steel)
		for a: float in [-0.8, 0.8]:
			b.tube(Vector3(x, g + 1.3, 1.2), Vector3(x + a, _ground(x + a, 1.2), 1.2), 0.04, steel)
	for y: float in [5.6, 5.95]:
		b.tube(Vector3(-7.1, g0 + y, 1.2), Vector3(7.1, g0 + y, 1.2), 0.06, steel)
	for i in 14:
		b.tube(Vector3(-7.0 + i, g0 + 5.6 + 0.35 * (i % 2), 1.2), Vector3(-6.0 + i, g0 + 5.6 + 0.35 * ((i + 1) % 2), 1.2), 0.03, steel)
	for i in BEAMS:
		b.block(Transform3D(Basis(Vector3.RIGHT, 0.5), _lamp_at(i)), Vector3.ZERO, Vector3(0.34, 0.4, 0.34), Models.fin(BLACK))
	# The generator at the side, its cable to the stacks, two crates.
	var gx := 10.5
	var gg := _ground(gx, 3.0)
	b.block(Transform3D.IDENTITY, Vector3(gx, gg + 0.55, 3.0), Vector3(1.5, 0.9, 0.9), Models.fin(Color("#c8412e")))
	b.block(Transform3D.IDENTITY, Vector3(gx, gg + 0.12, 3.0), Vector3(1.7, 0.2, 1.05), Models.fin(BLACK))
	b.pipe([Vector3(gx, gg + 0.15, 2.4), Vector3(gx - 1.6, _ground(gx - 1.6, 2.2) + 0.06, 2.2), Vector3(6.0, _ground(6.0, 1.4) + 0.06, 1.4)], 0.04, Models.fin(Color("#d98a1f")))
	for i in 3:
		b.block(Transform3D(Basis(Vector3.UP, 0.3 * i), Vector3(gx - 0.4 + 0.75 * i, _ground(gx, 4.4), 4.4 + 0.2 * i)), Vector3(0, 0.2, 0), Vector3(0.6, 0.4, 0.42), Models.fin(Color("#33405a") if i != 1 else Color("#6b2c2c")))
	_add(b.s)
	# The name, over the lamps' bar: lit letters, one tube a pixel.
	var wide := PixelFont.width(NAME)
	var px := 9.6 / wide
	var sign := Body.new()
	PixelFont.each_pixel(NAME, 0, func(x: int, row: int) -> void:
		sign.block(Transform3D.IDENTITY, Vector3((x - wide * 0.5 + 0.5) * px, g0 + 7.8 - row * px * 1.2, 1.2), Vector3(px * 0.9, px * 1.08, 0.1), Models.fin(Color.WHITE)))
	b = Body.new()
	b.block(Transform3D.IDENTITY, Vector3(0, g0 + 7.8 - 3.0 * px * 1.2, 1.1), Vector3(wide * px + 0.7, px * 9.6, 0.08), Models.fin(Color("#08080a")))
	_add(b.s)
	_sign = StandardMaterial3D.new()
	_sign.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add(sign.s).material_override = _sign
	_build_sand()
	# The loudspeakers' cones move with the kick.
	var disc := Body.new()
	var facing := Basis(Vector3.RIGHT, PI / 2.0)
	disc.turned(Transform3D(facing, Vector3.ZERO), [[0.0, 1.0, 1.0], [0.06, 0.96, 0.96], [-0.1, 0.4, 0.4], [-0.02, 0.0, 0.0]], 12, Models.fin(CONE))
	_cones = _multi(_mesh_of(disc.s), Models.material(), cones.size(), false, true)
	for i in cones.size():
		_cones.set_instance_transform(i, cones[i])
		_cones.set_instance_custom_data(i, Color(1, 1, 1, 0))
	set_meta("cones", cones)


## The bank here is trodden sand (the game has grass and a paved path): a sheet over the floor, its edge uneven.
func _build_sand() -> void:
	var s := Models.Shape.new()
	var step := 0.75
	var inside := func(x: float, z: float) -> bool:
		var e := Vector2(x / 17.5, (z - 20.0) / 22.0)
		return pow(absf(e.x), 3.0) + pow(absf(e.y), 3.0) < 1.0 + 0.13 * sin(x * 0.9 + z * 0.35) + 0.1 * sin(z * 0.8 - x * 0.4)
	for i in range(-28, 28):
		for j in range(-4, 64):
			var x := i * step
			var z := j * step
			if not inside.call(x + step * 0.5, z + step * 0.5):
				continue
			var p: Array[Vector3] = []
			for c: Vector2 in [Vector2(x, z), Vector2(x + step, z), Vector2(x + step, z + step), Vector2(x, z + step)]:
				var j2 := c + Vector2(sin(c.y * 3.1 + c.x), cos(c.x * 2.7 - c.y)) * 0.2
				p.append(Vector3(j2.x, _ground(j2.x, j2.y) + SAND, j2.y))
			var tone := 0.5 + 0.5 * sin(x * 2.3 + z * 1.7) * sin(z * 0.9 - x)
			var edge := pow(absf(x / 17.5), 3.0) + pow(absf((z - 20.0) / 22.0), 3.0)
			var f := Models.fin(Color("#5f5140").lerp(Color("#75654c"), tone).lerp(Color("#4c6a3e"), 0.75 * smoothstep(0.6, 1.05, edge)))
			s.tri(p[0], p[1], p[2], f, Vector3.UP)
			s.tri(p[0], p[2], p[3], f, Vector3.UP)
	# The drawn roads are pulled towards the camera (ground.gdshader): so is the sand that covers one.
	var sh := Shader.new()
	sh.code = """shader_type spatial;
void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	POSITION = PROJECTION_MATRIX * view;
	view.z += 1.0;
	vec4 near = PROJECTION_MATRIX * view;  // its depth only: a lens would move the sheet itself
	POSITION.z = near.z / near.w * POSITION.w;
}
void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_add(s).material_override = mat


func _lamp_at(i: int) -> Vector3:
	return Vector3(lerpf(-6.3, 6.3, i / float(BEAMS - 1)), 5.35, 1.35)


func _mesh_of(s: Models.Shape) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = s.pos
	arrays[Mesh.ARRAY_NORMAL] = s.nrm
	arrays[Mesh.ARRAY_COLOR] = s.col
	arrays[Mesh.ARRAY_TEX_UV] = s.uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


func _add(s: Models.Shape) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh_of(s)
	mi.material_override = Models.material()
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mi


func _multi(mesh: Mesh, mat: Material, n: int, colours: bool, custom: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colours
	mm.use_custom_data = custom
	mm.mesh = mesh
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(-300, -60, -300), Vector3(600, 160, 600))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	return mm


# --- light --------------------------------------------------------------------------------------

## Light one can see in the smoke: added to the picture, brightest where the shaft is looked through.
static func _air(soft_round: bool) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
void vertex() {
	%s
}
void fragment() {
	float a = COLOR.a;
	%s
	ALBEDO = COLOR.rgb * a;
}""" % ["MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);" if soft_round else "",
			"a *= pow(clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0), 1.8);" if soft_round else "a *= pow(abs(dot(normalize(NORMAL), VIEW)), 1.6);"]
	var m := ShaderMaterial.new()
	m.shader = sh
	m.render_priority = 1  # after the post quad, as glow.gdshader's lights
	return m


## A shaft along +y, one metre long and one wide at its far end.
static func _shaft(near: float, fade: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 16
	var rings := [[0.0, near, 1.0], [0.12, lerpf(near, 1.0, 0.12), 0.62], [0.45, lerpf(near, 1.0, 0.45), 0.24], [1.0, 1.0, 0.0 if fade else 0.5]]
	for r in rings.size() - 1:
		for i in n:
			for q: Array in [[r, i], [r, i + 1], [r + 1, i + 1], [r, i], [r + 1, i + 1], [r + 1, i]]:
				var a := TAU * int(q[1]) / n
				var ring: Array = rings[q[0]]
				st.set_color(Color(1, 1, 1, ring[2]))
				st.set_normal(Vector3(cos(a), 0, sin(a)))
				st.add_vertex(Vector3(cos(a) * float(ring[1]), ring[0], sin(a) * float(ring[1])))
	return st.commit()


func _no_shadow() -> void:
	(get_child(get_child_count() - 1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_lamps() -> void:
	_shafts = _multi(_shaft(0.1, true), _air(false), BEAMS + 1, true, false)
	_no_shadow()
	_rays = _multi(_shaft(1.0, false), _air(false), LASERS, true, false)
	_no_shadow()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_haze = _multi(quad, _air(true), 12, true, false)
	_no_shadow()
	for i in 4:
		var s := SpotLight3D.new()
		s.spot_range = 48.0
		s.spot_angle = 24.0
		s.spot_attenuation = 0.7
		s.shadow_enabled = i % 3 == 0
		add_child(s)
		_spots.append(s)
	var roof := float(spec.get("roof", 9.0))
	for i in 4:  # up under the girders, down the dance floor
		var o := OmniLight3D.new()
		o.omni_range = 20.0
		o.position = Vector3(-7.0 if i % 2 == 0 else 7.0, roof * 0.62, 7.0 + 14.0 * (i / 2))
		add_child(o)
		_washes.append(o)
	_front = OmniLight3D.new()  # on the stacks and the pier behind them
	_front.omni_range = 17.0
	_front.position = Vector3(0.0, 4.4, 5.5)
	add_child(_front)
	_strobe = OmniLight3D.new()
	_strobe.omni_range = 55.0
	_strobe.position = Vector3(0.0, 6.5, 4.0)
	add_child(_strobe)


static func _dir(from: Vector3, to: Vector3) -> Basis:
	var y := (to - from).normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


## 1 on the beat, falling away before the next.
static func _hit(beats: float, sharp := 3.0) -> float:
	return pow(1.0 - fposmod(beats, 1.0), sharp)


func _pose_lamps(beats: float) -> void:
	var bar := beats / 4.0
	var broken := _in_break(beats)
	var dropped := bar >= float(spec.get("break", 1e6)) + 1.0
	var into := bar - float(spec.get("break", 1e6))  # 0..1 through the break
	var kick := 0.0 if broken else _hit(beats)
	var main := RED
	var level := 0.0 if broken else 0.35 + 0.65 * kick
	for i in BEAMS:
		var from := _lamp_at(i)
		var k := i / float(BEAMS - 1) * 2.0 - 1.0
		var swing := sin(beats * PI / 4.0 + k * (1.4 if dropped else 0.6))
		var to := Vector3(from.x + k * 6.0 + swing * 9.0, (3.0 if i % 2 == 0 else -0.6) + 1.5 * cos(beats * PI / 8.0 + i), 26.0)
		if dropped and int(beats) % 2 == i % 2:
			to.y += 7.0
		_shafts.set_instance_transform(i, Transform3D(_dir(from, to) * Basis.from_scale(Vector3(3.0, 30.0, 3.0)), from))
		_shafts.set_instance_color(i, Color(main, 0.5 * level))
		if i % 2 == 0:
			var s := _spots[i / 2]
			s.position = from
			s.basis = _dir(from, to) * Basis(Vector3.RIGHT, PI / 2.0)
			s.light_color = main
			s.light_energy = 11.0 * level
	# Lasers: a flat fan over the heads from both ends of the bar, still before the break, sweeping after it.
	for i in LASERS:
		var half := LASERS / 2
		var side := -1.0 if i < half else 1.0
		var k := (i % half) / float(half - 1) * 2.0 - 1.0
		var from := Vector3(side * 6.2, 4.6, 1.5)
		var lift := 0.045 + (0.04 * sin(beats * PI / 2.0 + side) if dropped else 0.03 * sin(beats * PI / 4.0))
		var ang := k * (0.62 + (0.2 * sin(beats * PI / 4.0) if dropped else 0.0)) - side * 0.3
		var to := from + Vector3(sin(ang), lift + 0.05 * absf(k), cos(ang)) * 60.0
		_rays.set_instance_transform(i, Transform3D(_dir(from, to) * Basis.from_scale(Vector3(0.028, 60.0, 0.028)), from))
		var on := not broken and (dropped or int(bar) != 2)
		if dropped and int(beats * 2.0) % 4 == 3:
			on = i % 2 == 0
		_rays.set_instance_color(i, Color(GREEN, 0.9 if on else 0.0))
	for i in _washes.size():
		var w := _washes[i]
		w.light_color = main if i < 2 or not dropped else RED
		w.light_energy = 0.0 if broken else (2.2 + 5.0 * (kick if i < 2 else _hit(beats + 0.5)))
	_front.light_color = RED.lerp(WHITE, 0.25)
	_front.light_energy = 0.25 if broken else 2.0 + 2.5 * kick
	# The strobe: the drop's first bar, and the last beat of every fourth bar.
	var flash := (dropped and into < 3.0) or (not broken and int(beats) % 16 == 15)
	var white := 1.0 if flash and fposmod(beats, 1.0) < 0.34 else 0.0  # 2.5 a second: under three is safe for everyone's eyes
	_strobe.light_energy = 7.0 * white
	# The river police's searchlight in the break: across the crowd, once, slowly.
	var look := -1.0
	if broken:
		look = clampf(into, 0.0, 1.0)
	var lamp := _boat[0].position + Vector3(0, 3.4, 0) if not _boat.is_empty() else Vector3(-60, 3, 30)
	_search.position = lamp
	_search.light_energy = 0.0
	_blue.light_energy = 0.0
	_shafts.set_instance_color(BEAMS, Color(0, 0, 0, 0))
	if look >= 0.0:
		var to := Vector3(lerpf(-19.0, -9.0, smoothstep(0.0, 1.0, look)), 1.4, lerpf(8.0, 27.0, smoothstep(0.0, 1.0, look)))
		var basis_to := _dir(lamp, to)
		_search.basis = basis_to * Basis(Vector3.RIGHT, PI / 2.0)
		_search.light_energy = 60.0
		_blue.light_energy = 18.0 if int(beats * 3.0) % 2 == 0 else 0.0
		var long := lamp.distance_to(to) * 1.25
		_shafts.set_instance_transform(BEAMS, Transform3D(basis_to * Basis.from_scale(Vector3(long * 0.045, long, long * 0.045)), lamp))
		_shafts.set_instance_color(BEAMS, Color(Color("#dfeaff"), 2.4))
	# The boat's own lights in the damp air: the lamp, the blue flash, and the flash on the water.
	var blue := int(beats * 3.0) % 2 == 0
	for i in 3:
		var size: Vector3 = [Vector3(9.0, 9.0, 1.0), Vector3(17.0, 12.0, 1.0), Vector3(7.0, 17.0, 1.0)][i]
		_haze.set_instance_transform(9 + i, Transform3D(Basis.from_scale(size), lamp + Vector3(0, [0.0, 0.6, -6.5][i], 0)))
		var c: Color = [Color("#eaf2ff"), Color("#2f63ff"), Color("#2f63ff")][i]
		var a: float = [2.2 if broken else 0.5, 1.7 if blue else 0.15, 0.7 if blue else 0.05][i]
		_haze.set_instance_color(9 + i, Color(c, a if not _boat.is_empty() else 0.0))
	var glow := 0.12 if broken else 0.62 + 0.38 * kick
	_sign.albedo_color = Color(Color("#fff0e0") * glow, 1.0) if white == 0.0 else Color(1, 1, 1)
	for i in 9:
		var z := 3.0 + 3.6 * i
		var c := main.lerp(WHITE, 0.6 * white)
		_haze.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(26.0, 9.0, 1.0)), Vector3(sin(i * 2.1 + beats * 0.05) * 5.0, 3.2 + 0.6 * sin(i * 1.3), z)))
		_haze.set_instance_color(i, Color(c, (0.012 if broken else 0.03 + 0.045 * kick) + 0.10 * white))


func _in_break(beats: float) -> bool:
	var bar := beats / 4.0
	var at := float(spec.get("break", 1e6))
	return bar >= at and bar < at + 1.0


# --- people -------------------------------------------------------------------------------------

static func dancer(move: int, k: int) -> Models.Shape:
	var b := Body.new()
	var u := float(k) / STEPS * 2.0  # beats, 0..2
	var down := _hit(u, 1.6)  # the body falls on the beat and comes up after it
	var side := 1.0 if u < 1.0 else -1.0
	var half := sin(PI * u)  # + in the first beat, - in the second
	var hips := Vector3(half * 0.05, 0.975 - 0.075 * down, 0)
	var turn := Vector3(0, half * 0.22, 0)
	var lean := -6.0 - 7.0 * down
	var nod := -16.0 * down
	var feet := [Vector3(0.15, 0.105, 0.03), Vector3(-0.15, 0.105, 0.03)]
	var pitch := [0.0, 0.0]
	var hands := [Vector3(0.3, 1.12, -0.24), Vector3(-0.3, 1.12, -0.24)]
	var long := true
	var phone := false
	var up := maxf(half, 0.0)
	var other := maxf(-half, 0.0)
	match move:
		Move.STOMP:
			feet = [Vector3(0.15, 0.105 + 0.24 * up, 0.03 - 0.17 * up), Vector3(-0.15, 0.105 + 0.24 * other, 0.03 - 0.17 * other)]
			hands = [Vector3(0.31, 1.14 + 0.16 * other, -0.26 - 0.16 * other), Vector3(-0.31, 1.14 + 0.16 * up, -0.26 - 0.16 * up)]
		Move.KICK:
			long = false
			feet = [Vector3(0.12, 0.105 + 0.2 * up, 0.0 - 0.42 * up), Vector3(-0.12, 0.105 + 0.2 * other, 0.0 - 0.42 * other)]
			pitch = [-0.5 * up, -0.5 * other]
			hands = [Vector3(0.36 - 0.24 * up, 1.0 + 0.1 * up, -0.2 - 0.2 * up), Vector3(-0.36 + 0.24 * other, 1.0 + 0.1 * other, -0.2 - 0.2 * other)]
			lean = -2.0 - 6.0 * down
			turn.y = half * 0.4
		Move.NOD:
			hips.y = 0.975 - 0.035 * down
			lean = -3.0 - 3.0 * down
			nod = -26.0 * down
			turn.y = half * 0.08
			hands = [Vector3(0.21, 0.96, -0.1), Vector3(-0.21, 0.96, -0.1)]
		Move.FIST:
			long = false
			feet[0] = Vector3(0.15, 0.105 + 0.1 * up, 0.03)
			feet[1] = Vector3(-0.15, 0.105 + 0.1 * other, 0.03)
			hands[0] = Vector3(0.3, 1.94 - 0.24 * (1.0 - down), -0.3 - 0.16 * down)
			lean = -4.0 - 4.0 * down
		Move.SWAY:
			hips.x = half * 0.11
			turn = Vector3(0, half * 0.5, half * 0.1)
			hands = [Vector3(0.34 + 0.08 * half, 1.35 + 0.16 * half, -0.26), Vector3(-0.34 + 0.08 * half, 1.35 - 0.16 * half, -0.26)]
			nod = -8.0 * down
		Move.UP:
			long = false
			hips.y = 0.975 + 0.06 * absf(sin(PI * u)) - 0.05 * down
			feet = [Vector3(0.13, 0.105 + 0.1 * absf(sin(PI * u)), 0.02), Vector3(-0.13, 0.105 + 0.1 * absf(sin(PI * u)), 0.02)]
			pitch = [0.5 * absf(sin(PI * u)), 0.5 * absf(sin(PI * u))]
			hands = [Vector3(0.33, 1.98 - 0.1 * down, -0.12), Vector3(-0.36, 1.93 - 0.1 * down, -0.12)]
			lean = 2.0
			nod = 8.0
		Move.PHONE:
			hips.y = 0.975 - 0.02 * down
			lean = -2.0
			nod = 4.0
			turn.y = 0.0
			hands = [Vector3(0.12, 1.86, -0.34), Vector3(-0.25, 1.05, -0.2)]
			phone = true
		Move.STILL:
			hips = Vector3(0, 0.975, 0)
			turn = Vector3.ZERO
			lean = 0.0
			nod = 0.0
			hands = [Vector3(0.27, 0.84, -0.03), Vector3(-0.27, 0.84, -0.03)]
		Move.DJ:
			hips.y = 0.975 - 0.05 * down
			lean = -12.0 - 3.0 * down
			nod = -22.0 * down
			hands = [Vector3(0.5, 1.12, -0.4), Vector3(-0.1, 1.13 + 0.02 * half, -0.44)]
			if k >= STEPS / 2:
				hands[0] = Vector3(0.18, 1.66, -0.04)  # a hand at the headphones
	var black := Models.fin(BLACK)
	var cloth := Models.fin(Color.WHITE, Models.PAINT)
	var skin := Models.fin(RiderModels.SKIN)
	var pelvis := Transform3D(Basis.from_euler(turn * -0.4), hips)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var hip := pelvis * Vector3(s * 0.09, -0.02, 0)
		var knee := RiderModels._joint(hip, feet[i], RiderModels.THIGH, RiderModels.SHIN, Vector3(s * 0.25, 0, -1))
		RiderModels._leg(b, hip, knee, feet[i], black, black, 1.12)
		RiderModels._shoe(b, feet[i], pitch[i], Models.fin(Color("#0e0e10") if i == 0 else Color("#101013")))
	RiderModels._pelvis(b, pelvis, black)
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), hips)
	b.prism(chest, RiderModels._trunk(0.52, 1.05, -0.08), cloth, 0.3)
	var neck := Transform3D(Basis.from_euler(turn * 0.3) * Basis(Vector3.RIGHT, deg_to_rad(lean * 0.3 + nod)), chest * Vector3(0, 0.52, 0))
	var top := RiderModels.skull(neck)
	RiderModels._head(b, neck, skin)
	RiderModels._hair(b, top, Models.fin(Color("#1b1512"), Models.FIXED, Models.NOT_LOOK + Models.LOOK_FAIR))
	RiderModels._hair(b, top, Models.fin(Color("#c9a56a"), Models.FIXED, Models.LOOK + Models.LOOK_FAIR))
	RiderModels._cap(b, top, Models.fin(BLACK, Models.FIXED, Models.LOOK + Models.LOOK_CAP))
	RiderModels._pony(b, top, Models.fin(Color("#1b1512"), Models.FIXED, Models.LOOK + Models.LOOK_LONG_HAIR), half)
	RiderModels._shades(b, top, Models.fin(Color("#060607"), Models.FIXED, Models.LOOK + Models.LOOK_COAT))
	b.prism(chest, [[0.02, 0.0, 0.0], [0.02, 0.19, 0.17, -0.02], [0.13, 0.185, 0.165, -0.02], [0.13, 0.0, 0.0]], Models.fin(Color("#0c0c0e"), Models.FIXED, Models.LOOK + Models.LOOK_BAG))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var sh := chest * Vector3(s * 0.24, 0.42, 0.0)
		var high: bool = hands[i].y > 1.5
		var el := RiderModels._joint(sh, hands[i], RiderModels.UPPER, RiderModels.FORE, Vector3(s * (0.7 if high else 0.22), -0.6 if not high else 0.0, 0.3 if not high else -0.5))
		RiderModels._arm(b, sh, el, hands[i], cloth, 0.98 if long else 0.5, skin, skin)
	if phone:
		b.block(Transform3D.IDENTITY, hands[0] + Vector3(-0.02, 0.12, -0.02), Vector3(0.09, 0.17, 0.02), black)
		b.block(Transform3D.IDENTITY, hands[0] + Vector3(-0.02, 0.12, 0.0), Vector3(0.08, 0.15, 0.012), Models.fin(Color("#cfe0ff"), Models.LIT_SIGN))
	return b.s


func _build_people() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260828
	var n := int(spec.get("crowd", 170))
	var wide := float(spec.get("wide", 11.0))
	var deep := float(spec.get("deep", 26.0))
	var taken: Array[Vector2] = []
	var tries := 0
	while _people.size() < n and tries < 20000:
		tries += 1
		# Thick at the loudspeakers, loose at the back.
		var far := pow(rng.randf(), 1.35)
		var p := Vector2(rng.randf_range(-1.0, 1.0) * wide * (0.75 + 0.25 * far), 4.0 + far * deep)
		var gap := lerpf(0.62, 0.9, far)
		var free := true
		for q in taken:
			if q.distance_to(p) < gap:
				free = false
				break
		if not free:
			continue
		taken.append(p)
		var look := 0
		if rng.randf() < 0.22:
			look |= 1 << Models.LOOK_CAP
		elif rng.randf() < 0.45:
			look |= 1 << Models.LOOK_LONG_HAIR
		if rng.randf() < 0.18:
			look |= 1 << Models.LOOK_FAIR
		if rng.randf() < 0.3:
			look |= 1 << Models.LOOK_COAT  # dark glasses, at night
		if rng.randf() < 0.3:
			look |= 1 << Models.LOOK_BAG  # a belt bag
		var move := SHARE[rng.randi() % SHARE.size()]
		if move == Move.NOD and p.y > 22.0:
			move = Move.STOMP  # the nearest ones to the camera dance
		if rng.randf() < 0.05:
			move = Move.PHONE
		_people.append({"p": Vector3(p.x, _ground(p.x, p.y) + SAND + 0.06, p.y), "yaw": atan2(p.x, p.y) + rng.randf_range(-0.45, 0.45),
				"move": move, "off": (rng.randi() % 2) * STEPS / 2 + (rng.randi() % 3 - 1), "look": look, "s": rng.randf_range(0.93, 1.07),
				"paint": Color(CLOTHS[rng.randi() % CLOTHS.size()]), "late": rng.randf()})
	_people.append({"p": Vector3(0.1, _ground(0.0, 1.0) + 0.7, 0.72), "yaw": PI, "move": Move.DJ, "off": 0, "look": 1 << Models.LOOK_CAP, "s": 1.04, "paint": Color(CLOTHS[0]), "late": 0.0})
	for m in MOVES:
		for k in STEPS:
			_pools.append(_multi(_mesh_of(dancer(m, k)), Models.material(), 0, false, true))
	_counts.resize(_pools.size())


func _pose_people(beats: float) -> void:
	var bar := beats / 4.0
	var broken := _in_break(beats)
	var at := float(spec.get("break", 1e6))
	var dropped := bar >= at + 1.0
	var rows: Array[Array] = []
	rows.resize(_pools.size())
	for p: Dictionary in _people:
		var move: int = p["move"]
		if broken and move != Move.PHONE:
			move = Move.STILL  # nobody moves while the searchlight passes
		elif dropped and move != Move.DJ and move != Move.PHONE and bar < at + 3.0 and float(p["late"]) < 0.62:
			move = Move.UP
		var step := posmod(int(floor(beats / 2.0 * STEPS + 0.001)) + int(p["off"]), STEPS)
		var id := move * STEPS + (0 if move == Move.STILL else step)
		if rows[id] == null:
			rows[id] = []
		var o: Vector3 = p["p"]
		var yaw: float = p["yaw"]
		if broken and move == Move.STILL and not _boat.is_empty() and p["move"] != Move.DJ:
			var to := _boat[0].position - o
			yaw = lerp_angle(yaw, atan2(-to.x, -to.z), smoothstep(0.0, 0.22, bar - at - 0.12 * float(p["late"])))
		rows[id].append([Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * float(p["s"])), o), p])
	for id in _pools.size():
		var row: Array = rows[id] if rows[id] != null else []
		var mm := _pools[id]
		if mm.instance_count < row.size():
			mm.instance_count = row.size()
		mm.visible_instance_count = row.size()
		for i in row.size():
			var p: Dictionary = row[i][1]
			var c: Color = p["paint"]
			mm.set_instance_transform(i, row[i][0])
			mm.set_instance_custom_data(i, Color(c.r, c.g, c.b, 16.0 * int(p["look"]) + 2.0))


# --- the river ----------------------------------------------------------------------------------

func _build_boat() -> void:
	_search = SpotLight3D.new()
	_search.spot_range = 130.0
	_search.spot_angle = 3.6
	_search.spot_attenuation = 0.4
	_search.light_color = Color("#dfeaff")
	add_child(_search)
	_blue = OmniLight3D.new()  # the boat's blue lamp on whoever stands at the water's side
	_blue.omni_range = 34.0
	_blue.light_color = Color("#2f63ff")
	_blue.position = Vector3(-22.0, 4.5, 14.0)
	add_child(_blue)
	if not spec.has("boat"):
		return
	for id in ["police_boat_a", "police_boat_b"]:
		var mi := MeshInstance3D.new()
		mi.mesh = River.mesh(id)
		mi.material_override = Models.material()
		add_child(mi)
		_boat.append(mi)


func _pose_boat(beats: float) -> void:
	if _boat.is_empty():
		return
	var w: Array = spec["boat"]
	var u := beats / (float(spec.get("bars", 8)) * 4.0)
	var a := Vector2(w[0], w[1])
	var b := Vector2(w[2], w[3])
	var p := a.lerp(b, u)
	var at := transform.affine_inverse() * Vector3(p.x, float(_map.call("terrain_height", p.x, p.y)), p.y)
	var to := transform.basis.inverse() * Vector3(b.x - a.x, 0.0, b.y - a.y)
	for i in 2:
		_boat[i].transform = Transform3D(Basis(Vector3.UP, atan2(-to.x, -to.z)) * Basis.from_scale(Vector3.ONE * 1.6), at)
		_boat[i].visible = (int(beats * 2.0) % 2 == 0) == (i == 0)


# --- the clock ----------------------------------------------------------------------------------

func pose(t: float) -> void:
	_t = t
	var beats := t / beat + 0.001
	_pose_boat(beats)
	_pose_lamps(beats)
	_pose_people(beats)
	var push := 0.0 if _in_break(beats) else _hit(beats, 2.0) * 0.12
	var cones: Array[Transform3D] = get_meta("cones")
	for i in cones.size():
		_cones.set_instance_transform(i, cones[i].translated_local(Vector3(0, 0, push)))


## The city beyond the loaded streets is plain dark shapes: seen through a lens at night they get lit rooms.
func _light_far() -> void:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded;
varying vec3 at;
varying vec3 wall;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wall = COLOR.rgb;
}
void fragment() {
	vec3 n = normalize(cross(dFdx(at), dFdy(at)));  // the far shapes carry no normals
	vec2 g = vec2((abs(n.x) > abs(n.z) ? at.z : at.x) / 3.4, at.y / 3.8);
	vec2 f = abs(fract(g) - 0.5);
	float on = step(0.72, hash(floor(g) + 9.1)) * step(f.x, 0.36) * step(f.y, 0.3);
	ALBEDO = wall * vec3(0.05, 0.055, 0.09) + vec3(1.0, 0.76, 0.46) * mix(0.25, 0.5, hash(floor(g) * 0.37)) * on
			* step(abs(n.y), 0.4) * step(8.0, at.y);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var n := 0
	for g: Node in _map.find_children("p_*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).material_override = mat
		n += 1
	print("rave: far shapes lit: ", n)
	# The far sectors the picture lives from (the Palace's) stand in full.
	for key: String in spec.get("far", []):
		var full := load("res://map/sectors/%s.scn" % key) as PackedScene
		if full == null:
			push_warning("rave: no sector " + key)
			continue
		_map.add_child(full.instantiate())
		for g: Node in _map.find_children(key.replace("s_", "p_"), "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).visible = false


func _process(_dt: float) -> void:
	if not _far:
		_far = true
		_light_far()
	# No sky full of stars: Warsaw has none (F, 2026-12-23).
	if _sky == null:
		for n: Node in get_viewport().find_children("*", "MeshInstance3D", true, false):
			var m := (n as MeshInstance3D).material_override as ShaderMaterial
			if m != null and m.shader != null and m.shader.resource_path.ends_with("/post.gdshader"):
				_sky = m
				break
	if _sky != null:
		_sky.set_shader_parameter(&"stars", 0.0)
	var cam := get_viewport().get_camera_3d()
	if cam == null or _lenses.is_empty():
		return
	var bar := _t / (beat * 4.0) + 0.001
	var l := _lenses[0]
	var until := float(spec.get("bars", 8))
	for i in _lenses.size():
		if bar >= _lenses[i][0]:
			l = _lenses[i]
			until = _lenses[i + 1][0] if i + 1 < _lenses.size() else float(spec.get("bars", 8))
	var u := clampf((bar - l[0]) / maxf(until - l[0], 0.01), 0.0, 1.0)
	var yaw := deg_to_rad(l[4])
	var look := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(l[5]))
	var o := Vector3(l[1], l[2], l[3]) - Basis(Vector3.UP, yaw).z * (l[7] if l.size() > 7 else 0.0) * u
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = l[6]
	cam.near = 0.3
	cam.far = 4000.0
	cam.global_transform = transform * Transform3D(look, o)


## The heights of the floor round the booth, for choosing the spot (AW_LENS_MAP=1).
func survey() -> void:
	for z in range(-4, 72, 6):
		var row := "z %3d:" % z
		for x in range(-36, 37, 6):
			row += " %6.2f" % (_ground(x, z) + position.y)
		print(row)
