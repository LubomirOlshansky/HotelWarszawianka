class_name FilmStreet
extends Node3D
## Street level for reel takes (F 2026-12-26, the Drive reel's night in Wola): --film-street=NAME draws
## data/film_street/NAME.json at the foot of the city's own houses, for a camera at a car's height. The city is
## built for the view from above; what only a film's camera sees stays here, so a player's phone never loads or
## draws it (the script and its data are left out of exported games, and nothing exists without the flag).
##
## The data (map metres, +x east, +z south):
##   houses   street_level.gd's rows: whole fronts of real ground floors, in the race streets' kit
##   fronts   the KITS' own fronts: {k, from, to, ...}, `from` the left end seen from the street
##   things   the KITS' things or street_parts.gd stands: {k, at: [x, z], face: degrees, long, paint}
##   glows    light on the ground: {from, to, reach, paint, power}, thrown out to the street from that line; with a
##            reach of STREAK_FROM or more it is a sign's reflection on the wet road, which follows the lens
##   clear    [{line: [[x, z], ...], reach}]: the town's own trees within reach of it are taken out of the picture
##   include  more files under data/film_street, joined to this one
##
## --film-street=NAME,shoot:CAMS.json:OUT saves a picture for each camera of CAMS.json and quits:
##   [{name, eye: [x, metres over the ground, z], look: [x, metres, z], fov}]

const DIR := "res://data/film_street/"
const StreetLevel := preload("res://scripts/street_level.gd")
const StreetParts := preload("res://scripts/street_parts.gd")
## Each adds its own kinds of front and thing; the first that knows a kind draws it.
const KITS: Array[GDScript] = [preload("res://scripts/film_street_parts.gd"), preload("res://scripts/film_street_rondo.gd")]
const Models := preload("res://scripts/models.gd")
const GLOW := preload("res://shaders/film_street_glow.gdshader")
const STREAK := preload("res://shaders/film_street_streak.gdshader")
## A glow that reaches this far (m) is no shop's light on the pavement but a sign's reflection on the wet road.
const STREAK_FROM := 20.0
const LISTS: Array[String] = ["houses", "fronts", "things", "glows", "clear"]
## Seconds between two looks for sectors that came in, and the frames a picture waits for its place to load.
const POLL := 0.25
const SETTLE := 45
## The same where the last picture was taken less than NEAR m away: its streets are loaded already.
const SETTLE_NEAR := 10
const NEAR := 150.0
## Lawns by night: the game's fresh green, tuned for the view from above, glows under the lamps at a car's height.
## [ground.gdshader's own line, the film's].
const LAWN: Array[Array] = [["const vec3 GRASS_TINT = vec3(0.86, 1.0, 1.2);", "const vec3 GRASS_TINT = vec3(0.34, 0.34, 0.4);"],
		["const float GRASS_CHROMA = 0.88;", "const float GRASS_CHROMA = 0.5;"]]

var _main: Node
var _map: Node3D
var _data: Dictionary = {}
var _poll := 0.0
var _felled: Dictionary[MultiMesh, bool] = {}
var _cams: Array = []
var _out := ""
var _at := 0
var _wait := 0
var _lens: Camera3D


static func make(m: Node, map: Node3D, world: Node3D, spec: String) -> Node3D:
	var r := new()
	r.name = "FilmStreet"
	r._main = m
	r._map = map
	var v := spec.split(",")
	r._data = read(v[0])
	for part in v.slice(1):
		if part.begins_with("shoot:"):
			var bits := part.trim_prefix("shoot:").split(":")
			var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(bits[0]))
			r._cams = got if got is Array else []
			r._out = bits[1] if bits.size() > 1 else "/tmp"
	world.add_child(r)
	return r


## The record NAME with everything it includes.
static func read(id: String) -> Dictionary:
	var got: Dictionary = {}
	for key in LISTS:
		got[key] = []
	var path := DIR + id + ".json"
	if not FileAccess.file_exists(path):
		if id != "none":
			push_error("--film-street: no " + path)
		return got
	var own: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not own is Dictionary:
		push_error("--film-street: %s is not a JSON object" % path)
		return got
	for key in LISTS:
		(got[key] as Array).append_array((own as Dictionary).get(key, []))
	for more: String in (own as Dictionary).get("include", []):
		var part := read(more)
		for key in LISTS:
			(got[key] as Array).append_array(part[key])
	return got


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 3000  # the shooter's lens after every other camera
	build(self, _data, _ground)
	if not (_data["clear"] as Array).is_empty():
		_darken_lawns()
	if _out != "":
		_lens = Camera3D.new()
		_lens.near = 0.2
		_lens.far = 4000.0
		add_child(_lens)


## This run's ground shader with the film's lawns: nothing is saved.
func _darken_lawns() -> void:
	var mat := _map.get("flat_material") as ShaderMaterial if _map != null else null
	if mat == null:
		return
	var code := mat.shader.code
	for swap in LAWN:
		if not code.contains(swap[0]):
			push_error("--film-street: ground.gdshader no longer has '%s'" % swap[0])
		code = code.replace(swap[0], swap[1])
	mat.shader.code = code


func _ground(x: float, z: float) -> float:
	return float(_map.call(&"ground_height", x, z)) if _map != null and _map.has_method(&"ground_height") else 0.0


## The meshes of `data` under `parent`: one for each 120 m square, and one for its light on the ground. Returns how
## many rows named a kind that no kit has.
static func build(parent: Node3D, data: Dictionary, ground: Callable) -> int:
	var unknown := 0
	var lots: Dictionary[Vector2i, SurfaceTool] = {}
	for row: Dictionary in data["houses"]:
		StreetLevel.add_house(_lot(lots, row["from"]), row, ground)
	for row: Dictionary in data["fronts"]:
		var st := _lot(lots, row["from"])
		var frame := wall_frame(row, ground)
		if not KITS.any(func(kit: GDScript) -> bool: return kit.call("front", st, frame, row)):
			unknown += 1
			push_error("--film-street: no front '%s'" % row["k"])
	for row: Dictionary in data["things"]:
		var at: Array = row["at"]
		var xf := Transform3D(Basis(Vector3.UP, -deg_to_rad(float(row.get("face", 0.0)))), Vector3(at[0], float(ground.call(at[0], at[1])) + float(row.get("up", 0.0)), at[1]))
		var st := _lot(lots, at)
		var long := float(row.get("long", 3.0))
		var paint := Color(str(row.get("paint", "#26282c")))
		if not KITS.any(func(kit: GDScript) -> bool: return kit.call("thing", st, xf, str(row["k"]), long, paint, row)) \
				and not StreetParts.stand(st, xf, str(row["k"]), long, paint):
			unknown += 1
			push_error("--film-street: no thing '%s'" % row["k"])
	for k in lots:
		var mi := MeshInstance3D.new()
		mi.name = "Street_%d_%d" % [k.x, k.y]
		mi.mesh = lots[k].commit()
		mi.material_override = Models.material()
		parent.add_child(mi)
	_glows(parent, data["glows"], ground)
	return unknown


## A front's own frame: x along the wall from `from`, y up from the lowest ground at its foot, z out to the street.
static func wall_frame(row: Dictionary, ground: Callable) -> Transform3D:
	var a := Vector2(row["from"][0], row["from"][1])
	var b := Vector2(row["to"][0], row["to"][1])
	var right := (b - a).normalized()
	var out := Vector2(-right.y, right.x)
	var y := INF
	for k in 5:
		var p := a.lerp(b, k / 4.0) + out * 0.8
		y = minf(y, float(ground.call(p.x, p.y)))
	return Transform3D(Basis(Vector3(right.x, 0, right.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(a.x, y, a.y))


static func _lot(lots: Dictionary[Vector2i, SurfaceTool], at: Array) -> SurfaceTool:
	var k := Vector2i(floori(float(at[0]) / 120.0), floori(float(at[1]) / 120.0))
	if not lots.has(k):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		lots[k] = st
	return lots[k]


static func _glows(parent: Node3D, rows: Array, ground: Callable) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wet := SurfaceTool.new()
	wet.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row: Dictionary in rows:
		var a := Vector2(row["from"][0], row["from"][1])
		var b := Vector2(row["to"][0], row["to"][1])
		var right := (b - a).normalized()
		var reach := float(row.get("reach", 7.0))
		var out := Vector2(-right.y, right.x) * reach
		# Light spreads: the far edge is wider than the glass by a third of its reach on each side.
		var grow := right * reach * 0.35
		var c := Color(str(row.get("paint", "#ffd9a0"))).srgb_to_linear() * float(row.get("power", 0.35))
		c.a = 1.0
		if reach >= STREAK_FROM:
			var foot := (a + b) * 0.5
			# A streak is level, the street is not: it lies on the highest of the ground it crosses.
			var top := -INF
			for part: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
				var under := foot + out * part
				top = maxf(top, float(ground.call(under.x, under.y)))
			const STEPS := 10
			for i in STEPS:
				for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
					wet.set_color(c)
					wet.set_uv(Vector2(q.x, (i + q.y) / STEPS))
					wet.set_uv2(Vector2(maxf(a.distance_to(b), 1.2), reach))
					wet.add_vertex(Vector3(foot.x, top + 0.12, foot.y))
			continue
		const N := 6
		const ROWS := 3
		for r in ROWS:
			for i in N:
				var corner := func(u: float, v: float) -> void:
					var p := (a - grow * v).lerp(b + grow * v, u) + out * v
					st.set_color(c)
					st.set_uv(Vector2(u, v))
					st.add_vertex(Vector3(p.x, float(ground.call(p.x, p.y)) + 0.06, p.y))
				var u0 := float(i) / N
				var u1 := float(i + 1) / N
				var v0 := float(r) / ROWS
				var v1 := float(r + 1) / ROWS
				for q: Vector2 in [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v0), Vector2(u1, v1), Vector2(u0, v1)]:
					corner.call(q.x, q.y)
	_light_mesh(parent, "Glows", st, GLOW)
	_light_mesh(parent, "Streaks", wet, STREAK)


## One mesh of added light over the finished ground; none when nothing was put in it.
static func _light_mesh(parent: Node3D, title: String, st: SurfaceTool, shader: Shader) -> void:
	var mesh := st.commit()
	if mesh.get_surface_count() == 0:
		return
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = 1  # over the post pass, as the car's beams
	var mi := MeshInstance3D.new()
	mi.name = title
	mi.mesh = mesh
	mi.material_override = mat
	mi.extra_cull_margin = 90.0  # a streak grows out of its foot in the shader
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _process(dt: float) -> void:
	_poll -= dt
	if _poll <= 0.0:
		_poll = POLL
		_fell(_map)
	if _out != "":
		_shoot()


## The town's trees by the `clear` lines go: their crowns are made for the view from above and hang like
## balloons at a car's height. Looks through what is loaded now; a sector that comes in later is met next time.
func _fell(under: Node) -> void:
	if (_data["clear"] as Array).is_empty() or _map == null or not "cut_materials" in _map:
		return
	var leaves: Shader = _map.leaf_material.shader
	for node: Node in under.find_children("*", "MultiMeshInstance3D", true, false):
		var batch := node as MultiMeshInstance3D
		var mat := batch.material_override as ShaderMaterial
		if mat == null or mat.shader != leaves or batch.multimesh == null or batch.multimesh in _felled:
			continue
		var mm := batch.multimesh
		_felled[mm] = true
		for i in mm.instance_count:
			var at := mm.get_instance_transform(i)
			if _cleared(Vector2(at.origin.x, at.origin.z)):
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), at.origin))


func _cleared(p: Vector2) -> bool:
	for row: Dictionary in _data["clear"]:
		var line: Array = row["line"]
		var reach := float(row["reach"])
		for i in line.size() - 1:
			var a := Vector2(line[i][0], line[i][1])
			var b := Vector2(line[i + 1][0], line[i + 1][1])
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < reach:
				return true
	return false


func _shoot() -> void:
	if not bool(_main.get("_started")):
		return
	if _at >= _cams.size():
		get_tree().quit()
		return
	var c: Dictionary = _cams[_at]
	var e: Array = c["eye"]
	var l: Array = c["look"]
	# The city streams round the game's own camera: it is sent along.
	_main.set("_free_cam_at", Vector3(e[0], _ground(e[0], e[2]), e[2]))
	_lens.make_current()
	_lens.fov = float(c.get("fov", 60.0))
	_lens.look_at_from_position(Vector3(e[0], _ground(e[0], e[2]) + float(e[1]), e[2]), Vector3(l[0], _ground(l[0], l[2]) + float(l[1]), l[2]))
	_wait += 1
	var near := false
	if _at > 0:
		var last: Array = _cams[_at - 1]["eye"]
		near = Vector2(last[0], last[2]).distance_to(Vector2(e[0], e[2])) < NEAR
	if _wait >= (SETTLE_NEAR if near else SETTLE):
		_wait = 0
		_lens.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, c["name"]])
		print("film_street: %s" % c["name"])
		_at += 1
