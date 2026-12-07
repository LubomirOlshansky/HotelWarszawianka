extends SceneTree
## Wet bridge decks at night (F's night reel, 2026-12-07: "with the bridge something is wrong
## with the lighting"). The surface map (tools/bake_water.py) writes a deck's road over the water
## under it and the deck's height into A as (y + 32) * 4. Before the fix the post pass read the
## river under Most Świętokrzyski as road and laid the street's puddles on it (pale blotches),
## the deck's own puddles mirrored the lit stays into white smears, and the deck lamps' streaks
## ran into one glare. This check keeps the root causes out:
##   1. city_maps.gdshaderinc decodes the deck height in one place (city_deck_y), the inverse of
##      the bake's (y + 32) * 4, and returns "no deck" for A = 0;
##   2. post.gdshader decodes through it, mirrors nothing under a deck and lays no puddles on one;
##   3. ground.gdshader dims the river's lamp columns under a deck and in the rain, and halves the
##      lamp streaks on a deck's wet road.
## Source only, no map, no renderer (CI quick).
## Prints `check_deck_surface: OK`, else what failed, and exits 0 / 1.
##   godot --headless --path game --script res://tools/check_deck_surface.gd

const INC := "res://shaders/city_maps.gdshaderinc"
const POST := "res://shaders/post.gdshader"
const GROUND := "res://shaders/ground.gdshader"

var _fails: PackedStringArray = []


func _init() -> void:
	var inc := FileAccess.get_file_as_string(INC)
	var post := FileAccess.get_file_as_string(POST)
	var ground := FileAccess.get_file_as_string(GROUND)
	if inc.is_empty() or post.is_empty() or ground.is_empty():
		_fail("a shader file is missing (%s, %s, %s)" % [INC, POST, GROUND])
		_finish()
		return
	# 1. One decode, the bake's inverse.
	if not inc.contains("float city_deck_y(vec4 surf)"):
		_fail("city_maps.gdshaderinc has no city_deck_y(vec4 surf)")
	elif not inc.contains("surf.a * 255.0 / 4.0 - 32.0"):
		_fail("city_deck_y no longer decodes A as (y + 32) * 4 (tools/bake_water.py)")
	# The same arithmetic here, round-tripped through the bake's byte for decks the map has
	# (river level ~78 m up to the Wisłostrada viaducts).
	for y in [-20.0, 0.0, 12.5, 30.0]:
		var a := clampi(roundi((y + 32.0) * 4.0), 1, 255)
		var back := a / 4.0 - 32.0
		if absf(back - y) > 0.25:
			_fail("deck height %.2f decodes as %.2f" % [y, back])
	# 2. The post pass.
	if not post.contains("city_deck_y(surf)"):
		_fail("post.gdshader decodes the deck height on its own, not through city_deck_y")
	if not post.contains("bool on_deck"):
		_fail("post.gdshader has no on_deck: the river under a bridge reads as the deck's road again")
	elif not post.contains("!on_deck) {\n\t\t\twater = 0.0;"):
		_fail("post.gdshader no longer clears the reflections under a deck")
	if not post.contains("road + paving > 0.0 && !on_deck"):
		_fail("post.gdshader lays puddles on bridge decks again (they mirror the lit stays)")
	# 3. The ground's lamp light.
	if not ground.contains("lamp_columns(wp, away, 1.6) * 0.7 * (under_deck ? 0.3 : 1.0) * (1.0 - 0.55 * rain)"):
		_fail("ground.gdshader's river lamp columns lost the deck shade or the rain dimming")
	if not ground.contains("* mix(1.0, 0.5, step(0.001, surf.a))"):
		_fail("ground.gdshader's lamp streaks on a deck's wet road are no longer halved")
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
