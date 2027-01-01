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
			continue
		out[c.id] = _measure(c, g, city, open)
	if plot != "":
		FileAccess.open(plot, FileAccess.WRITE).store_string(JSON.stringify(out))
	bench.close()
	quit()


## ClosedCourse._lay without the way back to the line.
func _lay_open(c: ClosedCourse, g: ClosedCourse.LaneGraph, row: Dictionary) -> void:
	c.graph = g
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


func _measure(c: ClosedCourse, g: ClosedCourse.LaneGraph, city: Dictionary, open: bool) -> Dictionary:
	var names := PackedStringArray()
	var shared := 0
	for e in c.edges:
		if names.is_empty() or names[-1].get_slice(" ", 0) != g.e_name[e]:
			names.append(g.e_name[e] + " ")
		names[-1] = "%s %.0f" % [g.e_name[e], float(names[-1].get_slice(" ", names[-1].get_slice_count(" ") - 1)) + g.e_len[e]]
	var way := c.driven(STEP)
	if open:  # `driven` bends the last street back to the first: cut that off
		var e := c.edges[-1]
		var span := c.road_span(e)
		var end := g.point_at(e, g.e_s1[e], (span.x + span.y) * 0.5)
		while way.size() > 2 and (way[-1][0] as Vector2).distance_to(end) > 0.05:
			way.pop_back()
	var n := way.size()
	var wide := PackedFloat32Array()
	for w: Array in way:
		wide.append(float(w[1]) * 2.0)
	wide.sort()
	var bends := PackedStringArray()
	var i := SPAN if open else 0
	while i < (n - SPAN if open else n):
		var a: Vector2 = way[i][0] - way[posmod(i - SPAN, n)][0]
		var b: Vector2 = way[(i + SPAN) % n][0] - way[i][0]
		var turn := rad_to_deg(a.angle_to(b))
		if absf(turn) >= BEND:
			var most := turn
			var at := i
			while i < n and i < at + 12:
				i += 1
				a = way[i % n][0] - way[posmod(i - SPAN, n)][0]
				b = way[(i + SPAN) % n][0] - way[i % n][0]
				var t := rad_to_deg(a.angle_to(b))
				if absf(t) > absf(most):
					most = t
			bends.append("%d%s@%d" % [absf(most), "R" if most > 0.0 else "L", at * STEP])
		i += 1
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
	print("   wide %.1f / %.1f / %.1f m (narrow, middle, wide), %d bends: %s" % [wide[n / 20], wide[n / 2], wide[n * 19 / 20], bends.size(), " ".join(bends)])
	print("   height %.1f m, steepest %.0f %%, %d barrier lines, %d tram crossings, houses on %d %% of its sides" % [hi - lo, steep * 100.0, c.barriers.size(), trams, housed * 50 / n])
	# Where it is narrow: metres from the line, how long, how wide at the least.
	var tight := PackedStringArray()
	var j0t := -1
	for j in n + 1:
		var narrow: bool = j < n and float(way[j][1]) * 2.0 < NARROW
		if narrow and j0t < 0:
			j0t = j
		elif not narrow and j0t >= 0:
			var least := INF
			for m in range(j0t, j):
				least = minf(least, float(way[m][1]) * 2.0)
			tight.append("%.1f m for %d m @%d" % [least, (j - j0t) * STEP, j0t * STEP])
			j0t = -1
	print("   under %.0f m: %s" % [NARROW, "nowhere" if tight.is_empty() else ", ".join(tight)])
	var flat: Array = []
	for w: Array in way:
		flat.append_array([snappedf(w[0].x, 0.1), snappedf(w[0].y, 0.1)])
	return {"length": c.length, "way": flat}
