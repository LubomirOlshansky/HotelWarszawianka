extends SceneTree
## The barrier rails of the closed race courses (closed_course.gd `rails`): for every course of
## data/closed_courses.json with `"rails": true`, one closed line along each side of the road, written
## to data/closed_rails.json. From behind the car a street race is a corridor: the rails are what keeps
## everybody on the track, so they also stand across every side street.
##
## A rail stands past the road's edge by as much of the pavement as is free (EXTRA; more on the outside
## of a bend, where a car comes out wide), in front of whatever the map stands there: trees, lamps,
## signals, shelters, houses. Never nearer to the lanes than LEAST. Run again when a course, or the map
## under it, changes; check_closed_race.gd says when the lines no longer fit.
##
##   godot --headless --path game --script res://tools/bake_course_rails.gd [-- --plot=FILE.json]
## Prints the widths, and the places where something stands nearer to the road than LEAST.

const RaceBench := preload("res://tools/race_bench.gd")
const ClosedCourse := preload("res://scripts/closed_course.gd")

const STEP := 2.0
const EXTRA := 1.8
const EXTRA_BEND := 4.5
const LEAST := 0.3
## A bend: the way turns more than this (radians) within BEND_SPAN m to each side.
const BEND := 0.35
const BEND_SPAN := 8.0
## The rail's front stands this far before a thing on the pavement.
const GAP := 0.45
## A thing narrows the rail this far before and after it, eased over EASE m: long, or the rail turns into
## the road like a wall at every tree (check_closed_race.gd C3 bounds its slope).
const HOLD := 10.0
const EASE := 12.0
## The map's lists that hold standing things: numbers for one, its radius (m).
const THINGS := {"trees3d": [6, 0.35], "lamps": [2, 0.15], "signals": [3, 0.2], "shelters": [3, 1.9], "columns": [3, 0.8],
		"bins": [3, 0.3], "benches": [3, 0.9], "bikes": [3, 0.9]}
const REACH := 12.0
## A rail comes nearer to the road by at most this much a metre (check_closed_race.gd RAIL_SLOPE).
const SLOPE := 0.14


func _initialize() -> void:
	await process_frame
	var bench := RaceBench.new()
	if not bench.open(root):
		print("bake_course_rails: %s" % bench.error)
		quit(1)
		return
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var out := {"_note": "Baked by tools/bake_course_rails.gd, never edited by hand: the barrier lines of closed_courses.json's courses, [x, z, x, z, ...] in metres, closed, in the way the lap is driven."}
	for row: Dictionary in ClosedCourse.table():
		if not bool(row.get("rails", false)):
			continue
		var c: ClosedCourse = ClosedCourse.load_course(bench.graph, str(row["id"]))
		if c.error != "":
			print("bake_course_rails: %s" % c.error)
			quit(1)
			return
		out[c.id] = _rails(c, city)
	var file := FileAccess.open(ClosedCourse.RAILS, FileAccess.WRITE)
	file.store_string(JSON.stringify(out, "\t", false) .replace(",\n\t\t\t", ", ") + "\n")
	file.close()
	bench.close()
	print("bake_course_rails: OK")
	quit()


func _rails(c: ClosedCourse, city: Dictionary) -> Dictionary:
	var way := c.driven(STEP)
	var n := way.size()
	var normal := PackedVector2Array()
	var bend := PackedFloat32Array()
	var k := int(BEND_SPAN / STEP)
	for i in n:
		var d := (way[(i + 1) % n][0] as Vector2) - (way[posmod(i - 1, n)][0] as Vector2)
		normal.append(Vector2(-d.y, d.x).normalized())  # to the driver's right
		var a: Vector2 = way[i][0] - way[posmod(i - k, n)][0]
		var b: Vector2 = way[(i + k) % n][0] - way[i][0]
		bend.append(a.angle_to(b))
	var free: Array = [[], []]
	for side in 2:
		for i in n:
			# A positive angle turns to the right (z runs south): its outside is the left.
			var outside := bend[i] > BEND and side == 0 or bend[i] < -BEND and side == 1
			free[side].append(float(way[i][1]) + (EXTRA_BEND if outside else EXTRA))
	for what: String in THINGS:
		var list: Array = city.get(what, [])
		for i in range(0, list.size() - 1, THINGS[what][0]):
			_stand(Vector2(list[i], list[i + 1]), THINGS[what][1], way, normal, free, what)
	for b: Dictionary in city["buildings"]:
		var p: Array = b["p"]
		var m := p.size() / 2
		for i in m:
			var from := Vector2(p[i * 2], p[i * 2 + 1])
			var to := Vector2(p[(i + 1) % m * 2], p[(i + 1) % m * 2 + 1])
			var pieces := maxi(1, ceili(from.distance_to(to) / 1.5))
			for j in pieces:
				_stand(from.lerp(to, float(j) / pieces), 0.0, way, normal, free, "house")
	var out := {"version": c.version}
	var wide := PackedFloat32Array()
	wide.resize(n)
	for side in 2:
		var hold: PackedFloat32Array = _least_near(free[side], int(HOLD / STEP) + int(EASE / STEP))
		var line: Array[float] = []
		var span := int(EASE / STEP)
		var last := Vector2.INF
		var offs := PackedFloat32Array()
		for i in n:
			var sum := 0.0
			for j in range(-span, span + 1):
				sum += hold[posmod(i + j, n)]
			offs.append(maxf(sum / (span * 2 + 1), float(way[i][1]) + LEAST))
		for i in n:
			# Where the road itself gets narrower at a stroke, the rail comes in slowly.
			var off := offs[i]
			for j in range(-span * 2, span * 2 + 1):
				off = maxf(off, offs[posmod(i + j, n)] - absf(j) * STEP * SLOPE)
			if off > free[side][i] + 0.3 and off > offs[i] + 0.1:
				print("  %s rail at (%.1f, %.1f): %.1f m past what is free" % ["left" if side == 0 else "right", way[i][0].x, way[i][0].y, off - free[side][i]])
			wide[i] += off
			var at: Vector2 = way[i][0] + normal[i] * off * (1.0 if side == 1 else -1.0)
			# On the inside of a tight bend the offset line folds back on itself: those points go.
			if last != Vector2.INF and (at - last).dot(way[(i + 1) % n][0] - way[i][0]) < 0.2:
				continue
			line.append_array([snappedf(at.x, 0.01), snappedf(at.y, 0.01)])
			last = at
		out["left" if side == 0 else "right"] = line
	var sorted := wide.duplicate()
	sorted.sort()
	print("%s: %d m, between the rails %.1f m at least, %.1f in the middle, %.1f at most" % [c.id, n * STEP, sorted[0], sorted[n / 2], sorted[-1]])
	return out


## A thing at `p` of `radius` narrows the rail on its side of the way.
func _stand(p: Vector2, radius: float, way: Array, normal: PackedVector2Array, free: Array, what: String) -> void:
	for i in way.size():
		var to: Vector2 = p - way[i][0]
		if absf(to.x) > REACH or absf(to.y) > REACH:
			continue
		var across := to.dot(normal[i])
		if absf(to.dot(Vector2(normal[i].y, -normal[i].x))) > radius + STEP * 0.5 + 0.1:
			continue
		var room := absf(across) - radius - GAP
		var side := int(across > 0.0)
		if room < float(way[i][1]) + LEAST:
			print("  %s at (%.1f, %.1f): %.1f m from the middle, the road ends at %.1f" % [what, p.x, p.y, absf(across), way[i][1]])
		free[side][i] = minf(free[side][i], room)


func _least_near(list: Array, span: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in list.size():
		var least := INF
		for j in range(-span, span + 1):
			least = minf(least, list[posmod(i + j, list.size())])
		out.append(least)
	return out
