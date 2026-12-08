extends SceneTree
## Wet bridge decks at night (F's night reel, 2026-12-07: "with the bridge something is wrong
## with the lighting"). The surface map (tools/bake_water.py) writes a deck's road over the water
## under it and the deck's height into A as (y + 32) * 4. Before the fix the post pass read the
## river under Most Świętokrzyski as road and laid the street's puddles on it (pale blotches),
## the deck's own puddles mirrored the lit stays into white smears, and the deck lamps' streaks
## ran into one glare; the river's lamp columns spread into round blotches. This check keeps
## the root causes out (Codex review 2026-12-08):
##   1. post.gdshader mirrors nothing on a deck's footprint (A > 0), on the deck or under it;
##   2. ground.gdshader lays no puddles (and so no drop rings) on a deck, cuts the lamp streaks to a fifth on
##      a deck's wet road, and dims the river's lamp columns under a deck and in the rain;
##   3. lamp_columns keeps a narrow core (neighbouring lamps stay separate streaks), a faint wash,
##      and breaks up harder in the rain;
##   4. on wet roads the lamp pools blend smooth, dim a little, and the streaks lead (ADR-0029);
##      dry roads keep the pixel bands.
## Source only, no map, no renderer (CI quick).
## Prints `check_deck_surface: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_deck_surface.gd

const POST := "res://shaders/post.gdshader"
const GROUND := "res://shaders/ground.gdshader"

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
	# 2. The ground's puddles and lamp light.
	if not ground.contains("id < 0)), surf.a <= 0.0))) {\n\t\t\tfloat pm"):
		_fail("ground.gdshader lays puddles on bridge decks again")
	if not ground.contains("lamp_columns(wp, away, 1.6) * 0.7 * (under_deck ? 0.3 : 1.0) * (1.0 - 0.3 * rain)"):
		_fail("ground.gdshader's river lamp columns lost the deck shade or the rain dimming")
	if not ground.contains("* mix(1.0, 0.2, step(0.001, surf.a))"):
		_fail("ground.gdshader's lamp streaks on a deck's wet road are no longer cut to a fifth")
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
	if not night.contains("vec4 lamp_pool(vec2 xz, vec2 frag, float soft)") or not night.contains("mix(level, smooth_level, soft)"):
		_fail("night.gdshaderinc's lamp_pool lost its soft blend (ADR-0029)")
	if not ground.contains("lamp_pool(wp, FRAGCOORD.xy, smoothstep(0.1, 0.6, wetness))"):
		_fail("ground.gdshader no longer softens the lamp pools on wet roads (ADR-0029)")
	if not ground.contains("pool.a *= 1.0 - 0.45 * wetness;") or not ground.contains("* (1.0 + 0.9 * wetness) *"):
		_fail("ground.gdshader's wet pool dimming or wet streak boost is gone (ADR-0029)")
	_finish()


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
