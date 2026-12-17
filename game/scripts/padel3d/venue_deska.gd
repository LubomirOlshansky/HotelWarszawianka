extends "res://scripts/padel3d/venue.gd"
## WTS DESKA: an affectionate parody of a tennis and padel club on the Vistula in Warsaw, at golden
## hour, at ground level. Left (-x) the two-storey club house with its terrace and stand, right (+x)
## a stand, hedges, a neighbouring padel court, clay courts and the grey tennis hall. Far end (-z):
## paved walk, hedge, lawn with deckchairs, a row of tall poplars (their shadows fall over the
## court) and Warsaw's skyline over the dark escarpment. Near end (+z): lawn, flood embankment,
## the river and the far bank with the stadium and the bridge.
## Cost: about 7 draw calls (ground, water, solid mesh, far mesh, glass, sign, deckchair cloth). Everything
## repeated (people, trees, chairs) is merged into the two meshes with vertex colours instead of
## MultiMesh, because per-part colours (skin, shirt, trousers) do not fit a per-instance colour.

const SKIN: Array[Color] = [Color("#f1c9a5"), Color("#e2ac86"), Color("#c98a62"), Color("#9a6040"), Color("#6b4128"), Color("#f6d7bc")]
const TOPS: Array[Color] = [Color("#b8b09c"), Color("#9a8f7a"), Color("#2f6f8f"), Color("#d4573b"), Color("#e4b43c"), Color("#36363e"), Color("#7aa66a"), Color("#c46d9a"), Color("#3c4f8a"), Color("#8a2f3a"), Color("#4a8f86"), Color("#8fa0b0")]
const PANTS: Array[Color] = [Color("#26283a"), Color("#3a3d46"), Color("#c9b997"), Color("#1d1f24"), Color("#4a5a74"), Color("#e8e4da"), Color("#59463a")]
const HAIR: Array[Color] = [Color("#1c1612"), Color("#3a281c"), Color("#6a4a2a"), Color("#c9a35c"), Color("#8a8a86"), Color("#a8481f")]
const CUSHION: Array[Color] = [Color("#3f8a86"), Color("#b4502f"), Color("#d49a3a"), Color("#2f4a6a"), Color("#8a3a3a"), Color("#6a8a5a")]
const Crowd := preload("res://scripts/padel3d/crowd.gd")
const Foliage := preload("res://scripts/padel3d/foliage.gd")
const STEEL := Color("#16212b")
const WOOD_DARK := Color("#4a3426")
const WOOD_TOP := Color("#9a7550")
const LEAF: Array[Color] = [Color("#3e5a22"), Color("#4c6a26"), Color("#5f7a2a"), Color("#7f8c2e"), Color("#36501f")]

const GROUND_CODE := """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float sdbox(vec2 p, vec2 c, vec2 h) { vec2 d = abs(p - c) - h; return max(d.x, d.y); }
float band(float d, float w) { return 1.0 - smoothstep(w, w + 0.025, abs(d)); }
float tennis(vec2 q) {
	vec2 a = abs(q);
	float m = band(a.y - 11.885, 0.035) * step(a.x, 5.52);
	m = max(m, band(a.x - 5.485, 0.035) * step(a.y, 11.92));
	m = max(m, band(a.x - 4.115, 0.035) * step(a.y, 11.92));
	m = max(m, band(a.y - 6.4, 0.035) * step(a.x, 4.15));
	m = max(m, band(a.x, 0.035) * step(a.y, 6.43));
	return m;
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (wp.z > 33.5) discard;
	vec2 p = wp.xz;
	float dist = length(wp - CAMERA_POSITION_WORLD);
	vec3 n1 = texture(noise, p * 0.04).rgb;
	vec3 n2 = texture(noise, p * 0.37).rgb;
	vec3 n3 = texture(noise, p * 1.9).rgb;
	vec3 col = mix(vec3(0.04, 0.07, 0.012), vec3(0.09, 0.14, 0.025), n1.g) * (0.7 + 0.6 * n3.r) * (0.86 + 0.14 * sin(p.y * 2.2) * sin(p.x * 0.35 + 1.0));
	col = mix(col, vec3(0.15, 0.12, 0.035), smoothstep(0.62, 0.9, n1.r) * 0.2);
	float path = (1.0 - smoothstep(0.5, 0.6, abs(p.y + 20.4))) * (1.0 - smoothstep(30.0, 32.0, abs(p.x)));
	col = mix(col, vec3(0.36, 0.28, 0.19) * (0.85 + 0.3 * n3.g), path);
	float paved = 1.0 - smoothstep(-0.05, 0.05, sdbox(p, vec2(1.0, 0.0), vec2(25.0, 13.6)));
	vec2 slab = vec2(2.4, 1.6);
	vec2 q = p / slab;
	float row = floor(q.y);
	q.x += 0.5 * mod(row, 2.0);
	vec2 id = vec2(floor(q.x), row);
	vec2 f = fract(q) * slab;
	float e = min(min(f.x, slab.x - f.x), min(f.y, slab.y - f.y));
	float joint = 1.0 - smoothstep(0.007, 0.011 + 1.4 * fwidth(e), e);
	joint *= 1.0 - 0.6 * smoothstep(25.0, 60.0, dist);
	float h = hash(id);
	vec3 pave = mix(vec3(0.55, 0.47, 0.37), vec3(0.65, 0.56, 0.44), h);
	pave *= 0.84 + 0.28 * n1.g + 0.14 * (n2.r - 0.5);
	pave *= 1.0 - 0.2 * smoothstep(0.55, 0.8, n2.g);
	pave *= 1.0 - 0.1 * (1.0 - smoothstep(0.0, 0.14, e));
	pave *= 0.95 + 0.1 * n3.b;
	pave = mix(pave, vec3(0.13, 0.12, 0.11), joint);
	col = mix(col, pave, paved);
	float aa = 0.02;
	float in2 = 1.0 - smoothstep(-0.02, 0.02, sdbox(p, vec2(19.0, 0.0), vec2(5.0, 10.0)));
	vec2 c2 = p - vec2(19.0, 0.0);
	vec3 blue = vec3(0.012, 0.075, 0.2) * (0.88 + 0.24 * n3.r);
	float l2 = band(sdbox(p, vec2(19.0, 0.0), vec2(4.97, 9.97)), 0.03);
	l2 = max(l2, band(abs(c2.y) - 6.95, 0.03) * step(abs(c2.x), 5.0));
	l2 = max(l2, band(c2.x, 0.03) * step(abs(c2.y), 6.95));
	blue = mix(blue, vec3(0.8), l2);
	col = mix(col, blue, in2);
	float clay = 1.0 - smoothstep(-0.05, 0.05, sdbox(p, vec2(39.5, 0.0), vec2(14.0, 15.5)));
	vec3 cl = vec3(0.34, 0.11, 0.05) * (0.82 + 0.3 * n1.g + 0.18 * n3.g) ;
	cl *= 1.0 + 0.1 * sin(p.x * 3.0 + n2.r * 4.0);
	float tl = max(tennis(p - vec2(32.5, 0.0)), tennis(p - vec2(46.5, 0.0)));
	cl = mix(cl, vec3(0.75, 0.73, 0.68), tl);
	col = mix(col, cl, clay);
	col = mix(col, vec3(0.5, 0.26, 0.11), smoothstep(40.0, 260.0, dist) * 0.3);
	ALBEDO = col;
	ROUGHNESS = 0.95;
}
"""

const WATER_CODE := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 horizon : source_color = vec3(0.93, 0.74, 0.46);
uniform vec3 deep : source_color = vec3(0.05, 0.15, 0.27);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// Seen this low the river is mostly sky: pale gold far off, slate blue nearer, with long thin
	// ripples that shrink with distance so they never read as slabs.
	float away = clamp((wp.z - 33.5) / 285.0, 0.0, 1.0);
	float fade = 1.0 - smoothstep(0.1, 0.7, away);
	float w1 = texture(noise, vec2(wp.x * 0.012 + TIME * 0.003, wp.z * 0.09)).g;
	float w2 = texture(noise, vec2(wp.x * 0.05 - TIME * 0.006, wp.z * 0.5)).r;
	float rip = mix(0.5, w1 * 0.55 + w2 * 0.45, 0.3 + 0.7 * fade);
	vec3 c = mix(vec3(0.2, 0.22, 0.27), horizon * 0.8, smoothstep(0.0, 0.55, away) * 0.8 + 0.12 + (rip - 0.5) * 0.7);
	c = mix(c, vec3(0.1, 0.12, 0.08), smoothstep(0.86, 1.0, away) * 0.75);
	c += vec3(1.0, 0.8, 0.5) * smoothstep(0.62, 0.8, rip) * 0.5 * fade;
	ALBEDO = c;
}
"""

var _r := RandomNumberGenerator.new()
var _solid: MeshKit
var _far: MeshKit
var _glass: MeshKit
var _glass2: MeshKit
var _fol: Foliage
var _fol_far: Foliage
var _crowd: Crowd
var _cloth: Array[Transform3D] = []


func style() -> Dictionary:
	return {"turf": Color("#1f6088"), "sign_text": "WTS DESKA"}


func dress() -> void:
	_r.seed = 8731
	_solid = MeshKit.new()
	_far = MeshKit.new()
	_glass = MeshKit.new()
	_glass2 = MeshKit.new()
	_fol = Foliage.new(_r)
	_fol_far = Foliage.new(_r)
	_crowd = Crowd.new()
	_crowd.tops = [Color("#2f5f7f"), Color("#a8432f"), Color("#c0912f"), Color("#5e7f55"), Color("#93506f"), Color("#34467a"), Color("#742831"), Color("#3d726b"), Color("#7f8b98"), Color("#8a7a5a"), Color("#b0653a"), Color("#4a4a58")]
	add_child(_crowd)
	_ground()
	_building()
	_bleachers(-1.0)
	_bleachers(1.0)
	_right_side()
	_far_end()
	_near_end()
	_floodlights()
	_string_lights()
	_horizon()
	_crowd.finish()
	add_child(_solid.done(true, 0.85))
	add_child(_fol.done(true))
	add_child(_fol_far.done(false))
	add_child(_far.done(false, 1.0))
	var g := _glass.done(false)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.7, 0.9, 0.95, 0.2)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	gm.roughness = 0.1
	g.material_override = gm
	add_child(g)
	var g2 := _glass2.done(false)
	var gm2 := gm.duplicate() as StandardMaterial3D
	gm2.albedo_color = Color(0.75, 0.92, 0.95, 0.06)
	g2.material_override = gm2
	add_child(g2)
	_cloth_multimesh()
	print("deska triangles: solid ", _solid.triangles(), " far ", _far.triangles(), " glass ", _glass.triangles(), " foliage ", _fol.triangles(), "+", _fol_far.triangles(), " people ", _crowd.count())


# ---------------------------------------------------------------- helpers

func _hz(hex: String, glow := 0.35) -> Color:
	return MeshKit.paint(Color(hex), glow)


func _jit(c: Color, amount := 0.08) -> Color:
	var f := 1.0 + _r.randf_range(-amount, amount)
	return Color(c.r * f, c.g * f, c.b * f, c.a)


func _at(k: MeshKit, pos: Vector3, yaw := 0.0) -> void:
	k.place = Transform3D(Basis(Vector3.UP, yaw), pos)


func _home(k: MeshKit) -> void:
	k.place = Transform3D.IDENTITY


## A quad whose winding is fixed so that its front looks along `out`.
func _quado(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, col: Color) -> void:
	var n := (c - a).cross(b - a)
	if n.dot(out) < 0.0:
		k.quad(a, d, c, b, col)
	else:
		k.quad(a, b, c, d, col)


func _hedge(k: MeshKit, a: Vector3, b: Vector3, h: float, col: Color) -> void:
	var lo := a.min(b)
	var hi := b.max(a)
	k.box(Vector3(lo.x + 0.1, 0.0, lo.z + 0.1), Vector3(hi.x - 0.1, h * 0.8, hi.z - 0.1), Color("#1b2c14"))
	var len := maxf(hi.x - lo.x, hi.z - lo.z)
	var n := int(len / 1.6) + 1
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		var c0 := lo.lerp(hi, t0)
		var c1 := lo.lerp(hi, t1)
		var mid := (c0 + c1) * 0.5
		var half := ((c1 - c0).abs() + Vector3(0.5, 0, 0.5)) * 0.5
		_fol.crown(Vector3(mid.x, h * 0.5, mid.z), Vector3(half.x, h * 0.5, half.z), int(8.0 + 30.0 * h), _jit(col, 0.1), 0.4)


## A leafy bush with optional flower dots on its sunny side.
func _bush(k: MeshKit, at: Vector3, r: float, leaf: Color, flower: Color, flowers: int) -> void:
	_fol.crown(at + Vector3(0, r * 0.7, 0), Vector3(r, r * 0.7, r), 16, leaf, r * 0.8)
	if flowers > 0:
		_fol.crown(at + Vector3(0, r * 0.95, 0), Vector3(r * 0.85, r * 0.4, r * 0.85), flowers * 2, flower, r * 0.45)


func _grass_tuft(k: MeshKit, at: Vector3, h: float, col: Color) -> void:
	for i in 7:
		var a := _r.randf() * TAU
		var lean := Vector3(cos(a), 0.0, sin(a)) * h * _r.randf_range(0.25, 0.5)
		k.tube(at, at + Vector3(0, h * _r.randf_range(0.8, 1.1), 0) + lean, 0.025, 0.004, 3, _jit(col, 0.1), false)


func _planter(k: MeshKit, at: Vector3, size: Vector2, kind: int) -> void:
	k.box(Vector3(at.x - size.x * 0.5, 0, at.z - size.y * 0.5), Vector3(at.x + size.x * 0.5, 0.55, at.z + size.y * 0.5), Color("#b9ab98"), Color("#5a4332"))
	if quality == 0:
		return
	var n := maxi(1, int(maxf(size.x, size.y) / 0.9))
	for i in n:
		var t := (i + 0.5) / n - 0.5
		var p := at + Vector3(t * size.x * 0.8, 0.55, t * size.y * 0.8)
		match kind:
			0: _bush(k, p, 0.42, Color("#3f6330"), Color("#8fa6e8"), 5)
			1: _bush(k, p, 0.4, Color("#46682e"), Color("#e07fb0"), 5)
			_: _grass_tuft(k, p, 0.8, Color("#c9a860"))


# ---------------------------------------------------------------- people




# ---------------------------------------------------------------- ground and water

func _ground() -> void:
	var noise := Court.grain()
	var gm := ShaderMaterial.new()
	gm.shader = Shader.new()
	gm.shader.code = GROUND_CODE
	gm.set_shader_parameter("noise", noise)
	var plane := PlaneMesh.new()
	plane.size = Vector2(900.0, 900.0)
	var n := MeshInstance3D.new()
	n.mesh = plane
	n.position = Vector3(0, -0.02, 0)
	n.material_override = gm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	var wm := ShaderMaterial.new()
	wm.shader = Shader.new()
	wm.shader.code = WATER_CODE
	wm.set_shader_parameter("noise", noise)
	var wp := PlaneMesh.new()
	wp.size = Vector2(900.0, 285.0)
	var w := MeshInstance3D.new()
	w.mesh = wp
	w.position = Vector3(0, -0.5, 33.5 + 142.5)
	w.material_override = wm
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(w)


# ---------------------------------------------------------------- club house (left)

func _building() -> void:
	var k := _solid
	var z0 := -11.5
	var z1 := 9.5
	var xf := -14.0
	# terrace deck: boards of slightly different brown
	k.box(Vector3(xf, 0, z0), Vector3(-10.6, 0.28, z1), Color("#7d5c3d"))
	var bz := z0
	while bz < z1 - 0.1:
		var c := _jit(Color("#a07c52"), 0.09)
		k.quad(Vector3(xf, 0.282, bz + 0.12), Vector3(-10.6, 0.282, bz + 0.12), Vector3(-10.6, 0.282, bz), Vector3(xf, 0.282, bz), c)
		bz += 0.14
	# ground floor: dark wood cladding, slat by slat
	k.box(Vector3(-21.0, 0, z0), Vector3(xf, 3.55, z1), Color("#150d08"))
	var sz := z0
	var si := 0
	while sz < z1 - 0.05:
		si += 1
		var tones: Array[Color] = [Color("#5a3b26"), Color("#7a5232"), Color("#46301f"), Color("#6a4630")]
		var c := _jit(tones[si % 4], 0.1)
		k.quad(Vector3(xf + 0.01, 3.55, sz), Vector3(xf + 0.01, 3.55, sz + 0.24), Vector3(xf + 0.01, 0.28, sz + 0.24), Vector3(xf + 0.01, 0.28, sz), c)
		sz += 0.3
	# upper floor: warm white render
	k.box(Vector3(-21.0, 3.55, z0), Vector3(xf, 7.2, z1), Color("#ecd9b0"))
	k.box(Vector3(-21.0, 7.2, z0), Vector3(xf + 0.15, 7.55, z1), Color("#d3c5aa"))
	k.box(Vector3(-21.0, 3.55, z0), Vector3(xf + 0.07, 4.1, z1), Color("#b49d78"))
	k.box(Vector3(-21.0, 4.1, z0), Vector3(xf + 0.09, 4.16, z1), Color("#d9c9a8"))
	k.box(Vector3(-17.0, 7.55, -9.0), Vector3(-15.0, 8.6, -6.5), Color("#cfc2a8"))
	k.box(Vector3(-19.0, 7.55, 2.0), Vector3(-17.2, 8.0, 4.4), Color("#9aa2a8"))
	# glowing windows, ground floor
	var warm := Color("#ffb560")
	for zc: float in [-8.4, -3.6, 1.2, 6.0]:
		k.box(Vector3(xf - 0.03, 0.55, zc - 1.6), Vector3(xf + 0.05, 3.0, zc + 1.6), MeshKit.paint(Color("#e08a3a"), 0.42))
		k.box(Vector3(xf - 0.05, 2.7, zc - 1.6), Vector3(xf + 0.06, 3.0, zc + 1.6), MeshKit.paint(Color("#b4642a"), 0.35))
		for m in 3:
			var mz := zc - 1.6 + 1.6 * m
			k.box(Vector3(xf - 0.06, 0.5, mz - 0.04), Vector3(xf + 0.06, 3.05, mz + 0.04), STEEL)
		k.box(Vector3(xf - 0.06, 0.5, zc - 1.65), Vector3(xf + 0.06, 0.6, zc + 1.65), STEEL)
		k.box(Vector3(xf - 0.06, 2.95, zc - 1.65), Vector3(xf + 0.06, 3.05, zc + 1.65), STEEL)
		for pz: float in [-0.9, 0.9]:
			k.blob(Vector3(xf + 0.5, 2.3, zc + pz), Vector3(0.2, 0.13, 0.2), 2, 6, MeshKit.paint(Color("#fff0c8"), 1.0), 0.0, 3)
	# glowing windows, upper floor
	for zc: float in [-9.6, -7.0, -4.6, 6.2, 8.4]:
		k.box(Vector3(xf - 0.02, 4.4, zc - 0.8), Vector3(xf + 0.04, 6.5, zc + 0.8), MeshKit.paint(Color("#e08a3a"), 0.42))
		k.box(Vector3(xf - 0.07, 4.3, zc - 0.98), Vector3(xf + 0.07, 4.42, zc + 0.98), Color("#8a7a62"))
		k.box(Vector3(xf - 0.05, 5.4, zc - 0.03), Vector3(xf + 0.05, 6.5, zc + 0.03), Color("#4a3a2c"))
		k.box(Vector3(xf - 0.05, 6.45, zc - 0.88), Vector3(xf + 0.05, 6.55, zc + 0.88), Color("#4a3a2c"))
		k.box(Vector3(xf - 0.05, 4.4, zc - 0.88), Vector3(xf + 0.05, 6.5, zc - 0.82), Color("#4a3a2c"))
		k.box(Vector3(xf - 0.05, 4.4, zc + 0.82), Vector3(xf + 0.05, 6.5, zc + 0.88), Color("#4a3a2c"))
	# the -z end wall and +z end wall: a few lit windows
	for zf: float in [z0, z1]:
		for xc: float in [-19.5, -17.0, -15.0]:
			k.box(Vector3(xc - 0.6, 4.4, zf - 0.03), Vector3(xc + 0.6, 6.4, zf + 0.03), MeshKit.paint(Color("#e08a3a"), 0.35))
	# balcony slab over the terrace, columns, soffit lamps
	k.box(Vector3(xf, 3.55, z0), Vector3(-11.4, 3.78, z1), Color("#6b4d34"), Color("#8e7352"))
	for zc in 5:
		var cz := z0 + 0.3 + zc * 5.1
		k.box(Vector3(-11.6, 0.28, cz - 0.1), Vector3(-11.4, 3.55, cz + 0.1), Color("#4b392b"))
	var lz := z0 + 0.8
	while lz < z1:
		k.blob(Vector3(-12.7, 3.5, lz), Vector3(0.13, 0.07, 0.13), 2, 6, MeshKit.paint(Color("#ffdca0"), 1.0), 0.0, 4)
		lz += 1.7
	# steel top rails and posts for the glass rails (the panels are in the glass mesh)
	for rail: Array in [[-11.4, 3.78, 4.8, z0, z1], [-10.6, 0.28, 1.25, z0, z1]]:
		var rx: float = rail[0]
		var y0: float = rail[1]
		var y1: float = rail[2]
		k.box(Vector3(rx - 0.03, y1, rail[3]), Vector3(rx + 0.03, y1 + 0.05, rail[4]), Color("#c9ccd0"))
		var pz2: float = rail[3]
		while pz2 <= rail[4] + 0.01:
			k.box(Vector3(rx - 0.03, y0, pz2 - 0.03), Vector3(rx + 0.03, y1, pz2 + 0.03), Color("#9aa0a6"))
			pz2 += 1.5
		_glass.quad(Vector3(rx, y0 + 0.08, rail[3]), Vector3(rx, y1, rail[3]), Vector3(rx, y1, rail[4]), Vector3(rx, y0 + 0.08, rail[4]), Color(1, 1, 1, 1))
	# wall lamps between the windows
	for zl: float in [-6.0, -1.2, 3.6, 8.2]:
		k.box(Vector3(xf, 2.3, zl - 0.02), Vector3(xf + 0.14, 2.9, zl + 0.02), STEEL)
		k.box(Vector3(xf + 0.04, 2.2, zl - 0.1), Vector3(xf + 0.2, 2.42, zl + 0.1), MeshKit.paint(Color("#ffdca0"), 1.0))
	# roof clutter and the sign frame
	k.box(Vector3(xf - 0.02, 4.0, -4.35), Vector3(xf + 0.12, 7.0, -4.3), Color("#cdbfa5"))
	k.box(Vector3(xf, 4.25, -3.5), Vector3(xf + 0.1, 6.65, 4.7), Color("#3a2a1f"))
	for zl: float in [-2.0, 3.2]:
		k.tube(Vector3(xf + 0.25, 6.8, zl), Vector3(xf + 0.7, 6.35, zl), 0.025, 0.025, 4, STEEL)
		k.box(Vector3(xf + 0.62, 6.28, zl - 0.12), Vector3(xf + 0.85, 6.4, zl + 0.12), MeshKit.paint(Color("#ffe2a8"), 1.0))
	# climbing plants: red and green creeper up the wall, round the posts, in planters at the foot
	for zv: float in [-11.0, -9.0, -5.9, 3.6, 7.2, 9.1]:
		_vine(k, Vector3(xf + 0.08, 0.3, zv), _r.randf_range(4.2, 7.4))
	# planters and tables on the terrace
	for zp: float in [-10.4, -0.8, 7.6]:
		_planter(k, Vector3(-10.9, 0, zp), Vector2(0.5, 1.8), _r.randi() % 3)
	for zt: float in [-8.0, -2.2, 3.4, 7.0]:
		var tx := -12.6
		k.tube(Vector3(tx, 0.28, zt), Vector3(tx, 0.72, zt), 0.03, 0.03, 5, STEEL)
		k.tube(Vector3(tx, 0.72, zt), Vector3(tx, 0.75, zt), 0.42, 0.42, 10, Color("#d9d0bd"))
		for a in 3:
			var ang := a * TAU / 3.0 + 0.5
			var cp := Vector3(tx + cos(ang) * 0.68, 0.28, zt + sin(ang) * 0.68)
			k.box(cp + Vector3(-0.2, 0.0, -0.2), cp + Vector3(0.2, 0.46, 0.2), Color("#e9e3d6"), Color("#cfa069"))
		k.tube(Vector3(tx, 0.76, zt), Vector3(tx, 0.84, zt), 0.04, 0.04, 5, MeshKit.paint(Color("#ffd592"), 0.9))
	if quality > 0:
		for zp: float in [-4.8, -1.2, 5.6]:
			_crowd.stand(Vector3(-11.9, 3.78, zp), Vector3(0, 1, zp * 0.5), _r)
		_crowd.seat(Vector3(-12.2, 0.28 + 0.46, -7.2), Vector3(0, 1, -7.0), _r)
		_crowd.seat(Vector3(-12.2, 0.28 + 0.46, -8.8), Vector3(0, 1, -8.0), _r)
		_crowd.seat(Vector3(-12.2, 0.28 + 0.46, 3.4), Vector3(0, 1, 3.0), _r)
	var sign := sign_board("DESKA", Vector2(7.4, 1.95), Color("#2b1f18"), Color("#f2e3bd"), 800, "KLUB NAD WISŁĄ")
	var sm := sign.material_override as StandardMaterial3D
	sm.emission_enabled = true
	sm.emission_texture = sm.albedo_texture
	sm.emission_energy_multiplier = 0.45
	sign.position = Vector3(xf + 0.12, 5.45, 0.6)
	sign.rotation.y = PI * 0.5
	add_child(sign)


## A creeper climbing a wall: leaf clumps in green, orange and red up a thin stem.
func _vine(k: MeshKit, at: Vector3, h: float) -> void:
	var cols: Array[Color] = [Color("#4f7a2a"), Color("#6a8a2c"), Color("#b4501f"), Color("#c8702a"), Color("#8a2f22"), Color("#3f6a28")]
	var steps := int(h / 0.5)
	for i in steps:
		var y := at.y + 0.2 + i * 0.5
		var sway := sin(i * 0.7 + at.z) * 0.3
		_fol.crown(Vector3(at.x + 0.12, y, at.z + sway), Vector3(0.1, 0.3, 0.35), 6, cols[_r.randi() % cols.size()], 0.4)


# ---------------------------------------------------------------- stands (both sides)

## Low wooden bleachers with cushions, bags and about 14 spectators.
func _bleachers(side: float) -> void:
	var k := _solid
	var slots: Array[Vector3] = []
	for i in 3:
		var top := 0.4 * (i + 1)
		var x_in := side * (6.5 + 0.75 * i)
		var x_out := side * (7.25 + 0.75 * i)
		k.box(Vector3(x_in, 0, -8.0), Vector3(x_out, top, 7.5), WOOD_DARK, WOOD_TOP)
		var pz := -8.0
		while pz < 7.4:
			k.quad(Vector3(x_in, top + 0.003, pz), Vector3(x_out, top + 0.003, pz), Vector3(x_out, top + 0.003, pz + 0.012), Vector3(x_in, top + 0.003, pz + 0.012), Color("#3a2a1e"))
			pz += 1.0
		for j in 15:
			slots.append(Vector3(x_out - side * 0.25, top, -7.3 + j * 1.0))
	var used := {}
	var want := 22 if quality > 0 else 9
	var guard := 0
	while used.size() < want and guard < 400:
		guard += 1
		var start := _r.randi() % slots.size()
		for q in 1 + _r.randi() % 3:
			var idx := start + q
			if idx < slots.size() and idx / 15 == start / 15 and used.size() < want:
				used[idx] = true
	for idx: int in used:
		var p := slots[idx]
		var look := Vector3(0, 1.0, p.z * 0.6)
		if p.y > 1.1 and _r.randf() < 0.4:
			_crowd.stand(Vector3(p.x + side * 0.3, p.y, p.z), look, _r)
		else:
			_crowd.seat(p + Vector3(0, 0.05, 0), look, _r)
	for idx in slots.size():
		if _r.randf() < 0.5:
			var p := slots[idx]
			var cc: Color = CUSHION[_r.randi() % CUSHION.size()]
			k.box(Vector3(p.x - 0.26, p.y, p.z - 0.22), Vector3(p.x + 0.26, p.y + 0.05, p.z + 0.22), cc)
	if quality > 0:
		for bz: float in [-6.4, -0.5, 5.2]:
			var bc: Color = [Color("#1d2630"), Color("#8a2f2a"), Color("#2e5a6a")][_r.randi() % 3]
			k.box(Vector3(side * 6.1 - 0.17, 0, bz - 0.35), Vector3(side * 6.1 + 0.17, 0.32, bz + 0.35), bc)
			k.box(Vector3(side * 6.1 - 0.18, 0.12, bz - 0.06), Vector3(side * 6.1 + 0.18, 0.2, bz + 0.06), Color("#e8e4dc"))
		for pz: float in [-8.7, 8.0]:
			_planter(k, Vector3(side * 7.4, 0, pz), Vector2(1.0, 1.1), (_r.randi() % 3))


# ---------------------------------------------------------------- right side: hedge, courts, hall

func _right_side() -> void:
	var k := _solid
	_hedge(k, Vector3(10.0, 0, -8.5), Vector3(11.3, 0, 8.5), 1.5, Color("#2c4a22"))
	if quality > 0:
		for z: float in [-5.0, 1.0, 6.0]:
			_bush(k, Vector3(9.7, 0, z), 0.6, Color("#3f6330"), Color("#d77f9f"), 6)
		for z: float in [-8.9, 9.0]:
			_planter(k, Vector3(10.6, 0, z), Vector2(1.4, 1.2), 2)
	# the neighbouring padel court: same black frame, simplified
	var cx := 19.0
	for sx: float in [-5.0, 5.0]:
		var z := -10.0
		while z <= 10.01:
			k.box(Vector3(cx + sx - 0.05, 0, z - 0.05), Vector3(cx + sx + 0.05, 4.0, z + 0.05), STEEL)
			z += 2.5
		k.box(Vector3(cx + sx - 0.04, 3.95, -10.0), Vector3(cx + sx + 0.04, 4.05, 10.0), STEEL)
		k.box(Vector3(cx + sx - 0.03, 0.15, -10.0), Vector3(cx + sx + 0.03, 0.24, 10.0), STEEL)
		k.box(Vector3(cx + sx - 0.03, 3.0, -10.0), Vector3(cx + sx + 0.03, 3.06, 10.0), STEEL)
		_glass2.quad(Vector3(cx + sx, 0.2, -10.0), Vector3(cx + sx, 3.0, -10.0), Vector3(cx + sx, 3.0, 10.0), Vector3(cx + sx, 0.2, 10.0), Color.WHITE)
	for sz: float in [-10.0, 10.0]:
		var x := cx - 5.0
		while x <= cx + 5.01:
			k.box(Vector3(x - 0.05, 0, sz - 0.05), Vector3(x + 0.05, 4.0, sz + 0.05), STEEL)
			x += 2.5
		k.box(Vector3(cx - 5.0, 3.95, sz - 0.04), Vector3(cx + 5.0, 4.05, sz + 0.04), STEEL)
		_glass2.quad(Vector3(cx - 5.0, 0.2, sz), Vector3(cx - 5.0, 3.0, sz), Vector3(cx + 5.0, 3.0, sz), Vector3(cx + 5.0, 0.2, sz), Color.WHITE)
	k.box(Vector3(cx - 5.0, 0.0, -0.02), Vector3(cx + 5.0, 0.95, 0.02), Color("#1c2630"), Color("#e8e8e0"))
	for sx: float in [-5.0, 5.0]:
		k.box(Vector3(cx + sx - 0.05, 0, -0.06), Vector3(cx + sx + 0.05, 1.05, 0.06), STEEL)
	# clay courts: fences, nets, benches
	for ccx: float in [32.5, 46.5]:
		for sz: float in [-14.5, 14.5]:
			k.box(Vector3(ccx - 7.3, 0.0, sz - 0.02), Vector3(ccx + 7.3, 3.0, sz + 0.02), Color("#2f6a3a"))
			var x := ccx - 7.3
			while x <= ccx + 7.31:
				k.box(Vector3(x - 0.04, 0, sz - 0.04), Vector3(x + 0.04, 3.1, sz + 0.04), Color("#1f2a24"))
				x += 3.65
		k.box(Vector3(ccx - 0.04, 0, -0.04), Vector3(ccx + 0.04, 1.07, 0.04), STEEL)
		k.box(Vector3(ccx - 5.8, 0.0, -0.02), Vector3(ccx + 5.8, 0.92, 0.02), Color("#e6e6dc"), Color("#f4f4ee"))
		k.box(Vector3(ccx - 5.9, 0, -0.06), Vector3(ccx - 5.8, 1.07, 0.06), STEEL)
		k.box(Vector3(ccx + 5.8, 0, -0.06), Vector3(ccx + 5.9, 1.07, 0.06), STEEL)
		k.box(Vector3(ccx - 0.9, 0, -13.2), Vector3(ccx + 0.9, 0.45, -12.8), Color("#3a5a40"), Color("#a07a52"))
	for fx: float in [26.4, 53.4]:
		k.box(Vector3(fx - 0.03, 0, -14.5), Vector3(fx + 0.03, 3.0, 14.5), Color("#1f2a24"))
	# the grey arched hall and the white winter dome
	_hall(Vector3(66.0, 0, -14.0), 22.0, 38.0)
	_far.blob(Vector3(48.0, 0, 30.0), Vector3(15.0, 8.5, 15.0), 6, 18, _hz("#e6e1d6", 0.1), 0.0, 1)
	_solid.blob(Vector3(46.0, 0, 32.0), Vector3(13.0, 8.0, 13.0), 6, 18, Color("#e8e3d8"), 0.0, 1)
	# trees between the courts and the hall
	for p: Vector3 in [Vector3(24.8, 0, 17.0), Vector3(55.0, 0, 18.0), Vector3(40.0, 0, -20.0), Vector3(54.0, 0, -22.0)]:
		_maple(_solid, p, _r.randf_range(8.0, 10.0))


func _hall(c: Vector3, width: float, length: float) -> void:
	var k := _solid
	var rise := 6.5
	var wall := 3.2
	var segs := 14
	var r := width * 0.5
	for i in segs:
		var a0 := PI * i / segs
		var a1 := PI * (i + 1) / segs
		var p0 := c + Vector3(cos(a0) * r, wall + sin(a0) * rise, 0)
		var p1 := c + Vector3(cos(a1) * r, wall + sin(a1) * rise, 0)
		var z0 := -length * 0.5
		var z1 := length * 0.5
		var col := Color("#8d949b").lerp(Color("#b5bcc2"), float(i) / segs)
		var mid := (p0 + p1) * 0.5 - c
		_quado(k, p0 + Vector3(0, 0, z0), p1 + Vector3(0, 0, z0), p1 + Vector3(0, 0, z1), p0 + Vector3(0, 0, z1), Vector3(mid.x, mid.y - wall, 0), col)
	for zr in 9:
		var zz := -length * 0.5 + zr * length / 8.0
		for i in segs:
			var a0 := PI * i / segs
			var a1 := PI * (i + 1) / segs
			var p0 := c + Vector3(cos(a0) * (r + 0.1), wall + sin(a0) * (rise + 0.1), zz)
			var p1 := c + Vector3(cos(a1) * (r + 0.1), wall + sin(a1) * (rise + 0.1), zz)
			k.box(Vector3(minf(p0.x, p1.x), minf(p0.y, p1.y), zz - 0.1), Vector3(maxf(p0.x, p1.x), maxf(p0.y, p1.y) + 0.12, zz + 0.1), Color("#6e757c"))
	for sx: float in [-1.0, 1.0]:
		k.box(Vector3(c.x + sx * r - 0.1, 0, c.z - length * 0.5), Vector3(c.x + sx * r + 0.1, wall, c.z + length * 0.5), Color("#9aa1a7"))
	k.box(Vector3(c.x - r, 0, c.z - length * 0.5 - 0.1), Vector3(c.x + r, wall, c.z - length * 0.5), Color("#a4abb1"))
	k.box(Vector3(c.x - r, 0, c.z + length * 0.5), Vector3(c.x + r, wall, c.z + length * 0.5 + 0.1), Color("#a4abb1"))


# ---------------------------------------------------------------- trees

## A tall slim poplar: a pale trunk, columnar canopy of leaf clumps with gaps for the light.
func _poplar(k: MeshKit, x: float, z: float, h: float, w: float, seed_i: int) -> void:
	var far := z < -32.0 or absf(x) > 35.0
	var f := _fol_far if far else _fol
	var col := Color("#55642c").lerp(Color("#b4783c"), clampf((-z - 28.0) / 220.0, 0.0, 0.5)) if far else Color("#55642c")
	f.poplar(Vector3(x, 0, z), h, col, 190 if quality > 0 else 90)
	Foliage.trunk(k, Vector3(x, 0, z), h * 0.55, 0.2 * w)


## A broad maple (or plane) with a round crown.
func _maple(k: MeshKit, at: Vector3, h: float) -> void:
	Foliage.trunk(k, at, h * 0.6, 0.28)
	var cols: Array[Color] = [Color("#5f7a2a"), Color("#6a7f2c"), Color("#4c6a26"), Color("#a8762a")]
	for i in 3:
		var c := at + Vector3(_r.randf_range(-0.2, 0.2) * h, h * _r.randf_range(0.66, 0.88), _r.randf_range(-0.2, 0.2) * h)
		k.tube(at + Vector3(0, h * 0.5, 0), c - Vector3(0, h * 0.1, 0), 0.1, 0.05, 5, Color("#5a4838"), false)
		_fol.crown(c, Vector3(h * 0.3, h * 0.2, h * 0.3), 90 if quality > 0 else 45, cols[_r.randi() % cols.size()], h * 0.12)


# ---------------------------------------------------------------- far end (-z)

func _far_end() -> void:
	var k := _solid
	_hedge(k, Vector3(-14.0, 0, -14.6), Vector3(14.0, 0, -13.8), 0.85, Color("#2f5226"))
	# deckchairs on the lawn, parasols, poplars
	var chairs: Array[Vector3] = [Vector3(-5.8, 0, -16.8), Vector3(-4.5, 0, -17.0), Vector3(-3.2, 0, -16.8), Vector3(3.4, 0, -17.2), Vector3(4.8, 0, -16.9), Vector3(6.1, 0, -17.2), Vector3(-11.5, 0, -17.5), Vector3(11.8, 0, -17.0)]
	var cn := chairs.size() if quality > 0 else 4
	for i in cn:
		_deckchair(k, chairs[i], 0.0 + _r.randf_range(-0.12, 0.12))
	_parasol(k, Vector3(-9.0, 0, -16.4), 1.35, 2.5, Color("#c9603c"), Color("#f1e7d0"))
	_parasol(k, Vector3(9.6, 0, -16.0), 1.3, 2.4, Color("#e8dcc0"), Color("#3f8a86"))
	if quality > 0:
		for p: Vector3 in [Vector3(-8.0, 0, -15.0), Vector3(7.8, 0, -15.4), Vector3(-1.0, 0, -15.2)]:
			_bush(k, p, 0.55, Color("#406a30"), Color("#8fa6e8"), 6)
		for p: Vector3 in [Vector3(-2.0, 0, -15.0), Vector3(1.6, 0, -15.2), Vector3(10.5, 0, -15.0)]:
			_grass_tuft(k, p, 0.9, Color("#cdb064"))
	var poplars := [
		[-17.0, -21.0, 18.0, 1.5], [-10.5, -22.0, 19.5, 1.3], [-4.5, -30.0, 17.0, 1.3],
		[7.5, -27.0, 18.5, 1.6], [13.5, -22.5, 15.0, 1.4], [20.0, -25.0, 17.5, 1.5], [-24.0, -25.0, 16.5, 1.5],
		[-30.0, -23.0, 19.0, 1.6], [27.0, -23.5, 14.5, 1.3], [-14.0, -33.0, 20.0, 1.7], [4.0, -36.0, 19.0, 1.6],
		[17.0, -34.0, 18.0, 1.5], [-34.0, -31.0, 17.0, 1.5], [32.0, -32.0, 16.5, 1.5],
		[-46.0, -24.0, 17.0, 1.5], [-52.0, -28.0, 15.5, 1.4], [46.0, -24.0, 17.0, 1.5], [52.0, -28.0, 16.0, 1.4]]
	for i in poplars.size():
		var p: Array = poplars[i]
		_poplar(k, p[0], p[1], p[2], p[3], 100 + i)
	_maple(k, Vector3(-16.0, 0, -15.5), 9.0)
	# a belt of trimmed shrubs and flowering beds along the lawn, then a darker mid-distance tree line
	var bx := -13.0
	while bx < 13.0:
		var kind := _r.randi() % 3
		if kind == 0:
			_fol.crown(Vector3(bx, 0.42, -18.8), Vector3(0.5, 0.42, 0.5), 14, Color("#3b5c2a"), 0.45)
		elif kind == 1:
			_bush(k, Vector3(bx, 0, -18.8), 0.5, Color("#40662f"), Color("#d77f9f") if _r.randf() < 0.5 else Color("#8fa6e8"), 7)
		else:
			_grass_tuft(k, Vector3(bx, 0, -18.8), 0.95, Color("#cdb064"))
		bx += 1.7
	_hedge(k, Vector3(-34.0, 0, -24.6), Vector3(34.0, 0, -23.8), 1.7, Color("#2f4a22"))
	for line: Array in [[-36.0, "#46562a", 18], [-56.0, "#5e5a34", 16]]:
		var lz: float = line[0]
		for t in int(line[2]) * 2:
			var tx := -170.0 + t * (340.0 / (int(line[2]) * 2)) + _r.randf_range(-4.0, 4.0)
			var th := _r.randf_range(5.0, 8.0)
			_far.tube(Vector3(tx, 0, lz), Vector3(tx, th * 0.6, lz), 0.4, 0.25, 5, _hz("#4a3f34", 0.15), false)
			_fol_far.crown(Vector3(tx, th * 0.8, lz), Vector3(4.2, 2.6, 4.2), 40, Color(line[1]).lerp(Color("#b4783c"), _r.randf_range(0.0, 0.15)), 2.4)


## A beige sling deckchair facing +z (rotated by yaw); the cloth with DESKA is added as a quad later.
func _deckchair(k: MeshKit, at: Vector3, yaw: float) -> void:
	var wood := Color("#9a7a50")
	var cloth := Color("#d8c49a")
	k.place = Transform3D(Basis(Vector3.UP, yaw), at)
	for sx: float in [-0.29, 0.29]:
		k.tube(Vector3(sx, 0, -0.42), Vector3(sx, 0.86, -0.3), 0.02, 0.02, 4, wood, false)
		k.tube(Vector3(sx, 0, 0.32), Vector3(sx, 0.46, 0.22), 0.02, 0.02, 4, wood, false)
		k.tube(Vector3(sx, 0.1, -0.1), Vector3(sx, 0.34, 0.2), 0.016, 0.016, 4, wood, false)
	k.place = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.33), at + Basis(Vector3.UP, yaw) * Vector3(0, 0.34, 0.07))
	k.box(Vector3(-0.27, -0.01, -0.22), Vector3(0.27, 0.01, 0.22), cloth)
	var back := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.42), at + Basis(Vector3.UP, yaw) * Vector3(0, 0.56, -0.25))
	k.place = back
	k.box(Vector3(-0.27, -0.34, -0.008), Vector3(0.27, 0.34, 0.0), cloth)
	_cloth.append(back * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.004)))
	_home(k)


func _parasol(k: MeshKit, at: Vector3, r: float, h: float, c1: Color, c2: Color) -> void:
	k.tube(at, at + Vector3(0, h + 0.2, 0), 0.035, 0.03, 5, Color("#8a6a44"), false)
	k.tube(at, at + Vector3(0, 0.05, 0), 0.28, 0.28, 8, Color("#8d8a84"))
	var apex := at + Vector3(0, h + 0.4, 0)
	var n := 10
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var c := c1 if i % 2 == 0 else c2
		var p0 := at + Vector3(cos(a0) * r, h, sin(a0) * r)
		var p1 := at + Vector3(cos(a1) * r, h, sin(a1) * r)
		k.tri(apex, p0, p1, c)
		_quado(k, p0, p1, p1 - Vector3(0, 0.18, 0), p0 - Vector3(0, 0.18, 0), p0 - at + p1 - at, c)
		k.tri(apex, p1, p0, Color(c.r * 0.7, c.g * 0.7, c.b * 0.7))


# ---------------------------------------------------------------- near end (+z)

func _near_end() -> void:
	var k := _solid
	_hedge(k, Vector3(-14.0, 0, 14.2), Vector3(14.0, 0, 15.0), 0.85, Color("#2f5226"))
	var chairs: Array[Vector3] = [Vector3(-5.5, 0, 18.5), Vector3(-4.2, 0, 18.3), Vector3(3.6, 0, 18.6), Vector3(4.9, 0, 18.4), Vector3(-11.0, 0, 19.5), Vector3(11.2, 0, 19.0)]
	var cn := chairs.size() if quality > 0 else 3
	for i in cn:
		_deckchair(k, chairs[i], PI + _r.randf_range(-0.12, 0.12))
	_parasol(k, Vector3(-9.5, 0, 19.6), 1.35, 2.5, Color("#e8dcc0"), Color("#c9603c"))
	_parasol(k, Vector3(10.0, 0, 21.0), 1.3, 2.4, Color("#3f8a86"), Color("#f1e7d0"))
	if quality > 0:
		for p: Vector3 in [Vector3(-8.0, 0, 16.0), Vector3(8.2, 0, 16.4), Vector3(0.4, 0, 16.2)]:
			_bush(k, p, 0.55, Color("#406a30"), Color("#e07fb0"), 6)
		for p: Vector3 in [Vector3(-2.0, 0, 16.0), Vector3(2.2, 0, 16.2)]:
			_grass_tuft(k, p, 0.9, Color("#cdb064"))
	# the flood embankment: a grass dyke with a paved crown path, falling to the river
	var prof: Array[Vector2] = [Vector2(22.0, 0.0), Vector2(27.0, 1.0), Vector2(29.5, 1.0), Vector2(33.0, -0.3), Vector2(34.5, -0.5)]
	for i in prof.size() - 1:
		var a := prof[i]
		var b := prof[i + 1]
		var out := Vector3(0, b.x - a.x, -(b.y - a.y))
		var col := Color("#35491f") if i != 1 else Color("#cbc5b6")
		if i == 3:
			col = Color("#44502a")
		_quado(k, Vector3(-120, a.y, a.x), Vector3(120, a.y, a.x), Vector3(120, b.y, b.x), Vector3(-120, b.y, b.x), out, col)
	_quado(k, Vector3(-120, 1.02, 27.6), Vector3(120, 1.02, 27.6), Vector3(120, 1.02, 29.0), Vector3(-120, 1.02, 29.0), Vector3.UP, Color("#cfc9ba"))
	_copse(-17.0, 23.0, 3)
	_copse(15.0, 25.0, 4)


## An uneven clump of small trees with low branches and an undergrowth skirt.
func _copse(cx: float, cz: float, n: int) -> void:
	for i in n:
		var at := Vector3(cx + _r.randf_range(-4.5, 4.5) * (1.0 + 0.25 * i), 0.0, cz + _r.randf_range(-2.5, 2.5))
		var h := _r.randf_range(5.0, 9.0)
		Foliage.trunk(_solid, at, h * 0.55, 0.2)
		for j in 3:
			var c := at + Vector3(_r.randf_range(-0.25, 0.25) * h, h * (0.35 + 0.2 * j), _r.randf_range(-0.25, 0.25) * h)
			_solid.tube(at + Vector3(0, h * 0.3, 0), c, 0.07, 0.04, 4, Color("#5a4838"), false)
			var tone: Color = LEAF[_r.randi() % LEAF.size()]
			_fol.crown(c, Vector3(h * 0.28, h * 0.18, h * 0.28), 45, tone, h * 0.11)
	_fol.crown(Vector3(cx, 0.9, cz), Vector3(5.0, 1.0, 3.0), 50, Color("#3f5a26"), 1.1)


# ---------------------------------------------------------------- floodlights and string lights

func _floodlights() -> void:
	var k := _solid
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * 7.6
			var z := sz * 11.6
			var base := Vector3(x, 0, z)
			var inward := Vector3(-sx, 0, -sz).normalized()
			k.box(Vector3(x - 0.22, 0, z - 0.22), Vector3(x + 0.22, 0.35, z + 0.22), Color("#4a5560"))
			k.tube(base, base + Vector3(0, 6.2, 0), 0.11, 0.065, 8, STEEL)
			var ctr := base + Vector3(0, 6.2, 0) + inward * 1.1
			var prev := base + Vector3(0, 6.2, 0)
			for i in range(1, 7):
				var a := float(i) / 6.0 * PI * 0.55
				var p := ctr + (-inward * cos(a) + Vector3.UP * sin(a)) * 1.1
				k.tube(prev, p, 0.065, 0.06, 6, STEEL, false)
				prev = p
			k.tube(prev + Vector3(0, 0.1, 0), prev + Vector3(0, 0.22, 0), 0.24, 0.14, 8, STEEL)
			k.tube(prev - Vector3(0, 0.07, 0), prev + Vector3(0, 0.1, 0), 0.26, 0.26, 8, STEEL)
			k.tube(prev - Vector3(0, 0.1, 0), prev - Vector3(0, 0.07, 0), 0.22, 0.22, 8, MeshKit.paint(Color("#ffe6b0"), 1.0))


## Strings of warm bulbs over the terrace, on posts and the wall.
func _string_lights() -> void:
	if quality == 0:
		return
	var k := _solid
	var posts: Array[Vector3] = []
	for z: float in [-10.5, -4.0, 2.5, 9.0]:
		posts.append(Vector3(-10.75, 0.28, z))
		k.tube(Vector3(-10.75, 0.28, z), Vector3(-10.75, 3.3, z), 0.04, 0.035, 5, Color("#3a2a1f"), false)
	var bulb := MeshKit.paint(Color("#ffd592"), 1.0)
	for i in posts.size() - 1:
		_strand(k, posts[i] + Vector3(0, 3.0, 0), posts[i + 1] + Vector3(0, 3.0, 0), 0.5, bulb)
	for p in posts:
		_strand(k, p + Vector3(0, 3.0, 0), Vector3(-14.0, 3.35, p.z), 0.45, bulb)


func _strand(k: MeshKit, a: Vector3, b: Vector3, sag: float, col: Color) -> void:
	var n := int(a.distance_to(b) / 0.4)
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		k.box(p - Vector3(0.035, 0.05, 0.035), p + Vector3(0.035, 0.03, 0.035), col)


# ---------------------------------------------------------------- horizon: escarpment, skyline, far bank

func _horizon() -> void:
	var k := _far
	# the escarpment trees: three hazy layers of rounded tree line, lighter and warmer with distance
	for layer: Array in [[-130.0, 6.0, "#3f4a2b"], [-190.0, 7.0, "#6c5c3c"], [-250.0, 8.0, "#9a7048"]]:
		var x := -330.0
		while x < 330.0:
			var hh: float = float(layer[1]) * _r.randf_range(0.6, 1.2)
			_fol_far.crown(Vector3(x, hh * 0.3, float(layer[0]) + _r.randf_range(-6, 6)), Vector3(_r.randf_range(9, 13), hh * 0.55, 8.0), 26, Color(layer[2]).lerp(Color("#c07a3c"), _r.randf_range(0.0, 0.12)), 6.0)
			x += _r.randf_range(10.0, 14.0)
	# Warsaw's skyline, small and hazy near the horizon (scaled and nudged so it sits in the frame)
	var s := 0.2
	var zs := -365.0
	var x := -300.0
	var hz := "#b98671"
	_pkin(Vector3(-52, -8, zs), s, hz)
	_tower(k, Vector3(-18, -8, zs), 34.0 * s, 34.0 * s, 230.0 * s, hz)
	k.tube(Vector3(-18, -8 + 230.0 * s, zs), Vector3(-18, -8 + 305.0 * s, zs), 0.9 * s, 0.1 * s, 4, _hz(hz, 0.3))
	_sail(Vector3(-84, -8, zs - 10), s, hz)
	for t: Array in [[-110.0, 28.0, 150.0], [-34.0, 24.0, 120.0], [10.0, 40.0, 175.0], [30.0, 22.0, 140.0], [52.0, 26.0, 190.0], [76.0, 30.0, 160.0], [100.0, 22.0, 110.0], [-132.0, 24.0, 100.0], [-70.0, 20.0, 90.0]]:
		_tower(k, Vector3(t[0], -8, zs + _r.randf_range(-20, 10)), t[1] * s, t[1] * s * 0.9, t[2] * s, "#c0907a")
	k.tube(Vector3(-4, -8, zs - 12), Vector3(-4, -8 + 164.0 * s, zs - 12), 14.0 * s, 14.0 * s, 10, _hz("#be8c76", 0.3))
	# far bank, the stadium crown, the bridge
	_quado(k, Vector3(-450, 0.4, 318), Vector3(450, 0.4, 318), Vector3(450, 0.4, 326), Vector3(-450, 0.4, 326), Vector3.UP, _hz("#dcc592", 0.45))
	_quado(k, Vector3(-450, 0.6, 326), Vector3(450, 0.6, 326), Vector3(450, 0.6, 420), Vector3(-450, 0.6, 420), Vector3.UP, _hz("#5b6046", 0.3))
	x = -300.0
	while x < 300.0:
		var h := _r.randf_range(7.0, 16.0)
		var tone := [Color("#6a7048"), Color("#7a7a4a"), Color("#58663c"), Color("#868050")][_r.randi() % 4] as Color
		_fol_far.crown(Vector3(x, h * 0.5 + 0.6, 332.0 + _r.randf_range(-4, 8)), Vector3(_r.randf_range(6, 11), h * 0.5, 6.0), 26, tone, 5.0)
		x += _r.randf_range(7.0, 11.0)
	_stadium(Vector3(62.0, 0.6, 356.0))
	_bridge(Vector3(0, 0, 236.0))


func _tower(k: MeshKit, at: Vector3, w: float, d: float, h: float, hex: String) -> void:
	k.box(Vector3(at.x - w * 0.5, at.y, at.z - d * 0.5), Vector3(at.x + w * 0.5, at.y + h, at.z + d * 0.5), _hz(hex, 0.32))


## The Palace of Culture: stepped body, corner turrets and the spire.
func _pkin(at: Vector3, s: float, hex: String) -> void:
	var k := _far
	_tower(k, at, 110.0 * s, 70.0 * s, 42.0 * s, hex)
	_tower(k, at + Vector3(0, 42.0 * s, 0), 46.0 * s, 42.0 * s, 70.0 * s, hex)
	_tower(k, at + Vector3(0, 112.0 * s, 0), 30.0 * s, 30.0 * s, 40.0 * s, hex)
	_tower(k, at + Vector3(0, 152.0 * s, 0), 18.0 * s, 18.0 * s, 28.0 * s, hex)
	k.tube(at + Vector3(0, 180.0 * s, 0), at + Vector3(0, 237.0 * s, 0), 4.0 * s, 0.4 * s, 6, _hz(hex, 0.3))
	for sx: float in [-1.0, 1.0]:
		_tower(k, at + Vector3(sx * 40.0 * s, 42.0 * s, 0), 16.0 * s, 20.0 * s, 28.0 * s, hex)


## Złota 44: a curved glass sail, built from slices along an arc.
func _sail(at: Vector3, s: float, hex: String) -> void:
	var n := 12
	for i in n:
		var t := float(i) / (n - 1)
		var h := (40.0 + 150.0 * sin(t * PI * 0.5 + 0.2) * (0.6 + 0.4 * t)) * s
		var px := at.x + (t - 0.5) * 50.0 * s
		_tower(_far, Vector3(px, at.y, at.z + sin(t * PI) * 10.0 * s), 5.0 * s, 20.0 * s, h, hex)


func _stadium(c: Vector3) -> void:
	var k := _far
	var n := 48
	var bands := 4
	var hh := 14.0
	for b in bands:
		var y0 := hh * b / bands
		var y1 := hh * (b + 1) / bands
		var ra := 24.0 + 6.0 * y0 / hh
		var rb := 24.0 + 6.0 * y1 / hh
		for i in n:
			var a0 := TAU * (i + 0.5 * (b % 2)) / n
			var a1 := TAU * (i + 1 + 0.5 * (b % 2)) / n
			var col := _hz("#c9453f", 0.3) if (i + b) % 2 == 0 else _hz("#ece6da", 0.4)
			var p0 := c + Vector3(cos(a0) * ra, y0, sin(a0) * ra)
			var p1 := c + Vector3(cos(a1) * ra, y0, sin(a1) * ra)
			var q1 := c + Vector3(cos(a1) * rb, y1, sin(a1) * rb)
			var q0 := c + Vector3(cos(a0) * rb, y1, sin(a0) * rb)
			_quado(k, p0, p1, q1, q0, (p0 + p1) * 0.5 - c, col)
	# roof membrane, rim, masts leaning out, ring cable, spire and cable net
	var top := c + Vector3(0, 40.0, 0)
	var prev_tip := Vector3.ZERO
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var rim0 := c + Vector3(cos(a0) * 30.0, hh, sin(a0) * 30.0)
		var rim1 := c + Vector3(cos(a1) * 30.0, hh, sin(a1) * 30.0)
		var in0 := c + Vector3(cos(a0) * 15.0, hh + 2.0, sin(a0) * 15.0)
		var in1 := c + Vector3(cos(a1) * 15.0, hh + 2.0, sin(a1) * 15.0)
		_quado(k, rim0, rim1, in1, in0, Vector3.UP, _hz("#cfcac0", 0.35))
		var tip := c + Vector3(cos(a0) * 35.0, 31.0, sin(a0) * 35.0)
		k.tube(rim0, tip, 0.5, 0.2, 4, _hz("#f4efe4", 0.5), false)
		if i > 0:
			k.tube(prev_tip, tip, 0.12, 0.12, 3, _hz("#e8e2d6", 0.5), false)
		prev_tip = tip
		if i % 2 == 0:
			k.tube(tip, top, 0.1, 0.07, 3, _hz("#e8e2d6", 0.5), false)
	k.tube(c + Vector3(0, hh, 0), top, 1.2, 0.12, 6, _hz("#f4efe4", 0.5), false)


func _bridge(c: Vector3) -> void:
	var k := _far
	var dark := "#2a2328"
	k.box(Vector3(-190, 4.2, c.z - 5.0), Vector3(190, 5.2, c.z + 5.0), _hz(dark, 0.0))
	for sz: float in [-5.0, 5.0]:
		k.box(Vector3(-190, 5.2, c.z + sz - 0.15), Vector3(190, 6.6, c.z + sz + 0.15), _hz(dark, 0.0))
		k.box(Vector3(-190, 6.5, c.z + sz - 0.3), Vector3(190, 6.8, c.z + sz + 0.3), _hz(dark, 0.0))
	var x := -150.0
	while x <= 150.0:
		k.box(Vector3(x - 1.6, -1.0, c.z - 3.5), Vector3(x + 1.6, 4.3, c.z + 3.5), _hz("#7e726c", 0.25))
		x += 50.0
	x = -180.0
	while x <= 180.0:
		k.tube(Vector3(x, 5.2, c.z - 5.6), Vector3(x, 9.6, c.z - 5.6), 0.12, 0.08, 4, _hz(dark, 0.0), false)
		k.box(Vector3(x - 0.5, 9.5, c.z - 5.8), Vector3(x + 0.5, 9.7, c.z - 5.2), _hz("#ffd9a0", 0.9))
		x += 14.0
	for i in 34:
		var vx := _r.randf_range(-180.0, 175.0)
		var bus := _r.randf() < 0.18
		var len := 11.0 if bus else 4.2
		var hgt := 3.0 if bus else 1.5
		var lane := [-3.0, -1.0, 1.0, 3.0][_r.randi() % 4] as float
		var col := _hz(["#6a3a36", "#3a4658", "#8a8478", "#2e2e34", "#a08a4a"][_r.randi() % 5], 0.15)
		k.box(Vector3(vx, 5.2, c.z + lane - 0.9), Vector3(vx + len, 5.2 + hgt, c.z + lane + 0.9), col)


# ---------------------------------------------------------------- deckchair cloth ("DESKA")

func _cloth_multimesh() -> void:
	if _cloth.is_empty():
		return
	var board := sign_board("DESKA", Vector2(0.54, 0.68), Color("#d8c49a"), Color("#5a3d28"), 800)
	var m := board.material_override as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.95
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = board.mesh
	mm.instance_count = _cloth.size()
	for i in _cloth.size():
		mm.set_instance_transform(i, _cloth[i])
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = m
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)
	board.free()
