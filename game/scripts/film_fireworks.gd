class_name FilmFireworks
extends Node3D
## The filming fireworks (F 2026-12-24, the New Year reel): --film-fireworks=FILE for reel takes at Max,
## beside --film-rain and --film-splash. Never made without the flag, so a player's game neither
## loads nor draws any of it.
##
## FILE is a JSON show: {"lead": seconds before second 0, "gain": brightness, "shells": [{"t": when it
## breaks, "at": [x, height over sea, z], "kind": KINDS' name, "r": metres, "a": "#colour", "b":
## "#colour" it dies in, "from": [x, z] of its mortar (no rocket without it)}], "fans": [{"t", "at",
## "yaw", "n", "speed", "a", "b"}]}. Every spark is placed once, at the start; film_fireworks.gdshader
## flies it by its age, so the same show is the same picture on every take.
## The breaks alight now also light the city: LIGHTS lamps stand in the brightest of them.

const SHADER := preload("res://shaders/film_fireworks.gdshader")
## A spark's ribbon: this many pieces.
const PIECES := 12
const LIGHTS := 6
## The figures a "words" shell can break into, 5 by 7 dots each.
const FIGURES := {"2": ["01110", "10001", "00001", "00110", "01000", "10000", "11111"], "0": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
		"7": ["11111", "00001", "00010", "00100", "00100", "01000", "01000"]}
## stars, drag 1/s, life s, tail s, gravity share, half width m, twinkle, uneven speed, lamp seconds
const KINDS := {
	"peony": [180, 2.6, 1.8, 0.16, 0.9, 1.0, 0.0, 0.05, 0.6],
	"chrys": [150, 2.2, 2.3, 0.6, 1.0, 0.75, 0.25, 0.05, 0.75],
	"willow": [140, 1.9, 4.6, 1.5, 2.9, 0.62, 0.5, 0.14, 1.6],
	"brocade": [240, 2.1, 3.2, 0.9, 2.0, 0.6, 1.0, 0.18, 1.3],
	"palm": [46, 1.6, 2.6, 0.9, 1.7, 1.2, 0.3, 0.12, 1.0],
	"ring": [64, 2.4, 1.8, 0.2, 0.8, 1.2, 0.0, 0.0, 0.5],
	"strobe": [190, 2.4, 2.8, 0.05, 0.9, 0.9, 1.0, 0.35, 1.0],
}

var show_file: Dictionary = {}
var _main: Node
var _clock := 0.0
var _mats: Array[ShaderMaterial] = []
var _lamps: Array[OmniLight3D] = []
var _shells: Array = []
var _rows := {0: [], 1: [], 2: []}  # mode -> [Transform3D, custom Color, Color]
var _rng := RandomNumberGenerator.new()


static func make(m: Node, world: Node3D, path: String) -> Node3D:
	var r := new()
	r.name = "FilmFireworks"
	r._main = m
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_error("--film-fireworks: %s is not a show" % path)
		return null
	r.show_file = data
	world.add_child(r)
	return r


func _ready() -> void:
	process_priority = 2000
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rng.seed = 2027
	_clock = -float(show_file.get("lead", 2.0))
	for s: Dictionary in show_file.get("shells", []):
		_shell(s)
	for w: Dictionary in show_file.get("words", []):
		_words(w)
	for f: Dictionary in show_file.get("fans", []):
		_fan(f)
	_pool(2, _quad(), 2)  # smoke behind, glow, then sparks, all over the post pass
	_pool(1, _quad(), 3)
	_pool(0, _ribbon(), 4)
	for i in LIGHTS:
		var l := OmniLight3D.new()
		l.omni_range = float(show_file.get("reach", 420.0))
		l.omni_attenuation = 0.7
		l.light_specular = 0.0
		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_lamps.append(l)
	print("fireworks: %d breaks, %d sparks" % [_shells.size(), (_rows[0] as Array).size()])


## The linear colour of `hex` as a basis column.
func _col(hex: String) -> Vector3:
	var c := Color(hex).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


func _spark(from: Vector3, v: Vector3, a: Vector3, b: Vector3, birth: float, life: float, drag: float, tail: float,
		wide: float, twinkle: float, pull: float) -> void:
	_rows[0].append([Transform3D(Basis(v, a, b), from), Color(birth, life, drag, tail),
			Color(wide / 4.0, twinkle, pull / 4.0, _rng.randf())])


func _shell(s: Dictionary) -> void:
	var k: Array = KINDS[str(s.get("kind", "peony"))]
	var p: Array = s["at"]
	var at := Vector3(float(p[0]), float(p[1]), float(p[2]))
	var t := float(s["t"])
	var r := float(s.get("r", 70.0))
	var a := _col(str(s.get("a", "#ffd27a")))
	var b := _col(str(s.get("b", s.get("a", "#ffd27a"))))
	var n := int(float(k[0]) * float(s.get("dense", 1.0)))
	var drag := float(k[1])
	var turn := Basis.from_euler(Vector3(_rng.randf() * TAU, _rng.randf() * TAU, 0.0))
	for i in n:
		# Evenly over a sphere (a sunflower's spiral), each a little off, as real stars are packed.
		var y := 1.0 - 2.0 * (float(i) + 0.5) / float(n)
		var ring := sqrt(1.0 - y * y)
		var g := float(i) * 2.399963
		var d := Vector3(cos(g) * ring, y, sin(g) * ring)
		if str(s.get("kind")) == "ring":
			d = Vector3(cos(TAU * float(i) / float(n)), 0.0, sin(TAU * float(i) / float(n)))
		d = (turn * d + Vector3(_rng.randfn(), _rng.randfn(), _rng.randfn()) * 0.035).normalized()
		var v := d * r * drag * (1.0 + _rng.randf_range(-1.0, 0.4) * float(k[7]))
		_spark(at, v, a, b, t, float(k[2]) * _rng.randf_range(0.82, 1.08), drag, float(k[3]), float(k[5]), float(k[6]), float(k[4]))
	if s.has("heart"):  # a second, smaller colour inside
		var h := _col(str(s["heart"]))
		for i in 50:
			var d := Vector3(_rng.randfn(), _rng.randfn(), _rng.randfn()).normalized()
			_spark(at, d * r * 0.45 * drag, h, h, t, float(k[2]) * 0.8, drag, 0.12, float(k[5]), 0.0, float(k[4]))
	_rows[1].append([Transform3D(Basis(Vector3(r * 1.9, 0, 0), a, b), at), Color(t, float(k[2]), 0, 0), Color(0, 0, 0, _rng.randf())])
	for i in 5:
		var off := Vector3(_rng.randfn(), _rng.randfn(), _rng.randfn()) * r * 0.28
		_rows[2].append([Transform3D(Basis(Vector3(r * _rng.randf_range(0.4, 0.7), 0, 0), a, a), at + off),
				Color(t + 0.1, 7.0, 0, 0), Color(0, 0, 0, _rng.randf())])
	_shells.append({"t": t, "at": at, "a": a, "b": b, "r": r, "lamp": float(k[8]), "life": float(k[2])})
	if s.has("from"):
		_rocket(Vector3(float(s["from"][0]), at.y - 200.0 if s["from"].size() < 3 else float(s["from"][2]), float(s["from"][1])), at, t)


## A shell that breaks into figures and hangs there: {"t", "at", "words", "wide" (m), "yaw" the camera's, "a", "b"}.
func _words(w: Dictionary) -> void:
	var p: Array = w["at"]
	var at := Vector3(float(p[0]), float(p[1]), float(p[2]))
	var yaw := deg_to_rad(float(w["yaw"]))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var text := str(w["words"])
	var dot := float(w.get("wide", 180.0)) / float(text.length() * 6 - 1)
	var a := _col(str(w.get("a", "#ffd890"))) * float(w.get("gain", 1.0))
	var b := _col(str(w.get("b", w.get("a", "#ffd890")))) * float(w.get("gain", 1.0))
	var t := float(w["t"])
	var drag := 3.2
	for i in text.length():
		var rows: Array = FIGURES[text[i]]
		for y in 7:
			for x in 5:
				if str(rows[y])[x] != "1":
					continue
				for q in 9:
					var off := side * ((float(i * 6 + x) - (float(text.length() * 6) - 2.0) * 0.5 + (float(q % 3) - 1.0) / 3.0) * dot) \
							+ Vector3.UP * ((3.0 - float(y) + (float(q / 3) - 1.0) / 3.0) * dot)
					_spark(at, off * drag, a, b, t, float(w.get("last", 4.6)) * _rng.randf_range(0.9, 1.1), drag, 0.10, dot * float(w.get("bold", 0.36)), 0.0, 0.0)
	_rows[1].append([Transform3D(Basis(Vector3(110.0, 0, 0), a.normalized(), b.normalized()), at), Color(t, 2.0, 0, 0), Color(0, 0, 0, 0.5)])
	_shells.append({"t": t, "at": at, "a": a.normalized(), "b": b.normalized(), "r": 60.0, "lamp": 1.2, "life": 3.0})


## The rocket that carries a shell: it slows to a near stop where the shell breaks.
func _rocket(from: Vector3, to: Vector3, t: float) -> void:
	var up := 1.5
	var drag := 0.9
	var pull := 1.0
	var f := (1.0 - exp(-drag * up)) / drag
	var v := (to - from + Vector3(0.0, 9.8 * pull / drag * (up - f), 0.0)) / f
	var gold := _col("#ffc878")
	_spark(from, v, gold, gold * 0.5, t - up, up, drag, 0.42, 0.75, 0.0, pull)
	for i in 26:  # the sparks it sheds
		var at := up * float(i) / 26.0
		var g := (1.0 - exp(-drag * at)) / drag
		var p := from + v * g + Vector3(0.0, -9.8 * pull / drag * (at - g), 0.0)
		_spark(p, Vector3(_rng.randfn(), _rng.randfn() - 3.0, _rng.randfn()) * 2.2, gold, gold * 0.3, t - up + at, 0.55, 1.5, 0.1, 0.3, 1.0, 0.6)


## A fan of comets from one point (a roof, the square): {"t", "at", "yaw", "n", "speed", "wide", "a", "b"}.
func _fan(f: Dictionary) -> void:
	var p: Array = f["at"]
	var at := Vector3(float(p[0]), float(p[1]), float(p[2]))
	var n := int(f.get("n", 7))
	var yaw := deg_to_rad(float(f.get("yaw", 0.0)))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var a := _col(str(f.get("a", "#ffd27a")))
	var b := _col(str(f.get("b", f.get("a", "#ffd27a"))))
	for i in n:
		var lean := deg_to_rad(float(f.get("wide", 35.0))) * (2.0 * float(i) / maxf(float(n - 1), 1.0) - 1.0)
		var v := (Vector3.UP * cos(lean) + side * sin(lean)) * float(f.get("speed", 75.0))
		_spark(at, v, a, b, float(f["t"]) + float(f.get("step", 0.0)) * float(i), 1.9, 0.7, 0.5, 0.9, 0.3, 1.0)


func _pool(mode: int, mesh: Mesh, order: int) -> void:
	var rows: Array = _rows[mode]
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter(&"mode", mode)
	mat.set_shader_parameter(&"gain", float(show_file.get("gain", 1.0)))
	mat.render_priority = order
	_mats.append(mat)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = rows.size()
	for i in rows.size():
		mm.set_instance_transform(i, rows[i][0])
		mm.set_instance_custom_data(i, rows[i][1])
		mm.set_instance_color(i, rows[i][2])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3.ONE * -1.0e5, Vector3.ONE * 2.0e5)
	add_child(n)


func _ribbon() -> ArrayMesh:
	var uv := PackedVector2Array()
	for i in PIECES + 1:
		uv.append(Vector2(float(i) / PIECES, 0.0))
		uv.append(Vector2(float(i) / PIECES, 1.0))
	var idx := PackedInt32Array()
	for i in PIECES:
		var o := i * 2
		idx.append_array([o, o + 1, o + 3, o, o + 3, o + 2])
	return _mesh(uv, idx)


func _quad() -> ArrayMesh:
	return _mesh(PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), PackedInt32Array([0, 1, 2, 0, 2, 3]))


func _mesh(uv: PackedVector2Array, idx: PackedInt32Array) -> ArrayMesh:
	var v := PackedVector3Array()
	v.resize(uv.size())
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return mesh


func _process(dt: float) -> void:
	if _main != null and not bool(_main.get("_started")):
		return
	# "hold": the show stands still at this second (camera tests).
	_clock = float(show_file["hold"]) if show_file.has("hold") else _clock + dt
	var lit: Array = []
	var all := Vector3.ZERO
	for s: Dictionary in _shells:
		var age := _clock - float(s["t"])
		if age < 0.0 or age > float(s["life"]):
			continue
		var c: Vector3 = (s["a"] as Vector3).lerp(s["b"], smoothstep(0.15, 0.75, age / float(s["life"])))
		c = c.lerp(Vector3.ONE, 0.6 * exp(-age * 14.0))
		var power := (exp(-age / float(s["lamp"])) + 1.2 * exp(-age * 14.0)) * float(s["r"]) / 70.0
		lit.append([power, s["at"], c])
		all += c * power
	lit.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for i in LIGHTS:
		var l := _lamps[i]
		l.visible = i < lit.size()
		if l.visible:
			var c: Vector3 = lit[i][2]
			l.position = lit[i][1]
			l.light_color = Color(c.x, c.y, c.z).linear_to_srgb()
			l.light_energy = float(lit[i][0]) * float(show_file.get("light", 2.5))
	for m in _mats:
		m.set_shader_parameter(&"clock", _clock)
		m.set_shader_parameter(&"burning", all)
