extends "res://scripts/place.gd"
## The fronts study (living-city phase 2, F 2026-12-11): the generic fronts of front_kit.gd on real
## Marszałkowska walls in five situations (a row of plain shops, a corner, a café terrace, MDM's
## arcade, a spot with no room), so F sees how they sit in the buildings before any is placed in
## the city. Built only with `--front-study[=v0|v1|v2|v3|cards|biedronix]` (v2 stands each front on the drawn wall, its "drawn" row from tools/front_walls.gd) (places.gd skips the row otherwise); one poured mesh,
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
		if variant in ["v2", "v3", "cards", "biedronix"] and drawn.get("walk") != null:
			proud = float(drawn["walk"])
		var w := a.distance_to(b)
		if variant in ["v3", "cards"] and drawn.get("glass_top") != null:
			# v3: the host draws its own glass: dress it, hang the sign at its glass top, span whole bays
			fit["dress"] = true
			fit["top"] = float(drawn["glass_top"])
			var span := [] if bool(fit.get("no_snap", false)) else _bays_span(drawn.get("bays", []), w)
			if not span.is_empty():
				# the probe's u runs along (-n.z, n.x) in the map plane
				mid = mid + Vector2(-n2.y, n2.x) * (span[0] + span[1]) * 0.5
				w = span[1] - span[0]
		if variant == "cards" and str(drawn.get("kind", "")) == "arcade" and bool(fit.get("plate", false)) and drawn.get("upper") != null:
			# in an arcade the plate goes on the colonnade's outer lintel, seen from the street (the card
			# pilot: a plate inside the arcade is hidden behind the columns), at the probe's upper height
			proud = float(drawn["upper"])
			fit["top"] = 5.2 - 0.3
		if fit.has("chain"):
			# the chain pilot (BIEDRONIX): a host with its own shop glass is dressed, the sign at its top
			if str(drawn.get("kind", "")) == "arcade" and drawn.get("upper") != null:
				# under an arcade the sign goes on its outer face, over the openings (seen from the street)
				proud = float(drawn["upper"])
				fit["dress"] = true
				fit["pavilion"] = false
				fit["top"] = 3.2
			elif drawn.get("glass_top") != null and not bool(fit.get("pavilion", false)):
				fit["dress"] = true
				fit["top"] = float(drawn["glass_top"])
		var base := mid + n2 * proud
		var g: float = map.ground_height(base.x, base.y)
		var xf := Transform3D(Basis(x, Vector3.UP, n), Vector3(base.x, g, base.y) + n * 0.02)
		var built: Array[String] = []
		if fit.has("chain"):
			built = FrontKit.add_chain_front(st, xf, str(fit["chain"]), w, fit)
		else:
			built = FrontKit.add_front(st, xf, str(f["style"]), w, fit)
		count += 1
		print("front_study: %s %s %.1f m at %.0f, %.0f (%+.2f m off the outline, sign at %s m): %s" % [f["spot"], f["style"], w, mid.x, mid.y, proud, str(fit.get("top", FrontKit.GLASS_TOP)), ", ".join(built)])
	pour(st.commit(), true, "FrontStudy")


## The host's window groups (probe u) that lie on the front (within w / 2 + 0.3 m of its middle:
## a group is never shared with the next front), as one span
## [u0, u1] with a 0.1 m margin; the group nearest the middle when none does; [] without bays.
static func _bays_span(bays: Array, w: float) -> Array:
	var lo := INF
	var hi := -INF
	var nearest: Array = []
	for b: Array in bays:
		var c := (float(b[0]) + float(b[1])) * 0.5
		if float(b[0]) >= -w * 0.5 - 0.3 and float(b[1]) <= w * 0.5 + 0.3:
			lo = minf(lo, float(b[0]))
			hi = maxf(hi, float(b[1]))
		if nearest.is_empty() or absf(c) < absf((float(nearest[0]) + float(nearest[1])) * 0.5):
			nearest = b
	if lo == INF:
		if nearest.is_empty():
			return []
		lo = float(nearest[0])
		hi = float(nearest[1])
	return [lo - 0.1, hi + 0.1]
