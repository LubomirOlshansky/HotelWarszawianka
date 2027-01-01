extends SceneTree
## Wet bridge decks at night (F's night reel, 2026-12-07: "with the bridge something is wrong
## with the lighting"). The surface map (tools/bake_water.py) writes a deck's road over the water
## under it and the deck's height into A as (y + 32) * 4. Before the fix the post pass read the
## river under Most Świętokrzyski as road and laid the street's puddles on it (pale blotches),
## the deck's own puddles mirrored the lit stays into white smears, and the deck lamps' streaks
## ran into one glare; the river's lamp columns spread into round blotches. This check keeps
## the root causes out (Codex review 2026-12-08):
##   1. post.gdshader mirrors nothing on a deck's footprint (A > 0), on the deck or under it;
##   2. ground.gdshader lays no standing water (and so no drop rings) on a deck: it is the surface
##      map's (city_standing_water, 0 where A > 0; ADR-0036), and dims the river's lamp columns
##      under a deck and in the rain; the bake keeps G clear of water near decks (bake_water.py GUARD);
##   3. lamp_columns keeps a narrow core (neighbouring lamps stay separate streaks), a faint wash,
##      and breaks up harder in the rain;
##   4. on wet roads the lamp pools blend smooth and dim (ADR-0029, ADR-0036); dry roads keep
##      the pixel bands; the land's lamp streaks are wet_streaks.gdshader's cards, which draw
##      nothing on a deck (A > 0) or water (R > 0), not the old light-map copy (ADR-0036).
##   5. both Świętokrzyski stay fans fade toward the shaft, which is lit from deck level. Their
##      material fractions are reserved for the bridge and agree with the shader's constants.
## Source only, no map, no renderer (CI quick).
## Prints `check_deck_surface: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_deck_surface.gd

const POST := "res://shaders/post.gdshader"
const GROUND := "res://shaders/ground.gdshader"
const RIVER := "res://scripts/landmarks/river.gd"
const FACADE_KIT := "res://scripts/facade_kit.gd"
const NUMBER := "(?:[0-9]+(?:\\.[0-9]*)?|\\.[0-9]+)(?:[eE][+-]?[0-9]+)?"
const Tiers := preload("res://scripts/tiers.gd")

var _fails: PackedStringArray = []


func _init() -> void:
	var post := FileAccess.get_file_as_string(POST)
	var ground := FileAccess.get_file_as_string(GROUND)
	if post.is_empty() or ground.is_empty():
		_fail("a shader file is missing (%s, %s)" % [POST, GROUND])
		_finish()
		return
	# 1. The post pass: nothing on a deck's footprint mirrors.
	if not post.contains("if (surf.a > 0.0) {\n\t\t\twater = 0.0;\n\t\t\troad = 0.0;\n\t\t\tpaving = 0.0;"):
		_fail("post.gdshader mirrors on bridge decks again (the river under them, the lit stays on them)")
	# The mirror's march refines a hit inside its step (2026-12-10: whole 3 m steps drew a saw-toothed
	# river mirror that jumped a step at a time as the view turned).
	var main := FileAccess.get_file_as_string("res://scripts/main.gd")
	var refinement := main.get_slice('set_shader_parameter("reflect_refine",', 1).get_slice("\n", 0)
	if not refinement.contains('Tiers.value(quality, "reflect_refine")') \
			or not post.contains("for (int b = 0; b < reflect_refine; b++)") or not post.contains("t = hi;"):
		_fail("the reflection hit must use the tier's refinement count")
	for tier in Tiers.QUALITY.size():
		if Tiers.value(tier, "reflect_refine") != (3 if tier >= Tiers.HIGH else 0):
			_fail("%s: only High and above refine the coarse hit three times" % Tiers.NAMES[tier])
	if not (post.contains("ray - scene < thickness") and post.contains("float hi = t;")
			and post.contains("if (gap > 0.2 && gap < thickness) {\n\t\t\t\t\t\t\thi = mid;")):
		_fail("post.gdshader's reflection refinement can replace a coarse hit with foreground outside the depth window")
	# 2. The ground's puddles and lamp light.
	# Only the river mesh can supply moonlight. A screen pixel above the river can be a boat.
	var water := ground.get_slice("else if (id == 3) {", 1).get_slice("\n\t}", 0)
	var moon := water.get_slice("if (all(bvec4(flowing, surf.a == 0.0,", 1).get_slice("\n\t\t}", 0)
	if post.contains("moon_path") or not water.contains("bool flowing = surf.b > 0.9;") \
			or not moon.contains("moon_path > 0.0") or not moon.contains("emit += silver"):
		_fail("moon glints must be emitted only by drawn flowing water outside deck footprints")
	var maps := FileAccess.get_file_as_string("res://shaders/city_maps.gdshaderinc")
	if not ground.contains("puddle = city_standing_water(surf, wetness)") or not post.contains("float puddle = city_standing_water(surf, wetness);"):
		_fail("ground or post no longer take the standing water from the surface map (ADR-0036)")
	if not maps.contains("float land = step(surf.r, 0.0) * step(surf.a, 0.0) * step(0.2, surf.b) * step(surf.b, 0.6);"):
		_fail("city_standing_water lays water on decks, under them or on the river again (ADR-0036)")
	if ground.contains("value_noise(wp * 0.16 + 11.3)") or post.contains("value_noise(world.xz * 0.16 + 11.3)"):
		_fail("the noise puddles are back (the cream blobs, ADR-0036)")
	if not ground.contains("lamp_columns(wp, away, 0.8) * 0.7 * (under_deck ? 0.3 : 1.0) * (1.0 - 0.3 * rain)"):
		_fail("ground.gdshader's river lamp columns lost the deck shade or the rain dimming")
	if ground.contains("lamp_reflection("):
		_fail("ground.gdshader paints the lamp light map's offset copy on the land again (the cream, ADR-0036)")
	var streaks := FileAccess.get_file_as_string("res://shaders/wet_streaks.gdshader")
	if not streaks.contains("step(surf.a, 0.0) * step(surf.r, 0.0)"):
		_fail("wet_streaks.gdshader draws on decks or water again (ADR-0036)")
	# 3. The columns' shape.
	if not ground.contains("smoothstep(0.7, 1.0, b) * fall"):
		_fail("lamp_columns' core widened again (neighbouring lamps merge into blotches)")
	if not ground.contains("wash * 0.01"):
		_fail("lamp_columns' wash changed (it was 0.01; a stronger wash keeps the round pool footprint)")
	if not ground.contains("smoothstep(0.4 + 0.15 * rain, 0.7 + 0.1 * rain,"):
		_fail("lamp_columns no longer breaks up in the rain")
	if not ground.contains("return core * column *"):
		_fail("lamp_columns lost its column mask (the lit water turns into one wide patch again)")
	# 4. Wet lamp pools (ADR-0029).
	var night := FileAccess.get_file_as_string("res://shaders/night.gdshaderinc")
	if not night.contains("vec4 lamp_pool(vec2 xz, vec2 frag, float soft, float wet)") or not night.contains("mix(level, smooth_level, soft)"):
		_fail("night.gdshaderinc's lamp_pool lost its soft blend (ADR-0029)")
	if not (ground.contains("lamp_pool(wp, FRAGCOORD.xy, 1.0, wetness)") and ground.contains("pool_bands(vec2(under_lamps, 0.0), FRAGCOORD.xy, 1.0, wetness)")):
		_fail("ground.gdshader's lamp pools are banded again on some nights (ADR-0029, F 2026-12-10: smooth always)")
	# The old Adreno's shaders take the same light without working out the bands that `soft` 1 throws away.
	if not night.contains("POOL_LEVELS.w * mix(edge, (fall + edge) * 0.425, wet)"):
		_fail("night.gdshaderinc's pool_smooth no longer gives pool_bands' light at soft 1")
	for file: String in ["ground", "building"]:
		var old := FileAccess.get_file_as_string("res://shaders/old_adreno/%s.gdshader" % file)
		if not old.contains("pool_smooth(") or old.contains("pool_bands(") or old.contains("lamp_pool("):
			_fail("old_adreno/%s.gdshader works out the pools' unseen bands again (part of 2 ms a night frame on the Nothing Phone)" % file)
	# The wet pool dims where a lamp streak replaces it (ADR-0029, ADR-0036), less where none can
	# stand; the wet pool's edge keeps half the dry curve so the road between lamps stays readable
	# (lighting review 2026-12-13: a plain `fall` edge kept ~8% of the dry pool).
	var streaked := ground.get_slice("bool streaked =", 1).get_slice(";", 0)
	if not (streaked.contains("!under_deck") and streaked.contains("surf.a <= 0.0")):
		_fail("ground.gdshader uses full wet pool dimming in a deck footprint where wet streaks cannot draw (ADR-0036)")
	if not ground.contains("pool.a *= 1.0 - (streaked ? 0.45 : 0.25) * wetness;"):
		_fail("ground.gdshader's wet pool dimming is gone or no longer depends on a streak standing there (ADR-0029, ADR-0036)")
	if not night.contains("mix(sqrt(fall), mix(fall, sqrt(fall), 0.5) * 0.85, wet)"):
		_fail("night.gdshaderinc's wet pool edge fell back to the dark curve (lighting review 2026-12-13)")
	_check_swieto_lighting()
	_finish()


## Keep the cable fans on the graded membrane path and the pylon's legs on their own stone profile.
func _check_swieto_lighting() -> void:
	var river := FileAccess.get_file_as_string(RIVER)
	var swieto := river.get_slice("func _build_swieto(", 1).get_slice("\n\n# ---", 0)
	# Every beam whose colour is the stays' is either a profiled membrane (the stay) or plain stone (its
	# anchor housing): never a lamp.
	var stays := swieto.count("SWIETO_STAY, false, SWIETO_STAY_MODE, true)")
	if stays == 0 or swieto.count("_beam(") != stays + swieto.count("SWIETO_STAY, false, M_STONE)"):
		_fail("Świętokrzyski's stays must use profiled membrane beams (no M_LAMP)")
	var kit := FileAccess.get_file_as_string(FACADE_KIT)
	var beam := kit.get_slice("func _beam(", 1).get_slice("\n\n\n##", 0)
	if not beam.contains("profiled := false") or not beam.contains("Vector2(-1, -2 if profiled else -1)") \
			or not beam.contains("var uv_b := Vector2(-1, -1)") \
			or not beam.contains("uv_a, uv_a, uv_b, -1.0, solid)") \
			or not beam.contains("uv_a, uv_b, uv_b, -1.0, solid)"):
		_fail("_beam must encode profiled stays from shaft UV (-1, -2) to deck UV (-1, -1)")
	var building := FileAccess.get_file_as_string("res://shaders/building.gdshader")
	var membrane := building.get_slice("mode == M_MEMBRANE) {", 1).get_slice("\n\t}\n", 0)
	if not membrane.contains("clamp(-uv.y - 1.0, 0.0, 1.0)") or not membrane.contains("1.0 - smoothstep(0.0, 0.95, t)") \
			or not membrane.contains("* gain, float(abs(param - SWIETO_STAY_PARAM) < 0.01)"):
		_fail("building.gdshader's stay membrane must fade from deck to shaft")
	var leg := river.get_slice("func _swieto_leg(", 1).get_slice("\n\n\n", 0)
	if swieto.contains("kit_flood(") or not swieto.contains("_mode = SWIETO_PYLON_MODE\n\t\t_swieto_leg(") \
			or not leg.contains("var h0 := y0 - deck") or not leg.contains("SWIETO_TOP - deck)"):
		_fail("Świętokrzyski's legs must use deck-relative uplight")
	var stone := building.get_slice("} else if (mode == M_STONE) {", 1).get_slice("} else if (mode == M_ATTIC) {", 0)
	if not stone.contains("abs(param - SWIETO_PYLON_PARAM) < 0.01") \
			or not building.contains("mode == M_STONE, abs(fract(style_x) - SWIETO_PYLON_PARAM) < 0.01"):
		_fail("building.gdshader must use the pylon constant for uplight and to suppress extra lamp wash")
	_check_reserved_profile(river, swieto, building, kit, "SWIETO_PYLON", "M_STONE")
	_check_reserved_profile(river, swieto, building, kit, "SWIETO_STAY", "M_MEMBRANE")


## Read the bridge codes from source and look for collisions at material setters and flood inputs.
func _check_reserved_profile(river: String, swieto: String, shader: String, kit: String,
		profile: String, material: String) -> void:
	var param := profile + "_PARAM"
	var mode := profile + "_MODE"
	var gd_param := RegEx.create_from_string("(?m)^const %s[ \t]*:=[ \t]*(%s)[ \t]*(?:#[^\n]*)?$" % [param, NUMBER]).search(river)
	var shader_param := RegEx.create_from_string("(?m)^const float %s\\s*=\\s*(%s)\\s*;" % [param, NUMBER]).search(shader)
	var packing := "const %s := %s + %s\n" % [mode, material, param]
	if gd_param == null or shader_param == null or not river.contains(packing):
		_fail("cannot read %s's numeric constants or its %s packing" % [profile, material])
		return
	var fraction := gd_param.get_string(1).to_float()
	if fraction != shader_param.get_string(1).to_float():
		_fail("%s differs between river.gd (%s) and building.gdshader (%s)" % [param, fraction, shader_param.get_string(1)])
	var strip := RegEx.create_from_string('"(?:\\\\.|[^"\\\\\n])*"|\'(?:\\\\.|[^\'\\\\\n])*\'|#[^\n]*')
	var literals := RegEx.create_from_string("(?m)^\\s*const\\s+(\\w+)\\s*(?::\\s*float\\s*)?:?=\\s*(%s)[ \t]*$" % NUMBER)
	var kit_values := _numeric_constants(literals, strip.sub(kit, "", true))
	if not kit_values.has(material):
		_fail("cannot read %s's base material mode from facade_kit.gd" % material)
		return
	var base: float = kit_values[material]
	var term := "(%s|[A-Za-z_]\\w*)" % NUMBER
	var rules: Array[RegEx] = [
		RegEx.create_from_string("\\b%s\\s*\\+\\s*\\(?\\s*%s\\b" % [material, term]),
		RegEx.create_from_string("(?<![\\w.])%s\\s*\\+\\s*%s\\b" % [term, material]),
	]
	if material == "M_STONE":
		rules.append(RegEx.create_from_string("\\b(?:_flood_frac\\s*:?=|kit_flood\\s*\\()\\s*%s\\b" % term))
		rules.append(RegEx.create_from_string("\\bconst FLOOD_\\w+\\s*:=\\s*%s\\b" % term))
	var packed := RegEx.create_from_string(
			"\\b(?:(?:%s|\\w*(?i:mode))\\s*(?::\\s*float\\s*)?:?=|(?:_?uv2\\s*=|set_uv2\\s*\\()\\s*Vector2\\s*\\()\\s*(%s)\\b"
			% [material, NUMBER])
	var reserved := RegEx.create_from_string("\\b(?:%s|%s)\\b" % [param, mode])
	for path: String in _scripts("res://scripts"):
		var source := FileAccess.get_file_as_string(path)
		if path == RIVER:
			# Blank the owning code so a collision below it keeps its original line number.
			for owned: String in [swieto, gd_param.get_string(), packing]:
				source = source.replace(owned, "\n".repeat(owned.count("\n")))
		var code := strip.sub(source, "", true)
		var values := kit_values.duplicate()
		values.merge(_numeric_constants(literals, code), true)
		var collisions := reserved.search_all(code)
		for rule: RegEx in rules:
			for hit: RegExMatch in rule.search_all(code):
				var operand := hit.get_string(1)
				var value: float = operand.to_float() if operand.is_valid_float() else values.get(operand, INF)
				if absf(value - fraction) < 0.01:
					collisions.append(hit)
		for hit: RegExMatch in packed.search_all(code):
			if absf(hit.get_string(1).to_float() - base - fraction) < 0.01:
				collisions.append(hit)
		for hit: RegExMatch in collisions:
			_fail("%s:%d uses %s's reserved %s fraction (%s)" % [path,
					1 + code.count("\n", 0, hit.get_start()), profile, material, fraction])


func _numeric_constants(pattern: RegEx, code: String) -> Dictionary:
	var values := {}
	for hit: RegExMatch in pattern.search_all(code):
		values[hit.get_string(1)] = hit.get_string(2).to_float()
	return values


func _scripts(dir: String) -> PackedStringArray:
	var paths: PackedStringArray = []
	for file: String in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			paths.append(dir.path_join(file))
	for child: String in DirAccess.get_directories_at(dir):
		paths.append_array(_scripts(dir.path_join(child)))
	return paths


func _fail(msg: String) -> void:
	_fails.append(msg)


func _finish() -> void:
	if _fails.is_empty():
		print("check_deck_surface: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_deck_surface: FAIL " + f)
		quit(1)
