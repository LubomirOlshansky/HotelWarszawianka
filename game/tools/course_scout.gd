extends SceneTree
## Measures a possible closed race course before it goes into data/closed_courses.json (street race leagues,
## 2027-01-01): which streets the lap takes, how long and wide it is, its bends, its climb, how many streets
## have to be shut, where trams cross it and how much of its sides has houses. No game and no drawing.
##
##   godot --headless --path game --script res://tools/course_scout.gd -- --try=NAME:x,z;x,z;x,z... [--try=...]
##       each x,z a corner in the order driven, the line first; a point off the junctions goes to the nearest one
##   ... -- --sprint=NAME:x,z;x,z;x,z...  the same from the first point to the last: a race that ends somewhere else
##   ... -- --all        the courses of closed_courses.json
##   ... -- --find=STREET  the junctions of a street, to take corners from
## `--plot=FILE.json` also writes every lap's way, for a map.

const RaceBench := preload("res://tools/race_bench.gd")
const ClosedCourse := preload("res://scripts/closed_course.gd")
const STEP := 4.0
## A bend turns at least this much (degrees) within SPAN points to each side.
const BEND := 28.0
const SPAN := 3
## Narrower than this (m, both ways of the street) two cars can't pass a third: these stretches are listed.
const NARROW := 6.0


func _initialize() -> void:
	await process_frame
	var bench := RaceBench.new()
	if not bench.open(root):
		print("course_scout: %s" % bench.error)
		quit(1)
		return
	var g := bench.graph
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var rows: Array = []
	var plot := ""
	for a in OS.get_cmdline_user_args():
		if a == "--all":
			rows += ClosedCourse.table()
		elif a.begins_with("--plot="):
			plot = a.trim_prefix("--plot=")
		elif a.begins_with("--find="):
			_find(g, a.trim_prefix("--find="))
		elif a.begins_with("--try=") or a.begins_with("--sprint="):
			var part := a.get_slice("=", 1).split(":")
			var pts: Array = []
			for p in part[1].split(";"):
				var n := g.nearest_node(Vector2(float(p.split(",")[0]), float(p.split(",")[1])))
				pts.append([g.node_pos[n].x, g.node_pos[n].y])
			rows.append({"id": part[0], "version": 1, "name": [part[0], part[0]], "laps": 1, "line": pts[0], "gates": pts.slice(1), "open": a.begins_with("--sprint=")})
	var result := _survey(rows, g, city, plot)
	bench.close()
	quit(result)


static func _survey(rows: Array, g: ClosedCourse.LaneGraph, city: Dictionary, plot: String) -> int:
	var out := {}
	for row: Dictionary in rows:
		var c: ClosedCourse = ClosedCourse.new()
		var open := bool(row.get("open", false))
		if open:
			_lay_open(c, g, row)
		else:
			c._lay(g, row)
		if c.error != "":
			print("%s: %s" % [row["id"], c.error])
			return 1
		if c.edges.is_empty():
			print("%s: no streets in course" % row["id"])
			return 1
		out[c.id] = _measure(c, g, city)
	if plot != "":
		var file := FileAccess.open(plot, FileAccess.WRITE)
		if file == null or not file.store_string(JSON.stringify(out)):
			print("course_scout: could not write plot %s" % plot)
			return 1
	return 0


## ClosedCourse._lay without the way back to the line.
static func _lay_open(c: ClosedCourse, g: ClosedCourse.LaneGraph, row: Dictionary) -> void:
	c.graph = g
	c.open_way = true
	c.id = str(row["id"])
	c.line_node = c._anchor(row["line"])
	var from := c.line_node
	for p: Array in row["gates"]:
		var to := c._anchor(p)
		if from < 0 or to < 0 or not c._run(from, to):
			c.error = "no way from %d to %d (towards %s)" % [from, to, p]
			return
		from = to
	c._close()


func _find(g: ClosedCourse.LaneGraph, street: String) -> void:
	var seen := {}
	for e in g.e_a.size():
		if not g.e_name[e].containsn(street):
			continue
		for n: int in [g.e_a[e], g.e_b[e]]:
			var others := seen.get(n, {}) as Dictionary
			for f: int in g.node_out[n] + g.node_in[n]:
				others[g.e_name[f]] = true
			seen[n] = others
	print("%s:" % street)
	for n: int in seen:
		print("  %.1f,%.1f  %s" % [g.node_pos[n].x, g.node_pos[n].y, ", ".join((seen[n] as Dictionary).keys())])


## Printable consecutive streets and their lengths.
static func _street_names(c: ClosedCourse, g: ClosedCourse.LaneGraph) -> PackedStringArray:
	var names := PackedStringArray()
	var street := ""
	var length := 0.0
	for e in c.edges:
		if g.e_name[e] != street and length > 0.0:
			names.append("%s %.0f" % [street, length])
			length = 0.0
		street = g.e_name[e]
		length += g.e_len[e]
	if length > 0.0:
		names.append("%s %.0f" % [street, length])
	return names


static func _measure(c: ClosedCourse, g: ClosedCourse.LaneGraph, city: Dictionary) -> Dictionary:
	var names := _street_names(c, g)
	var way := c.driven(STEP)
	var open := c.open_way
	var n := way.size()
	var widths := _widths(way, open)
	var wide: Vector3 = widths["wide"]
	var tight: PackedStringArray = widths["tight"]
	var bends := _bends(way, open)
	# The bench's map is flat: the climb comes from the 10 m terrain grid (the ground, not a bridge's deck).
	var land: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/terrain.json"))
	var y := PackedFloat32Array()
	for k in range(0, n, 2):
		var p: Vector2 = way[k][0]
		var i0 := clampi(roundi((p.x - float(land["x0"])) / float(land["step"])), 0, int(land["nx"]) - 1)
		var j0 := clampi(roundi((p.y - float(land["z0"])) / float(land["step"])), 0, int(land["nz"]) - 1)
		y.append(float(land["h"][j0 * int(land["nx"]) + i0]))
	var lo := INF
	var hi := -INF
	var steep := 0.0
	for k in y.size() - (4 if open else 0):
		lo = minf(lo, y[k])
		hi = maxf(hi, y[k])
		steep = maxf(steep, absf(y[(k + 4) % y.size()] - y[k]) / 32.0)
	# Trams: how often a track crosses the way, and how far the way runs beside one.
	var trams := 0
	for t: Dictionary in city["trams"]:
		var p: Array = t["p"]
		for k in range(0, p.size() - 3, 2):
			for j in n - (1 if open else 0):
				if Geometry2D.segment_intersects_segment(Vector2(p[k], p[k + 1]), Vector2(p[k + 2], p[k + 3]), way[j][0], way[(j + 1) % n][0]) != null:
					trams += 1
	# Houses: a wall within 16 m of the road's edge, each side.
	var walls := {}
	for b: Dictionary in city["buildings"]:
		var p: Array = b["p"]
		for k in range(0, p.size(), 2):
			var q := Vector2(p[k], p[(k + 1)])
			var r := Vector2(p[(k + 2) % p.size()], p[(k + 3) % p.size()])
			for m in maxi(1, ceili(q.distance_to(r) / 4.0)):
				walls[Vector2i((q.lerp(r, m / maxf(1.0, ceilf(q.distance_to(r) / 4.0))) / 4.0).floor())] = true
	var housed := 0
	for j in n:
		var d: Vector2 = ((way[(j + 1) % n][0] as Vector2) - (way[j][0] as Vector2)).normalized()
		var side := Vector2(-d.y, d.x)
		for s: float in [-1.0, 1.0]:
			for off in range(0, 17, 2):
				if walls.has(Vector2i(((way[j][0] as Vector2) + side * s * (float(way[j][1]) + off)).snapped(Vector2(0.01, 0.01)) / 4.0 - Vector2(0.5, 0.5))) \
						or walls.has(Vector2i((((way[j][0] as Vector2) + side * s * (float(way[j][1]) + off)) / 4.0).floor())):
					housed += 1
					break
	print("%s: %.0f m | %s" % [c.id, c.length, " > ".join(names)])
	print("   wide %.1f / %.1f / %.1f m (narrow, middle, wide), %d bends: %s" % [wide.x, wide.y, wide.z, bends.size(), " ".join(bends)])
	print("   height %.1f m, steepest %.0f %%, %d barrier lines, %d tram crossings, houses on %d %% of its sides" % [hi - lo, steep * 100.0, c.barriers.size(), trams, housed * 50 / n])
	print("   under %.0f m: %s" % [NARROW, "nowhere" if tight.is_empty() else ", ".join(tight)])
	var flat: Array = []
	for w: Array in way:
		flat.append_array([snappedf(w[0].x, 0.1), snappedf(w[0].y, 0.1)])
	return {"length": c.length, "way": flat}


## Bend readings use a look-behind and look-ahead on the measured way.
static func _bends(way: Array, open: bool) -> PackedStringArray:
	var n := way.size()
	var bends := PackedStringArray()
	var i := SPAN if open else 0
	var stop := n - SPAN if open else n
	var peak_stop := stop if open else n + 1
	while i < stop:
		var a: Vector2 = way[i][0] - way[posmod(i - SPAN, n)][0]
		var b: Vector2 = way[(i + SPAN) % n][0] - way[i][0]
		var turn := rad_to_deg(a.angle_to(b))
		if absf(turn) >= BEND:
			var most := turn
			var at := i
			while i + 1 < peak_stop and i < at + 12:
				i += 1
				a = way[i % n][0] - way[posmod(i - SPAN, n)][0]
				b = way[(i + SPAN) % n][0] - way[i % n][0]
				var t := rad_to_deg(a.angle_to(b))
				if absf(t) > absf(most):
					most = t
			bends.append("%d%s@%d" % [absf(most), "R" if most > 0.0 else "L", at * STEP])
		i += 1
	return bends


## Weight each span by its length. Coincident edge endpoints change width without adding distance.
static func _widths(way: Array, open: bool) -> Dictionary:
	var widths: Array[Vector2] = []
	var tight := PackedStringArray()
	var at := 0.0
	var narrow_from := -1.0
	var narrow_to := -1.0
	var least := INF
	for j in way.size() - (1 if open else 0):
		var a: Array = way[j]
		var b: Array = way[(j + 1) % way.size()]
		var length := (a[0] as Vector2).distance_to(b[0])
		if length == 0.0:
			continue
		var start_width := float(a[1]) * 2.0
		var end_width := float(b[1]) * 2.0
		widths.append(Vector2((start_width + end_width) * 0.5, length))
		if minf(start_width, end_width) < NARROW:
			var start := at if start_width < NARROW else at + length * inverse_lerp(start_width, end_width, NARROW)
			var end := at + length if end_width < NARROW else at + length * inverse_lerp(start_width, end_width, NARROW)
			if start > narrow_to:
				if narrow_to > narrow_from:
					tight.append("%.1f m for %.0f m @%.0f" % [least, narrow_to - narrow_from, narrow_from])
				narrow_from = start
				least = INF
			narrow_to = end
			least = minf(least, minf(start_width, end_width))
		at += length
	widths.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var wide := Vector3(_width_at(widths, at * 0.05), _width_at(widths, at * 0.5), _width_at(widths, at * 0.95))
	if narrow_to > narrow_from:
		tight.append("%.1f m for %.0f m @%.0f" % [least, narrow_to - narrow_from, narrow_from])
	return {"wide": wide, "tight": tight}


static func _width_at(widths: Array[Vector2], metres: float) -> float:
	for span in widths:
		metres -= span.y
		if metres <= 0.0:
			return span.x
	return 0.0 if widths.is_empty() else widths[-1].x
