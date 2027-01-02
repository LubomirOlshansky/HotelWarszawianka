extends SceneTree
## The street-fronts integrity gate (F, 2026-12-05, after the Old Town fronts seen from below, "badly
## laid on, a hole by the roof"; docs/design/street-fronts.md). Every house the pipeline wrote
## (game/data/street_fronts/*.json, sites "sf_*") is built alone on the flat stub map, the way
## check_mesh_quality.gd builds a landmark, and its triangles must hold a closed, flush house:
##   - HOLE: a ray from outside (level, from 45 degrees above, from 30 degrees below: the driving
##     camera, the helicopter, a player looking up from the pavement) reaches a point 0.4 m inside a
##     wall unblocked: a gap in a wall, between a wall and its roof (the eave), or under a front;
##   - ROOF: a vertical ray over the inside of a part meets nothing at or above its eave;
##   - OUT: a vertex more than OUT_PLAN m outside the house's outline (balconies, sills and shades
##     reach 1.5 m) or higher than the tallest part + its roof + a plant room: something sticks out;
##   - ZFIGHT, FLOAT, DEGENERATE, BADNORMAL, plain (a draw call of its own): tools/mesh_probe.gd's
##     counts, which must all be 0 (there is no ratchet: a house the pipeline writes is new);
##   - COVER: the plain map house under each part is hidden (keeps_building false, a LoD2 run's box
##     centre replaced) even when the outline is concave and its centre falls outside it (the
##     z-fight on Jagiellońska 1757, 2026-12-06), no other map building's centre is taken, and no
##     wall-thin old part is left standing on the new front;
##   - the ground-floor kit (ground_kit.gd), row by row, whether a house uses it yet or not: ground_row_probe.gd;
##   - BUDGET: the house's "budget" (triangles, set by the Build step from the set's cap) must exist
##     and hold.
## Prints a line per house, then `fronts: OK` (exit 0) or the problems (exit 1).
## `--part=I/N` judges every N-th house in site order (I starts at 1). Part 1 runs the selftest,
## as does an unsplit check of the whole city.
##   godot --headless --path game --quit-after 60000 --script res://tools/check_fronts.gd -- --nosave [--site=sf_KEY] [--set=NAME] [--selftest] [--part=I/N] [--kit]

const Landmarks := preload("res://scripts/landmarks.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const Fakes := preload("res://tools/fakes.gd")
const GroundRows := preload("res://tools/ground_row_probe.gd")

const OUT_PLAN := 1.6
const OVER_TOP := 2.9    ## a plant room (2.6) and its lip over the tallest roof
const INSIDE := 0.4      ## the probe points stand this far inside a wall
const DEEP := {"gate": 4.2}   ## behind an opening of the shared ground floors the probe stands behind its
const DEEP_SHOP := 1.1   ## own back wall (ground_kit.gd: a display box 0.8 m deep, a gate passage 3.9 m)
const STEP := 1.2        ## the probe grid along a wall and up it
const STRIP_TALL := 10.0   ## a map part taller than this and thinner than STRIP_THICK on a front hides it
const STRIP_THICK := 1.2
const STRIP_AROUND := 20.0 ## its outline is at least this long: a small filler between two houses hides nothing
const CELL := 2.0        ## the triangle grid's cell (plan)
const RAYS := [Vector2(1.0, 0.0), Vector2(0.7071, 0.7071), Vector2(0.866, -0.5)]   ## (out, up) of each ray, unit

var problems: Array[String] = []
var _pos := PackedVector3Array()
var _openings: Array[Dictionary] = []   ## the judged house's ground-floor openings (fp_openings)
var _grid := {}   ## Vector2i cell -> triangle indexes
## The middle of every mapped building, by its number; worked out once, since every house is held against all.
var _centres: Array[Vector2] = []


func _initialize() -> void:
	if "--kit" in OS.get_cmdline_user_args():   # the ground-floor kit alone, a few seconds
		_ground_rows(MeshProbe.new())
		_verdict(0)
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("fronts: map/centrum.json missing or unreadable")
		quit(1)
		return
	var only := ""
	var only_set := ""
	var only_selftest := false   # the broken house alone, without judging the city's
	var part := 1
	var parts := 1
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--site="):
			only = a.trim_prefix("--site=")
		elif a.begins_with("--set="):
			only_set = "sf_" + a.trim_prefix("--set=") + "_"
		elif a == "--selftest":
			only_selftest = true
		elif a.begins_with("--part="):
			var pn := a.trim_prefix("--part=").split("/")
			if pn.size() == 2 and pn[0].is_valid_int() and pn[1].is_valid_int():
				part = int(pn[0])
				parts = int(pn[1])
				if part >= 1 and part <= parts:
					continue
			print("fronts: invalid part %s (expected --part=I/N with 1 <= I <= N)" % a)
			quit(1)
			return
	var map := Fakes.BuilderMap.new()
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	var marks = Landmarks.new(map, data)
	var probe := MeshProbe.new(data)
	var houses := 0
	var eligible := 0
	for s: Dictionary in marks.sites:
		var key: String = s["key"]
		if only_selftest or not s.has("street_front"):
			continue
		var id: String = s.get("sf_id", key)   # a house with a card keeps its landmark key
		if (only != "" and only not in [key, id]) or (only_set != "" and not id.begins_with(only_set)):
			continue
		eligible += 1
		if (eligible - 1) % parts != part - 1:
			continue
		var rec := MeshProbe.Recorder.new()
		marks.build(rec, Rect2(), key)
		houses += 1
		_judge(marks, id, s, rec, probe.examine(key, rec))
		_cover(marks, id, s, data["buildings"])
	if only == "" and only_set == "" and part == 1:
		_check_selection()
		_selftest(marks)
		_ground_rows(probe)
	map.free()
	var selection_problem := _selection_problem(only, only_set, houses, eligible)
	if not selection_problem.is_empty():
		problems.append(selection_problem)
	_verdict(houses)


static func _selection_problem(only: String, only_set: String, houses: int, eligible: int) -> String:
	if only != "" and houses == 0:
		return "no street-front house %s" % only
	if only_set != "" and eligible == 0:
		return "no eligible street-front houses in set %s" % only_set.trim_prefix("sf_").trim_suffix("_")
	return ""


func _check_selection() -> void:
	if _selection_problem("", "sf_missing_", 0, 0).is_empty():
		problems.append("selftest: an explicit set with no eligible houses must fail")
	if not _selection_problem("", "sf_populated_", 0, 1).is_empty():
		problems.append("selftest: an empty shard of a populated set must pass")


func _verdict(houses: int) -> void:
	if problems.is_empty():
		print("fronts: OK (%d houses)" % houses)
		quit(0)
	else:
		print("fronts: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)


func _ground_rows(probe: MeshProbe) -> void:
	var rows := GroundRows.new()
	rows.run(probe)
	problems.append_array(rows.problems)
	print("fronts: %d ground-floor rows, most triangles a metre: %s" % [rows.rows, rows.most])


## The check must see the defects it is for (F's Old Town fronts: a gap under the roof, a slab
## standing off the wall): the first house is built again and broken three ways, and each break
## must be found. Runs once per full check, so a change that blinds a probe fails here.
func _selftest(marks) -> void:
	var first: Dictionary = {}
	for s: Dictionary in marks.sites:
		# A house the HOLE probe judges: it leaves out those split into volumes (`cuts`, `rest`, `skin_over`).
		if s.has("street_front") and not ["cuts", "rest", "skin_over"].any(
				func(k: String) -> bool: return (s["look"] as Dictionary).has(k)):
			first = s
			break
	if first.is_empty():
		problems.append("selftest: no street house in one volume to break")
		return
	var rec := MeshProbe.Recorder.new()
	marks.build(rec, Rect2(), first["key"])
	var polys: Array[PackedVector2Array] = []
	var tops: Array[float] = []
	var top := 0.0
	for part: Dictionary in first["parts"]:
		polys.append(marks.kit_ccw(marks._simplify(_pts(part["p"]), 1.0)))
		tops.append(_eave(part, first["look"]))
		top = maxf(top, tops[-1])
	# 1. The eave: every triangle wholly in the top 1.2 m of the walls goes (a gap under the roof).
	_pos = PackedVector3Array()
	for t in rec.pos.size() / 3:
		var lo := minf(rec.pos[t * 3].y, minf(rec.pos[t * 3 + 1].y, rec.pos[t * 3 + 2].y))
		var hi := maxf(rec.pos[t * 3].y, maxf(rec.pos[t * 3 + 1].y, rec.pos[t * 3 + 2].y))
		if lo >= top - 1.2 - 0.01 and hi <= top + 0.01 and hi - lo > 0.0:
			continue
		if lo < top - 1.2 and hi > top - 1.2 and hi <= top + 0.01:
			continue   # a wall quad reaching up to the eave: cut it too
		for k in 3:
			_pos.append(rec.pos[t * 3 + k])
	_index()
	if _holes(polys, tops, first["look"]).is_empty():
		problems.append("selftest: a gap under the eaves of %s was not found (HOLE probe blind)" % first["key"])
	# 2. The roof: every upward triangle at the top goes.
	_pos = PackedVector3Array()
	for t in rec.pos.size() / 3:
		var a := rec.pos[t * 3]
		var n := (rec.pos[t * 3 + 1] - a).cross(rec.pos[t * 3 + 2] - a).normalized()
		if absf(n.y) > 0.9 and a.y > top - 1.0:
			continue
		for k in 3:
			_pos.append(rec.pos[t * 3 + k])
	_index()
	if _roofs(polys, tops).is_empty():
		problems.append("selftest: an open roof on %s was not found (ROOF probe blind)" % first["key"])
	# 3. A slab 3 m off the front (the photo-front overlay that stood off its wall).
	_pos = rec.pos.duplicate()
	# Off a wall with free space before it: the first wall of an L-shaped house can face its own yard.
	var far := Vector2.ZERO
	var free := -1.0
	for i in polys[0].size():
		var p := polys[0][i]
		var q := polys[0][(i + 1) % polys[0].size()]
		var e := (q - p).normalized()
		var off := Vector2(e.y, -e.x)
		var mid := (p + q) * 0.5
		if Geometry2D.is_point_in_polygon(mid + off * 0.2, polys[0]):
			off = -off
		var gap := INF
		for poly in polys:
			if Geometry2D.is_point_in_polygon(mid + off * 3.0, poly):
				gap = -1.0
				break
			for j in poly.size():
				var near := Geometry2D.get_closest_point_to_segment(mid + off * 3.0, poly[j], poly[(j + 1) % poly.size()])
				gap = minf(gap, near.distance_to(mid + off * 3.0))
		if gap > free + 0.01:
			free = gap
			far = mid + off * 3.0
	for v: Vector3 in [Vector3(far.x, 4.0, far.y), Vector3(far.x + 0.5, 4.0, far.y), Vector3(far.x, 5.0, far.y)]:
		_pos.append(v)
	if _out(polys, top + OVER_TOP + 3.0).is_empty():
		problems.append("selftest: a slab 3 m off %s was not found (OUT probe blind)" % first["key"])
	# 4. COVER: a house with probe circles (a concave outline) loses them; its map house must show.
	for s: Dictionary in marks.sites:
		if not s.has("street_front") or (s["zone"] as Array).size() == (s["parts"] as Array).size():
			continue
		var zone: Array = s["zone"]
		s["zone"] = zone.slice(0, (s["parts"] as Array).size())
		var seen := false
		for part: Dictionary in s["parts"]:
			if marks.keeps_building({"p": part["p"]}):
				seen = true
		s["zone"] = zone
		if not seen:
			problems.append("selftest: %s without its probe circles still hides its map house (COVER blind)" % s["key"])
		break
	print("fronts: selftest on %s done" % first["key"])


func _judge(marks, key: String, s: Dictionary, rec: MeshProbe.Recorder, f: Dictionary) -> void:
	_pos = rec.pos
	_index()
	var look: Dictionary = s["look"]
	var attic: Dictionary = look.get("attic", {})
	var rise := float(attic.get("rise", look.get("roof_rise", 3.0) if look.get("roof_shape", "flat") == "mansard" else 0.0))
	# A villa's own hip and a pitched roof (LoD2's ridge over its eave) are roof, not a plant room: OUT counts from their ridge.
	rise = maxf(rise, float((look.get("villa", {}) as Dictionary).get("roof", {}).get("hip", 0.0)))
	if look.get("roof_shape", "flat") == "pitched":
		for part: Dictionary in s["parts"]:
			if float(part.get("eave", 0.0)) > 2.5:
				rise = maxf(rise, clampf(float(part.get("ridge", 0.0)) - float(part["eave"]), 0.0, 6.0))
	var polys: Array[PackedVector2Array] = []
	var tops: Array[float] = []
	var stepped_polys: Array[PackedVector2Array] = []
	var stepped_tops: Array[float] = []
	var tier_walls: Array = []
	var tier_count := 0
	var top := 0.0
	for part: Dictionary in s["parts"]:
		# Use the builder's outline, including any rounded corner segments.
		var poly: PackedVector2Array = marks._mf_outline(part, look)
		polys.append(poly)
		var eave := _eave(part, look)
		# `_mf_volumes`: the look's `rest` sets the part's height, its `cuts` stand at their own.
		for r: Array in look.get("rest", []):
			if Geometry2D.is_point_in_polygon(r[0], poly):
				eave = float(r[1])
		tops.append(eave)
		top = maxf(top, float(part["ridge"]) if eave != float(part["h"]) and not look.has("rest") and not attic.has("rise") else eave)
		for c: Array in look.get("cuts", []):
			top = maxf(top, float(c[1]))
		if look.has("setbacks"):
			# The mapped footprint still needs a cap. At an upper tier, check its own
			# walls and cap as well, including the new eave above each terrace.
			var original := _eave(part, look)
			for vol: Array in marks._mf_volumes(poly, original, look):
				var tiers: Array = marks._mf_tiers(vol[0], vol[1], look)
				stepped_polys.append(vol[0])
				stepped_tops.append(float(vol[1]) if tiers.is_empty() else float(tiers[0][1]))
				if not look.has("cuts") and not tiers.is_empty():
					tops[-1] = float(tiers[0][1])
				tier_count += tiers.size()
				for tier: Array in tiers:
					stepped_polys.append(tier[0])
					stepped_tops.append(float(tier[2]))
					tier_walls.append_array(_holes([tier[0]], [float(tier[2])], {}, float(tier[1])))
	if look.has("setbacks") and tier_count == 0:
		problems.append("%s: no mapped part fits its specified setbacks" % key)
	# The burial records are surface panes. Only the earlier opening records can have a recess.
	_openings.assign(marks.fp_openings.filter(func(opening: Dictionary) -> bool: return opening.get("source", "") == ""))
	var holes := _holes(polys, tops, look)
	_openings.clear()
	holes.append_array(tier_walls)
	var roofs := _roofs(polys, tops) if not look.has("setbacks") else _roofs(stepped_polys, stepped_tops)
	if look.has("crown"):   # a set-back body over the flat top (front_profiles.gd _fp_crown)
		top = maxf(top, float(look["crown"]["body"]["to"]))
	var out := _out(polys, top + rise + OVER_TOP)
	var budget := int(s.get("budget", 0))
	print("fronts: %-22s %5d tris (budget %s)  hole %d  roof %d  out %d  zfight %d  float %d  degenerate %d  badnormal %d  plain %d" % [
			key, f["tris"], str(budget) if budget > 0 else "NONE", holes.size(), roofs.size(), out.size(),
			f["zfight"], f["float"], f["degenerate"], f["badnormal"], f["plain"]])
	# The shape rule (CLAUDE.md, F 2026-11-28) for houses with no spec: front_set.py roofs records
	# LoD2's levels per part in "shape"; a block with a tower on it needs its cuts/rest first.
	var shape := str(s.get("shape", ""))
	if shape == "":
		problems.append("%s: no shape line (run tools/front_set.py roofs: the 3D check)" % key)
	elif "SPLIT" in shape and not look.has("cuts") and not look.has("rest"):
		problems.append("%s: LoD2 shows a block with a tower (%s): add cuts/rest from massing_parts.py --heights" % [key, shape])
	if budget <= 0:
		problems.append("%s: no budget (the Build step sets one from the set's cap)" % key)
	elif int(f["tris"]) > budget:
		problems.append("%s: %d triangles (budget %d)" % [key, f["tris"], budget])
	for kind: Array in [["hole", holes], ["roof", roofs], ["out", out]]:
		if not (kind[1] as Array).is_empty():
			problems.append("%s: %d %s%s" % [key, (kind[1] as Array).size(), kind[0], _at(kind[1])])
	for kind: String in ["zfight", "float", "degenerate", "badnormal", "plain"]:
		if int(f[kind]) > 0:
			var at: Array = f.get("at_" + kind, [])
			problems.append("%s: %d %s%s" % [key, f[kind], kind, _at(at)])


## Whether `part` is a wing of the mapped house `whole`: a house drawn round its court is split into
## wings (Nowogrodzka 12 to 18), so its map outline is ours although no part repeats it and its centre
## lies in the court. A neighbour never holds nine tenths of our part.
func _wing_of(part: PackedVector2Array, whole: PackedVector2Array) -> bool:
	var area := func(ring: PackedVector2Array) -> float:
		var sum := 0.0
		for k in ring.size():
			sum += ring[k].cross(ring[(k + 1) % ring.size()])
		return absf(sum) * 0.5
	var shared := 0.0
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(part, whole):
		shared += area.call(piece)
	return shared > 0.9 * float(area.call(part))


## COVER: the map tests one point of a building (vertex mean, box centre) against the site zones;
## both points of every part's own outline must be replaced, and no other building whose centre
## stands outside the house may be dropped by this site's probe circles (fronts.gd).
func _cover(marks, key: String, s: Dictionary, buildings: Array) -> void:
	var own := {}
	var outlines: Array[PackedVector2Array] = []
	for part: Dictionary in s["parts"]:
		var outline := _pts(part["p"])
		outlines.append(outline)
		own[str(part["p"].slice(0, 4))] = true
		if marks.keeps_building({"p": part["p"]}):
			problems.append("%s: the map house under part at %s is still drawn (its centre is not covered)" % [key, marks._centre(outline).round()])
		var box := Rect2(outline[0], Vector2.ZERO)
		for q in outline:
			box = box.expand(q)
		if not marks.replaces(box.get_center()):
			problems.append("%s: a LoD2 run boxed like part at %s is still drawn (box centre not covered)" % [key, box.get_center().round()])
	var zone_box: Rect2 = s["box"]
	if _centres.is_empty():
		for bld: Dictionary in buildings:
			_centres.append(marks._centre(_pts(bld["p"])) if (bld["p"] as Array).size() >= 6 else Vector2(INF, INF))
	var reach := zone_box.grow(1.0)
	var around := zone_box.grow(40.0)   # a thin part on the front can have its middle outside `reach`
	for i in buildings.size():
		var c := _centres[i]
		if not around.has_point(c):
			continue
		var bld: Dictionary = buildings[i]
		var p: Array = bld["p"]
		if own.has(str(p.slice(0, 4))):
			continue
		if float(bld.get("h", 0.0)) > STRIP_TALL and _is_strip(_pts(p), outlines, zone_box):
			if marks.keeps_building(bld):
				problems.append("%s: a thin old map part at %s (h %.1f) still stands on the new front: name its centre in \"probes\"" % [key, marks._centre(_pts(p)), float(bld["h"])])
			continue
		if not reach.has_point(c):
			continue
		var in_house := false
		for o in outlines:
			if Geometry2D.is_point_in_polygon(c, o):
				in_house = true
				break
		if in_house or _wing_of(outlines[0], _pts(p)):
			continue
		# A bay hung on this front, or a wall-thin step of it, may be named in "probes" on purpose.
		if (float(bld.get("mh", 0.0)) > 2.0 or _is_strip(_pts(p), outlines, zone_box)) and _named(c, s):
			continue
		for z: PackedVector2Array in s["zone"]:
			if Geometry2D.is_point_in_polygon(c, z):
				problems.append("%s: takes the map building centred at %s, which stands outside the house" % [key, c.round()])
				break


## True when the set names this point on purpose (a house's "probes").
func _named(c: Vector2, s: Dictionary) -> bool:
	for at: Array in s.get("probes", []):
		if c.distance_to(Vector2(at[0], at[1])) < 0.65:
			return true
	return false


## True for a wall-thin map part (a bay or a step in the front that OSM draws on its own) lying on this
## house's outline. Its centre falls outside the house, so the map keeps it, and its plain wall hides the
## new front (Nowogrodzka 8106 and 8165, 2026-12-26).
func _is_strip(poly: PackedVector2Array, outlines: Array[PackedVector2Array], near: Rect2) -> bool:
	if not near.grow(STRIP_THICK).has_point(poly[0]):
		return false
	var area := 0.0
	var around := 0.0
	for i in poly.size():
		var b := poly[(i + 1) % poly.size()]
		area += poly[i].cross(b) * 0.5
		around += poly[i].distance_to(b)
	if around < STRIP_AROUND or 2.0 * absf(area) / around > STRIP_THICK:
		return false
	var touching := 0
	for q in poly:
		for o in outlines:
			var on := Geometry2D.is_point_in_polygon(q, o)
			for i in o.size():
				if on:
					break
				on = q.distance_to(Geometry2D.get_closest_point_to_segment(q, o[i], o[(i + 1) % o.size()])) < 0.35
			if on:
				touching += 1
				break
	return touching * 5 >= poly.size() * 2


## Probe points 0.4 m inside every wall, on a grid up to just under the eave, each seen from
## outside along every ray in RAYS: a ray that gets there unblocked looks into the house.
func _holes(polys: Array[PackedVector2Array], tops: Array[float], look: Dictionary, bottom := 0.0) -> Array:
	var found: Array = []
	var skip_over := float(look.get("skin_over", INF))
	var edge_min := 0.15 if look.has("corners") else 2.0
	for pi in polys.size():
		var poly := polys[pi]
		var h := tops[pi]
		if look.has("cuts") or look.has("rest") or h >= skip_over:
			continue   # a part split into volumes has its own heights; a shaft is the tower skin's
		var n := poly.size()
		for i in n:
			var a := poly[i]
			var b := poly[(i + 1) % n]
			var length := a.distance_to(b)
			if length < edge_min:
				continue
			var along := (b - a) / length
			var out := Vector2(along.y, -along.x)   # outward for a counter-clockwise ring (y = z down)
			if Geometry2D.is_point_in_polygon((a + b) * 0.5 + out * 0.2, poly):
				out = -out
			if _shared(a, b, polys, pi):
				continue   # a wall against another part of the house: inside, never seen
			var ys: Array[float] = []
			var y := bottom + 0.6
			while y < h - 0.5:
				ys.append(y)
				y += STEP
			ys.append(h - 0.15)   # just under the eave: the gap F saw
			var pad := minf(0.6, length * 0.5)
			var t := pad
			while t <= length - pad:
				var inner := a + along * t - out * INSIDE
				t += STEP
				if _inside_others(inner, polys, pi):
					continue
				for yy in ys:
					var target := Vector3(inner.x, yy, inner.y)
					for r: Vector2 in RAYS:
						var dir := (Vector3(out.x, 0.0, out.y) * r.x + Vector3.UP * r.y).normalized()
						var from := target + dir * 4.0
						if from.y < 0.05:
							continue   # under the ground
						if not _blocked(from, target):
							var deep := _deep_opening(target)
							if deep > 0.0:
								# A hand's width aside: through the middle a ray runs along an arch's own seam.
								# Two places, because the shift itself can land on a seam of the back wall.
								var back := target - Vector3(out.x, 0.0, out.y) * (deep - INSIDE)
								var side := Vector3(along.x, 0.0, along.y)
								if [0.05, -0.07].any(func(shift: float) -> bool:
										var p := back + side * shift
										return _blocked(p + dir * (4.0 + deep), p)):
									continue
							found.append(target)
							break
	return found


## How far behind the wall the back of the ground-floor opening at `p` lies, 0 when `p` is behind
## plain wall: a hole through the back of a display or a passage is still found.
func _deep_opening(p: Vector3) -> float:
	for opening: Dictionary in _openings:
		var face: PackedVector2Array = opening["face"]
		var dir := (face[1] - face[0]).normalized()
		var at := Vector2(p.x, p.z) - face[0]
		var span: Vector2 = opening["u"]
		var u := at.dot(dir)
		if absf(at.cross(dir)) < INSIDE + 0.3 and u > span.x and u < span.y and p.y > float(opening["threshold"]) \
				and p.y < float(opening["head"]):
			return DEEP.get(opening["kind"], DEEP_SHOP)
	return 0.0


## A vertical ray over the inside of each part (a grid 1.5 m apart, 0.6 m in from the walls)
## must meet a triangle at or above the part's eave: an open roof otherwise.
func _roofs(polys: Array[PackedVector2Array], tops: Array[float]) -> Array:
	var found: Array = []
	for pi in polys.size():
		var poly := polys[pi]
		var inner := Geometry2D.offset_polygon(poly, -0.6)
		if inner.size() != 1:
			continue
		var r := Rect2(poly[0], Vector2.ZERO)
		for p in poly:
			r = r.expand(p)
		var x := r.position.x + 0.75
		while x < r.end.x:
			var z := r.position.y + 0.75
			while z < r.end.y:
				var p := Vector2(x, z)
				if Geometry2D.is_point_in_polygon(p, inner[0]):
					var hit := _first_hit(Vector3(x, tops[pi] + 60.0, z), Vector3(x, tops[pi] - 0.6, z))
					if hit < 0.0:
						found.append(Vector3(x, tops[pi], z))
				z += 1.5
			x += 1.5
	return found


## Vertices more than OUT_PLAN m outside every part's outline, or over `ceiling`, or under ground.
func _out(polys: Array[PackedVector2Array], ceiling: float) -> Array:
	var found: Array = []
	var grown: Array = []
	for poly in polys:
		grown.append_array(Geometry2D.offset_polygon(poly, OUT_PLAN, Geometry2D.JOIN_MITER))
	var seen := {}
	for v in _pos:
		var key := Vector3i(roundi(v.x * 10.0), roundi(v.y * 10.0), roundi(v.z * 10.0))
		if seen.has(key):
			continue
		seen[key] = true
		var inside := false
		for g: PackedVector2Array in grown:
			if not Geometry2D.is_polygon_clockwise(g) and Geometry2D.is_point_in_polygon(Vector2(v.x, v.z), g):
				inside = true
				break
		if not inside or v.y > ceiling or v.y < -0.6:
			found.append(v)
	return found


func _shared(a: Vector2, b: Vector2, polys: Array[PackedVector2Array], pi: int) -> bool:
	var mid := (a + b) * 0.5
	for k in polys.size():
		if k == pi:
			continue
		var q := polys[k]
		for i in q.size():
			var c := q[i]
			var d := q[(i + 1) % q.size()]
			if Geometry2D.get_closest_point_to_segment(mid, c, d).distance_to(mid) < 0.3:
				return true
	return false


func _inside_others(p: Vector2, polys: Array[PackedVector2Array], pi: int) -> bool:
	for k in polys.size():
		if k != pi and Geometry2D.is_point_in_polygon(p, polys[k]):
			return true
	return false


func _index() -> void:
	_grid.clear()
	for t in _pos.size() / 3:
		var lo := _pos[t * 3].min(_pos[t * 3 + 1]).min(_pos[t * 3 + 2])
		var hi := _pos[t * 3].max(_pos[t * 3 + 1]).max(_pos[t * 3 + 2])
		for i in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
			for j in range(floori(lo.z / CELL), floori(hi.z / CELL) + 1):
				var c := Vector2i(i, j)
				if not _grid.has(c):
					_grid[c] = []   # an Array: a Packed one in a Dictionary is copied on append
				(_grid[c] as Array).append(t)


func _blocked(from: Vector3, to: Vector3) -> bool:
	var hit := _first_hit(from, to)
	return hit >= 0.0 and hit < from.distance_to(to) - 0.05


## Distance along from -> to of the first triangle met, or -1.
func _first_hit(from: Vector3, to: Vector3) -> float:
	var dir := (to - from).normalized()
	var length := from.distance_to(to)
	var seen := {}
	var best := -1.0
	var steps := maxi(1, ceili(Vector2(to.x - from.x, to.z - from.z).length() / (CELL * 0.5)))
	for k in steps + 1:
		var p := from.lerp(to, float(k) / steps)
		for di in [-1, 0, 1]:
			for dj in [-1, 0, 1]:
				var c := Vector2i(floori(p.x / CELL) + di, floori(p.z / CELL) + dj)
				if not _grid.has(c):
					continue
				for t: int in _grid[c]:
					if seen.has(t):
						continue
					seen[t] = true
					var hit: Variant = Geometry3D.ray_intersects_triangle(from, dir, _pos[t * 3], _pos[t * 3 + 1], _pos[t * 3 + 2])
					if hit != null:
						var d := from.distance_to(hit)
						if d <= length and (best < 0.0 or d < best):
							best = d
	return best


func _at(list: Array) -> String:
	if list.is_empty():
		return ""
	var parts: Array[String] = []
	for v in list.slice(0, 3):
		parts.append("(%.1f, %.1f, %.1f)" % [v.x, v.y, v.z])
	return " e.g. at " + ", ".join(parts)


## Where a part's walls stop: LoD2's eave under a pitched roof (the same test as `_mf_site`), else
## the part's height.
func _eave(part: Dictionary, look: Dictionary) -> float:
	var rise := float(part.get("ridge", 0.0)) - float(part.get("eave", 0.0))
	if look.get("roof_shape", "flat") == "pitched" and float(part.get("eave", 0.0)) > 2.5 and rise >= 1.5 and rise <= 6.0:
		return float(part["eave"])
	return float(part["h"])


func _pts(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size() - 1, 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out
