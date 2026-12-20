## The opt-in fence answer uses the baked row and builder protection.
extends SceneTree

const Rules := preload("res://scripts/barrier_rules.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Solidity := preload("res://scripts/solidity.gd")
const WallMarks := preload("res://scripts/wall_marks.gd")

class FlatMap extends "res://scripts/map_builder.gd":
	func terrain_height(_x: float, _z: float) -> float:
		return 0.0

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
	_default_ignores_trial_keys()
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
		_visible_paths(look, p)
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


## Check the legacy payload alongside original-distance runs in the opt-in paths.
func _visible_paths(look: StringName, p: Array) -> void:
	for c: Array in [["wall", "balustrade_rail", "balustrade_rail"], ["fence", "rail_tram", "tram_railing"]]:
		var line := {"k": c[0], "ty": c[1], "st": c[2], "sc": "S", "p": p}
		var legacy_rail := _build(line, false)
		line["fv2"] = {"sc": "S", "bt": "LIGHT", "g": [[3.5, 3.0, 0]]}
		var decorated_rail := _build(line, false)
		if var_to_bytes(legacy_rail) != var_to_bytes(decorated_rail) or not (legacy_rail["panels"] as Dictionary).is_empty():
			problems.append("Default %s placed %s changed geometry or began drawing panels" % [look, c[2]])
	var wall := {"k": "wall", "ty": "wall_precast", "sc": "S", "h": 0.55, "p": p}
	for cut: String in ["stair", "sunken"]:
		if cut == "sunken":
			wall["p"] = [2990.0, 3000.0, 2997.5, 3000.0, 3002.5, 3000.0, 3010.0, 3000.0]
		var patch := {"fv2": {"sc": "S", "bt": "LOW"}}
		var legacy := _build(wall, false, false, false, cut)
		var decorated := _build(wall.merged(patch), false, false, false, cut)
		var candidate := _build(wall.merged(patch), true, false, false, cut)
		var before := _runs(legacy)
		var after := _runs(candidate)
		var legacy_end := 8.75 if cut == "stair" else 7.5
		var original_start := 20.0 - legacy_end
		if var_to_bytes(legacy) != var_to_bytes(decorated) or before != PackedFloat64Array([0.0, legacy_end]):
			problems.append("Default %s %s changed legacy geometry, marks or sweep runs" % [look, cut])
		if after != PackedFloat64Array([0.0, original_start]):
			problems.append("F04 %s %s sweep resumes at %s, expected %.2f" % [look, cut, after, original_start])
		if look == &"panels" and GpuQuirks.panels():
			var tiles: Dictionary = candidate["panels"]
			var buf: PackedFloat32Array = tiles.get(Vector2i(5, 5), [PackedFloat32Array()])[0]
			var saw_resume := false
			for o in range(0, buf.size(), CityBarriers.PANEL_FLOATS):
				var x := buf[o + 3] - 2990.0
				if x >= original_start:
					saw_resume = saw_resume or is_equal_approx(x, original_start)
					if not is_equal_approx(x, buf[o + 13]):
						problems.append("F04 %s panel run %.2f at %.2f" % [cut, buf[o + 13], x])
			if not saw_resume:
				problems.append("F04 %s missing first panel piece after the cut" % cut)

	var hoarding := {"k": "fence", "ty": "hoarding", "h": 2.0, "sc": "S", "p": p}
	var legacy := _build(hoarding, false)
	hoarding["fv2"] = {"sc": "S", "bt": "LIGHT"}
	var decorated := _build(hoarding, false)
	var trial := _build(hoarding, true)
	var counts: Dictionary = legacy["marks"]
	if var_to_bytes(legacy) != var_to_bytes(decorated) or (look == &"typed" and not counts.has("banner")):
		problems.append("Default %s hoarding changed when given a candidate record" % look)
	if (trial["marks"] as Dictionary).has("banner"):
		problems.append("F04 %s put a static banner on a yielding hoarding" % look)

	var masonry := {"k": "wall", "ty": "wall_precast", "h": 0.8, "sc": "S",
			"p": [2680.0, 2900.0, 3050.0, 2900.0]}
	legacy = _build(masonry, false)
	masonry["fv2"] = {"sc": "S", "bt": "LOW"}
	decorated = _build(masonry, false)
	trial = _build(masonry, true)
	if var_to_bytes(legacy) != var_to_bytes(decorated) or (look == &"typed" and (legacy["marks"] as Dictionary).is_empty()):
		problems.append("Default %s precast marks changed when given a candidate record" % look)
	if not (trial["marks"] as Dictionary).is_empty():
		problems.append("F04 %s put static marks on yielding precast" % look)
	if look == &"typed":
		masonry.erase("fv2")
		masonry["h"] = 1.8
		masonry["sc"] = "H"
		legacy = _build(masonry, false, false, false, "ramp")
		trial = _build(masonry, true, false, false, "ramp")
		if (legacy["marks"] as Dictionary).is_empty() or not (trial["marks"] as Dictionary).is_empty():
			problems.append("F04 marks for the omitted ramp wall must be suppressed only in the test mode")


static func _runs(result: Dictionary) -> PackedFloat64Array:
	var soft: Dictionary = result["soft"]
	var segs: PackedFloat64Array = soft.get("segs", PackedFloat64Array())
	var runs := PackedFloat64Array()
	for i in range(0, segs.size(), CityBarriers.SOFT_STRIDE):
		runs.append(segs[i + 9])
	return runs


func _build(line: Dictionary, trial: bool, hard := false, protected := false, cut := "") -> Dictionary:
	CityBarriers.fence_v2 = trial
	CityBarriers.soft_off = hard
	var map := FlatMap.new()
	map._in_sector = true
	map._sector = Vector2i(5, 5)
	map._sector_rect = Rect2(2560.0, 2560.0, 512.0, 512.0)
	map.data = {"lines": [line]}
	if cut == "stair":
		map.data["steps"] = [{"p": [3000.0, 2996.0, 3000.0, 3004.0], "w": 2.0}]
	elif cut == "sunken":
		map._sunk_box = Rect2(2997.5, 2996.0, 5.0, 4.0)
		map._sunk.append({"wide": PackedVector2Array(), "ring": PackedVector2Array([
				Vector2(2997.5, 3000.0), Vector2(3002.5, 3000.0), Vector2(3002.5, 2996.0), Vector2(2997.5, 2996.0)])})
	elif cut == "ramp":
		map._sunk_box = Rect2(2679.0, 2899.0, 372.0, 2.0)
		var ring := PackedVector2Array([Vector2(2679, 2899), Vector2(3051, 2899), Vector2(3051, 2901), Vector2(2679, 2901)])
		map._sunk.append({"wide": ring, "ring": ring})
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
	var marks := {}
	for tile: Vector2i in map.barriers.mark_tiles:
		var mark: WallMarks.Tile = map.barriers.mark_tiles[tile]
		marks[tile] = [mark.verts, mark.norms, mark.uvs, mark.quads]
	var out := {"meshes": meshes, "panels": panels, "faces": faces, "soft": soft,
			"marks": map.barriers.mark_counts, "mark tiles": marks, "slogans": map.barriers.slogan_log,
			"diamonds": map.barriers.kit_diamonds, "gaps": map.barriers.gate_counts["gaps"]}
	map.free()
	return out


## Audit of #1797 (2026-12-20): with the flag off, every look row and placed type builds the same
## city whether or not the palette carries the trial's keys (`break_row`, `fv2_*`, the tier fields):
## the shipping answer never reads them. Each row is built as a line of its own kind and height in
## every look, then again with those keys stripped from the in-memory palette rows.
const TRIAL_KEYS := ["break_row", "tier", "sc", "low_max", "above_low", "hard_kind"]


func _default_ignores_trial_keys() -> void:
	var p := [2990.0, 3000.0, 3010.0, 3000.0, 3010.0, 3006.0]
	var lines: Array[Dictionary] = []
	for id: StringName in Solidity.looks():
		var row := Solidity.look_row(id)
		if bool(row.get("fv2_panel", false)):
			continue
		var kind := "hedge" if str(id).begins_with("hedge") else ("wall" if str(row.get("family", "")) != "light" else "fence")
		lines.append({"k": kind, "ty": str(id), "sc": "S" if str(row.get("family", "")) == "light" else "H", "p": p})
	for st: String in ["tram_railing", "balustrade_rail", "low_wall", "basin_rim", "island_edge", "garden_ring", "pkin_wall"]:
		lines.append({"k": "wall" if st != "tram_railing" else "fence", "ty": "low_wall", "st": st, "sc": "S", "p": p})
	var looks: Array[StringName] = [&"classic", &"typed", &"panels"]
	var before := {}
	for look: StringName in looks:
		Solidity.set_barrier_look(look)
		for i in lines.size():
			before["%s/%d" % [look, i]] = var_to_bytes(_build(lines[i], false))
	var saved := _strip_trial_keys()
	var differ: Array[String] = []
	for look: StringName in looks:
		Solidity.set_barrier_look(look)
		for i in lines.size():
			if var_to_bytes(_build(lines[i], false)) != before["%s/%d" % [look, i]]:
				differ.append("%s %s%s" % [look, lines[i]["ty"], (" st " + str(lines[i]["st"])) if lines[i].has("st") else ""])
	_restore_rows(saved)
	Solidity._look_override = &""
	CityBarriers.fence_v2 = false
	if not differ.is_empty():
		problems.append("Default build reads trial palette keys: %s" % ", ".join(differ))


## Swaps the palette's look and type tables for copies without the trial keys (the loaded tables are
## read-only); returns the originals for _restore_rows.
func _strip_trial_keys() -> Array:
	var saved := [Solidity._looks, Solidity._types]
	var looks: Dictionary = Solidity._looks.duplicate(true)
	var types: Dictionary = Solidity._types.duplicate(true)
	for table: Dictionary in [looks, types]:
		var rows: Dictionary = table["row"]
		for id: Variant in rows.keys():
			var row: Dictionary = (rows[id] as Dictionary).duplicate(true)
			for key: Variant in row.keys():
				var k := str(key)
				if k in TRIAL_KEYS or k.begins_with("fv2"):
					row.erase(key)
			rows[id] = row
	Solidity._looks = looks
	Solidity._types = types
	return saved


func _restore_rows(saved: Array) -> void:
	Solidity._looks = saved[0]
	Solidity._types = saved[1]
