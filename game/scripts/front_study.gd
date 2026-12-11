extends "res://scripts/place.gd"
## The fronts study (living-city phase 2, F 2026-12-11): the generic fronts of front_kit.gd on real
## Marszałkowska walls in five situations (a row of plain shops, a corner, a café terrace, MDM's
## arcade, a spot with no room), so F sees how they sit in the buildings before any is placed in
## the city. Built only with `--front-study[=v0|v1|v2]` (v2 stands each front on the drawn wall, its "drawn" row from tools/front_walls.gd) (places.gd skips the row otherwise); one poured mesh,
## nothing solid. The spots are game/data/front_study.json (from tools/front_slots.py).

const FrontKit := preload("res://scripts/front_kit.gd")
const STUDY := "res://data/front_study.json"


func build() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(STUDY))
	if not data is Dictionary:
		push_error("front_study: %s missing or broken" % STUDY)
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var variant := str((ctx.get("logs", {}) as Dictionary).get("front_study", "v1"))
	for f: Dictionary in data["fronts"]:
		if not (f.get("v", []) as Array).has(variant):
			continue
		var a := Vector2(f["a"][0], f["a"][1])
		var b := Vector2(f["b"][0], f["b"][1])
		var n2 := Vector2(f["n"][0], f["n"][1]).normalized()
		var mid := (a + b) * 0.5
		var n := Vector3(n2.x, 0.0, n2.y)
		var x := Vector3.UP.cross(n).normalized()  # right-handed: x along the wall, y up, z out
		var fit: Dictionary = (f["fit"] as Dictionary).duplicate()
		var corner := int(fit.get("corner", 0))
		if corner != 0:
			var end := b if corner > 0 else a
			fit["corner"] = 1 if Vector3(end.x - mid.x, 0.0, end.y - mid.y).dot(x) > 0.0 else -1
		# v2: on the wall the city DRAWS (tools/front_walls.gd), which can stand 1-3 m off the outline
		var proud := 0.0
		var drawn: Dictionary = f.get("drawn", {}) if f.get("drawn") is Dictionary else {}
		if variant == "v2" and drawn.get("walk") != null:
			proud = float(drawn["walk"])
		var base := mid + n2 * proud
		var g: float = map.ground_height(base.x, base.y)
		var xf := Transform3D(Basis(x, Vector3.UP, n), Vector3(base.x, g, base.y) + n * 0.02)
		var built := FrontKit.add_front(st, xf, str(f["style"]), a.distance_to(b), fit)
		count += 1
		print("front_study: %s %s %.1f m at %.0f, %.0f (%+.2f m off the outline): %s" % [f["spot"], f["style"], a.distance_to(b), mid.x, mid.y, proud, ", ".join(built)])
	pour(st.commit(), true, "FrontStudy")
