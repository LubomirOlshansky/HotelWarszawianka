extends SceneTree
## Material ids read through `int()` stay exact on every camera (2026-12-08, the castle's
## street-level shot for an X reply). building.gdshader packs a mode and its parameter in UV2.x
## (M_DIAL = 5, M_GOLD = 4, M_LAMP = 10, + a fraction) and its fragment decodes it with int().
## The value is the same on a triangle's three corners, so the orthographic game camera read it
## exactly; a perspective camera's interpolation rounded 5.0 to 4.9999995 on some pixels, int()
## took the next mode down and the Clock Tower's dials and the Bazyliszek's gold speckled.
##
## Source only (no map): in every shader under res://shaders, a varying that the vertex stage
## fills from UV2 and the fragment stage passes to int() must be declared `flat`. `-- --selftest`
## runs the rule on the old building.gdshader lines (must fail) and on the fixed ones (must pass).
## Prints `check_shader_ids: OK`, else the offending shader and varying, exit 1.
##   godot --headless --path game --script res://tools/check_shader_ids.gd

const DIR := "res://shaders/"

## The old building.gdshader (smooth `style`, int(style.x)): the rule must flag it.
const OLD := "varying vec2 style;\nvoid vertex() {\n\tstyle = UV2;\n}\nvoid fragment() {\n\tint mode = style.x >= 2.0 ? int(style.x) : 0;\n}\n"
## The fixed one: the id read from a flat varying.
const NEW := "varying vec2 style;\nvarying flat float style_x;\nvoid vertex() {\n\tstyle = UV2;\n\tstyle_x = UV2.x;\n}\nvoid fragment() {\n\tint mode = style_x >= 2.0 ? int(style_x) : 0;\n}\n"

var _varying := RegEx.create_from_string("(?m)^\\s*varying\\s+(flat\\s+|smooth\\s+)?(?:highp\\s+|mediump\\s+|lowp\\s+)?[a-z0-9]+\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*;")


func _init() -> void:
	if "--selftest" in OS.get_cmdline_user_args():
		var bad := _offenders(OLD)
		var good := _offenders(NEW)
		if bad.is_empty() or not good.is_empty():
			print("check_shader_ids: FAIL selftest (old flagged %s, fixed flagged %s)" % [bad, good])
			quit(1)
			return
		print("check_shader_ids: selftest OK (old flagged %s)" % [bad])
	var fails: PackedStringArray = []
	var n := 0
	for f in DirAccess.get_files_at(DIR):
		if not (f.ends_with(".gdshader") or f.ends_with(".gdshaderinc")):
			continue
		n += 1
		for v in _offenders(FileAccess.get_file_as_string(DIR + f)):
			fails.append("%s: varying `%s` comes from UV2 and goes through int(): declare it `flat`" % [f, v])
	if not fails.is_empty():
		for line in fails:
			print("check_shader_ids: " + line)
		print("check_shader_ids: FAIL (%d)" % fails.size())
		quit(1)
		return
	print("check_shader_ids: OK (%d shaders)" % n)
	quit(0)


## The smooth varyings filled from UV2 that the code passes to int() (directly or a component).
func _offenders(code: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for m in _varying.search_all(code):
		if m.get_string(1).strip_edges() == "flat":
			continue
		var name := m.get_string(2)
		var fed := RegEx.create_from_string("\\b%s\\s*=\\s*UV2\\b" % name)
		var read := RegEx.create_from_string("\\bint\\s*\\(\\s*%s\\b" % name)
		if fed.search(code) != null and read.search(code) != null:
			out.append(name)
	return out
