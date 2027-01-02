extends SceneTree
## The Adreno 6xx shader budget (2026-11-08, gpu_quirks.gd): that GPU's Vulkan driver fails to link
## a pipeline once the fragment stage's control flow is too big, and the mesh then doesn't draw
## (the Nothing Phone 1 drew no ground, roads or buildings). Measured on the phone with a probe app,
## one change at a time: every `if`, loop, early `return`, short-circuit `&&` / `||` and function
## call adds to it (each call counts its callee's whole body again, as the driver inlines it); a
## plain ternary, all() / any(), step() / mix() and straight-line maths don't. Godot's own lighting
## code shares the limit, so a lit shader has less room than an unshaded one, and building.gdshader's
## lite copy (no specular lobe) more than ground.gdshader.
##
## This estimates that cost from the source (includes resolved, comments dropped). The estimate
## also counts ternaries. It checks the spatial shaders in res://shaders and its Blocks directory,
## plus the generated lite building shader. The budgets sit a little under the first count that failed on the phone:
## ground.gdshader passed at 275 and failed at 285 (lit), building's lite copy passed at 508 and
## failed at 518, led_screen.gdshader (unshaded) passes at 309.
## Prints each shader's cost and `check_shader_budget: OK`, else the shaders over and exit 1.
##   godot --headless --path game --script res://tools/check_shader_budget.gd

const DIR := "res://shaders/"
const GPU_QUIRKS := preload("res://scripts/gpu_quirks.gd")
const BLOCKS_SHADERS := [GPU_QUIRKS.BLOCKS_BUILDING, GPU_QUIRKS.BLOCKS_GROUND, "res://shaders/blocks/foliage.gdshader"]
const OLD_COSTS := {GPU_QUIRKS.OLD_GROUND: 252, GPU_QUIRKS.OLD_BUILDING: 418}
const LIT_BUDGET := 260
const UNSHADED_BUDGET := 320
## building.gdshader runs as its lite copy on these GPUs (gpu_quirks.gd).
const BUDGETS := {"building.gdshader": 386}
const BUILDING_SINGLE_CALLS := ["ghost_fade", "glass_wall"]
## W4 of the walls look (docs/design/walls-true-to-life.md 6.4): panel.gdshader keeps well under the
## lit budget (the panels are the one light fence; a fence that fails to link draws nothing).
## Świętokrzyski's profile uses the branch freed by the membrane gain. Keep the 418 baseline.
## Shaders for filming from the project, which no exported game carries: each must be in the
## exclude_filter of every export preset, and then no phone ever links it.
const FILM_ONLY := ["film_car.gdshader", "promo_glow.gdshader", "promo_mist.gdshader", "promo_pane.gdshader"]
## The scripts of the same kind.
const FILM_SCRIPTS := ["film_car.gd", "film_riders.gd", "promo_reel_mlotek.gd", "promo_dance.gd", "promo_mist.gd"]
## The largest const table either building shader may hold (build 21 shipped 16-row ones). The 64-row
## glass tables cost 0.88 ms of GPU on the Galaxy A56 (2026-12-23).
const TABLE_ROWS := 16
const NO_GLASS := "#define NO_GLASS_TABLES\n"
## Keep the Blocks polish within the existing fragment control-flow cost.
const CAPS := {"building.gdshader": 419, "panel.gdshader": 200, "chain_front.gdshader (Blocks)": 37,
		"blocks/building.gdshader": 131, "blocks/foliage.gdshader": 38, "blocks/ground.gdshader": 138}

var _func := RegEx.create_from_string("(?m)^[a-z][A-Za-z0-9_]*\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*\\([^;{]*\\)\\s*\\{")
var _flow := RegEx.create_from_string("\\bif\\s*\\(|\\bfor\\s*\\(|\\bwhile\\s*\\(|\\breturn\\b|\\?|&&|\\|\\|")
var _call := RegEx.create_from_string("\\b([A-Za-z_][A-Za-z0-9_]*)\\s*\\(")


func _init() -> void:
	var over: PackedStringArray = []
	var files := DirAccess.get_files_at(DIR)
	for file in DirAccess.get_files_at(DIR.path_join("blocks")):
		files.append("blocks/" + file)
	var building_file := GPU_QUIRKS.BUILDING.get_file()
	if not files.has(building_file):
		over.append("%s is missing" % building_file)
	for path: String in BLOCKS_SHADERS:
		if not files.has(path.trim_prefix(DIR)):
			over.append("%s is missing from the shader budget" % path.trim_prefix(DIR))
	for f in files:
		if not f.ends_with(".gdshader"):
			continue
		var code := _strip(_resolve(DIR + f, {}))
		# The source as the compiler sees it: blocks its defines switch off are not in it.
		var variants := {f: preprocess(code)}
		if f == "windscreen.gdshader":
			var simple := preprocess("#define SIMPLE_GLASS\n" + code)
			variants[f + " (Low / Blocks)"] = simple
			if simple.contains("hint_screen_texture") or simple.contains("hint_depth_texture") or simple.contains("textureLod("):
				over.append("Low and Blocks windscreen must paint drops without screen or depth reads")
		if DIR + f == GPU_QUIRKS.CHAIN_FRONT:
			var blocks := preprocess(GPU_QUIRKS.BLOCKS_FRONT_DEFINE + "\n" + code)
			variants[f + " (Blocks)"] = blocks
			if not blocks.contains("render_mode unshaded") or blocks.contains("BAYER["):
				over.append("chain_front.gdshader (Blocks) needs unshaded lighting and arithmetic dither")
			var wall := preprocess(_strip(_resolve(GPU_QUIRKS.BLOCKS_BUILDING, {})))
			var threshold := "if (dither < BLOCK_GHOST_THRESHOLD(fade, ghost_keep))"
			var definition := "#define BLOCK_GHOST_THRESHOLD(fade, keep)"
			if not blocks.contains(threshold) or not wall.contains(threshold) \
					or not blocks.contains(definition) or not wall.contains(definition):
				over.append("Blocks walls and storefronts must use the shared ghost discard threshold")
		if f == building_file:
			var preview := GPU_QUIRKS.WINDOW_PREVIEW_DEFINE + "\n"
			variants[f + " (window preview)"] = preprocess(preview + code)
			if code.count(GPU_QUIRKS.BUILDING_MODE) != 1:
				over.append("%s must have exactly one lite anchor \"%s\"" % [f, GPU_QUIRKS.BUILDING_MODE])
			else:
				var lite := GPU_QUIRKS.lite_code(code)
				if lite == code or not lite.contains(GPU_QUIRKS.BUILDING_LITE_MODE):
					over.append("gpu_quirks.gd did not apply the lite render mode to %s" % f)
				variants[f + " (lite)"] = preprocess(lite)
				variants[f + " (lite window preview)"] = preprocess(preview + lite)
				over.append_array(_glass_variant_problems(code, variants[f], variants[f + " (lite)"]))
		for label: String in variants:
			var source: String = variants[label]
			# Check the A13 sampler rule on both source variants.
			var sampler := aniso_repeat(source)
			if not sampler.is_empty():
				over.append("%s samples %s anisotropically with repeat_enable (the A13 has no slot for it)" % [label, sampler])
			if f == building_file:
				var calls := _func.sub(source, "", true)
				for callee: String in BUILDING_SINGLE_CALLS:
					var pattern := RegEx.create_from_string("\\b" + callee + "\\s*\\(")
					var count := pattern.search_all(calls).size()
					if count != 1:
						over.append("%s has %d call sites for %s, expected one" % [label, count, callee])
			# Upscaling runs at display resolution. It must reuse the container's
			# source texture with one tap and no screen copy.
			if label == "upscale.gdshader":
				if source.count("texture(TEXTURE,") != 1 or source.contains("hint_screen_texture") or _flow.search(source) != null:
					over.append("upscale.gdshader must be branchless and use one viewport texture sample")
			if not source.contains("shader_type spatial"):
				continue
			if f in FILM_ONLY:
				over.append_array(_shipped_in("shaders/" + f))
				print("%s: videos only, left out of every export" % label)
				continue
			var unshaded := RegEx.create_from_string("render_mode[^;]*\\bunshaded\\b").search(source) != null
			var budget: int = BUDGETS.get(f, UNSHADED_BUDGET if unshaded else LIT_BUDGET)
			var cost := fragment_cost(source)
			print("%s: %d of %d%s" % [label, cost, budget, " (unshaded)" if unshaded else ""])
			if cost > budget:
				over.append("%s %d > %d" % [label, cost, budget])
			var cap := int(CAPS.get(label, CAPS.get(f, 0)))
			if cap > 0 and cost >= cap:
				over.append("%s %d, its cap is under %d" % [label, cost, cap])
	for f: String in FILM_SCRIPTS:
		over.append_array(_shipped_in("scripts/" + f))
	# The frozen copies old Adrenos draw: neither they nor the includes they share may grow (each links on
	# the Nothing Phone 1 at exactly this cost).
	for path: String in OLD_COSTS:
		over.append_array(_table_problems(path))
		var source := _strip(_resolve(path, {}))
		var variants := {path.trim_prefix(DIR): source}
		if path == GPU_QUIRKS.OLD_BUILDING:
			variants[path.trim_prefix(DIR) + " (window preview)"] = GPU_QUIRKS.WINDOW_PREVIEW_DEFINE + "\n" + source
		for label: String in variants:
			var old_cost := fragment_cost(preprocess(variants[label]))
			print("%s: %d of %d (old Adrenos)" % [label, old_cost, OLD_COSTS[path]])
			if old_cost > int(OLD_COSTS[path]):
				over.append("%s %d > %d" % [label, old_cost, OLD_COSTS[path]])
	over.append_array(_unknown_ground_ids())
	if not GPU_QUIRKS.is_old_adreno("Adreno (TM) 642L") or not GPU_QUIRKS.is_old_adreno("adreno (tm) 642l") or GPU_QUIRKS.is_old_adreno("Adreno (TM) 740") \
			or GPU_QUIRKS.is_old_adreno("Apple A13 GPU") or GPU_QUIRKS.is_old_adreno("Mali-G78"):
		over.append("gpu_quirks.gd is_old_adreno picks the wrong GPUs")
	if over.is_empty():
		print("check_shader_budget: OK")
		quit(0)
	else:
		print("check_shader_budget: %d over: %s" % [over.size(), "; ".join(over)])
		quit(1)


## The ground layers the builder lays (map_builder.gd L_*) that a ground shader never names. The frozen old
## Adreno copy missed the wheel tracks and gutters (24, 25), which would draw as flat bands there (2026-12-24).
func _unknown_ground_ids() -> PackedStringArray:
	var out: PackedStringArray = []
	var ids := RegEx.create_from_string("(?m)^const (L_[A-Z_]+)\\s*:?=\\s*([0-9]+)\\.0").search_all(
			FileAccess.get_file_as_string("res://scripts/map_builder.gd"))
	if ids.is_empty():
		out.append("no L_* ground layers found in map_builder.gd")
	for path: String in [GPU_QUIRKS.GROUND, GPU_QUIRKS.OLD_GROUND]:
		var code := _strip(FileAccess.get_file_as_string(path))
		for m in ids:
			# 0 is the bare ground, which the shaders take with the negative ids.
			var named := "\\bid <= 0\\b" if m.get_string(2) == "0" else "\\bid == %s\\b" % m.get_string(2)
			if RegEx.create_from_string(named).search(code) == null:
				out.append("%s does not know %s (%s)" % [path.trim_prefix(DIR), m.get_string(1), m.get_string(2)])
	return out


## The export presets that would carry a videos-only shader.
func _shipped_in(f: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var cfg := ConfigFile.new()
	if cfg.load("res://export_presets.cfg") != OK:
		return PackedStringArray(["export_presets.cfg does not load"])
	for s in cfg.get_sections():
		if cfg.has_section_key(s, "exclude_filter") \
				and not String(cfg.get_value(s, "exclude_filter")).split(",").has(f):
			out.append("%s is for videos only, but export \"%s\" carries it" % [f, cfg.get_value(s, "name", s)])
	return out


func _glass_variant_problems(code: String, full: String, lite: String) -> PackedStringArray:
	var problems: PackedStringArray = []
	for name in ["lived_in_room", "office_rank ="]:
		if not full.contains(name) or lite.contains(name):
			problems.append("building.gdshader: %s must be present only in the full source" % name)
	# The tower glass is switched off by one define, and stays whole behind it.
	if code.count(NO_GLASS) != 1:
		problems.append("building.gdshader must have exactly one \"%s\"" % NO_GLASS.strip_edges())
	var glass := preprocess(code.replace(NO_GLASS, ""))
	for name in ["glass_mode", "glass_reflection", "glass_lines", "GLASS_OPTICS", "GLASS_MODULE"]:
		if not glass.contains(name):
			problems.append("building.gdshader: %s is gone from behind NO_GLASS_TABLES" % name)
		if full.contains(name) or lite.contains(name):
			problems.append("building.gdshader: %s must be compiled out" % name)
	if not glass.contains("if (all(bvec2(profile > 0, glass_mode > 0)))"):
		problems.append("building.gdshader: A2 optics must require both a pilot tag and glass_mode > 0")
	if not glass.contains("profile = tag;") or not glass.contains("GLASS_MODULE[profile]"):
		problems.append("building.gdshader: the tower night pattern needs the measured pilot profile")
	# A const table indexed per pixel costs GPU time, on any phone, whoever adds it.
	var table := RegEx.create_from_string("(?m)^const\\s+\\w+\\s+(\\w+)\\s*\\[(\\w+)\\]")
	for variant: Array in [["full", full], ["lite", lite]]:
		for m in table.search_all(variant[1]):
			if not m.get_string(2).is_valid_int() or int(m.get_string(2)) > TABLE_ROWS:
				problems.append("building.gdshader (%s): const table %s[%s] is over %d rows" % [variant[0], m.get_string(1), m.get_string(2), TABLE_ROWS])
	return problems


## The text with its #ifdef / #ifndef blocks resolved by its own #defines.
static func preprocess(code: String) -> String:
	var defined := {}
	var live: Array[bool] = []  # one per open block
	var out: PackedStringArray = []
	for line in code.split("\n"):
		var words := line.strip_edges().split(" ", false)
		var head := words[0] if words.size() > 0 else ""
		if head == "#ifdef" or head == "#ifndef":
			live.append(defined.has(words[1]) == (head == "#ifdef"))
		elif head == "#else":
			live[-1] = not live[-1]
		elif head == "#endif":
			live.pop_back()
		elif not live.has(false):
			if head == "#define":
				defined[words[1].get_slice("(", 0)] = true
			out.append(line)
	return "\n".join(out)


## The iPhone 11's GPU (A13, Metal without argument buffers) has 16 sampler slots in a stage, and
## Godot 4.7.2 puts its anisotropic repeat sampler in slot 17: a shader or material sampling that way
## makes Metal reject the pipeline and the surface draws black (3D padel's court, 2026-12-18; measured
## on the phone: the same texture with clamp, or wrapped by hand with fract() and textureGrad(),
## passes). Returns the first such uniform's name, else "". Materials set in code follow the same rule
## (texture_repeat off with an anisotropic filter); check_padel3d_flow walks the built court for it.
static func aniso_repeat(code: String) -> String:
	var re := RegEx.create_from_string("uniform\\s+sampler2D\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*:([^;]*)")
	for m in re.search_all(code):
		var hints := m.get_string(2)
		if hints.contains("anisotropic") and hints.contains("repeat_enable"):
			return m.get_string(1)
	return ""


## The control-flow cost of fragment() with every call inlined.
func fragment_cost(code: String) -> int:
	var bodies := {}
	for m in _func.search_all(code):
		var depth := 1
		var i := m.get_end()
		while depth > 0 and i < code.length():
			var c := code[i]
			if c == "{":
				depth += 1
			elif c == "}":
				depth -= 1
			i += 1
		bodies[m.get_string(1)] = code.substr(m.get_end(), i - m.get_end())
	if not bodies.has("fragment"):
		return 0
	return _cost("fragment", bodies, {})


## The old Adrenos' building copy holds no const table, and gives a uniform to every one building.gdshader
## has. With const tables indexed per pixel the Nothing Phone 1 links the shader and draws no house, with no
## error anywhere (2026-12-24), so only this check can tell.
func _table_problems(path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	if path != GPU_QUIRKS.OLD_BUILDING:
		return out
	var code := _strip(_resolve(path, {}))
	for found in RegEx.create_from_string("\\bconst\\s+\\w+\\s+(\\w+)\\s*\\[").search_all(code):
		out.append("%s indexes a const table, %s: old Adrenos then draw no house; make it a uniform or work it out" % [path, found.get_string(1)])
	var rows: Dictionary = GPU_QUIRKS.house_rows(FileAccess.get_file_as_string(GPU_QUIRKS.BUILDING))
	for found in RegEx.create_from_string("uniform vec4 (HOUSE_[A-Z]+)\\[(\\d+)\\]").search_all(code):
		var table := found.get_string(1)
		if not rows.has(table) or (rows[table] as PackedVector4Array).size() != int(found.get_string(2)):
			out.append("%s asks for %s[%s], building.gdshader has no such table" % [path, table, found.get_string(2)])
	# A vector read at an index worked out per pixel (OpVectorExtractDynamic), 2027-01-02's other suspect.
	for file: String in [path, GPU_QUIRKS.BUILDING]:
		if RegEx.create_from_string("vec[234]\\([^()]*\\)\\[(?![0-9]+\\])").search(_strip(_resolve(file, {}))) != null:
			out.append("%s reads a vector at an index of its own; use PICK4" % file)
	var bits := RegEx.create_from_string("uniform ivec4 SIGN_BITS\\[(\\d+)\\]").search(code)
	if bits == null or int(bits.get_string(1)) != GPU_QUIRKS.SIGN_ROWS \
			or GPU_QUIRKS.sign_rows(FileAccess.get_file_as_string(GPU_QUIRKS.BUILDING)).size() != GPU_QUIRKS.SIGN_ROWS * 4:
		out.append("%s and building.gdshader disagree on the signs' masks (SIGN_BITS)" % path)
	# A long sum of masks picked by comparing is how the words took every house away on the Nothing Phone.
	var sums := RegEx.create_from_string("ivec4\\([0-9, ]+\\)").search_all(code).size()
	if sums > 0:
		out.append("%s picks %d rows of literal masks one by one; read them from a uniform table" % [path, sums])
	return out


func _cost(name: String, bodies: Dictionary, memo: Dictionary) -> int:
	if memo.has(name):
		return memo[name]
	memo[name] = 0  # no recursion in GLSL; this only guards a parse slip
	var body: String = bodies[name]
	var n := _flow.search_all(body).size()
	for m in _call.search_all(body):
		var callee := m.get_string(1)
		if bodies.has(callee):
			n += 1 + _cost(callee, bodies, memo)
	memo[name] = n
	return n


## The shader's text with its #includes in place (each file once, as the include guards do).
func _resolve(path: String, seen: Dictionary) -> String:
	if seen.has(path):
		return ""
	seen[path] = true
	var out := ""
	for line in FileAccess.get_file_as_string(path).split("\n"):
		var t := line.strip_edges()
		if t.begins_with("#include"):
			out += _resolve(t.get_slice("\"", 1), seen) + "\n"
		else:
			out += line + "\n"
	return out


func _strip(code: String) -> String:
	code = RegEx.create_from_string("(?s)/\\*.*?\\*/").sub(code, "", true)
	return RegEx.create_from_string("//[^\\n]*").sub(code, "", true)
