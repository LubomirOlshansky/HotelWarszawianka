extends Node3D
## The rally's stage round the posed cast (video only): the road in snow, banners, barrels, stand, screen, crane, arch, flags, real floodlights
## and headlights, falling snow, what the wheels throw, smoke and sparks. Built once from stage.json; `pose(t)` moves what moves.
const Models := preload("res://scripts/models.gd")
var rig: Node3D
var spec := {}
var here := ""
var tracks := {}      # car id -> Array[Transform3D], 60 a second, from second -1
var beams := {}
var spray: MultiMesh
var smoke: MultiMesh
var sparks: MultiMesh
var flakes: MultiMesh
var spark_lights := []
var waving := []
var screens := []
const T0 := -1.0
const RATE := 60.0

func mat(c: Color, rough := 0.9, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.roughness = rough
	if glow > 0.0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = glow
	return m
func put(mesh: Mesh, xf: Transform3D, m: Material, parent: Node3D = self, shadow := true) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh; n.material_override = m; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if not shadow: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n); n.transform = xf
	return n
func box(size: Vector3, at: Vector3, m: Material, parent: Node3D = self) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = size
	return put(b, Transform3D(Basis.IDENTITY, at), m, parent)
var letters := FontFile.new()
func words(s: String, size: float, m: Material, at: Transform3D, parent: Node3D) -> void:
	var t := TextMesh.new()
	t.text = s; t.font = letters; t.font_size = 32; t.pixel_size = size / 32.0; t.depth = 0.015
	put(t, at, m, parent, false)
func spot(x: float, z: float, y: String = "ground") -> Vector3:
	return Vector3(x, rig.call("_height", Vector2(x, z), rig.call("_level", Vector2(x, z), y)), z)
func root_at(d: Dictionary) -> Node3D:
	var n := Node3D.new(); add_child(n)
	n.position = spot(d["at"][0], d["at"][1], d.get("y", "ground")) + Vector3.UP * float(d.get("up", 0.0))
	n.rotation.y = -deg_to_rad(float(d.get("yaw", 0.0)))   # heading: 0 north (-z), clockwise; a thing's front is -z
	n.scale = Vector3.ONE * float(d.get("scale", 1.0))
	return n

func setup(r: Node3D, folder: String) -> void:
	rig = r; here = folder
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	spec = JSON.parse_string(FileAccess.get_file_as_string(folder + "/stage.json"))
	letters.load_dynamic_font(folder + "/PixelifySans-B.ttf")
	_roads()
	for d: Dictionary in spec["things"]:
		call("_" + str(d["k"]), d, root_at(d))
	_sample()
	spray = _cloud(2600, Vector3.ONE, mat(Color(0.80, 0.80, 0.86), 1.0), true)
	smoke = _cloud(1600, Vector3.ONE, null, true)
	sparks = _cloud(1200, Vector3.ONE, mat(Color(1.0, 0.62, 0.2), 1.0, 9.0), false)
	flakes = _cloud(5200, Vector3.ONE, mat(Color(0.86, 0.88, 0.95), 1.0, 0.12), false)

# --- the road ---
func _roads() -> void:
	var sh := Shader.new(); sh.code = FileAccess.get_file_as_string(here + "/slush.gdshader")
	var m := ShaderMaterial.new(); m.shader = sh
	for way: Dictionary in spec["ways"]:
		var c := Curve2D.new()
		for p: Array in way["pts"]: c.add_point(Vector2(p[0], p[1]))
		var L := c.get_baked_length(); var half := float(way["w"]) * 0.5; var n := int(L); var near: float = rig.call("_level", c.sample_baked(0.0), way.get("y", "ground"))
		var rows := []; var ys := []
		for i in n + 1:
			var s := L * i / n
			var p := c.sample_baked(s); var d := (c.sample_baked(minf(s + 1.5, L)) - c.sample_baked(maxf(s - 1.5, 0.0))).normalized(); var side := Vector2(-d.y, d.x)
			near = rig.call("_height", p, near)
			var row := []
			for k in 13:
				var o := (k / 6.0 - 1.0) * half; var q := p + side * o
				var h: float = rig.call("_height", q, near)
				if absf(h - near) > 0.8: h = near
				var clear := 1.0
				for r: Array in spec["rings"]: clear = minf(clear, clampf((q.distance_to(Vector2(r[0], r[1])) - float(r[2]) * 0.74) / 2.5, 0.0, 1.0))
				row.append([Vector3(q.x, h + 0.05, q.y), Vector2(s, o), clear * minf(1.0 - absf(k / 6.0 - 1.0), minf(s, L - s) / 6.0) * 1.7])
			rows.append(row)
		put(_grid(rows), Transform3D.IDENTITY, m, self, false)
	for r: Array in spec["rings"]:
		# one even plane through the crossing: the height function jumps where two roads' levels meet
		var sum := Vector3.ZERO; var sxx := 0.0; var szz := 0.0; var sxz := 0.0; var sxy := 0.0; var szy := 0.0; var got := []
		for i in 24:
			for k in range(1, 7):
				var o := Vector2.from_angle(TAU * i / 24.0) * float(r[2]) * k / 6.0
				got.append(Vector3(o.x, spot(r[0] + o.x, r[1] + o.y).y, o.y)); sum.y += got[-1].y
		var mid := sum.y / got.size()
		for p: Vector3 in got: sxx += p.x * p.x; szz += p.z * p.z; sxz += p.x * p.z; sxy += p.x * (p.y - mid); szy += p.z * (p.y - mid)
		var det := sxx * szz - sxz * sxz; var gx := (sxy * szz - szy * sxz) / det; var gz := (szy * sxx - sxy * sxz) / det
		var rows := []
		for i in 73:
			var a := TAU * i / 72.0; var row := []
			for k in 25:
				var rad := float(r[2]) * k / 24.0; var q := Vector2(r[0], r[1]) + Vector2(cos(a), sin(a)) * rad
				var y := mid + gx * (q.x - float(r[0])) + gz * (q.y - float(r[1])) + 0.08
				row.append([Vector3(q.x, y, q.y), Vector2(absf(a - PI) * rad, rad), (1.0 - k / 24.0) * 1.9])
			rows.append(row)
		put(_grid(rows, 1.0), Transform3D.IDENTITY, m, self, false)
func _grid(rows: Array, ring := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows.size() - 1:
		for k in (rows[i] as Array).size() - 1:
			for v: Array in [rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k], rows[i + 1][k + 1], rows[i][k + 1]]:
				st.set_color(Color(clampf(v[2], 0.0, 1.0), ring, 0)); st.set_uv(v[1]); st.set_normal(Vector3.UP); st.add_vertex(v[0])
	return st.commit()

# --- things ---
func _banner(d: Dictionary, n: Node3D) -> void:
	var L := float(d.get("w", 3.0))
	box(Vector3(L - 0.02, 1.02, 0.09), Vector3(0, 0.60, 0), mat(Color(str(d["c"]))), n)
	box(Vector3(L, 0.10, 0.5), Vector3(0, 0.05, 0), mat(Color("#5a5e66")), n)
	words(str(d["s"]), float(d.get("size", 0.62)), mat(Color(str(d["ink"]))), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.60, -0.055)), n)
func _drum(d: Dictionary, n: Node3D) -> void:
	for i in 5:
		var c := CylinderMesh.new(); c.top_radius = 0.36 + (0.0 if i % 2 else 0.018); c.bottom_radius = c.top_radius; c.radial_segments = 14; c.rings = 0; c.height = 0.30 if i in [1, 3] else 0.05 if i != 2 else 0.34
		put(c, Transform3D(Basis.IDENTITY, Vector3(0, [0.025, 0.20, 0.52, 0.84, 1.0][i], 0)), mat(Color(str(d["c"])) if i != 2 else Color("#f4f1ea"), 0.45), n)
	for a: float in [0.0, PI * 0.5, PI, PI * 1.5]:
		words(str(d["s"]).left(5) if str(d["s"]).length() > 5 else str(d["s"]), 0.13, mat(Color(str(d["c"]))), Transform3D(Basis(Vector3.UP, a), Vector3(sin(a), 0, cos(a)) * 0.366 + Vector3.UP * 0.52), n)
func _feather(d: Dictionary, n: Node3D) -> void:
	var pole := CylinderMesh.new(); pole.top_radius = 0.025; pole.bottom_radius = 0.035; pole.height = 4.6; pole.radial_segments = 6
	put(pole, Transform3D(Basis.IDENTITY, Vector3(0, 2.3, 0)), mat(Color("#2a2c31")), n)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ps := [Vector2(0.03, 1.1), Vector2(0.75, 1.1), Vector2(0.92, 3.4), Vector2(0.72, 4.3), Vector2(0.3, 4.72), Vector2(0.03, 4.6)]
	for i in range(1, ps.size() - 1):
		for p: Vector2 in [ps[0], ps[i], ps[i + 1]]: st.set_normal(Vector3.BACK); st.add_vertex(Vector3(p.x, p.y, 0))
	var m := mat(Color(str(d["c"]))); m.cull_mode = BaseMaterial3D.CULL_DISABLED
	put(st.commit(), Transform3D.IDENTITY, m, n)
	for f: float in [0.0, PI]:
		words(str(d["s"]), 0.5, mat(Color(str(d["ink"]))), Transform3D(Basis(Vector3.UP, f) * Basis(Vector3.BACK, PI * 0.5), Vector3(0.45, 2.7, 0.02 if f == 0.0 else -0.02)), n)
	waving.append([n, n.rotation.y])
func _stand(d: Dictionary, n: Node3D) -> void:
	var steel := mat(Color("#70757e"), 0.6); var red := mat(Color("#c5202b"), 0.6)
	var W := float(d["w"])
	for r in int(d["rows"]):
		var y := 1.3 + r * 0.42; var z := 0.6 + r * 0.8
		box(Vector3(W, 0.08, 0.8), Vector3(0, y, z), steel, n)
		for i in int(W / 0.56): box(Vector3(0.44, 0.34, 0.10), Vector3(-W * 0.5 + 0.3 + i * 0.56, y + 0.42, z + 0.25), red, n)
		if r % 2 == 0:
			for i in int(W / 3.0) + 1: box(Vector3(0.07, y + 1.0, 0.07), Vector3(-W * 0.5 + i * 3.0, y * 0.5 - 0.5, z), steel, n)
	box(Vector3(W, 0.06, 0.06), Vector3(0, 2.35, 0.1), steel, n)
	for i in int(W / 4.0):
		var b := Node3D.new(); n.add_child(b); b.position = Vector3(-W * 0.5 + 2.0 + i * 4.0, 0.72, 0.0)
		var k: Array = spec["brands"][i % (spec["brands"] as Array).size()]
		_banner({"w": 4.0, "s": k[0], "c": k[1], "ink": k[2]}, b)
func _screen(d: Dictionary, n: Node3D) -> void:
	var steel := mat(Color("#22242a"), 0.6)
	for x: float in [-3.6, 3.6]: box(Vector3(0.35, 7.6, 0.35), Vector3(x, 3.8, 0.2), steel, n)
	box(Vector3(7.6, 0.35, 0.35), Vector3(0, 7.5, 0.2), steel, n)
	box(Vector3(6.6, 3.9, 0.3), Vector3(0, 5.0, 0.15), steel, n)
	var q := QuadMesh.new(); q.size = Vector2(6.3, 3.54)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	put(q, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 5.0, -0.03)), m, n, false)
	screens.append(m)
	var g := OmniLight3D.new(); g.light_color = Color(0.6, 0.5, 1.0); g.light_energy = 1.2; g.omni_range = 9.0; n.add_child(g); g.position = Vector3(0, 4.5, -2.5)
func _crane(d: Dictionary, n: Node3D) -> void:
	var y := mat(Color("#e9b11c"), 0.6); var dark := mat(Color("#26282e"))
	box(Vector3(2.4, 1.5, 5.2), Vector3(0, 1.3, 0), y, n); box(Vector3(2.5, 0.8, 5.6), Vector3(0, 0.45, 0), dark, n)
	var a := Vector3(0, 2.0, 1.0); var b := Vector3(0, 9.5, 2.6); var c := Vector3(0, 15.5, -1.2)
	for s: Array in [[a, b, 0.5], [b, c, 0.34]]:
		var d3: Vector3 = s[1] - s[0]
		var bm := BoxMesh.new(); bm.size = Vector3(s[2], d3.length() + 0.3, s[2])
		put(bm, Transform3D(Basis(Quaternion(Vector3.UP, d3.normalized())), (s[0] + s[1]) * 0.5), y, n)
	box(Vector3(1.5, 0.9, 0.8), c, dark, n)
	_lamp(n, c + Vector3(0, 0.3, -0.5), d)
## A real floodlight: lit panes and a spot that throws shadows.
func _lamp(n: Node3D, at: Vector3, d: Dictionary) -> void:
	for x: float in [-0.5, 0.0, 0.5]: box(Vector3(0.42, 0.5, 0.12), at + Vector3(x, 0, 0), mat(Color(0.93, 0.96, 1.0), 1.0, 7.0), n)
	var l := SpotLight3D.new(); add_child(l)
	l.global_position = n.global_transform * (at + Vector3(0, 0, -0.4))
	l.look_at(spot(d["look"][0], d["look"][1]) + Vector3.UP * 0.5, Vector3.UP)
	l.light_color = Color(str(d.get("light", "#e6edff"))); l.light_energy = float(d.get("e", 14.0)); l.spot_range = float(d.get("range", 55.0)); l.spot_angle = float(d.get("angle", 42.0)); l.spot_attenuation = 0.9; l.spot_angle_attenuation = 0.7
	l.shadow_enabled = bool(d.get("shadow", true)); l.shadow_blur = 1.2; l.light_volumetric_fog_energy = float(d.get("fog", 1.0))
func _mast(d: Dictionary, n: Node3D) -> void:
	var h := float(d.get("h", 8.0))
	box(Vector3(1.4, 0.9, 2.0), Vector3(0, 0.6, 0), mat(Color("#3b3f47"), 0.6), n)
	box(Vector3(0.16, h, 0.16), Vector3(0, h * 0.5, 0), mat(Color("#6b7078"), 0.6), n)
	_lamp(n, Vector3(0, h, -0.1), d)
func _arch(d: Dictionary, n: Node3D) -> void:
	var skin := mat(Color(str(d["c"])), 0.7)
	for s: Array in [[Vector3(1.1, 5.0, 1.1), Vector3(-4.6, 2.5, 0)], [Vector3(1.1, 5.0, 1.1), Vector3(4.6, 2.5, 0)], [Vector3(10.3, 1.5, 1.1), Vector3(0, 5.2, 0)]]: box(s[0], s[1], skin, n)
	for f: float in [0.0, PI]: words(str(d["s"]), 1.15, mat(Color(str(d["ink"])), 0.8, 0.7), Transform3D(Basis(Vector3.UP, f), Vector3(0, 5.2, 0.57 if f == 0.0 else -0.57)), n)
func _fountain(d: Dictionary, n: Node3D) -> void:
	box(Vector3(0.4, 0.4, 0.4), Vector3(0, 0.2, 0), mat(Color("#1d1e22")), n)
	var l := OmniLight3D.new(); n.add_child(l); l.position = Vector3(0, 2.2, 0); l.light_color = Color(1.0, 0.66, 0.3); l.omni_range = 14.0
	spark_lights.append([l, n.position, d["from"], d["to"]])

# --- what moves ---
func _cloud(n: int, _s: Vector3, m: Material, lump: bool) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D
	if lump:
		var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 7; s.rings = 4; mm.mesh = s
	else:
		var b := BoxMesh.new(); b.size = Vector3.ONE; mm.mesh = b
	if m == null:
		var sh := Shader.new(); sh.code = FileAccess.get_file_as_string(here + "/powder.gdshader")
		var q := ShaderMaterial.new(); q.shader = sh; q.render_priority = 2; m = q
		var card := QuadMesh.new(); card.size = Vector2.ONE * 1.6; mm.mesh = card
	mm.instance_count = n; mm.custom_aabb = AABB(Vector3(-5000, -200, -5000), Vector3(10000, 600, 10000))
	var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(i)
	mm.visible_instance_count = 0
	return mm
func _sample() -> void:
	var cast: Array = rig.get("cast"); var none: Array[Dictionary] = []; rig.set("cast", none)
	for i in int((float(spec["secs"]) + 1.5) * RATE):
		for f: Array in rig.call("figures", T0 + i / RATE):
			if str(f[2]).begins_with("show_"): (tracks.get_or_add(f[0], []) as Array).append(f[3])
	rig.set("cast", cast)
	for id: String in tracks:
		var l := SpotLight3D.new(); add_child(l)
		l.light_color = Color(1.0, 0.95, 0.84); l.light_energy = 9.0; l.spot_range = 34.0; l.spot_angle = 30.0; l.spot_attenuation = 1.1; l.shadow_enabled = true; l.light_volumetric_fog_energy = 1.6
		var r := OmniLight3D.new(); add_child(r); r.light_color = Color(1.0, 0.12, 0.06); r.light_energy = 0.5; r.omni_range = 4.0
		beams[id] = [l, r]
func car(id: String, t: float) -> Transform3D:
	var a: Array = tracks[id]; var f := clampf((t - T0) * RATE, 0.0, a.size() - 1.001)
	return (a[int(f)] as Transform3D).interpolate_with(a[int(f) + 1], f - int(f))
func h1(x: float) -> float: return fposmod(sin(x * 127.1 + 3.7) * 43758.5453, 1.0)
func pose(t: float, eye: Vector3) -> void:
	var n := 0; var s := 0
	for id: String in tracks:
		var now := car(id, t); var fwd := -now.basis.z.normalized()
		(beams[id][0] as SpotLight3D).global_transform = Transform3D(Basis.IDENTITY, now.origin + fwd * 2.5 + Vector3.UP * 0.8).looking_at(now.origin + fwd * 16.0 - Vector3.UP * 0.2, Vector3.UP)
		(beams[id][1] as OmniLight3D).global_position = now.origin - fwd * 2.7 + Vector3.UP * 0.8
		if now.origin.distance_to(eye) > 130.0: continue
		# snow off the wheels: 900 lumps a second, each where its wheel was when it left
		var first := int((t - 0.75) * 900.0)
		for e in range(first, int(t * 900.0)):
			var te := e / 900.0; var age := t - te
			if te < T0 + 0.1: continue
			var x := car(id, te); var v := (x.origin - car(id, te - 0.03).origin) / 0.03; var f := -x.basis.z.normalized(); var right := x.basis.x.normalized()
			var slip := absf(right.dot(v)); var hard := clampf(0.10 + slip / 5.5, 0.0, 1.0) * clampf(v.length() / 7.0, 0.0, 1.0)
			var q := h1(e); if h1(e + 0.31) > hard: continue
			var wheel := x.origin + right * (0.95 if q > 0.5 else -0.95) * 1.1 - f * (1.35 if h1(e + 0.7) > 0.25 else -1.35)
			var out := v * 0.30 - f * lerpf(1.0, 5.0, h1(e + 0.11)) * hard + right * (h1(e + 0.23) - 0.5) * 3.0 + right * signf(right.dot(v)) * slip * 0.55
			var up := lerpf(0.8, 4.4, h1(e + 0.47) * h1(e + 0.53)) * lerpf(0.5, 1.0, hard)
			var p := wheel + out * age + Vector3.UP * (0.1 + up * age - 4.9 * age * age)
			if p.y < x.origin.y - 0.1 or n >= spray.instance_count: continue
			var size := lerpf(0.035, 0.17, pow(h1(e + 0.61), 3.0)) * (1.0 + age * 0.5)
			spray.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3(size, size * 0.8, size)), p)); n += 1
		# fine powder hanging behind it
		for e in range(int((t - 1.5) * 150.0), int(t * 150.0)):
			var te := e / 150.0; var age := t - te
			if te < T0 + 0.1 or s >= smoke.instance_count: continue
			var x := car(id, te); var v := (x.origin - car(id, te - 0.03).origin) / 0.03; var slip := absf(x.basis.x.normalized().dot(v))
			var hard := clampf(slip / 5.0, 0.12, 1.0)
			var p := x.origin + x.basis.z.normalized() * 1.9 + Vector3(h1(e) - 0.5, 0.25 + age * 0.55, h1(e + 0.4) - 0.5) * Vector3(1.8, 1, 1.8) + v * 0.12 * age
			var size := (0.5 + age * 1.5) * hard * (1.0 - smoothstep(0.7, 1.5, age))
			if size > 0.05: smoke.set_instance_transform(s, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), p)); s += 1
	spray.visible_instance_count = n
	var k := 0
	for f: Array in spark_lights:
		var on := t > float(f[2]) and t < float(f[3])
		(f[0] as OmniLight3D).light_energy = (5.0 + 2.0 * sin(t * 71.0) + sin(t * 43.0)) if on else 0.0
		for e in range(int((t - 0.9) * 420.0), int(t * 420.0)):
			var te := e / 420.0; var age := t - te
			if te < float(f[2]) or te > float(f[3]) or k >= sparks.instance_count: continue
			var a := h1(e) * TAU; var o := h1(e + 0.2) * 1.25; var v := Vector3(cos(a) * o, lerpf(5.0, 9.5, h1(e + 0.5)), sin(a) * o)
			var p: Vector3 = f[1] + Vector3.UP * 0.4 + v * age + Vector3.DOWN * 4.9 * age * age
			if p.y < (f[1] as Vector3).y: continue
			var now := (v + Vector3.DOWN * 9.8 * age).normalized()
			sparks.set_instance_transform(k, Transform3D(Basis(Quaternion(Vector3.UP, now)).scaled_local(Vector3(0.025, 0.28, 0.025) * (1.0 - age * 0.7)), p)); k += 1
			if e % 14 == 0 and s < smoke.instance_count: smoke.set_instance_transform(s, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.4 + age * 1.6)), f[1] + Vector3(cos(a), 0, sin(a)) * age * 0.6 + Vector3.UP * (1.0 + age * 2.6))); s += 1
	sparks.visible_instance_count = k; smoke.visible_instance_count = s
	# snowfall in a box round the lens
	var B := Vector3(44, 18, 44); var o0 := Vector3(floorf(eye.x / B.x), 0, floorf(eye.z / B.z))
	for i in flakes.instance_count:
		var p := Vector3(h1(i) * B.x + 1.1 * t + 0.4 * sin(t * 1.7 + i), h1(i + 0.3) * B.y - (1.5 + h1(i + 0.9)) * t, h1(i + 0.6) * B.z + 0.5 * t)
		p = Vector3(fposmod(p.x - eye.x + B.x * 0.5, B.x) - B.x * 0.5, fposmod(p.y, B.y) - 4.0, fposmod(p.z - eye.z + B.z * 0.5, B.z) - B.z * 0.5) + eye
		var far := p.distance_to(eye)
		flakes.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.03 if far > 5.0 else 0.0)), p))
	flakes.visible_instance_count = flakes.instance_count
	for w: Array in waving: (w[0] as Node3D).rotation.y = float(w[1]) + 0.22 * sin(t * 2.3 + (w[0] as Node3D).position.x)
	for m: StandardMaterial3D in screens:
		var pics := DirAccess.get_files_at(here + "/screen")
		if pics.size() > 0:
			var id := here + "/screen/" + pics[posmod(int(t * 0.7), pics.size())]
			if m.get_meta(&"pic", "") != id: m.set_meta(&"pic", id); m.albedo_texture = ImageTexture.create_from_image(Image.load_from_file(id))
		else: m.albedo_color = Color(0.35, 0.28, 0.75)
