## The opt-in fence answer uses the baked row and builder protection.
extends SceneTree

const Rules := preload("res://scripts/barrier_rules.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Solidity := preload("res://scripts/solidity.gd")

var problems: Array[String] = []


func _initialize() -> void:
	var line := {"ty": "wall_precast", "h": 0.25, "hs": 0.9, "fv2": {"bt": "LOW", "sc": "R"}}
	var kerb := Rules.read(line, false)
	if kerb["response"] != "R" or kerb["height"] != 0.25 or kerb["tier"] != Rules.Tier.LOW:
		problems.append("Explicit kerb height and candidate answer")
	var hazard := Rules.read(line, true)
	if hazard["response"] != "H" or hazard["tier"] != Rules.Tier.HAZARD:
		problems.append("Builder protection overrides a kerb")
	var net := Rules.read({"ty": "ball_net", "h": 6.2}, false)
	if net["response"] != "S" or net["height"] != 6.2 or net["tier"] != Rules.Tier.LIGHT:
		problems.append("A tall net reads the LIGHT/S row default")
	var rail := Rules.read({"ty": "ball_net", "h": 6.2, "fv2": {"ty": "guard_rail", "bh": 0.75}}, false)
	if rail["type"] != &"guard_rail" or rail["height"] != 0.75 or rail["response"] != "H":
		problems.append("A structural correction reads the replacement row")
	if not Rules.stamp_matches({}, false) or Rules.stamp_matches({}, true) \
			or Rules.stamp_matches({Rules.STAMP_KEY: Rules.VERSION}, false) \
			or not Rules.stamp_matches({Rules.STAMP_KEY: Rules.VERSION}, true):
		problems.append("Only the matching fence rule version can load a prebuilt city")
	_builder_cases()
	for problem in problems:
		print("PROBLEM ", problem)
	print("check_barrier_rules: OK" if problems.is_empty() else "check_barrier_rules: %d problems" % problems.size())
	quit(0 if problems.is_empty() else 1)


## Compare actual mesh arrays, panel buffers, faces and soft metadata with the flag off.
func _builder_cases() -> void:
	var p := [2990.0, 3000.0, 3010.0, 3000.0]
	var fence := {"k": "fence", "ty": "bars_pier", "sc": "S", "p": p, "g": [[8.0, 2.0, 0]]}
	var v2 := {"fv2": {"ty": "guard_rail", "sc": "R", "bt": "LOW", "bh": 0.25, "g": []}}
	for look: StringName in [&"classic", &"typed", &"panels"]:
		Solidity.set_barrier_look(look)
		var legacy := _build(fence, false)
		var decorated := _build(fence.merged(v2), false)
		if var_to_bytes(legacy) != var_to_bytes(decorated) or (legacy["soft"] as Dictionary).has("tiers"):
			problems.append("Default %s output depends on candidate fields" % look)
		_default_hard_look(look, p)
		var rail := {"k": "fence", "ty": "bars_black", "ft": "railing", "p": p, "h": 0.25,
				"sc": "H", "fv2": {"bt": "LOW", "sc": "R"}}
		for hard in [false, true]:
			var kerb := _build(rail, true, hard)
			if not (kerb["faces"] as Dictionary).is_empty() or not (kerb["soft"] as Dictionary).is_empty():
				problems.append("%s R railing emitted faces or sweep data (hard: %s)" % [look, hard])
		var rim := {"k": "wall", "ty": "wall_precast", "p": p, "h": 0.4,
				"sc": "R", "fv2": {"bt": "LOW", "sc": "S"}}
		var solid_rim := _build(rim, false)
		var yielding_rim := _build(rim, true)
		if (solid_rim["faces"] as Dictionary).is_empty() or not (solid_rim["soft"] as Dictionary).is_empty() \
				or (yielding_rim["soft"] as Dictionary).is_empty():
			problems.append("%s the 0.4 m precast rim should route from legacy faces to an opt-in sweep" % look)
		var hazard := _build(fence, true, false, true)
		if (hazard["faces"] as Dictionary).is_empty() or not (hazard["soft"] as Dictionary).is_empty() \
				or hazard["gaps"] != 0:
			problems.append("%s landmark protection must keep the line hard and close generated cuts" % look)
		var placed := _build({"k": "fence", "ty": "rail_tram", "st": "tram_railing", "sc": "S", "p": p, "h": 0.25}, true)
		var segments: PackedFloat64Array = (placed["soft"] as Dictionary).get("segs", PackedFloat64Array())
		if segments.is_empty() or not is_equal_approx(segments[8], 1.1):
			problems.append("%s placed tram railing must use its resolved height in the sweep" % look)

	for look: StringName in [&"typed", &"panels"]:
		Solidity.set_barrier_look(look)
		var bay := _build(fence, true)
		var hard := _build(fence, true, true)
		var soft: Dictionary = bay["soft"]
		var ids: PackedStringArray = soft.get("ids", PackedStringArray())
		var tiers: PackedByteArray = soft.get("tiers", PackedByteArray())
		if ids != PackedStringArray([CityBarriers.damage_id("fence", p)]) or tiers != PackedByteArray([Rules.Tier.LIGHT]):
			problems.append("%s iron bay must keep its damage ID and one LIGHT tier byte" % look)
		if int(bay["diamonds"]) == 0 or bay["diamonds"] != hard["diamonds"] or bay["faces"] != hard["faces"]:
			problems.append("%s pier diamonds must survive both soft and hard builds" % look)
		if not (hard["soft"] as Dictionary).is_empty():
			problems.append("%s no-soft build must omit sweep metadata" % look)
	CityBarriers.fence_v2 = false
	CityBarriers.soft_off = false
	Solidity._look_override = &""  # back to the palette default (set_barrier_look refuses "")


## Removing the opt-in palette data must leave the full shipping sector output identical.
func _default_hard_look(look: StringName, p: Array) -> void:
	var rows: Dictionary = Solidity._looks["row"]
	for id: StringName in Solidity.looks():
		var row := Solidity.look_row(id)
		if not row.has("fv2_look"):
			continue
		var kind := str(row.get("hard_kind", "wall" if row["family"] == "heavy" and row["draw"] == "slab" else "fence"))
		if str(row.get("top", "")) == "leafy" and row["draw"] == "slab":
			kind = "hedge"
		var line := {"k": kind, "ty": str(id), "sc": "H", "p": p, "hz": "drop"}
		if id == &"guard_rail":
			line["h"] = 6.2
		var legacy := _build(line, false)
		line["fv2"] = {"bt": "HAZARD", "sc": "H", "bh": 0.75, "hz": "water"}
		var decorated := _build(line, false)
		var plain := row.duplicate()
		plain.erase("fv2_look")
		rows[id] = plain
		var baseline := _build(line, false)
		rows[id] = row
		if var_to_bytes(legacy) != var_to_bytes(decorated) or var_to_bytes(legacy) != var_to_bytes(baseline):
			problems.append("Default %s %s output depends on candidate shape or height" % [look, id])


func _build(line: Dictionary, trial: bool, hard := false, protected := false) -> Dictionary:
	CityBarriers.fence_v2 = trial
	CityBarriers.soft_off = hard
	var map := MapBuilder.new()
	map._in_sector = true
	map._sector = Vector2i(5, 5)
	map._sector_rect = Rect2(2560.0, 2560.0, 512.0, 512.0)
	map.data = {"lines": [line]}
	if protected:
		map.barriers._guards_made = true
		map.barriers._guard_boxes.append(Rect2(2980, 2990, 40, 20))
		map.barriers._guard_rings.append(PackedVector2Array([Vector2(2985, 2995), Vector2(3015, 2995),
				Vector2(3015, 3005), Vector2(2985, 3005)]))
	var surface := Chunked.new()
	map.barriers.build_barriers(surface)
	var meshes: Array = []
	for mesh: ArrayMesh in surface.meshes():
		meshes.append(mesh.surface_get_arrays(0))
	var panels := {}
	for tile: Vector2i in map.barriers.panel_tiles:
		var panel: CityBarriers.PanelTile = map.barriers.panel_tiles[tile]
		panels[tile] = [panel.buf, panel.meta(), panel.box]
	var faces: Dictionary = map._solids
	var soft: Dictionary = map.barriers.soft_data()
	# Compare restored hard faces by class. Within the same class a pier can precede a soft bay.
	var restored := CityBarriers.soft_hard_faces(soft, map._sector_rect) if not soft.is_empty() else {}
	for cls: StringName in restored:
		var existing: PackedVector3Array = faces.get(cls, PackedVector3Array())
		existing.append_array(restored[cls])
		faces[cls] = existing
	var out := {"meshes": meshes, "panels": panels, "faces": faces, "soft": soft,
			"diamonds": map.barriers.kit_diamonds, "gaps": map.barriers.gate_counts["gaps"]}
	map.free()
	return out
