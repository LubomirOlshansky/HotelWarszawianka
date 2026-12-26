extends SceneTree
## Bokiem na Narodowym, the place: the track's painted line (drift_line.gd) and the stadium round it (drift_venue.gd,
## drift_paddock.gd, drift_stadium.gd's builders). No scene, no map. The car, its points and the visit are
## check_drift_free.gd's, the quest and the final check_drift_event.gd's. Checks that:
## - L every track is a run of 15 to 30 s (LENGTH m), stays on the floor, has zones, three goals of a kind drift_stars.gd
##   knows (no more than it has, the first below its rival's points), and both languages; the figure eight changes sides twice, Wisła at least four
##   times, Agrafka at every hairpin, Patelnia never; car.gd names no drift script;
## - V, on every track (the triangles on the heaviest): V1 the bowl is whole: from the floor every direction ends in the stands under the roof; V2 the
##   venue's triangles at High (floor, bowl, spire, the crowd's cap, flames) are under TRI_BUDGET; V3 the line, the
##   zones' boards and cones are at least WALL_CLEAR m inside the track wall; V4 no line sample within ISLAND_CLEAR m of
##   an island's grass, no cone on it; V5 the tiers: smoke 64 / 40 / 24, crowd 1,500 / 900 / 400, the crowd has 1,500 to
##   take; V6 every board's words fit the atlas's row and have their English; V7 no word is said twice in
##   drift_tracks.json (the second silently wins); V8 the floodlight (layer 20) is built dark and hidden, lights only its
##   own layer, and shows only inside the stadium at night; V9 the props of drift_paddock.gd stand on the floor, CLEAR m
##   or more off the line and off the islands, the prints' words are in the atlas with their English, and the fx
##   shader's burst lasts BURST_LIFE.
##   godot --headless --path game --script res://tools/check_drift.gd

const DriftLine := preload("res://scripts/drift_line.gd")
const DriftVenue := preload("res://scripts/drift_venue.gd")
const DriftDress := preload("res://scripts/drift_dress.gd")
const DriftStars := preload("res://scripts/drift_stars.gd")
const DriftPaddock := preload("res://scripts/drift_paddock.gd")
const DriftStadium := preload("res://scripts/drift_stadium.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Tiers := preload("res://scripts/tiers.gd")

## V: the venue's budgets (drift-narodowy.md 0b.4: 60k triangles in all) and clearances (m).
const TRI_BUDGET := 60000
const WALL_CLEAR := 3.5
const ISLAND_CLEAR := 2.0
## What a track puts on its islands on purpose (drift_dress.gd).
const ON_ISLANDS := ["egg", "date", "pigeons", "barge"]
const LENGTH := Vector2(260.0, 340.0)
## How often each track changes sides: at least, at most.
const FLIPS := {"patelnia": [0, 0], "osemka": [2, 2], "wisla": [4, 5], "agrafka": [4, 4]}

var fails: Array[String] = []
var key := ""


func _init() -> void:
	if DriftLine.ids().size() < 4:
		_fail("L: %d tracks (4)" % DriftLine.ids().size())
	for id in DriftLine.ids():
		key = id
		var ln := DriftLine.load_track(id)
		_line(ln)
		_place(ln)
	key = ""
	_code()
	_venue()
	if fails.is_empty():
		print("check_drift: OK")
		quit(0)
	else:
		for f in fails:
			print("check_drift: PROBLEM " + f)
		print("check_drift: %d problems" % fails.size())
		quit(1)


func _fail(what: String) -> void:
	fails.append(what if key == "" else key + ": " + what)


# --- the line -------------------------------------------------------------------------------------

func _line(ln: RefCounted) -> void:
	if ln.length < LENGTH.x or ln.length > LENGTH.y:
		_fail("L: %.0f m (%.0f-%.0f)" % [ln.length, LENGTH.x, LENGTH.y])
	var flips: Array = FLIPS.get(key, [0, 99])
	if ln.flips.size() < int(flips[0]) or ln.flips.size() > int(flips[1]):
		_fail("L: %d changes of side (%s)" % [ln.flips.size(), flips])
	if ln.zones.size() < 5:
		_fail("L: %d zones" % ln.zones.size())
	if ln.goals.size() != DriftStars.EACH:
		_fail("L: %d goals" % ln.goals.size())
	for g: Array in ln.goals:
		if not str(g[0]) in ["reach", "points", "swings", "chain", "slide", "yanks"] or int(g[1]) < 1:
			_fail("L: no such goal: %s" % [g])
		if str(g[0]) in ["swings", "chain"] and int(g[1]) > ln.flips.size() or str(g[0]) == "yanks" and int(g[1]) > ln.bends.size():
			_fail("L: the goal %s asks for more than the track has" % [g])
	if str(ln.goals[0][0]) != "reach" or str(ln.goals[DriftStars.RIVAL][0]) != "points" or int(ln.goals[0][1]) > int(ln.goals[DriftStars.RIVAL][1]) * 0.6:
		_fail("L: the goals go from an easy one to the rival's: %s" % [ln.goals])
	for pair: Array in [ln.title, ln.asks, ln.rival]:
		if str(pair[0]) == "" or str(pair[1]) == "":
			_fail("L: words without both languages: %s" % [pair])
	for m: Array in ln.marks:
		if int(m[0]) >= ln.segments.size():
			_fail("L: a name for a bend it has not: %s" % [m])
	for i in ln.pos.size():
		var q: Vector2 = ln.pos[i]
		if absf(q.x) > 70.0 or absf(q.y) > 40.0:
			_fail("line: sample %d at %s is off the floor" % [i, str(q)])
			break
	var pr: Vector2 = ln.project(ln.at(20.0) + DriftLine.left(ln.yaw_at(20.0)) * 3.0)
	if absf(pr.x - 20.0) > 0.6 or absf(pr.y - 3.0) > 0.1:
		_fail("line: project gives %s for s 20, 3 m left" % str(pr))
	print("check_drift: %s %.1f m, changes sides at %s, %d zones" % [key, ln.length, str(ln.flips), ln.zones.size()])


func _code() -> void:
	var car_src := FileAccess.get_file_as_string("res://scripts/car.gd")
	for f in DirAccess.get_files_at("res://scripts"):
		if f.begins_with("drift_") and f.get_basename() in car_src:
			_fail("L: car.gd names %s" % f)


# --- V: the venue ---------------------------------------------------------------------------------

func _tris(m: Mesh) -> int:
	var n := 0
	for i in m.get_surface_count():
		var a := m.surface_get_arrays(i)
		var idx: Variant = a[Mesh.ARRAY_INDEX]
		n += ((idx as PackedInt32Array).size() if idx != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n


## Inside the track wall's path (convex: on the inner side of every edge; Geometry2D's ray test misread
## a point level with a vertex).
func _inside(q: Vector2, wp: PackedVector2Array) -> bool:
	var sgn := 0.0
	for i in wp.size():
		var a := wp[i]
		var b := wp[(i + 1) % wp.size()]
		if a.distance_to(b) < 1e-4:
			continue
		var c := (b - a).cross(q - a)
		if sgn == 0.0:
			sgn = signf(c)
		elif c * sgn < 0.0:
			return false
	return true


## V1: how high the bowl's mesh stands all round: up to the roof.
func _whole(m: Mesh) -> void:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var top := PackedFloat32Array()
	top.resize(36)
	for q in v:
		if absf(q.x) > DriftVenue.HALF.x or absf(q.z) > DriftVenue.HALF.y:
			var i := posmod(int(floor(atan2(q.z, q.x) / TAU * 36.0)), 36)
			top[i] = maxf(top[i], q.y)
	for i in 36:
		if top[i] < DriftVenue.ROOF_Y1 - 0.5:
			_fail("V1: towards %d° the bowl ends at %.0f m" % [i * 10, top[i]])


## V7: a word written twice in the "words" of drift_tracks.json.
func _twice() -> void:
	var text := FileAccess.get_file_as_string(DriftLine.DATA)
	var from := text.find("\"words\": {")
	var re := RegEx.create_from_string("\"(\\w+)\": \\[")
	var seen := {}
	for m in re.search_all(text.substr(from, text.find("}", from) - from)):
		if seen.has(m.get_string(1)):
			_fail("V7: the word '%s' is in drift_tracks.json twice" % m.get_string(1))
		seen[m.get_string(1)] = true
	if seen.size() < 20:
		_fail("V7: only %d words found in drift_tracks.json" % seen.size())


## V1 to V4 and V9 for one track.
func _place(ln: RefCounted) -> void:
	var t0 := Time.get_ticks_msec()
	var bowl := DriftVenue.bowl_mesh(ln, DriftPaddock.prints.bind(ln))
	var floor_m := DriftStadium.floor_mesh(ln)
	var built := Time.get_ticks_msec() - t0
	_whole(bowl)
	var wp := DriftVenue.wall_path(ln)
	# V2: the triangles at High.
	var crowd := DriftVenue.crowd(int(Tiers.DRIFT["drift_crowd"]))
	var tris := {"floor": _tris(floor_m), "bowl": _tris(bowl), "spire": _tris(DriftVenue.spire_mesh()), "crowd": _tris(crowd.mesh) * crowd.instance_count,
			"flames": _tris(DriftVenue.flame_mesh()) * int(Tiers.DRIFT["drift_flames"]),
			"fx": _tris(DriftPaddock.fx().mesh) * DriftPaddock.fx().instance_count,
			"beams": _tris(DriftPaddock.beams().mesh) * DriftPaddock.BEAMS}
	var total := 0
	for k: String in tris:
		total += int(tris[k])
	if total > TRI_BUDGET:
		_fail("V2: %d triangles at High (%s), over %d" % [total, str(tris), TRI_BUDGET])
	# V3: the wall round the line, the boards and the cones.
	if wp.size() < 10:
		_fail("V3: no track wall (%d points)" % wp.size())
	else:
		var pts: Array[Vector2] = []
		for q: Vector2 in ln.pos:
			pts.append(q)
		for z: Dictionary in ln.zones:
			for q: Vector2 in z["points"]:
				pts.append(q)
		var worst := INF
		for q: Vector2 in pts:
			var d := INF
			for i in wp.size() - 1:
				d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, wp[i], wp[i + 1])))
			if not _inside(q, wp):
				d = -d
			worst = minf(worst, d)
		if worst < WALL_CLEAR:
			_fail("V3: the line or a board comes %.1f m from the track wall (%.1f)" % [worst, WALL_CLEAR])
	# V4: the islands' grass.
	for isl: Array in ln.islands:
		var c := Vector2(float(isl[0]), float(isl[1]))
		var r := maxf(float(isl[2]), float(isl[3]))
		for q: Vector2 in ln.pos:
			if q.distance_to(c) < r + ISLAND_CLEAR:
				_fail("V4: the line at %s is %.1f m from the island at %s" % [str(q), q.distance_to(c) - r, str(c)])
				break
		for z: Dictionary in ln.zones:
			for q: Vector2 in z["points"]:
				if q.distance_to(c) < r + DriftVenue.KERB_W:
					_fail("V4: a %s cone or board at %s stands on the island" % [z["kind"], str(q)])
					break
	_glow_up(ln)
	print("check_drift: %s: %d triangles at High %s, floor and bowl built in %d ms" % [key, total, str(tris), built])


func _venue() -> void:
	var crowd := DriftVenue.crowd(int(Tiers.DRIFT["drift_crowd"]))
	_twice()
	# V5: the tiers.
	var want := {Tiers.LOW: [24, 400, 4], Tiers.MEDIUM: [40, 900, 8], Tiers.HIGH: [64, 1500, 16], Tiers.ULTRA: [64, 1500, 16]}
	for q: int in want:
		var got := []
		for key: String in ["drift_smoke", "drift_crowd", "drift_flames"]:
			got.append(int(Tiers.value(q, key, Tiers.DRIFT[key])))
		if got != want[q]:
			_fail("V5: %s's smoke, crowd and flames are %s (%s)" % [Tiers.NAMES[q], str(got), str(want[q])])
	if crowd.instance_count < 1500:
		_fail("V5: the crowd has %d seats (1,500)" % crowd.instance_count)
	# V6: the boards' words.
	var boards: Array = DriftLine.data().get("boards", [])
	if boards.is_empty():
		_fail("V6: no boards in drift_tracks.json")
	for bd: Dictionary in boards:
		var words: Array = bd.get("text", [])
		if words.size() < 2 or str(words[1]) == "":
			_fail("V6: board %s has no English" % str(words))
		elif PixelFont.width(str(words[0])) > DriftVenue.ATLAS_PX - 4:
			_fail("V6: board '%s' is %d px (%d)" % [words[0], PixelFont.width(str(words[0])), DriftVenue.ATLAS_PX - 4])
	var screens: Array = DriftLine.data().get("screens", [])
	if screens.is_empty():
		_fail("V6: no screens in drift_tracks.json")
	var window := int(DriftVenue.SCREEN_W / DriftVenue.SCREEN_TEXEL)
	for sc: Dictionary in screens:
		var words: Array = sc.get("text", [])
		var lines: Array = sc.get("lines", [])
		if words.size() < 2 or str(words[1]) == "":
			_fail("V6: screen %s has no English" % str(lines))
		if lines.size() != 2:
			_fail("V6: screen %s has %d lines (2)" % [str(words), lines.size()])
		for w in lines:
			if PixelFont.width(str(w)) + 2 * DriftVenue.BOARD_MARGIN > window:
				_fail("V6: screen line '%s' is %d px, its window %d" % [w, PixelFont.width(str(w)), window])
	# V8: the floodlight (layer 20) is off outside the stadium: built dark and hidden with no shadow,
	# lights only its own layer (never the city's layer 1), and shows only inside at night.
	var fl := DriftStadium.make_flood()
	if fl.visible or fl.light_energy != 0.0 or fl.shadow_enabled or fl.light_cull_mask != DriftStadium.FLOOD_LAYER or (fl.light_cull_mask & 1) != 0:
		_fail("V8: the floodlight is built lit, visible, shadowed or on the city's layer (mask %d)" % fl.light_cull_mask)
	fl.free()
	for n: float in [0.0, 0.5, 1.0]:
		if DriftStadium.flood_on(false, n):
			_fail("V8: the floodlight shows outside the stadium at night %.1f" % n)
	if not DriftStadium.flood_on(true, 1.0) or DriftStadium.flood_on(true, 0.0):
		_fail("V8: the floodlight inside: on at night, off by day")


## V9: the glow-up's props, prints and fx (drift_paddock.gd).
func _glow_up(ln: RefCounted) -> void:
	var n := 0
	for it: Array in DriftPaddock.items(ln) + DriftDress.items(ln):
		var c: Vector2 = it[0]
		var r: float = it[1]
		var what := str(it[3])
		n += 1
		if absf(c.x) + r > DriftVenue.HALF.x or absf(c.y) + r > DriftVenue.HALF.y:
			_fail("V9: the %s at %s (r %.1f) stands off the floor" % [what, str(c), r])
		var d := INF
		var s := 0.0
		while s < ln.length:
			d = minf(d, c.distance_to(ln.at(s)) - r)
			s += 1.0
		if d < DriftPaddock.CLEAR:
			_fail("V9: the %s at %s is %.1f m from the line (%.1f)" % [what, str(c), d, DriftPaddock.CLEAR])
		for isl: Array in ln.islands:
			var ic := Vector2(float(isl[0]), float(isl[1]))
			if not what in ON_ISLANDS and c.distance_to(ic) - r < maxf(float(isl[2]), float(isl[3])) + DriftVenue.KERB_W:
				_fail("V9: the %s at %s stands on the island at %s" % [what, str(c), str(ic)])
	# A floor logo keeps off the wall's long straights too, not only off its corners (TURBO TUR lay under it).
	if not DriftPaddock.crossed(PackedVector2Array([Vector2(-50, 0), Vector2(50, 0), Vector2(0, 60)]), Rect2(-5, -2, 10, 4)):
		_fail("V9: a wall's straight across a floor logo goes unseen")
	var rows := DriftPaddock.print_rows()
	for k: String in rows:
		if int(rows[k]) < 0:
			_fail("V9: the print '%s' is not in the atlas" % k)
	for pr: Dictionary in DriftLine.data().get("prints", []):
		var words: Array = pr.get("text", [])
		if words.size() < 2 or str(words[1]).is_empty():
			_fail("V9: print %s has no English" % str(words))
		elif PixelFont.width(str(words[0])) > DriftVenue.ATLAS_PX - 4:
			_fail("V9: print '%s' is %d px (%d)" % [words[0], PixelFont.width(str(words[0])), DriftVenue.ATLAS_PX - 4])
	# The fx and the searchlights go with the floor's root (hidden when the player leaves), cast nothing, and
	# the searchlights start hidden (shown only with the floodlight, inside at night).
	var root := Node3D.new()
	var glow := DriftStadium.make_glow(root)
	for g: MultiMeshInstance3D in glow:
		if g.get_parent() != root or g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			_fail("V9: the glow-up's %s is not under the floor's root or casts a shadow" % g.name)
	if glow[1].visible:
		_fail("V9: the searchlights are built visible (they show only with the floodlight)")
	# Outside the scene tree is_visible_in_tree() reads no parents: walk them (any hidden one hides the node).
	root.visible = false
	for g: MultiMeshInstance3D in glow:
		var shown := g.visible
		var up: Node = g.get_parent()
		while up != null:
			if up is Node3D and not (up as Node3D).visible:
				shown = false
			up = up.get_parent()
		if shown:
			_fail("V9: the glow-up's %s still shows with the floor's root hidden" % g.name)
	root.free()
	var code: String = (load(DriftPaddock.FX_SHADER) as Shader).code
	if not code.contains("const float BURST_LIFE = %.1f;" % DriftPaddock.BURST_LIFE):
		_fail("V9: drift_fx.gdshader's BURST_LIFE is not drift_paddock.gd's %.1f" % DriftPaddock.BURST_LIFE)
	print("check_drift: glow-up %d props clear of the line and the islands, %d prints, %d fx quads, %d searchlights" % [
			n, rows.size(), DriftPaddock.fx().instance_count, DriftPaddock.BEAMS])
