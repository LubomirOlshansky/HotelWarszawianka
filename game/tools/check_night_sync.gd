extends SceneTree
## The night lighting's layers agree with its one clock (night system audit 2026-11-30, PR 1;
## docs/architecture/night.md). time_of_day.gd alone writes the shader globals `lights_on`,
## `daylight`, `sky_colour`, `night_share`, `night_hours`, `night_sky` and the glass sky endpoints;
## the night's numbers live
## in night_look.gd (NightLook, PR 2). The layers below the clock (shaders, the builder, the sheet
## tools) may still copy a few of them, and this check holds every copy to the table's own value,
## read from NightLook or parsed from the files rather than written here, so a retune of the table
## fails the check until the copies follow it. No map, no renderer.
##   a. one writer: `global_shader_parameter_set` of the globals only in time_of_day.gd, and
##      time_of_day.gd sets each of them
##   b. the Evening base has no copies: building.gdshader defines HOUR_SHARE as `night_hours`, no
##      shader divides `night_share` by a number or writes the Evening's three shares in a row,
##      time_of_day.gd's first `night_share` is NightLook.PHASES[NightLook.EVENING], project.godot's
##      `night_share` default equals that row and its `night_hours` default is (1, 1, 1, 0)
##   c. the sheet tools name the night clock's phases, never write them as numbers (audit PR 4): no
##      numeric `--night-share=` in tools/*.sh (a numeric pin stays legal on the command line, for a
##      one-off experiment), every `--night-phase=NAME` there is a NightLook.NAMES entry, closeups'
##      `dusk` row passes `dusk` and its `dead` row `dead`; and a fixed look started without
##      --clock= pins its own phase (time_of_day.gd fixed_phase: Dusk the dusk, Dawn the dawn, Night
##      and Day the Evening)
##   d. a .gdshader that uses one of these names includes night.gdshaderinc (directly or through
##      another include) or declares that name `global uniform`, never a plain `uniform`
##   e. a shader that rolls lit windows reads the night clock: `night_share`, or `night_hours`
##      (time_of_day.gd, the one writer, derives it from night_share; map_edge.gdshader reads it
##      since audit PR 3), WINDOW_EXCEPTIONS aside (empty since PR 3)
##   f. no shader copies the Night look's sky colour as a literal (SKY_EXCEPTIONS, empty since PR 2:
##      the `night_sky` global carries it), and project.godot's `night_sky` default is that colour
##      made linear
##   g. the street lamps: night.gdshaderinc's STREET_WARM, STREET_WARM_POOL and LED equal NightLook's,
##      map_builder.gd's WARM_GLOW and LED_GLOW are NightLook's, and the families hold: warm
##      (r >= g >= b), LED cool (b >= g >= r)
##   h. scripts that test `lights_on` against a number or as a truth value (`not tod.lights_on`,
##      `bool(...lights_on)`) to ask "is it night": none outside time_of_day.gd, whose `lit()` and
##      `is_night()` they call (audit PR 3); no file above PREDICATES (empty since PR 3).
##      Gameplay also uses `is_night()` in place of testing the clock's fixed Night mode.
##   i. every glass roof's albedo fades with the clock's light level through sunset.
##   j. buildings, actors and foliage fade their cloud shade in rain and skip it at night.
##   k. A2 glass uses the graded linear sky, caps the added pane luminance and keeps navy in range.
## The clock rules' helpers read text only; `_selftest` feeds them broken text first and fails the check
## when a rule would not fire. Prints `check_night_sync: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_night_sync.gd

const TOD := preload("res://scripts/time_of_day.gd")
const Models := preload("res://scripts/models.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Access := preload("res://scripts/access.gd")
const LANDMARKS := preload("res://scripts/landmarks.gd")
const SKYLINE := preload("res://scripts/landmarks/skyline.gd")
const SELF := "res://tools/check_night_sync.gd"
const GLASS_SKY := ["glass_sky_top", "glass_sky_bottom"]
const GLOBALS := ["lights_on", "daylight", "sky_colour", "night_share", "night_hours", "night_sky",
		"glass_sky_top", "glass_sky_bottom"]
const BUILDING := "res://shaders/building.gdshader"
const OLD_ADRENO := "res://shaders/old_adreno/"
const NIGHT_INC := "res://shaders/night.gdshaderinc"
const BUILDER := "res://scripts/map_builder.gd"
const TOD_PATH := "res://scripts/time_of_day.gd"
## Shaders whose windows are lit at every hour (rule e). Empty since audit PR 3: map_edge.gdshader's
## windows follow the homes' hours (night_hours.x).
const WINDOW_EXCEPTIONS := {}
## Shaders the window heuristic (rule e) must find, so it cannot go blind after a rewrite.
const WINDOW_SHADERS := ["building.gdshader", "map_edge.gdshader"]
## Shaders allowed to hold the Night look's sky colour as a literal (rule f), present or not. Empty
## since audit PR 2: building.gdshader's sky lift reads the `night_sky` global.
const SKY_EXCEPTIONS := {}
## Rule h, a ratchet: lines per script (path under game/scripts/) that test the light level
## or fixed Night mode directly. Measured on main 2026-11-30 (38754de): main.gd 4, police.gd, rides.gd
## and rivals.gd 1 each; audit PR 3 replaced them all with `tod.lit()` / `tod.is_night()`, so it is
## empty and stays so (a script asks the clock). time_of_day.gd, where the predicates live, is exempt.
const PREDICATES := {}

var _fails: PackedStringArray = []
var _notes: PackedStringArray = []


func _init() -> void:
	_selftest()
	var phases: Array = NightLook.PHASES
	if TOD.NIGHT_PHASES != phases:
		_fails.append("time_of_day.gd NIGHT_PHASES is not NightLook.PHASES")
	# a
	var scripts := {}
	for dir in ["res://scripts", "res://tools"]:
		for f in _files(dir, ".gd"):
			if f != SELF:
				scripts[f] = FileAccess.get_file_as_string(f)
	_fails.append_array(writer_problems(scripts, TOD_PATH))
	# b
	var project_share: Variant = _project_global("night_share", TYPE_VECTOR4)
	var project_hours: Variant = _project_global("night_hours", TYPE_VECTOR4)
	var shaders := {}
	for f in _files("res://shaders", ".gdshader"):
		if f.begins_with(OLD_ADRENO):
			continue  # frozen copies of the same file names (gpu_quirks.gd): not today's night look
		shaders[f.trim_prefix("res://shaders/")] = FileAccess.get_file_as_string(f)  # blocks/building.gdshader is another shader than building.gdshader
	var incs := {}
	for f in _files("res://shaders", ".gdshaderinc"):
		incs[f] = FileAccess.get_file_as_string(f)
	var all_shaders := shaders.duplicate()
	for f: String in incs:
		all_shaders[f.trim_prefix("res://shaders/")] = incs[f]
	_fails.append_array(evening_problems(phases[NightLook.EVENING], all_shaders, project_share,
			project_hours, FileAccess.get_file_as_string(TOD_PATH)))
	# c
	var tools_dir := ProjectSettings.globalize_path("res://").path_join("../tools")
	var sheets := {}
	for f in DirAccess.get_files_at(tools_dir):
		if f.ends_with(".sh"):
			sheets[f] = FileAccess.get_file_as_string(tools_dir.path_join(f))
	if not sheets.has("closeups.sh"):
		_fails.append("tools/closeups.sh not found from %s" % tools_dir)
	_fails.append_array(sheet_problems(sheets, NightLook.NAMES))
	_fails.append_array(fixed_look_problems())
	# d, e, f
	for name: String in shaders:
		_fails.append_array(include_problems(name, shaders[name], incs))
	_fails.append_array(window_problems(shaders, WINDOW_EXCEPTIONS, WINDOW_SHADERS))
	var sky: Vector3 = TOD.LOOKS[TOD.NIGHT]["sky_colour"]
	_fails.append_array(sky_problems(all_shaders, sky, SKY_EXCEPTIONS))
	_fails.append_array(sky_default_problems(sky, _project_global("night_sky", TYPE_VECTOR3)))
	# g
	_fails.append_array(lamp_problems(FileAccess.get_file_as_string(NIGHT_INC), FileAccess.get_file_as_string(BUILDER), _lamp_table()))
	# h
	var game_scripts := {}
	for f in _files("res://scripts", ".gd"):
		if f != TOD_PATH:
			game_scripts[f.trim_prefix("res://scripts/")] = FileAccess.get_file_as_string(f)
	_fails.append_array(predicate_problems(game_scripts, PREDICATES))
	_check_glass_roof(shaders[BUILDING.get_file()])
	_check_cloud_shade(shaders, incs)
	_check_beacon(scripts, shaders["actor.gdshader"])
	_check_fire_lights()
	_check_room_colour(shaders[BUILDING.get_file()])
	_check_glass_sky(shaders[BUILDING.get_file()], incs[NIGHT_INC])
	for n in _notes:
		print("  note: " + n)
	if _fails.is_empty():
		print("check_night_sync: OK")
		quit(0)
	else:
		for f in _fails:
			print("  " + f)
		print("check_night_sync: %d failed" % _fails.size())
		quit(1)

func _check_beacon(scripts: Dictionary, actor: String) -> void:
	var writer := RegEx.create_from_string('global_shader_parameter_set\\s*\\(\\s*&?"emergency_lights"')
	var owners: Array[String] = []
	for f: String in scripts:
		for write in writer.search_all(_gd_code(scripts[f])):
			owners.append(f.get_file())
	if owners != ["models.gd"] or _project_global("emergency_lights", TYPE_VECTOR4) != Vector4.ZERO:
		_fails.append("emergency_lights needs one writer and a dark vec4 default")
	if not actor.contains("global uniform vec4 emergency_lights") or not actor.contains("emergency_lights.x : emergency_lights.y") \
			or not scripts["res://scripts/police.gd"].contains("Models.emergency_lights"):
		_fails.append("lenses and pools must consume the same sampled beacon channels")
	for pattern: int in Models.Beacon.values():
		_check_beacon_pattern(pattern)
		Models.set_emergency_pattern(pattern)
		for fps in [30, 40, 60]:
			var clock := Models.new()
			var dt := 1.0 / float(fps)
			for frame in range(1, fps * 8 + 1):
				clock.advance_beacon(dt)
				var sample := Models.emergency_sample(float(frame) / fps, pattern, false)
				if not Models.emergency_lights.is_equal_approx(sample):
					_fails.append("beacon %d differs at %d FPS, frame %d" % [pattern, fps, frame])
					break
	var paused_clock := Models.new()
	paused_clock.advance_beacon(Models.BEACON_WRAP - 0.01)
	paused_clock.advance_beacon(0.02)
	var wrapped := Models.emergency_lights
	paused_clock.advance_beacon(0.0)
	if not is_equal_approx(paused_clock._beacon_time, 0.01) or not wrapped.is_equal_approx(Models.emergency_lights):
		_fails.append("beacon clock drifted at wrap or during a zero-delta frame")
	Access.calm = true
	Access.push_lights()
	if not paused_clock.refresh_beacon_access() or not Models.emergency_lights.is_equal_approx(Vector4(0.5, 0.5, 0.5, 0.65)) \
			or paused_clock.refresh_beacon_access():
		_fails.append("paused beacon needs one refresh when Calm changes")
	Access.calm = false
	Access.push_lights()
	if not paused_clock.refresh_beacon_access() or not wrapped.is_equal_approx(Models.emergency_lights) \
			or not is_equal_approx(paused_clock._beacon_time, 0.01):
		_fails.append("paused beacon must resume the same flash phase after Calm")
	Models.set_emergency_pattern(Models.PRODUCTION_BEACON)


func _check_fire_lights() -> void:
	var expected := {0.0: 10, 0.5: 10, 2.0: 4, 2.5: 4, 4.0: 6, 4.5: 6, 6.0: 2, 6.5: 2}
	for rich in [false, true]:
		var fire := Traffic._night_bus_shape(Models.BUS_FIRE, rich)
		var phases := {}
		for i in range(0, fire.pos.size(), 3):
			if fire.pos[i] == fire.pos[i + 1]:
				continue
			var uv := fire.uv[i]
			if uv.x == Models.LIT_SIGN:
				_fails.append("fire engine submitted a destination sign")
			if uv.x == Models.BLINK:
				if uv.y < 6.0 and fire.col[i] != Models.BEACON_BLUE:
					_fails.append("fire engine's emergency lenses must stay blue")
				phases[uv.y] = int(phases.get(uv.y, 0)) + 1
		if phases != expected or Traffic.body_alpha(Traffic.Kind.BUS, Models.BUS_FIRE, true) != Models.BUS_FIRE + 8:
			_fails.append("fire engine lost a roof, auxiliary or reflective light channel")


func _check_beacon_pattern(pattern: int) -> void:
	var starts := Vector3i.ZERO
	var was := Models.emergency_sample(-1.0 / 240.0, pattern, false)
	var energy := 0.0
	for frame in 8 * 240:
		var t := float(frame) / 240.0
		var sample := Models.emergency_sample(t, pattern, false)
		var calm := Models.emergency_sample(t, pattern, true)
		if not sample.is_finite() or sample.x < 0.0 or sample.y < 0.0 or sample.z < 0.0 or sample.w < 0.0 \
				or sample.x + sample.y > 1.00001 or sample.z > 1.0 or sample.w > 0.65 \
				or not calm.is_equal_approx(Vector4(0.5, 0.5, 0.5, 0.65)) \
				or not sample.is_equal_approx(Models.emergency_sample(t + Models.BEACON_WRAP, pattern, false)):
			_fails.append("beacon %d violates the gain, Calm or wrap invariant at %.4f s" % [pattern, t])
			return
		if pattern == Models.Beacon.BLUE and not is_equal_approx(sample.x + sample.y, 1.0):
			_fails.append("Blue's combined roof gain dips during the crossfade at %.4f s" % t)
			return
		for channel in 3:
			if sample[channel] > 0.00001 and was[channel] <= 0.00001:
				starts[channel] += 1
		energy += sample.x + sample.y
		was = sample
	var cycles := [20, 16, 10][pattern] as int
	if starts != Vector3i(cycles, cycles, 12) or energy / (8 * 240) < 0.55:
		_fails.append("beacon %d has the wrong group cadence or too little roof illumination" % pattern)
	if pattern == Models.Beacon.BLUE:
		var handoff := Models.emergency_sample(0.25, pattern, false)
		var wrap := Models.emergency_sample(0.0, pattern, false)
		if not is_equal_approx(handoff.x, 0.5) or not is_equal_approx(wrap.x, 0.5) \
				or not is_equal_approx(Models.emergency_sample(0.23, pattern, false).x, 1.0) \
				or not is_zero_approx(Models.emergency_sample(0.27, pattern, false).x):
			_fails.append("Blue must crossfade over 40 ms at each handoff")
	if pattern == Models.Beacon.GROUP:
		var early := Models.emergency_sample(0.10, pattern, false)
		var late := Models.emergency_sample(0.22, pattern, false)
		if late.x <= 0.0 or late.x >= early.x or late.w * late.x <= early.w * early.x:
			_fails.append("Group must shift weight from a continuously lit roof to the auxiliary modules")


## Both roof albedo paths must blend with the live clock, or the glass jumps at sunset.
func _check_glass_roof(shader: String) -> void:
	var roof := RegEx.create_from_string("(?ms)^vec3 glass_roof\\([^{}]*\\)\\s*\\{(.*?)^\\}").search(_shader_code(shader))
	var returns := RegEx.create_from_string("\\breturn\\s+([^;]+);")
	var fade := RegEx.create_from_string(",\\s*lights_on\\s*(?:\\*|\\))")
	if roof == null or returns.search(roof.get_string(1)) == null:
		_fails.append("building.gdshader: cannot find glass roof albedo")
		return
	for line: RegExMatch in returns.search_all(roof.get_string(1)):
		if fade.search(line.get_string(1)) == null:
			_fails.append("building.gdshader: glass roof albedo must blend with lights_on")


## Surfaces share the rain and daylight gates so only visible cloud shadows sample noise.
func _check_cloud_shade(shaders: Dictionary, incs: Dictionary) -> void:
	var call := RegEx.create_from_string("cloud_shade\\([^;]*,\\s*clouds\\s*,\\s*daylight\\s*,\\s*rain\\s*\\)")
	for shader: String in ["building.gdshader", "actor.gdshader", "foliage.gdshader"]:
		if call.search(_shader_code(shaders[shader])) == null:
			_fails.append("%s: cloud shade must use daylight and rain" % shader)
	var common := _shader_code(incs["res://shaders/common.gdshaderinc"])
	var helper := common.substr(common.find("float cloud_shade("))
	var gate := RegEx.create_from_string(
		"(?s)amount \\* sun \\* \\(1\\.0 - rain_amount\\).*?if \\(weight <= 0\\.0\\)\\s*\\{\\s*return 1\\.0;\\s*\\}").search(helper)
	if gate == null or helper.find("cloud_shadow(") < gate.get_end():
		_fails.append("common.gdshaderinc: cloud shade must fade with rain and return before sampling when its weight is zero")


func _check_glass_sky(shader: String, inc: String) -> void:
	var day := TOD.glass_sky_gradient(TOD.LOOKS[TOD.DAY])
	for i in GLASS_SKY.size():
		var name: String = GLASS_SKY[i]
		if not _near3(day[i], _project_global(name, TYPE_VECTOR3)):
			_fails.append("project.godot %s must match the linear daytime glass sky" % name)
		if not _shader_code(inc).contains("global uniform vec3 %s;" % name):
			_fails.append("night.gdshaderinc must declare %s as a global vec3" % name)
	var src := _shader_code(shader)
	var pane_lift := RegEx.create_from_string("const float GLASS_PANE_LIFT = ([0-9.]+);").search(src)
	var base_at := src.find("float base_pane_y = dot(c, LUMA);")
	var limit_at := src.find("float max_pane_lift = base_pane_y * GLASS_PANE_LIFT;\n"
			+ "\t\tfloat lift_limit = clamp(base_pane_y + max_pane_lift - dot(c, LUMA), 0.0, max_pane_lift);")
	var cap_at := src.find("float reflection_y = dot(reflection, LUMA);\n"
			+ "\t\treflection *= lift_limit * inversesqrt(max(lift_limit * lift_limit + reflection_y * reflection_y, 0.00000001));")
	var split_at := src.find("vec3 reflected_albedo = reflection * (1.0 - share);")
	# Check the bound before the albedo/emission split. The rendered face average also
	# depends on lighting, grading and the subpixel coverage of the metal trim.
	var caps_before_split := base_at >= 0 and base_at < limit_at and limit_at < cap_at and cap_at < split_at
	if pane_lift == null or float(pane_lift.get_string(1)) <= 0.0 or float(pane_lift.get_string(1)) > 0.15 or not caps_before_split:
		_fails.append("building.gdshader: A2 must cap the total linear pane lift at 15% before splitting it")
	var optics_row := RegEx.create_from_string("GLASS_OPTICS\\[4\\]\\s*=\\s*vec4\\[4\\]\\(\\s*vec4\\(([^)]*)\\)").search(src)
	var tint_rows := RegEx.create_from_string(
		"GLASS_TINT\\[4\\]\\s*=\\s*vec3\\[4\\]\\(\\s*vec3\\(([^)]*)\\),\\s*vec3\\(([^)]*)\\)").search(src)
	var limits := RegEx.create_from_string(
		"GLASS_NAVY_BASE_Y = ([0-9.]+);\\s*const float GLASS_NAVY_REFLECTION_Y = ([0-9.]+);").search(src)
	if optics_row == null or tint_rows == null or limits == null:
		_fails.append("building.gdshader: missing pilot glass optics, tints or navy luminance limits")
		return
	var optics := _floats(optics_row.get_string(1))
	var navy_tint := _floats(tint_rows.get_string(1))
	var q22_tint := _floats(tint_rows.get_string(2))
	if navy_tint.size() != 3 or q22_tint.size() != 3:
		_fails.append("building.gdshader: invalid pilot glass tints")
		return
	if optics.size() != 4 or not (0.0 < optics[0] and optics[0] <= optics[1] and optics[1] <= 1.0) \
			or optics[2] < 0.0 or optics[2] > 1.0 or optics[3] < 0.0 or optics[3] > 1.0:
		_fails.append("building.gdshader: invalid navy facing, grazing, skyline or emission weights")
	var base_max := float(limits.get_string(1))
	var reflection_max := float(limits.get_string(2))
	if reflection_max <= 0.0 or base_max + reflection_max > 0.140001:
		_fails.append("building.gdshader: add the navy reflection within the clear-day pane luminance limit")
	var base_colours := {"cosmopolitan": SKYLINE.CS_GLASS}
	for spec: Dictionary in LANDMARKS.TOWERS:
		if spec["key"] in ["spire", "unit", "skyliner"]:
			base_colours[spec["key"]] = Color(spec["glass"])
	for grade: String in Grades.SETTING:
		var looks := TOD.build_looks(grade, -35.0)
		for mode: int in [TOD.DUSK, TOD.NIGHT]:
			var sky := TOD.glass_sky_gradient(looks[mode])
			if not _near3(sky[0], TOD._linear3(looks[mode]["sky_top"])) \
					or not _near3(sky[1], TOD._linear3(looks[mode]["sky_bottom"])):
				_fails.append("%s: glass sky must reach the graded %s endpoints" % [grade, TOD.NAMES[mode]])
		var endpoints := TOD.glass_sky_gradient(looks[TOD.DAY])
		var luma := Vector3(0.2126, 0.7152, 0.0722)
		for endpoint: Vector3 in endpoints:
			var navy_sky := endpoint * Vector3(navy_tint[0], navy_tint[1], navy_tint[2])
			var q22_sky := endpoint * Vector3(q22_tint[0], q22_tint[1], q22_tint[2])
			if not (navy_sky.z > navy_sky.y and navy_sky.y > navy_sky.x):
				_fails.append("%s: the navy sky contribution must keep B > G > R" % grade)
			if not (q22_sky.z > q22_sky.y and q22_sky.y > q22_sky.x):
				_fails.append("%s: Q22's sky contribution must support the blue-grey base" % grade)
		for key: String in base_colours:
			var base := TOD._linear3(base_colours[key])
			# Before lighting, the pane mixes with the legacy sky, then takes the worst
			# mirror ripple (0.9) and panel variation (0.97). Its A2 lift is non-negative.
			var low := minf(base_max, minf(base.dot(luma), (endpoints[0] * 0.45).dot(luma)) * 0.9 * 0.97)
			if low < 0.025 or not (base.z > base.y and base.y > base.x):
				_fails.append("%s/%s: clear-day navy pane Y or B > G > R is out of range" % [grade, key])


## The emitted office colour has headroom at its brightest ceiling for both lamp temperatures.
func _check_room_colour(shader: String) -> void:
	var code := _shader_code(shader)
	var gain := RegEx.create_from_string("const float ROOM_GAIN = ([0-9.]+);").search(code)
	var cool := RegEx.create_from_string("TOWER_COOL = vec3\\(([^)]*)\\)").search(code)
	var warm := RegEx.create_from_string("WARM_PALE = vec3\\(([^)]*)\\)").search(code)
	if gain == null or cool == null or warm == null \
			or not code.contains("mix(TOWER_COOL, WARM_PALE, step(0.8, pick))") \
			or not code.contains("ROOM_GAIN * mix(0.78, 1.12, intensity) * ceiling") \
			or not code.contains("float ceiling = mix(0.60, 1.0, smoothstep(0.15, 0.95, y));"):
		_fails.append("building.gdshader: office rooms need the 80/20 tones, run variation and ceiling gradient")
		return
	var c := _floats(cool.get_string(1))
	var w := _floats(warm.get_string(1))
	if c.size() != 3 or w.size() != 3:
		_fails.append("building.gdshader: invalid office room palette")
		return
	var peak := float(gain.get_string(1)) * 1.12
	if peak <= 0.0 or peak * maxf(c[2], w[0]) > 0.60:
		_fails.append("building.gdshader: office room emission needs at least 0.4 linear headroom")
	if not (c[0] < c[1] and c[1] < c[2] and w[0] > w[1] and w[1] > w[2]):
		_fails.append("building.gdshader: keep distinct cool and warm office pane colours")
	for binding in ["float office_run = float(subcode == 0.375);", "float ranks = mix(32.0, 64.0, office_run);",
			"max(office_run, float(subcode == 0.25))) * on;",
			"glow = mix(TOWER_DARK_GLOW * lights_on, occupied_colour", "ncol = mix(occupied_colour(", "room_col = occupied_colour(occupied.y, occupied.z, 1.0, 1.0, 0.0);",
			"+ occupied_colour(room.y, room.z, fy, office, hotel) * room.x * (glass + spill);"]:
		if not code.contains(binding):
			_fails.append("building.gdshader: a refined room path lost its colour or occupancy mask")
			break


## a. Every call that sets one of the night globals outside `owner` ("file: name"), and every one of
## them the owner does not set.
func writer_problems(texts: Dictionary, owner: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var re := RegEx.create_from_string("global_shader_parameter_set\\s*\\(\\s*&?\"(%s)\"" % "|".join(GLOBALS))
	for f: String in texts:
		if f == owner:
			continue
		for m in re.search_all(_gd_code(texts[f])):
			out.append("%s sets the shader global %s: only time_of_day.gd writes it" % [f.get_file(), m.get_string(1)])
	var set_by_owner := {}
	for m in re.search_all(_gd_code(texts.get(owner, ""))):
		set_by_owner[m.get_string(1)] = true
	for g: String in GLOBALS:
		if not set_by_owner.has(g):
			out.append("%s never sets the shader global %s" % [owner.get_file(), g])
	return out


## b. The Evening base (NightLook.PHASES[EVENING]) has no copies left: `shaders` maps file names to
## the text of every .gdshader and .gdshaderinc, `tod_text` is time_of_day.gd.
func evening_problems(evening: Vector4, shaders: Dictionary, project_share: Vector4, project_hours: Vector4, tod_text: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var want := Vector3(evening.x, evening.y, evening.z)
	var building: String = _shader_code(shaders.get(BUILDING.get_file(), ""))
	var define := RegEx.create_from_string("(?m)^\\s*#define\\s+HOUR_SHARE\\b(.*)$").search(building)
	if define == null:
		out.append("building.gdshader has no #define HOUR_SHARE")
	elif define.get_string(1).strip_edges().replace("(", "").replace(")", "").strip_edges() != "night_hours":
		out.append("building.gdshader defines HOUR_SHARE as `%s`, not the night_hours global" % define.get_string(1).strip_edges())
	# A share divided by a number, or the Evening's three values in a row (as divisors or a vector).
	var divided := RegEx.create_from_string("\\bnight_share\\b[^;\\n]*/\\s*[0-9.]|[0-9.]\\s*/\\s*[^;\\n]*\\bnight_share\\b")
	var parts: PackedStringArray = []
	for i in 3:
		parts.append("(?:1\\.0\\s*/\\s*)?" + _num_re(want[i]))
	var row := RegEx.create_from_string("(?<![0-9.])" + "\\s*,\\s*".join(parts) + "(?![0-9])")
	for n: String in shaders:
		var code := _shader_code(shaders[n])
		if divided.search(code) != null:
			out.append("%s divides night_share by a number: read the night_hours global" % n)
		if row.search(code) != null:
			out.append("%s writes the Evening's shares %s: read night_hours (NightLook.hours)" % [n, want])
	var first := RegEx.create_from_string("var\\s+night_share\\s*(?::\\s*\\w+\\s*)?:?=\\s*([^\\n]*)").search(_gd_code(tod_text))
	var init := first.get_string(1).strip_edges() if first != null else ""
	if init != "NightLook.PHASES[NightLook.EVENING]":
		out.append("time_of_day.gd's first night_share is `%s`, not NightLook.PHASES[NightLook.EVENING]" % init)
	if not _near3(Vector3(project_share.x, project_share.y, project_share.z), want):
		out.append("project.godot night_share default %s is not the Evening %s" % [project_share, want])
	if not project_hours.is_equal_approx(Vector4(1, 1, 1, 0)):
		out.append("project.godot night_hours default %s is not (1, 1, 1, 0), the Evening's hours" % project_hours)
	if not NightLook.hours(evening).is_equal_approx(Vector4(1, 1, 1, 0)):
		out.append("NightLook.hours of the Evening is %s, not (1, 1, 1, 0)" % NightLook.hours(evening))
	return out


## c. The sheet tools (`sheets`: file name -> text of tools/*.sh) pass the night clock's phases by
## name: no numeric `--night-share=` (a copy of a PHASES row that a retune would leave behind), every
## `--night-phase=NAME` one of `names` (NightLook.NAMES), and closeups.sh's `dusk` and `dead` rows
## name their own phase.
func sheet_problems(sheets: Dictionary, names: Array) -> PackedStringArray:
	var out: PackedStringArray = []
	var numeric := RegEx.create_from_string("--night-share=\\s*-?[0-9.]")
	var named := RegEx.create_from_string("--night-phase=([A-Za-z_$\\{][\\w${}]*)")
	var rows := {"dusk": "", "dead": ""}
	for f: String in sheets:
		for line: String in (sheets[f] as String).split("\n"):
			if numeric.search(line) != null:
				out.append("tools/%s writes a phase as numbers (%s): pass --night-phase=NAME (NightLook.NAMES)" % [f, line.strip_edges()])
			for m in named.search_all(line):
				var n := m.get_string(1)
				if not n.to_lower() in names:
					out.append("tools/%s passes --night-phase=%s, not one of NightLook.NAMES %s" % [f, n, names])
				elif f == "closeups.sh":
					for r: String in rows:
						if line.strip_edges().begins_with(r + ")"):
							rows[r] = n.to_lower()
	if sheets.has("closeups.sh"):
		for r: String in rows:
			if rows[r] != r:
				out.append("tools/closeups.sh's %s row does not pass --night-phase=%s%s" % [r, r, (" (it passes %s)" % rows[r]) if rows[r] != "" else ""])
	return out


## c. A fixed look started without --clock= pins its own phase: the Dusk look the dusk, the Dawn look
## the dawn, Night and Day the Evening (a sheet must not show the dead of night by accident).
func fixed_look_problems() -> PackedStringArray:
	var out: PackedStringArray = []
	var want := {TOD.DAY: NightLook.EVENING, TOD.DUSK: NightLook.DUSK, TOD.NIGHT: NightLook.EVENING, TOD.DAWN: NightLook.DAWN}
	for m: int in want:
		if TOD.fixed_phase(m) != want[m]:
			out.append("time_of_day.gd fixed_phase(%s) is phase %d, not %s" % [TOD.NAMES[m], TOD.fixed_phase(m), NightLook.NAMES[want[m]]])
	return out


## d. `name` (a .gdshader's file name) reads each night global it uses through night.gdshaderinc or
## its own `global uniform`; `incs` maps res:// include paths to their text.
func include_problems(name: String, text: String, incs: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var code := _shader_code(text)
	var seen := {}
	var reach := code
	var queue: Array[String] = _includes(code)
	while not queue.is_empty():
		var p: String = queue.pop_back()
		if seen.has(p):
			continue
		seen[p] = true
		var inc := _shader_code(incs.get(p, ""))
		reach += "\n" + inc
		queue.append_array(_includes(inc))
	var via_night := seen.has(NIGHT_INC)
	for g: String in GLOBALS:
		if not RegEx.create_from_string("\\b%s\\b" % g).search(code):
			continue
		var decl := RegEx.create_from_string("(?m)^\\s*(global\\s+|instance\\s+)?uniform\\s+\\w+\\s+%s\\b" % g)
		var global_decl := false
		for m in decl.search_all(reach):
			if m.get_string(1).strip_edges() == "global":
				global_decl = true
			else:
				out.append("%s declares %s as its own uniform: it is the clock's global (night.gdshaderinc)" % [name, g])
		if not via_night and not global_decl:
			out.append("%s uses %s without night.gdshaderinc or a global uniform" % [name, g])
	return out


## e. Which shaders roll lit windows, and whether each reads the night clock. The heuristic, on the
## code without comments: a "roll" is a line with a `hash...(` call inside a `step(` or a `<` / `>`
## comparison; a shader lights windows by roll when a line holding `lights_on` holds a roll itself
## (building.gdshader's `hash12(..) < k * HOUR_SHARE.x * lights_on`) or names a variable declared
## on a roll line (map_edge.gdshader's `float on = step(0.58, hash12(..))`, then `* on * lights_on`),
## and the file (comments too) says `window(s)` or `pane(s)`. That keeps out the stands' phone
## flashes (drift_venue), the screens' painted skylines (no lights_on on the roll) and the fences'
## holes (panel). Every name in `must_find` must be found, so a rewrite cannot blind it.
func window_problems(shaders: Dictionary, exceptions: Dictionary, must_find: Array) -> PackedStringArray:
	var out: PackedStringArray = []
	var found := window_shaders(shaders)
	for n: String in must_find:
		if shaders.has(n) and not n in found:
			out.append("rule e's heuristic no longer finds the lit windows of %s: fix the heuristic" % n)
	for n: String in found:
		var reads := RegEx.create_from_string("\\b(night_share|night_hours)\\b").search(_shader_code(shaders[n])) != null
		if exceptions.has(n):
			if reads:
				_notes.append("%s reads the night clock now: drop it from WINDOW_EXCEPTIONS (%s)" % [n, exceptions[n]])
		elif not reads:
			out.append("%s rolls lit windows without the night clock (night_share): at 03:00 they stay lit" % n)
	return out


## e. The shaders (file names) that roll lit windows, by the heuristic above.
func window_shaders(shaders: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var hash_call := RegEx.create_from_string("hash\\w*\\s*\\(")
	var decl := RegEx.create_from_string("^\\s*(?:float|vec[234]|bool|int)\\s+(\\w+)\\s*=")
	var words := RegEx.create_from_string("(?i)\\b(windows?|panes?)\\b")
	var lit := RegEx.create_from_string("\\blights_on\\b")
	for n: String in shaders:
		var text: String = shaders[n]
		if words.search(text) == null:
			continue
		var rolled := {}
		var hit := false
		for line: String in _shader_code(text).split("\n"):
			var roll := hash_call.search(line) != null and (line.contains("step(") or line.contains("<") or line.contains(">"))
			if roll:
				var d := decl.search(line)
				if d != null:
					rolled[d.get_string(1)] = true
			if lit.search(line) == null:
				continue
			if roll:
				hit = true
			else:
				for v: String in rolled:
					if RegEx.create_from_string("\\b%s\\b" % v).search(line) != null:
						hit = true
						break
			if hit:
				break
		if hit:
			out.append(n)
	return out


## f. The Night look's sky colour as a vec3 literal, as written in time_of_day.gd, in any shader.
func sky_problems(shaders: Dictionary, sky: Vector3, exceptions: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var parts: PackedStringArray = []
	for i in 3:
		parts.append(String.num(sky[i], 4).replace(".", "\\."))
	var re := RegEx.create_from_string("vec3\\(\\s*%s\\s*\\)" % "\\s*,\\s*".join(parts))
	for n: String in shaders:
		if exceptions.has(n):
			continue
		if re.search(_shader_code(shaders[n])) != null:
			out.append("%s copies the Night sky colour vec3(%s, %s, %s): read the night_sky global (linear) or sky_colour" % [n, String.num(sky.x, 4), String.num(sky.y, 4), String.num(sky.z, 4)])
	return out


## f. project.godot's `night_sky` default (`project_sky`) is the base Night look's sky made linear,
## what time_of_day.gd writes for the "classic" and every grade that keeps the Night's sky.
func sky_default_problems(sky: Vector3, project_sky: Vector3) -> PackedStringArray:
	var l := Color(sky.x, sky.y, sky.z).srgb_to_linear()
	var want := Vector3(l.r, l.g, l.b)
	if project_sky.distance_to(want) > 1e-4:
		return PackedStringArray(["project.godot night_sky default %s is not the Night sky %s made linear %s" % [project_sky, sky, want]])
	return PackedStringArray()


## g. The street lamps' colours: night.gdshaderinc's three constants (`inc`) equal `table`'s (name ->
## Vector3, NightLook's), map_builder.gd (`builder`) takes WARM_GLOW and LED_GLOW from NightLook,
## and every colour keeps its family (warm r >= g >= b, LED cool b >= g >= r).
func lamp_problems(inc: String, builder: String, table: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var code := _shader_code(inc)
	for k: String in ["STREET_WARM", "STREET_WARM_POOL", "LED"]:
		var m := RegEx.create_from_string("const\\s+vec3\\s+%s\\s*=\\s*vec3\\(([^)]*)\\)" % k).search(code)
		var c := _floats(m.get_string(1)) if m != null else PackedFloat64Array()
		var want: Vector3 = table.get(k, Vector3(-1, -1, -1))
		if c.size() != 3:
			out.append("night.gdshaderinc lamp colour %s not found" % k)
		elif not _near3(Vector3(c[0], c[1], c[2]), want):
			out.append("night.gdshaderinc %s is vec3(%s), NightLook.%s is %s: change both (the table is the source)" % [k, ", ".join(Array(c).map(func(x: float) -> String: return String.num(x, 4))), k, want])
	var b := _gd_code(builder)
	for k: String in ["WARM_GLOW", "LED_GLOW"]:
		if RegEx.create_from_string("(?m)^const\\s+%s\\s*(:\\s*\\w+\\s*)?:?=\\s*NightLook\\.%s\\s*$" % [k, k]).search(b) == null:
			out.append("map_builder.gd's %s is not NightLook.%s" % [k, k])
	for k: String in table:
		var v: Vector3 = table[k]
		var warm := not k.begins_with("LED")
		if warm and not (v.x >= v.y and v.y >= v.z):
			out.append("lamp colour %s %s is not warm (r >= g >= b)" % [k, v])
		elif not warm and not (v.z >= v.y and v.y >= v.x):
			out.append("lamp colour %s %s is not cool (b >= g >= r)" % [k, v])
	return out


## g. NightLook's lamp colours by name, as Vector3 (the glows' alpha is the halo's brightness).
static func _lamp_table() -> Dictionary:
	var out := {
		"STREET_WARM": NightLook.STREET_WARM,
		"STREET_WARM_POOL": NightLook.STREET_WARM_POOL,
		"LED": NightLook.LED,
	}
	for k: String in ["WARM_GLOW", "LED_GLOW"]:
		var c: Color = NightLook.WARM_GLOW if k == "WARM_GLOW" else NightLook.LED_GLOW
		out[k] = Vector3(c.r, c.g, c.b)
	return out


## h. Direct night tests per script, against `allowed`.
func predicate_problems(texts: Dictionary, allowed: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	var counts := predicate_counts(texts)
	for f: String in counts:
		var limit: int = allowed.get(f, 0)
		if counts[f] > limit:
			out.append("%s has %d direct night tests (allowed %d). Ask tod.lit() or tod.is_night()" % [f, counts[f], limit])
		elif counts[f] < limit:
			_notes.append("%s has %d direct night tests, PREDICATES allows %d: lower it" % [f, counts[f], limit])
	for f: String in allowed:
		if not counts.has(f) and texts.has(f):
			_notes.append("%s has no direct night tests left: drop it from PREDICATES" % f)
	return out


## h. {script: direct night tests}, comments left out. Testing `lights_on` against a number (`lights_on >
## 0.5`, `0.01 > x.lights_on`), or taken as a truth value (`not tod.lights_on`, `!tod.lights_on`,
## `bool(tod.lights_on)`, `if tod.lights_on:`, `and tod.lights_on` at the end of a test). Reading
## the number (`car.lights = tod.lights_on`, `hud.set_night(tod.lights_on)`) is not a test.
## Testing the fixed Night mode leaves out night on the Live game clock.
func predicate_counts(texts: Dictionary) -> Dictionary:
	var re := RegEx.create_from_string("lights_on\\)?\\s*(<=|>=|<|>|==|!=)\\s*-?\\.?[0-9]|[0-9]\\s*(<=|>=|<|>|==|!=)\\s*[\\w.(]*lights_on\\b")
	var truth := RegEx.create_from_string("(\\bnot\\s+|!\\s*|\\bbool\\(\\s*)[\\w.]*\\blights_on\\b(?!\\s*[<>=!(])|\\b(if|elif|while|and|or)\\s+[\\w.]*\\blights_on\\b\\s*(:|$|\\)|\\band\\b|\\bor\\b)")
	var mode := RegEx.create_from_string("\\btod\\.mode\\s*(==|!=)\\s*(2|\\w+\\.NIGHT)\\b|\\b(2|\\w+\\.NIGHT)\\s*(==|!=)\\s*tod\\.mode\\b")
	var out := {}
	for f: String in texts:
		var n := 0
		for line: String in _gd_code(texts[f]).split("\n"):
			if re.search(line) != null or truth.search(line) != null or mode.search(line) != null:
				n += 1
		if n > 0:
			out[f] = n
	return out


## Breaks each rule on made-up text and fails the check if one stays quiet (a, b, c, f, g and h; e
## by its own cases).
func _selftest() -> void:
	var ev := Vector4(0.55, 0.3, 0.8, 0.08)
	var shader := "#define HOUR_SHARE night_hours\nfloat k = 0.42 * HOUR_SHARE.y;\n"
	var tod := "var night_share: Vector4 = NightLook.PHASES[NightLook.EVENING]\n"
	var proj := Vector4(0.55, 0.3, 0.8, 0.0)
	var hrs := Vector4(1, 1, 1, 0)
	var old := "#define HOUR_SHARE (night_share * vec4(1.0 / 0.55, 1.0 / 0.3, 1.0 / 0.8, 0.0))\n"
	var b := func(sh: Dictionary, p: Vector4, h: Vector4, t: String) -> bool:
		return not evening_problems(ev, sh, p, h, t).is_empty()
	var cases := {
		"b passes": not b.call({"building.gdshader": shader}, proj, hrs, tod),
		"b old macro": b.call({"building.gdshader": old}, proj, hrs, tod),
		"b no macro": b.call({"building.gdshader": "float k = night_hours.y;\n"}, proj, hrs, tod),
		"b divided": b.call({"building.gdshader": shader, "x.gdshader": "float w = night_share.y / 0.3;\n"}, proj, hrs, tod),
		"b row": b.call({"building.gdshader": shader, "x.gdshaderinc": "const vec3 EV = vec3(0.55, .30, 0.8);\n"}, proj, hrs, tod),
		"b row comment": not b.call({"building.gdshader": shader + "// was 1.0 / 0.55, 1.0 / 0.3, 1.0 / 0.8\n"}, proj, hrs, tod),
		"b project": b.call({"building.gdshader": shader}, Vector4(0.5, 0.3, 0.8, 0.0), hrs, tod),
		"b hours default": b.call({"building.gdshader": shader}, proj, Vector4(1, 1, 1, 1), tod),
		"b var": b.call({"building.gdshader": shader}, proj, hrs, "var night_share := Vector4(0.55, 0.3, 0.8, 0.0)\n"),
	}
	var names := ["dusk", "evening", "late", "dead", "dawn"]
	var sh := "\t\tdusk) print -r -- \"--time=dusk --night-phase=dusk\" ;;\n\t\tdead) print -r -- \"--time=night --night-phase=dead\" ;;\n"
	cases["c passes"] = sheet_problems({"closeups.sh": sh}, names).is_empty()
	cases["c numbers"] = not sheet_problems({"closeups.sh": sh.replace("--night-phase=dead", "--night-share=0.125,0.0625,0.3")}, names).is_empty()
	cases["c numbers elsewhere"] = not sheet_problems({"closeups.sh": sh, "shots.sh": "S[x]=\"--time=night --night-share=.5,0.3,0.8\"\n"}, names).is_empty()
	cases["c unknown name"] = not sheet_problems({"closeups.sh": sh, "shots.sh": "S[x]=\"--night-phase=midnight\"\n"}, names).is_empty()
	cases["c other row"] = not sheet_problems({"closeups.sh": sh.replace("--night-phase=dead", "--night-phase=late")}, names).is_empty()
	cases["c dusk row unnamed"] = not sheet_problems({"closeups.sh": sh.replace(" --night-phase=dusk", "")}, names).is_empty()
	var sky := Vector3(0.12, 0.13, 0.32)
	var lit := "vec3 s = srgb_to_linear(vec3(0.12, 0.13,0.32)) * sky_lift;\n"
	cases["f fires"] = not sky_problems({"x.gdshader": lit}, sky, {}).is_empty()
	cases["f exception"] = sky_problems({"x.gdshader": lit}, sky, {"x.gdshader": "PR 2"}).is_empty()
	cases["f comment"] = sky_problems({"x.gdshader": "// " + lit}, sky, {}).is_empty()
	var lin := Color(0.12, 0.13, 0.32).srgb_to_linear()
	cases["f default passes"] = sky_default_problems(sky, Vector3(lin.r, lin.g, lin.b)).is_empty()
	cases["f default sRGB"] = not sky_default_problems(sky, sky).is_empty()
	var set_all := ""
	for g: String in GLOBALS:
		set_all += "RenderingServer.global_shader_parameter_set(" + "\"%s\", x)\n" % g
	var call := "RenderingServer.global_shader_parameter_set(" + "\"lights_on\", 1.0)\n"
	cases["a fires"] = not writer_problems({"res://scripts/x.gd": call, TOD_PATH: set_all}, TOD_PATH).is_empty()
	cases["a owner"] = writer_problems({TOD_PATH: set_all}, TOD_PATH).is_empty()
	cases["a owner misses one"] = not writer_problems({TOD_PATH: set_all.replace("\"night_sky\"", "\"edge_haze\"")}, TOD_PATH).is_empty()
	var table := {"STREET_WARM": Vector3(1.0, 0.7, 0.42), "STREET_WARM_POOL": Vector3(1.0, 0.72, 0.44),
			"LED": Vector3(0.62, 0.74, 1.0), "WARM_GLOW": Vector3(1.0, 0.76, 0.5), "LED_GLOW": Vector3(0.72, 0.82, 1.0)}
	var inc := "const vec3 STREET_WARM = vec3(1.0, 0.7, 0.42);\nconst vec3 LED = vec3(0.62, 0.74, 1.0);\nconst vec3 STREET_WARM_POOL = vec3(1.0, 0.72, 0.44);\n"
	var bld := "const WARM_GLOW := NightLook.WARM_GLOW\nconst LED_GLOW := NightLook.LED_GLOW\n"
	cases["g passes"] = lamp_problems(inc, bld, table).is_empty()
	cases["g shader drifts"] = not lamp_problems(inc.replace("0.72, 0.44", "0.72, 0.45"), bld, table).is_empty()
	cases["g builder copy"] = not lamp_problems(inc, bld.replace("NightLook.LED_GLOW", "Color(0.72, 0.82, 1.0, 0.5)"), table).is_empty()
	var cold := table.duplicate()
	cold["WARM_GLOW"] = Vector3(0.5, 0.76, 1.0)
	cases["g family"] = not lamp_problems(inc, bld, cold).is_empty()
	var pred := "\tif tod.lights_on " + "> 0.2:\n"
	cases["h fires"] = not predicate_problems({"x.gd": pred}, {}).is_empty()
	cases["h allowed"] = predicate_problems({"x.gd": pred + "\t# lights_on " + "> 0\n"}, {"x.gd": 1}).is_empty()
	cases["h fixed Night mode"] = predicate_counts({"x.gd": "\treturn tod.mode == 2\n\treturn TOD.NIGHT != tod.mode\n"}).get("x.gd", 0) == 2
	for t: String in ["\tf = a and not tod.lights_" + "on and b\n", "\tif !tod.lights_" + "on:\n",
			"\treturn bool(tod.lights_" + "on)\n", "\tif tod.lights_" + "on:\n", "\treturn x != null and tod.lights_" + "on\n"]:
		cases["h truthiness: " + t.strip_edges()] = not predicate_problems({"x.gd": t}, {}).is_empty()
	for t: String in ["\tcar.lights = tod.lights_" + "on\n", "\thud.set_night(tod.lights_" + "on)\n",
			"\treturn tod != null and tod.lit()\n", "\tvar k := tod.lights_" + "on * 2.0\n"]:
		cases["h reads: " + t.strip_edges()] = predicate_problems({"x.gd": t}, {}).is_empty()
	var win := "// the windows\nvoid fragment() {\n\tfloat on = step(0.5, hash12(c));\n\tE = w * on * lights_on;\n}\n"
	cases["e fires"] = not window_problems({"x.gdshader": win}, {}, []).is_empty()
	cases["e clock"] = window_problems({"x.gdshader": win.replace("hash12(c)", "hash12(c) * night_share.x")}, {}, []).is_empty()
	cases["e hours"] = window_problems({"x.gdshader": win.replace("hash12(c)", "hash12(c) * night_hours.x")}, {}, []).is_empty()
	var saved := _notes.duplicate()
	for k: String in cases:
		if not cases[k]:
			_fails.append("selftest: %s" % k)
	_notes = saved


## A [shader_globals] default from project.godot, or a value no check accepts when it is missing.
func _project_global(name: String, type: int) -> Variant:
	var v: Variant = ProjectSettings.get_setting("shader_globals/" + name)
	if v is Dictionary:
		v = (v as Dictionary).get("value")
	if typeof(v) != type:
		_fails.append("project.godot [shader_globals] %s has no %s value" % [name, type_string(type)])
		return Vector4(-1, -1, -1, -1) if type == TYPE_VECTOR4 else Vector3(-1, -1, -1)
	return v


## A regex for `x` as a shader may write it: 0.3 also as .3 or 0.30.
static func _num_re(x: float) -> String:
	var s := String.num(x, 4)
	if s.begins_with("0."):
		return "0?\\." + s.substr(2) + "0*"
	return s.replace(".", "\\.") + ("0*" if s.contains(".") else "(?:\\.0*)?")


static func _near3(a: Vector3, b: Vector3) -> bool:
	return a.distance_to(b) < 1e-4


## The numbers in "1.0, 0.7, 0.42" (spaces, a trailing `f` or a fourth value allowed).
static func _floats(s: String) -> PackedFloat64Array:
	var out := PackedFloat64Array()
	for p in s.split(","):
		var t := p.strip_edges().trim_suffix("f")
		if t.is_valid_float():
			out.append(t.to_float())
	return out


## res:// paths of the `#include`s in shader code.
static func _includes(code: String) -> Array[String]:
	var out: Array[String] = []
	for m in RegEx.create_from_string("#include\\s+\"([^\"]+)\"").search_all(code):
		out.append(m.get_string(1))
	return out


## Shader text without `//` and `/* */` comments (an `#include` line is kept whole: its path has `//`).
static func _shader_code(text: String) -> String:
	var t := RegEx.create_from_string("(?s)/\\*.*?\\*/").sub(text, "", true)
	var out: PackedStringArray = []
	for line in t.split("\n"):
		if line.strip_edges().begins_with("#include"):
			out.append(line)
		else:
			var i := line.find("//")
			out.append(line if i < 0 else line.substr(0, i))
	return "\n".join(out)


## GDScript text with `#` comments cut (strings kept, so a `#` inside quotes stays).
static func _gd_code(text: String) -> String:
	var out: PackedStringArray = []
	for line in text.split("\n"):
		var quote := ""
		var cut := line.length()
		var i := 0
		while i < line.length():
			var ch := line[i]
			if quote != "":
				if ch == "\\":
					i += 1
				elif ch == quote:
					quote = ""
			elif ch == "\"" or ch == "'":
				quote = ch
			elif ch == "#":
				cut = i
				break
			i += 1
		out.append(line.substr(0, cut))
	return "\n".join(out)


## Every file under `dir` (res://, recursive) ending in `ext`.
static func _files(dir: String, ext: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir.path_join(d), ext))
	return out
