extends SceneTree
## A landmark site's ground and its own flights on the real map (2026-12-20, F: "the cinema doors are
## buried"; Kino Muranów, build/km2/brief.md). The 10 m GUGiK grid has nodes on a podium's terraces and
## roofs right at its foot, so the ground ramped up the front: 2.1 m at the cinema's doors, a 1-5 m mound
## along the whole 170 m podium, the fountain's steps half under it. The site now lays its own floors
## (map_builder.gd SUNKEN `km_*`, style floor) and builds its own flights (facade_kit.gd
## `kit_stair_flight`, map_builder.gd SITE_FLIGHTS). On the city's own heights (`terrain_height`, the
## SUNKEN floors in) this checks, per site in SITES:
##   - SILL: in a strip in front of the doors the ground is the doors' sill (the lowest point of the
##     site's mesh on the door line) within SILL_TOL, and nothing of the site stands in the strip
##     between the sill and the door's head;
##   - EDGE: every edge of the site's floor rings meets the ground outside within EDGE_TOL (a floor
##     ring gets no walls of its own: a level floor against the grid's slope is a step in the ground),
##     unless the outside point lies under the site (its zone), its flights or another floor;
##   - FOOT: along the podium's front the ground 0.8 m out (past the zone) is no more than MOUND over the ground 6 m further;
##   - FOUNT: the ground under the fountain's platform stays under its first step's foot;
##   - FLIGHTS: every OSM flight with a point in the site's flight footprints is skipped by the bake
##     (`_stair_skipped`, so neither built nor painted) and is one the site builds (its middle on a
##     kit flight's plan); every kit flight the site builds lies in its footprints; a flight whose
##     foot (`ground_foot`) or top (`ground_top`) stands on the ground meets it within FLIGHT_TOL.
## Street-front units use real pavement samples. Authored openings keep the pilot's step and
## doorway limits. Automatic openings also check shop headroom and the house's shared floor line.
## Legacy, villa and court openings check the survey's maximum burial depth. Shader rows clear
## the highest pavement sampled along their wall.
## Shops at the start and first turn check their thresholds without floor rings.
## ~40 s (the map's heights and the selected sites, no sectors).
##   godot --headless --path game --script res://tools/check_site_ground.gd [-- --without=km_]
## --without=PREFIX drops the SUNKEN floors whose key starts with it (the before picture: the grid alone).
## --site=KEY runs only the named ground check.

const MapBuilder := preload("res://scripts/map_builder.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Muranow := preload("res://scripts/landmarks/muranow.gd")
const StreetSwietokrzyska := preload("res://scripts/landmarks/street_swietokrzyska.gd")
const Marsz140 := preload("res://scripts/landmarks/marsz140.gd")
const FirstRoute := preload("res://scripts/landmarks/first_route.gd")
const TwardaHouses := preload("res://scripts/landmarks/twarda_houses.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const MeshQuality := preload("res://tools/check_mesh_quality.gd")  # the flights' riser and going ranges
const SAWA_PAVING_SAMPLES := [Vector2(23.2, 23.05), Vector2(21.6, 25.5), Vector2(17.6, 27.9),
		Vector2(2.0, 29.0), Vector2(-53.0, 24.5), Vector2(-74.0, 33.0)]
const MAP_PATH := "res://map/centrum.json"
const INDEX_PATH := "res://map/index.json"
const SILL_TOL := 0.05
const EDGE_TOL := 0.12
const MOUND := 0.35
const FLIGHT_TOL := 0.05
const OPENING_MAX_STEP := 0.45
const FRONT_MAX_BURIAL := 0.25
## Per site: the door line in its (u, v) frame (doors from u0 to u1 on v = 0, the square at +v), how
## deep the strip in front of them is, and the floor rings' key prefix. Kino Muranów: the glazed doors
## (muranow.gd `_km_cinema_front`), the café tables start 2.6 m out.
const SITES := {
	"kino_muranow": {"u0": -2.4, "u1": 2.4, "depth": 2.4, "head": 3.0, "floors": "km_",
			"solids": [Muranow.KM_PODIUM_OUTER, Muranow.KM_CINEMA_BOX,
				[[68.8, -20.9], [83.3, -20.9], [83.3, -12.8], [68.8, -12.8]],
				[[-84.2, -18.9], [-69.4, -18.9], [-69.4, -10.8], [-84.2, -10.8]]]},
}

var map: Node3D
var _frames := 0
var _only := ""
var problems: Array[String] = []


func _initialize() -> void:
	map = MapBuilder.new()
	root.add_child(map)
	map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH)), ShaderMaterial.new(), ShaderMaterial.new())
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--site="):
			_only = a.trim_prefix("--site=")
		if a.begins_with("--without="):
			var prefix := a.trim_prefix("--without=")
			var kept: Array[Dictionary] = []
			for sk: Dictionary in map._sunk:
				if not str(sk["key"]).begins_with(prefix):
					kept.append(sk)
			print("check_site_ground: without %d SUNKEN floors (%s*)" % [map._sunk.size() - kept.size(), prefix])
			map._sunk = kept


func _h(p: Vector2) -> float:
	return float(map.terrain_height(p.x, p.y))


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 2:
		return false
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	var marks := Landmarks.new(map, data)
	var checked := 0
	for key: String in SITES:
		if not _only.is_empty() and _only != key:
			continue
		var site: Dictionary = {}
		for s: Dictionary in marks.sites:
			if s["key"] == key:
				site = s
		if site.is_empty():
			problems.append("%s: no such site on the map" % key)
			continue
		var rec := MeshProbe.Recorder.new()
		var nf: int = marks.kit_flights.size()
		marks.build(rec, Rect2(), key)
		_check_site(key, SITES[key], site, rec, marks.kit_flights.slice(nf), data)
		checked += 1
	if _only.is_empty() or _only == "marsz138":
		_check_marsz138_sills(marks)
		checked += 1
	if _only.is_empty() or _only == "marsz140":
		_check_marsz140_sills(marks)
		checked += 1
	if _only.is_empty() or _only == "marsz136":
		_check_marsz136_sills(marks)
		checked += 1
	if _only.is_empty() or _only == "swietokrzyska_32_34":
		_check_s32_sills(marks)
		checked += 1
	if _only.is_empty() or _only == "dtc":
		_check_sawa_paving(marks)
		checked += 1
	var fronts := _check_street_fronts(marks)
	checked += fronts
	if checked == 0 and problems.is_empty():
		problems.append("no ground check for %s" % _only)
	map.queue_free()
	if problems.is_empty():
		print("check_site_ground: OK (%d sites)" % checked)
		quit(0)
	else:
		print("check_site_ground: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)
	return true


## Trace the production ground triangles across the forecourt. The granite bridges the
## former grass strip, clears the kerb and stair, and stays just above the drawn terrain.
func _check_sawa_paving(marks: Landmarks) -> void:
	var rec := MeshProbe.Recorder.new()
	map._build_sawa_paving(rec)
	var scene: GDScript = load("res://scripts/first_scene.gd")
	for local: Vector2 in SAWA_PAVING_SAMPLES:
		var p: Vector2 = scene.FRAME_O + scene.FRAME_S * local.x + scene.FRAME_T * local.y
		var floor_y: float = map._drawn_height(p.x, p.y)
		var y := _sawa_paving_height(rec.pos, p, floor_y)
		if not is_finite(y) or y - floor_y < 0.035 or y - floor_y > 0.14:
			problems.append("dtc: missing or misaligned granite at %s (street s,t)" % local)
	for p: Vector2 in [Vector2(-931.36, 164.07), Vector2(-922.5, 173.0),
			Vector2(-917.37, 191.32), Vector2(-916.5, 190.9)]:
		if is_finite(_sawa_paving_height(rec.pos, p, _h(p))):
			problems.append("dtc: granite extends over the carriageway or the stair at %s" % p)
	print("check_site_ground: Sawa granite %d triangles" % (rec.pos.size() / 3))
	var building := MeshProbe.Recorder.new()
	var campaign_root := Node3D.new()
	var saved_out: Node3D = map._out
	map._out = campaign_root
	marks.build(building, Rect2(), "dtc")
	map._out = saved_out
	var campaign := campaign_root.get_node_or_null("SawaCampaign") as MeshInstance3D
	if campaign == null:
		problems.append("dtc: campaign missing when built on real terrain")
	else:
		var uvs: PackedVector2Array = campaign.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		var fringe := 0
		for i in range(0, uvs.size(), 3):
			fringe += int(uvs[i].x < -1.0)
		var granite := rec.pos.size() / 3
		var structure := building.pos.size() / 3
		var prints := uvs.size() / 3 - fringe
		var total := structure + prints + fringe + granite
		print("check_site_ground: DTC budget %d building + %d prints + %d fringe + %d granite = %d" %
				[structure, prints, fringe, granite, total])
		if total > 52000:
			problems.append("dtc: building, campaign and granite exceed 52,000 triangles")
	campaign_root.free()


func _sawa_paving_height(faces: PackedVector3Array, p: Vector2, y: float) -> float:
	var top := Vector3(p.x, y + 4.0, p.y)
	var base := Vector3(p.x, y - 0.5, p.y)
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(top, base, faces[i], faces[i + 1], faces[i + 2])
		if hit != null:
			return (hit as Vector3).y
	return INF


## Doors and shop glass that a street's own part draws (the look's `own`). They may stand on built
## steps, so the sill only has to clear the pavement; a door also needs its headroom.
func _check_own_openings(openings: Array[Dictionary]) -> void:
	for opening: Dictionary in openings:
		var face: PackedVector2Array = opening["face"]
		var span: Vector2 = opening["u"]
		var dir := (face[1] - face[0]).normalized()
		var out := Vector2(-dir.y, dir.x)
		var tag := "%s: own %s on face %s at u %.2f" % [opening["site"], opening["kind"], str(face[0]), (span.x + span.y) * 0.5]
		var pavement := -INF
		for u: float in [span.x, (span.x + span.y) * 0.5, span.y]:
			pavement = maxf(pavement, _h(face[0] + dir * u + out * 0.5))
		var sill: float = opening["sill"]
		if sill < pavement - 0.02:
			problems.append("%s: sill %.2f m under the pavement" % [tag, pavement - sill])
		if float(opening["head"]) >= float(opening["first"]):
			problems.append("%s: head reaches the first-floor line" % tag)
		if opening["kind"] == "door" and float(opening["clear_head"]) - sill < 2.05 - 0.00001:
			problems.append("%s: %.2f m of headroom" % [tag, float(opening["clear_head"]) - sill])


## Build the street-front sites in one pass. Isolated builds revisit every site and transfer the
## part state at each visit, which costs more than building and sampling the fronts together.
func _check_street_fronts(marks: Landmarks) -> int:
	var started := Time.get_ticks_msec()
	var fronts: Array[Dictionary] = []
	for site: Dictionary in marks.sites:
		if site.get("street_front", false) and (_only.is_empty() or _only == site["key"]):
			fronts.append(site)
	if fronts.is_empty() and not _only.is_empty():
		return 0
	marks.sites = fronts
	marks.build(MeshProbe.Recorder.new(), Rect2())
	var authored := {}
	var no_authored: Array[Dictionary] = []
	var own: Array[Dictionary] = []
	var automatic := 0
	var sources := {}
	var first := {}
	var misaligned := {}
	var worst := {}
	for face: Dictionary in marks.fp_storeys:
		if not face["has_line"]:
			continue   # A low part can end at its eave before the house datum.
		var key: String = face["site"]
		var level: float = face["first"]
		if not first.has(key):
			first[key] = level
		elif absf(level - float(first[key])) > 0.02:
			misaligned[key] = true
	for opening: Dictionary in marks.fp_openings:
		var key: String = opening["site"]
		if opening.get("auto", false):
			automatic += 1
			var source: String = opening.get("source", "")
			var emitter := "profiled" if source.is_empty() else source
			sources[emitter] = int(sources.get(emitter, 0)) + 1
			var problem := _auto_opening_problem(opening)
			var tag := key if source.is_empty() else "%s (%s)" % [key, source]
			if not problem.is_empty() and not worst.has(tag):
				worst[tag] = problem
		elif opening.get("own", false):
			own.append(opening)
		else:
			if not authored.has(key):
				authored[key] = [] as Array[Dictionary]
			authored[key].append(opening)
	for site: Dictionary in fronts:
		var expected := 0
		for face: Dictionary in site["look"].get("facades", []):
			expected += (face.get("openings", []) as Array).size()
			for unit: Dictionary in face.get("ground_row", {}).get("units", []):
				expected += int(unit["k"] != "blank")
		var key: String = site["key"]
		if expected > 0:
			_check_openings(key, expected, authored.get(key, no_authored))
	_check_own_openings(own)
	for key: String in misaligned:
		problems.append("%s: dressed faces disagree on the first storey line" % key)
	for key: String in worst:
		problems.append("%s: %s" % [key, worst[key]])
	for source: String in ["profiled", "legacy", "skin", "villa", "court", "automatic face"]:
		if _only.is_empty() and not sources.has(source):
			problems.append("no %s street-front openings were checked" % source)
	print("check_site_ground: opening records by emitter %s" % str(sources))
	print("check_site_ground: %d street-front houses, %d automatic units, %d checked floor datums in %.2f s" %
			[fronts.size(), automatic, first.size(), (Time.get_ticks_msec() - started) * 0.001])
	return fronts.size()


func _auto_opening_problem(opening: Dictionary) -> String:
	var face: PackedVector2Array = opening["face"]
	var span: Vector2 = opening["u"]
	var dir := (face[1] - face[0]).normalized()
	var out := Vector2(-dir.y, dir.x)
	var source: String = opening.get("source", "")
	var intervals := maxi(2, ceili((span.y - span.x) / 0.5)) if source == "skin" else 2
	var pavement := -INF
	for i in intervals + 1:
		var u := lerpf(span.x, span.y, float(i) / intervals)
		pavement = maxf(pavement, _h(face[0] + dir * u + out * 0.5))
	var kind: String = opening["kind"]
	var sill: float = opening["sill"]
	var floor_y := minf(sill, float(opening["threshold"]))
	var tolerance := 0.005 if source == "skin" else (0.02 if source.is_empty() else FRONT_MAX_BURIAL)
	if floor_y < pavement - tolerance:
		return "%s at %s is %.2f m below pavement" % [kind, str(face[0] + dir * span.x), pavement - floor_y]
	if not source.is_empty():
		return ""   # These openings keep the room their existing joinery and heads allow.
	var clear := float(opening["clear_head"]) - sill
	var required := 2.0 if kind == "shop" else (2.05 if kind in ["portal", "door"] else 0.0)
	if clear < required - 0.00001:
		return "%s at %s has %.2f m clear (min %.2f)" % [kind, str(face[0] + dir * span.x), clear, required]
	return ""


func _check_openings(key: String, expected: int, openings: Array[Dictionary]) -> void:
	if openings.size() != expected:
		problems.append("%s: built %d ground openings for %d rows" % [key, openings.size(), expected])
	var max_step := 0.0
	var min_clear := INF
	var threshold_range := Vector2(INF, -INF)
	for opening: Dictionary in openings:
		var face: PackedVector2Array = opening["face"]
		var span: Vector2 = opening["u"]
		var dir := (face[1] - face[0]).normalized()
		var out := Vector2(-dir.y, dir.x)
		var tag := "%s: %s on face %s at u %.2f" % [key, opening["kind"], str(face[0]), (span.x + span.y) * 0.5]
		var pavement: Array[float] = []
		for u: float in [span.x, (span.x + span.y) * 0.5, span.y]:
			pavement.append(_h(face[0] + dir * u + out * 0.5))
		var samples: Array = opening["samples"]
		for i in pavement.size():
			if absf(pavement[i] - float(samples[i])) > 0.00001:
				problems.append("%s: recorded sample %d disagrees with the terrain" % [tag, i])
		var threshold: float = opening["threshold"]
		var offset := threshold - float(pavement.max())
		var step := threshold - float(pavement.min())
		if offset < -0.00001 or offset > SILL_TOL:
			problems.append("%s: threshold %.3f m from the highest pavement sample" % [tag, offset])
		if step > OPENING_MAX_STEP:
			problems.append("%s: step %.3f m (max %.2f)" % [tag, step, OPENING_MAX_STEP])
		max_step = maxf(max_step, step)
		threshold_range.x = minf(threshold_range.x, threshold)
		threshold_range.y = maxf(threshold_range.y, threshold)
		if float(opening["head"]) >= float(opening["first"]):
			problems.append("%s: head reaches the first-floor line" % tag)
		if opening["kind"] == "door":
			var sill: float = opening["sill"]
			var room := float(opening["clear_head"]) - sill
			min_clear = minf(min_clear, room)
			if not is_equal_approx(sill, threshold) or room < 2.05 - 0.00001:
				problems.append("%s: sill %.3f m above threshold or clear headroom %.3f m (min 2.05)" % [tag, sill - threshold, room])
	var clearance := ", shortest clear doorway %.2f m" % min_clear if not is_inf(min_clear) else ""
	print("check_site_ground: %s %d openings, thresholds %.2f to %.2f m, max step %.2f m%s" %
			[key, openings.size(), threshold_range.x, threshold_range.y, max_step, clearance])


func _check_marsz138_sills(marks: Landmarks) -> void:
	var ring := StreetSwietokrzyska.M138_OUTLINE
	var doors: Array = []
	# Street edge, shop, distance south to north (negative for the centre), half width.
	for row: Array in [
		[1, "KURTYNA", 5.2, 0.69], [3, "link entry", -1.0, 0.68], [5, "theatre", -1.0, 1.20],
		[7, "ANTRAKT", 5.3, 0.69], [7, "PRASA I LOTTO", 13.0, 0.69], [7, "WIELKI SZEF", 20.6, 0.69],
		[7, "house entry", 27.9, 0.68], [9, "24H", -1.0, 0.69],
	]:
		var a := ring[int(row[0])]
		var b := ring[int(row[0]) + 1]
		var distance: float = row[2] if row[2] >= 0.0 else a.distance_to(b) * 0.5
		# These outline edges run against the kit's text direction.
		doors.append([row[1], b, a, a.distance_to(b) - distance, row[3], 0.03])
	_check_street_sills(marks, "marsz138", doors)


## Shop glass is set back 0.25 m. Compare its drawn threshold with the pavement
## outside the original wall line, including the entrance under each portico.
func _check_marsz140_sills(marks: Landmarks) -> void:
	var ring := Marsz140.M140_OUTLINE
	var doors: Array = []
	for i: int in Marsz140.M140_RUNS.size():
		var run := Marsz140.M140_RUNS[i]
		var a := ring[run.x]
		var b := ring[run.y]
		var pitch := a.distance_to(b) / run.z
		for shop: Dictionary in Marsz140.M140_SHOPS[i]:
			var bay := int(shop.door)
			doors.append([shop.label, a, b, pitch * (bay + 0.5), Marsz140.m140_bay_width(bay) * 0.5, -0.25])
	for i: int in Marsz140.M140_PORTICOS.size():
		var ends := Marsz140.M140_PORTICOS[i]
		var a := ring[ends.x]
		var b := ring[ends.y]
		var w := a.distance_to(b)
		for f: float in [1.0 / 6.0, 5.0 / 6.0]:
			doors.append(["portico side door %d" % i, a, b, w * f, 0.69, -0.25])
		var hw := 0.69 if i == 0 else 2.0
		var face := -3.0 if i == 1 else -0.25
		doors.append(["portico centre %d" % i, a, b, w * 0.5, hw, face])
	var a := ring[27]
	var b := ring[28]
	doors.append(["south door", a, b, a.distance_to(b) * 0.5, 1.15, -0.25])
	_check_street_sills(marks, "marsz140", doors)


func _check_marsz136_sills(marks: Landmarks) -> void:
	# The kit reads north to south on Marszałkowska, then west to east on Świętokrzyska.
	var west := FirstRoute.M136_CORNER[3]
	var corner := FirstRoute.M136_CORNER[2]
	var bay := west.distance_to(corner) / 3.0
	var south := FirstRoute.M136_WALL[0]
	var wing := FirstRoute.M136_WING[0]
	var end := FirstRoute.M136_WING[5]
	var pitch := (wing.distance_to(end) - 1.2) / 9.0
	_check_street_sills(marks, "marsz136", [
		["portico house", west, corner, bay * 0.5 - 0.62, 0.59, 0.058],
		["bank", west, corner, bay * 1.5, 0.77, 0.03],
		["café", south, wing, south.distance_to(wing) * 0.55, 0.69, 0.03],
		["florist", wing, end, 0.6 + pitch * 0.5, 0.69, 0.03],
		["repair shop", wing, end, 0.6 + pitch * 1.5 - 0.43, 0.54, 0.03],
		["136", wing, end, 0.6 + pitch * 2.5, 0.59, 0.058],
		["optician", wing, end, 0.6 + pitch * 3.5, 0.69, 0.03],
		["exchange", wing, end, 0.6 + pitch * 5.5, 0.69, 0.03],
	])


func _check_s32_sills(marks: Landmarks) -> void:
	var a := TwardaHouses.TW_S32_BASE[0]
	var b := TwardaHouses.TW_S32_BASE[2]
	var w := a.distance_to(b)
	var widths := TwardaHouses.TW_S32_SHOP_WIDTHS
	var centres := marks.kit_rhythm(0.75, w - 0.8, widths)
	# The salon frame is shorter on its east side than the original bay.
	var step := (centres[24] - centres[23]) / ((float(widths[24]) + float(widths[23])) * 0.5)
	var salon_left: float = centres[23] - float(widths[23]) * step * 0.5 + 0.22
	_check_street_sills(marks, "swietokrzyska_32_34", [
		["restaurant", a, b, centres[21], 0.69, 0.03],
		["sushi", a, b, centres[22], 0.69, 0.03],
		["salon", a, b, (salon_left + w - 8.21) * 0.5, 0.67, 0.03],
		["pharmacy", a, b, w - 1.05, 0.73, 0.03],
	])


## Read the bottom edge from the mesh. Compare both ends and the middle against the
## pavement half a metre out. Rows give the reading direction, centre, half width and frame face.
func _check_street_sills(marks: Landmarks, key: String, doors: Array) -> void:
	var rec := MeshProbe.Recorder.new()
	marks.build(rec, Rect2(), key)
	var worst := 0.0
	var low := INF
	var high := -INF
	for door: Array in doors:
		var a: Vector2 = door[1]
		var b: Vector2 = door[2]
		var along := a.direction_to(b)
		var out := Vector2(-along.y, along.x)
		var centre := a + along * float(door[3])
		var hw: float = door[4]
		var face: float = door[5]
		var sill := INF
		for vert: Vector3 in rec.pos:
			var offset := Vector2(vert.x, vert.z) - centre
			if absf(offset.dot(along)) <= hw + 0.004 and absf(offset.dot(out) - face) < 0.002:
				sill = minf(sill, vert.y)
		if is_inf(sill):
			problems.append("%s: %s has no frame on the door line" % [key, door[0]])
			continue
		low = minf(low, sill)
		high = maxf(high, sill)
		var error := 0.0
		for u: float in [-hw, 0.0, hw]:
			error = maxf(error, absf(_h(centre + along * u + out * 0.5) - sill))
		worst = maxf(worst, error)
		if error > SILL_TOL:
			problems.append("%s: %s sill is %.3f m off the pavement" % [key, door[0], error])
	print("check_site_ground: %s sill heights %.2f–%.2f m, worst pavement difference %.3f m" % [key, low, high, worst])


func _check_site(key: String, spec: Dictionary, site: Dictionary, rec, flights: Array, data: Dictionary) -> void:
	var o: Vector2 = Muranow.KM_O
	var eu: Vector2 = Muranow.KM_U
	var ev: Vector2 = Muranow.KM_V
	var at := func(u: float, v: float) -> Vector2: return o + eu * u + ev * v
	var uv := func(p: Vector2) -> Vector2: return Vector2((p - o).dot(eu), (p - o).dot(ev))
	# SILL: the doors' sill is the lowest vertex of the site on the door line.
	var sill := INF
	var u0: float = spec["u0"]
	var u1: float = spec["u1"]
	for p: Vector3 in rec.pos:
		var q: Vector2 = uv.call(Vector2(p.x, p.z))
		if q.x >= u0 - 0.01 and q.x <= u1 + 0.01 and q.y >= -0.01 and q.y <= 0.2:
			sill = minf(sill, p.y)
	if is_inf(sill):
		problems.append("%s: nothing of the site on its door line" % key)
		return
	var worst := 0.0
	var worst_at := Vector2.ZERO
	var v := 0.3
	while v <= float(spec["depth"]) + 0.001:
		var u := u0
		while u <= u1 + 0.001:
			var d := absf(_h(at.call(u, v)) - sill)
			if d > worst:
				worst = d
				worst_at = Vector2(u, v)
			u += 0.4
		v += 0.3
	print("check_site_ground: %s sill %.2f, the ground in front of the doors off it by %.2f m at most (u %.1f, v %.1f)" % [key, sill, worst, worst_at.x, worst_at.y])
	if worst > SILL_TOL:
		problems.append("%s: the ground in front of the doors is %.2f m off their sill %.2f (at u %.1f, v %.1f; at most %.2f)" % [key, worst, sill, worst_at.x, worst_at.y, SILL_TOL])
	var in_strip := 0
	for p: Vector3 in rec.pos:
		var q: Vector2 = uv.call(Vector2(p.x, p.z))
		if q.x > u0 and q.x < u1 and q.y > 0.25 and q.y < float(spec["depth"]) and p.y > sill + SILL_TOL and p.y < sill + float(spec["head"]):
			in_strip += 1
	if in_strip > 0:
		problems.append("%s: %d vertices of the site stand in front of the doors under their head" % [key, in_strip])
	# EDGE: the site's floor rings meet the ground outside them.
	# Under the site: its zone, its solids' plans (spec `solids`, in its frame) and its flights.
	var zones: Array = (site.get("zone", []) as Array).duplicate()
	for poly: Array in spec.get("solids", []):
		var ring := PackedVector2Array()
		for pair: Array in poly:
			ring.append(at.call(float(pair[0]), float(pair[1])))
		zones.append(ring)
	var footprints: Array = MapBuilder.SITE_FLIGHTS.get(key, [])
	var covered := func(p: Vector2, own: Variant) -> bool:
		for z: PackedVector2Array in zones:
			if Geometry2D.is_point_in_polygon(p, z):
				return true
		for f: Array in footprints:
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array(f)):
				return true
		if own is Dictionary:  # and another floor ring than `own` (null: no ring counts)
			for sk: Dictionary in map._sunk:
				if sk != own and Geometry2D.is_point_in_polygon(p, sk["ring"]):
					return true
		return false
	var edges := 0
	var bad := 0
	var edge_worst := 0.0
	var edge_at := ""
	for sk: Dictionary in map._sunk:
		if not str(sk["key"]).begins_with(str(spec["floors"])) or str(sk["site"]) != key:
			continue
		var ring: PackedVector2Array = sk["ring"]
		var c := Vector2.ZERO
		for q in ring:
			c += q
		c /= ring.size()
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i + 1) % ring.size()]
			var n := Vector2(b.y - a.y, a.x - b.x).normalized()
			if n.dot((a + b) * 0.5 - c) < 0.0:
				n = -n
			var steps := maxi(1, ceili(a.distance_to(b) / 0.5))
			for k in steps + 1:
				var p := a.lerp(b, float(k) / steps)
				var out := p + n * 0.3
				var inn := p - n * 0.15
				if covered.call(out, sk) or covered.call(inn, sk):
					continue
				edges += 1
				var d := absf(_h(out) - _h(inn))
				if d > EDGE_TOL:
					bad += 1
				if d > edge_worst:
					edge_worst = d
					var w: Vector2 = uv.call(p)
					edge_at = "%s at u %.1f, v %.1f" % [sk["key"], w.x, w.y]
	print("check_site_ground: %s floor ring edges: %d points, worst step %.2f m (%s)" % [key, edges, edge_worst, edge_at])
	if bad > 0:
		problems.append("%s: %d floor ring edge points step more than %.2f m against the ground outside (worst %.2f, %s)" % [key, bad, EDGE_TOL, edge_worst, edge_at])
	# FOOT: no mound along the podium's front (the outer face, KM_PODIUM_OUTER's +v edge at each u).
	var outer: Array = Muranow.KM_PODIUM_OUTER
	var mound := -INF
	var mound_at := 0.0
	var foot_n := 0
	var u := -84.0
	while u <= 81.0:
		var front := -INF
		for i in outer.size():
			var pa: Array = outer[i]
			var pb: Array = outer[(i + 1) % outer.size()]
			var ua := float(pa[0])
			var ub := float(pb[0])
			if absf(ub - ua) < 0.001 or u < minf(ua, ub) or u > maxf(ua, ub):
				continue
			front = maxf(front, lerpf(float(pa[1]), float(pb[1]), (u - ua) / (ub - ua)))
		var near: Vector2 = at.call(u, front + 0.8)
		var far: Vector2 = at.call(u, front + 6.8)
		if not is_inf(front) and not covered.call(near, null) and not covered.call(far, null):
			var rise := _h(near) - _h(far)
			foot_n += 1
			if rise > mound:
				mound = rise
				mound_at = u
		u += 1.0
	print("check_site_ground: %s podium foot over the ground 6 m out: %.2f m at most (u %.0f, %d points)" % [key, mound, mound_at, foot_n])
	if foot_n < 30:
		problems.append("%s: only %d points along the podium's foot are out in the open (the zone or rings moved?)" % [key, foot_n])
	if mound > MOUND:
		problems.append("%s: a mound along the podium's foot, %.2f m over the ground 6 m out at u %.0f (at most %.2f)" % [key, mound, mound_at, MOUND])
	# FOUNT: the ground under the fountain's platform stays under its first step's foot (its centre's ground).
	var fc: Vector2 = at.call(Muranow.KM_FOUNT.x, Muranow.KM_FOUNT.y)
	var g0 := _h(fc)
	var poke := 0.0
	var r_out: float = Muranow.KM_PLAT_R + Muranow.KM_TREAD * (Muranow.KM_STEPS - 1)
	for ring_r: float in [0.0, 1.5, 3.0, 4.5, 6.0, r_out - 0.2]:
		for k in 24:
			var p := fc + Vector2.from_angle(TAU * k / 24.0) * ring_r
			poke = maxf(poke, _h(p) - g0)
	print("check_site_ground: %s ground under the fountain's platform at most %.2f m over its foot" % [key, poke])
	if poke > 0.02:
		problems.append("%s: the ground pokes %.2f m over the fountain platform's foot" % [key, poke])
	# FLIGHTS: the site owns the flights in its footprints, and its own lie there and meet the ground.
	for s: Dictionary in data.get("steps", []):
		var poly := PackedVector2Array()
		var flat: Array = s["p"]
		for i in flat.size() / 2:
			poly.append(Vector2(float(flat[i * 2]), float(flat[i * 2 + 1])))
		var mine := false
		for q in poly:
			if MapBuilder.site_flight_at(q) == key:
				mine = true
		if not mine:
			continue
		if not map._stair_skipped(poly):
			problems.append("%s: the bake still builds OSM flight at (%.1f, %.1f) in the site's own flight" % [key, poly[0].x, poly[0].y])
		var mid := (poly[0] + poly[poly.size() - 1]) * 0.5
		var owned := false
		for f: Dictionary in flights:
			var plan: PackedVector2Array = f["plan"]
			if Geometry2D.is_point_in_polygon(mid, Geometry2D.offset_polygon(plan, 1.0)[0]):
				owned = true
		if not owned:
			problems.append("%s: OSM flight at (%.1f, %.1f) lies in its footprints but the site builds no flight there" % [key, mid.x, mid.y])
	if flights.is_empty():
		problems.append("%s: has flight footprints (SITE_FLIGHTS) but built no kit flight" % key)
	for f: Dictionary in flights:
		var plan: PackedVector2Array = f["plan"]
		var tag := "%s: kit flight at (%.1f, %.1f)" % [key, (f["foot"] as Vector2).x, (f["foot"] as Vector2).y]
		for q in plan:
			var inside := false
			for fp: Array in footprints:
				if Geometry2D.is_point_in_polygon(q, Geometry2D.offset_polygon(PackedVector2Array(fp), 0.05)[0]):
					inside = true
			if not inside:
				problems.append("%s: its plan leaves the site's footprints (map_builder SITE_FLIGHTS) at (%.1f, %.1f)" % [tag, q.x, q.y])
				break
		var dir: Vector2 = f["dir"]
		if f.get("ground_foot", false):
			var d := float(f["y0"]) - _h((f["foot"] as Vector2) - dir * 0.25)
			if absf(d) > FLIGHT_TOL:
				problems.append("%s: its foot is %.2f m off the ground" % [tag, d])
		if f.get("ground_top", false):
			var d := float(f["y1"]) - _h((f["top"] as Vector2) + dir * 0.25)
			if absf(d) > FLIGHT_TOL:
				problems.append("%s: its top is %.2f m off the ground" % [tag, d])
		var rg: Vector2 = MeshQuality.FLIGHT_RISE
		var gg: Vector2 = MeshQuality.FLIGHT_GOING
		if float(f["rise"]) < rg.x or float(f["rise"]) > rg.y or float(f["going"]) < gg.x or float(f["going"]) > gg.y:
			problems.append("%s: riser %.3f m, going %.2f m (want %.2f-%.2f and %.2f-%.2f)" % [tag, float(f["rise"]),
					float(f["going"]), rg.x, rg.y, gg.x, gg.y])
		print("check_site_ground: %s flight %s: %d risers of %.3f m, going %.2f m, %.2f -> %.2f" % [key, str(f.get("osm", "")),
				int(f["risers"]), float(f["rise"]), float(f["going"]), float(f["y0"]), float(f["y1"])])
