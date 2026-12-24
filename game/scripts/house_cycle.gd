class_name HouseCycle
extends Node
## TEST BRANCH ONLY, never merged: `--house-cycle[=SECONDS]` draws the city's houses with one shader variant
## after another, SECONDS each (default 20), so one start on the Nothing Phone tells which lines of the
## building shader throw its pixels away. The variant's name stands in the picture and in the log
## ("house-cycle: 03 nodiscard"). `--house-cycle=20:paint,const` runs only those.

const LIST: PackedStringArray = ["asis", "plainvert", "nobias", "const", "paint", "nodiscard", "onediscard", "nobayer",
		"uniform", "unibayer", "notable", "plainuni", "b21", "simple", "nocut", "notunnel", "noghost", "nofade", "nofront",
		"noshadowtest", "noflat", "specular", "nolandmark", "nohouse", "noroof", "nosnow", "cullback", "todayconst",
		"todaynodiscard", "todayuni", "todayplain", "lite7c", "todaylite", "today", "asis"]
const SEVENC := "res://shaders/old_adreno/lite7c.gdshader"

static var seconds := 0.0
static var names: PackedStringArray = LIST

var look: ShaderMaterial
var _at := -1
var _left := 0.0
var _label := Label.new()
var _frames := 0


static func read(value: String) -> void:
	var parts := value.split(":")
	seconds = maxf(float(parts[0]), 0.5) if parts[0] != "" else 20.0
	if parts.size() > 1:
		names = parts[1].split(",")


static func start(tree_root: Node, material: ShaderMaterial) -> void:
	if tree_root.has_node("HouseCycle"):
		return
	var me := HouseCycle.new()
	me.name = "HouseCycle"
	me.look = material
	tree_root.add_child.call_deferred(me)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	_label.position = Vector2(60, 60)
	_label.add_theme_font_size_override("font_size", 48)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 12)
	layer.add_child(_label)
	_left = seconds


func _process(delta: float) -> void:
	_left -= delta
	_frames += 1
	if _left > 0.0:
		return
	if _at >= 0:
		print("house-cycle: %02d %s ends, %.1f fps" % [_at, names[_at], _frames / seconds])
	_left = seconds
	_frames = 0
	_at += 1
	if _at >= names.size():
		print("house-cycle: all done")
		_label.text = "all done"
		set_process(false)
		return
	var made := Shader.new()
	var tables := {}
	made.code = code_of(names[_at], tables)
	look.shader = made
	for table: String in tables:
		look.set_shader_parameter(table, tables[table])
	_label.text = "%02d %s" % [_at, names[_at]]
	print("house-cycle: ", _label.text)


static func _swap(code: String, from: String, to: String) -> String:
	if not code.contains(from):
		push_error("house-cycle: not found: " + from)
	return code.replace(from, to)


## The part of `code` between the lines `from` and `to` (the second stays) taken out.
static func _without(code: String, from: String, to: String) -> String:
	var a := code.find(from)
	var b := code.find(to, a)
	if a < 0 or b < 0:
		push_error("house-cycle: no part: " + from)
		return code
	return code.substr(0, a) + code.substr(b)


## The HOUSE_* tables as uniforms (their numbers go to `tables`), not constants the shader indexes.
static func _tables_out(code: String, tables: Dictionary) -> String:
	var line := RegEx.create_from_string("(?m)^const vec4 (HOUSE_[A-Z]+)\\[(\\d+)\\] = vec4\\[\\d+\\]\\((.*)\\);$")
	var row := RegEx.create_from_string("vec4\\(([^)]*)\\)")
	for found in line.search_all(code):
		var rows := PackedVector4Array()
		for one in row.search_all(found.get_string(3)):
			var n := one.get_string(1).split_floats(",")
			rows.append(Vector4(n[0], n[1], n[2], n[3]))
		tables[found.get_string(1)] = rows
		code = code.replace(found.get_string(), "uniform vec4 %s[%s];" % [found.get_string(1), found.get_string(2)])
	if tables.is_empty():
		push_error("house-cycle: no tables")
	return code


## The dither's 4 x 4 pattern worked out, not read from a table.
static func _bayer_out(code: String) -> String:
	code = _swap(code, "BAYER[p.y * 4 + p.x]", "bayer(p)")
	return _swap(code, "void fragment() {\n", "float bayer(ivec2 p) {\n\tivec2 a = p % 2;\n\tivec2 b = (p / 2) % 2;\n"
			+ "\treturn float(4 * ((a.x ^ a.y) * 2 + a.y) + (b.x ^ b.y) * 2 + b.y);\n}\n\nvoid fragment() {\n")


static func code_of(variant: String, tables: Dictionary) -> String:
	var lite := GpuQuirks.lite_code((load(GpuQuirks.BUILDING) as Shader).code)
	match variant:
		"b21":
			return _swap((load("res://shaders/old_adreno/b21.gdshader") as Shader).code, "cull_disabled;", "cull_disabled, specular_disabled;")
		"simple":
			return (load("res://shaders/old_adreno/simple.gdshader") as Shader).code
		"todaynodiscard":
			return _swap(lite, "discard;", ";")
		"todayplain":
			return _swap(lite, "\tPOSITION = PROJECTION_MATRIX * view;\n\tPOSITION.z *= 1.0 + 0.18 * bias * lens;\n", "")
		"todayuni":
			return _tables_out(lite, tables)
		"todayconst":
			lite = lite.strip_edges(false, true)
			return lite.left(lite.length() - 1) + "\tALBEDO = ALBEDO * 0.001 + vec3(0.9, 0.4, 0.1);\n}\n"
	if variant == "today":
		return (load(GpuQuirks.BUILDING) as Shader).code
	if variant == "todaylite":
		return GpuQuirks.lite_code((load(GpuQuirks.BUILDING) as Shader).code)
	if variant == "lite7c":
		return (load(SEVENC) as Shader).code
	var code := (load(GpuQuirks.OLD_BUILDING) as Shader).code
	var cut := "\t\tif (cut) {\n\t\t\tdiscard;\n"
	var fade := "threshold < fade * 0.92))) {\n\t\t\t\tdiscard;\n"
	var tunnel := "world_pos.y > tunnel_cut.w - 1.0))) {\n\t\t\tdiscard;\n"
	var full := "if (fade > 0.01) {\n\t\t\t\tdiscard;\n"
	var ghost := "threshold < fade * (1.0 - ghost_keep)) {\n\t\t\tdiscard;\n"
	var head := "void fragment() {\n"
	match variant:
		"paint", "onediscard":
			code = _swap(code, head, head + "\tvec3 paint = vec3(0.0);\n")
			code = _swap(code, cut, cut.replace("discard;", "paint = vec3(1.0, 0.0, 0.0);"))
			code = _swap(code, fade, fade.replace("discard;", "paint = vec3(1.0, 1.0, 0.0);"))
			code = _swap(code, tunnel, tunnel.replace("discard;", "paint = vec3(0.0, 0.0, 1.0);"))
			code = _swap(code, full, full.replace("discard;", "paint = vec3(0.0, 1.0, 1.0);"))
			code = _swap(code, ghost, ghost.replace("discard;", "paint = vec3(1.0, 0.0, 1.0);"))
			var last := "\tif (paint.r + paint.g + paint.b > 0.5) {\n\t\t%s\n\t}\n}" % (
					"discard;" if variant == "onediscard" else "ALBEDO = vec3(0.0);\n\t\tEMISSION = paint;")
			code = code.strip_edges(false, true)
			code = code.left(code.length() - 1) + last + "\n"
		"uniform":
			code = _tables_out(code, tables)
		"nobayer":
			code = _bayer_out(code)
		"unibayer":
			code = _bayer_out(_tables_out(code, tables))
		"notable":
			var index := RegEx.create_from_string("(HOUSE_[A-Z]+)\\[t\\]")
			code = index.sub(code, "$1[2]", true)
			code = _swap(code, "HOUSE_D[clamp(int((sx - 1.0) * 16.0 + 0.004), 0, 15)]", "HOUSE_D[2]")
		"const":
			code = code.left(code.find(head)) + head + "\tALBEDO = vec3(0.9, 0.4, 0.1);\n}\n"
		"plainvert":
			code = _swap(code, "\tPOSITION = PROJECTION_MATRIX * view;\n", "")
		"nobias":
			code = _swap(code, "float(all(bvec2(style_x > 10.135, style_x < 10.20))) * 0.155", "0.0")
		"plainuni":
			code = _bayer_out(_tables_out(code, tables))
			code = _swap(code, "\tPOSITION = PROJECTION_MATRIX * view;\n", "")
		"nodiscard":
			code = _swap(code, "discard;", ";")
		"notunnel":
			code = _swap(code, tunnel, tunnel.replace("discard;", ";"))
			code = _swap(code, "vec2 tunnel = tunnel_test(world_pos);", "vec2 tunnel = vec2(1e4);")
		"nocut":
			code = _swap(code, cut, cut.replace("discard;", ";"))
		"noghost":
			code = _swap(code, ghost, ghost.replace("discard;", ";"))
			code = _swap(code, full, full.replace("discard;", ";"))
		"nofade":
			code = _swap(code, fade, fade.replace("discard;", ";"))
		"nofront":
			code = _swap(code, "!FRONT_FACING", "false")
		"noshadowtest":
			code = _swap(code, "if (!IN_SHADOW_PASS) {", "{")
		"noflat":
			code = _swap(code, "varying flat float style_x;", "varying float style_x;")
		"specular":
			code = _swap(code, "cull_disabled, specular_disabled", "cull_disabled")
		"cullback":
			code = _swap(code, "cull_disabled", "cull_back")
		"nolandmark":
			code = _swap(code, "col = landmark(mode, fract(style_x), col, UV, style.y, walls, world_pos, glow, cut);", "cut = false;")
		"nohouse":
			code = _swap(code, "col = house_facade(t, col, UV.x, UV.y, sd, style.y, px, sf, glow);", "")
			code = _swap(code, "col = old_town_facade(col, UV.x, UV.y, sd, style.y, glow);", "")
			code = _swap(code, "col = facade(col, UV.x, UV.y, style_x, style.y, COLOR.a < 0.75, sf, glow);", "")
		"noroof":
			code = _swap(code, "col = roof_surface(col, COLOR.rgb, normalize(world_n), style_x);", "")
		"nosnow":
			code = _swap(code, "if (snow_cover > 0.001) {", "if (false) {")
	return code
