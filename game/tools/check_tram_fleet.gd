extends SceneTree
## The tram fleet (scripts/tram_fleet.gd, 2026-11-06): the four looks on trams.gd's real tracks,
## headless, from the committed map data (map/centrum.json):
##   1. the meshes: each kind's cars are one surface each (made once: the same objects twice),
##      at most 2,300 vertices, glass fills at least 35% of each exposed end, lit panes fill at
##      least 25% of each side band, and route signs read outwards;
##   2. the fleet: the eight trams carry FLEET's looks (tram 0 the newest, tram 1 the old pair),
##      every kind runs, each tram's shown cars match its look (3 for the newest and today's, 2
##      for a pair: never more mesh nodes than before), the collision boxes are its cars' length,
##      the red tail glow hangs on its last car;
##   3. the vintage swap on a pair: the old set (2 cars of CAR m) and back to the pair's own look
##      (PAIR_CAR m cars, its meshes, its glow on car 2);
##   4. a minute of running: every tram moves, its posed cars stay on its length;
##   5. the stops: every platform and road stop line by a track is a stop on it.
## Prints "check_tram_fleet: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_tram_fleet.gd

const Models := preload("res://scripts/models.gd")
const StreetBus := preload("res://scripts/street_buses.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Fleet := preload("res://scripts/tram_fleet.gd")
const Trams := preload("res://scripts/trams.gd")
const OldTram := preload("res://scripts/old_tram.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Fakes := preload("res://tools/fakes.gd")


var problems: Array[String] = []


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	_check_meshes(digest)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var g := LaneGraph.new(data["graph"], null)
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var trams: Trams = Trams.new()
	root.add_child(trams)
	trams.setup(g, map, data)
	trams.player_on_road = false
	_check_halts(trams, g, data, digest)
	_check_fleet(trams, digest)
	_check_vintage(trams, digest)
	_check_running(trams, digest)
	_check_visibility(trams)
	trams.free()
	map.free()
	if problems.is_empty():
		print("check_tram_fleet: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_tram_fleet: %d problems" % problems.size())
		quit(1)


func _check_meshes(digest: PackedStringArray) -> void:
	var vs := PackedStringArray()
	var min_glass := 1.0
	var min_lit := 1.0
	for kind in Fleet.Kind.values():
		var meshes := Fleet.meshes(kind)
		if Fleet.meshes(kind)[0] != meshes[0]:
			problems.append("%s: meshes made again" % Fleet.label(kind))
		var pair: bool = kind == Fleet.Kind.PAIR or kind == Fleet.Kind.PAIR_NEW
		var car := Fleet.PAIR_CAR if pair else Trams.CAR
		if meshes.size() != (2 if pair else 3):
			problems.append("%s: %d cars" % [Fleet.label(kind), meshes.size()])
		var most := 0
		for i in meshes.size():
			var m: ArrayMesh = meshes[i]
			var v := (m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			most = maxi(most, v)
			var box := m.get_aabb()
			if m.get_surface_count() != 1:
				problems.append("%s: a car of %d surfaces" % [Fleet.label(kind), m.get_surface_count()])
			if box.size.x > 2.8 or box.size.z > car + 0.8 or box.size.y > 4.6 or box.position.y < 0.0:
				problems.append("%s: a car's box %s" % [Fleet.label(kind), box])
			var id := "%s car %d" % [Fleet.label(kind), i + 1]
			if v > 2300:
				problems.append("%s: %d vertices (cap 2300)" % [id, v])
			var cab := pair or i != 1
			if cab:
				var ends := PackedVector3Array([Vector3.FORWARD, Vector3.BACK] if pair else [Vector3.FORWARD])
				for view: Vector3 in ends:
					var glass := _glass_share(m, view, Rect2(-1.4, 0, 2.8, 3.4), car * 0.5 - 1.2, false)
					min_glass = minf(min_glass, glass)
					if glass < 0.35:
						problems.append("%s facing %s: %.1f%% exposed end glass, want 35%%" % [id, view, glass * 100.0])
			var low := 1.42 if pair else (0.98 if kind == Fleet.Kind.SMILE else 1.55)
			var high := 2.72 if pair else (2.99 if kind == Fleet.Kind.SMILE else 2.63)
			for view: Vector3 in [Vector3.LEFT, Vector3.RIGHT]:
				var lit := _glass_share(m, view, Rect2(-car * 0.5, low, car, high - low), 1.15, true)
				min_lit = minf(min_lit, lit)
				if lit < 0.25:
					problems.append("%s facing %s: %.1f%% lit side glass, want 25%%" % [id, view, lit * 100.0])
				_check_sign(m, view, "24" if cab and not pair else "", id)
			_check_sign(m, Vector3.FORWARD, ("24" if pair else "24 CENTRUM") if cab else "", id)
			_check_sign(m, Vector3.BACK, "", id)
		vs.append("%s %d×%d" % [Fleet.label(kind), meshes.size(), most])
	for solo: bool in [true, false]:
		for night: bool in [false, true]:
			var bus := StreetBus._city_bus(solo, night).mesh()
			var line := "N" if night else ("180" if solo else "175")
			var length := 12.0 if solo else 18.0
			for view: Vector3 in [Vector3.LEFT, Vector3.RIGHT]:
				var area := Rect2(-length * 0.5, StreetBus.WINDOW, length, StreetBus.EAVE - StreetBus.WINDOW)
				var lit := _glass_share(bus, view, area, 1.19, true)
				min_lit = minf(min_lit, lit)
				if lit < 0.25:
					problems.append("city bus %s facing %s: %.1f%% lit side glass, want 25%%" % [line, view, lit * 100.0])
			for view: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
				_check_sign(bus, view, line, "city bus " + line)
	digest.append("cars of 1 surface (%s vertices)" % ", ".join(vs))
	digest.append("at least %.1f%% end glass and %.1f%% lit side glass, route signs read outwards" %
			[min_glass * 100.0, min_lit * 100.0])


## Sample the visible body at 5 cm intervals. Depth keeps glass behind a wall out of the total.
func _glass_share(mesh: ArrayMesh, view: Vector3, area: Rect2, near: float, side: bool) -> float:
	const CELL := 0.05
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var depth := {}
	var glazed := {}
	var right := Vector3.UP.cross(view)
	for k in range(0, indices.size(), 3):
		var a := points[indices[k]]
		var b := points[indices[k + 1]]
		var c := points[indices[k + 2]]
		var normal := (c - a).cross(b - a)
		var facing := normal.dot(view)
		if facing <= 0.000001:
			continue
		var finish := uv[indices[k]]
		var glass := finish.x == Models.LIT_WINDOW
		if not side:
			glass = glass or (finish.x == Models.FIXED and finish.y == Models.SCREEN_TAG)
		var p := Vector2(a.dot(right), a.y)
		var q := Vector2(b.dot(right), b.y)
		var r := Vector2(c.dot(right), c.y)
		var bounds := Rect2(p, Vector2.ZERO).expand(q).expand(r).intersection(area)
		if not bounds.has_area():
			continue
		var across := normal.dot(right)
		for x in range(ceili(bounds.position.x / CELL), floori(bounds.end.x / CELL) + 1):
			for y in range(ceili(bounds.position.y / CELL), floori(bounds.end.y / CELL) + 1):
				var at := Vector2(x * CELL, y * CELL)
				if not _inside(at, p, q, r):
					continue
				var z := a.dot(view) - (across * (at.x - p.x) + normal.y * (at.y - p.y)) / facing
				var pixel := Vector2i(x, y)
				if z >= near and z > depth.get(pixel, -INF):
					depth[pixel] = z
					glazed[pixel] = glass
	return float(glazed.values().count(true)) / maxi(1, depth.size())


## Orient projected triangles clockwise towards the viewer before using this edge test.
func _inside(at: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	const EPS := 0.000001
	return (b - a).cross(at - a) <= EPS and (c - b).cross(at - b) <= EPS and (a - c).cross(at - c) <= EPS


## Compare the mesh's amber glyphs with the pixel font as seen from each outside direction.
## Sampling both lit and unlit cells catches a mirrored number even when its bounds are identical.
func _check_sign(mesh: ArrayMesh, view: Vector3, label: String, id: String) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var ink := PackedVector2Array()
	var right := Vector3.UP.cross(view)
	for k in range(0, indices.size(), 3):
		var index := indices[k]
		if uv[index].x != Models.LIT_SIGN or normals[index].dot(view) < 0.65:
			continue
		for j in range(k, k + 3):
			var p := points[indices[j]]
			ink.append(Vector2(p.dot(right), p.y))
	if label.is_empty() and ink.is_empty():
		return
	if label.is_empty() or ink.is_empty():
		problems.append("%s: sign presence changed facing %s (expect %s)" % [id, view, label])
		return
	var bounds := Rect2(ink[0], Vector2.ZERO)
	for p in ink:
		bounds = bounds.expand(p)
	var glyph := Models._text_rects(label)
	if label == "N":
		glyph.assign(Traffic.N_GLYPH)
	# Some digits leave a blank outer column. Normalise to the occupied bounds on both sides.
	var cells := glyph[0]
	for rect in glyph:
		cells = cells.merge(rect)
	for x in range(cells.position.x, cells.end.x):
		for y in range(cells.position.y, cells.end.y):
			var expected := false
			for rect in glyph:
				expected = expected or rect.has_point(Vector2i(x, y))
			var u := (x + 0.5 - cells.position.x) / cells.size.x
			var v := (cells.end.y - y - 0.5) / cells.size.y
			var at := bounds.position + Vector2(u, v) * bounds.size
			var pixel := false
			for k in range(0, ink.size(), 3):
				if _inside(at, ink[k], ink[k + 1], ink[k + 2]):
					pixel = true
					break
			if pixel != expected:
				problems.append("%s: %s reads incorrectly facing %s at cell %d,%d" % [id, label, view, x, y])
				return




## 5. the stops (2026-12-22, when `_find_halts` began to skip far pieces by their boxes): every platform
## and every fifth road stop line within reach of a track, found by the plain walk over all of them,
## is a stop on that track.
func _check_halts(trams: Trams, g: LaneGraph, data: Dictionary, digest: PackedStringArray) -> void:
	var found := 0
	var missing := 0
	for plat in data.get("platforms", []):
		var flat: Array = plat["p"]
		var centre := Vector2.ZERO
		for k in range(0, flat.size() - 1, 2):
			centre += Vector2(flat[k], flat[k + 1])
		centre /= flat.size() / 2.0
		for i in trams._pts.size():
			var near := trams._project(i, centre)
			if near.y < 7.5 and trams._len[i] > 20.0:
				found += 1
				var at := clampf(near.x + Trams.LENGTH * 0.5, minf(Trams.LENGTH, trams._len[i] - 1.0), trams._len[i] - 1.0)
				missing += int(not _has_halt(trams, i, at, 20.0, 0.0))
	for e in range(0, g.e_a.size(), 5):
		var stops := g.e_stops[e]
		for k in range(0, stops.size(), 3):
			var p := g.point_at(e, stops[k])
			var d := g.direction(e, stops[k])
			for i in trams._pts.size():
				var near := trams._project(i, p)
				if near.y < Trams.ROAD_REACH and trams._dir(i, near.x).dot(d) > 0.85 and near.x > 1.0 and near.x < trams._len[i] - 0.5:
					found += 1
					missing += int(not _has_halt(trams, i, near.x, 0.1, 1.0))
	if found < 50 or missing > 0:
		problems.append("halts: %d of the %d stops the tracks pass are missing" % [missing, found])
	digest.append("%d stops on their tracks" % found)


func _has_halt(trams: Trams, i: int, at: float, slack: float, kind: float) -> bool:
	for k in range(0, trams._halts[i].size(), 5):
		if trams._halts[i][k + 1] == kind and absf(trams._halts[i][k] - at) < slack:
			return true
	return false


func _check_fleet(trams: Trams, digest: PackedStringArray) -> void:
	var seen := {}
	if trams.trams.size() != Trams.COUNT:
		problems.append("fleet: %d trams" % trams.trams.size())
		return
	if trams.trams[0].kind != Fleet.Kind.SMILE or trams.trams[1].kind != Fleet.Kind.PAIR:
		problems.append("fleet: the first scene's trams are %d, %d (want the newest, the old pair)" % [
				trams.trams[0].kind, trams.trams[1].kind])
	var shown_total := 0
	for i in trams.trams.size():
		var t: Trams.Tram = trams.trams[i]
		trams._pose(t)
		seen[t.kind] = true
		if t.kind != Trams.FLEET[i]:
			problems.append("fleet: tram %d is %d, want %d" % [i, t.kind, Trams.FLEET[i]])
		var look: Array = Fleet.meshes(t.kind)
		if t.n_cars != look.size():
			problems.append("fleet: tram %d has %d cars, its look %d" % [i, t.n_cars, look.size()])
		for k in 3:
			var b := t.cars[k]
			var mi := b.get_child(0) as MeshInstance3D
			if k < t.n_cars:
				if mi.mesh != look[k]:
					problems.append("fleet: tram %d car %d without its mesh" % [i, k])
				for c in b.get_children():
					if c is CollisionShape3D and absf(((c as CollisionShape3D).shape as BoxShape3D).size.z - t.car_len) > 0.01:
						problems.append("fleet: tram %d car %d's box is not %.1f m" % [i, k, t.car_len])
			elif b.visible:
				problems.append("fleet: tram %d shows car %d past its %d" % [i, k, t.n_cars])
			shown_total += int(b.visible)
		if t.tail.get_parent() != t.cars[t.n_cars - 1]:
			problems.append("fleet: tram %d's tail glow not on its last car" % i)
	if seen.size() != Fleet.Kind.size():
		problems.append("fleet: only %d of %d kinds run" % [seen.size(), Fleet.Kind.size()])
	var names := PackedStringArray()
	for i in trams.trams.size():
		names.append(Fleet.label(trams.trams[i].kind))
	digest.append("8 trams: %s; %d car meshes shown (all modern: %d)" % [", ".join(names), shown_total, 3 * Trams.COUNT])


func _check_vintage(trams: Trams, digest: PackedStringArray) -> void:
	var t: Trams.Tram = trams.trams[1]
	var own: Array = Fleet.meshes(t.kind)
	trams.set_vintage(t, true, OldTram.vintage_meshes(), OldTram.CRUISE)
	trams._pose(t)
	if t.n_cars != 2 or absf(t.car_len - Trams.CAR) > 0.01 or t.cars[2].visible:
		problems.append("vintage on a pair: %d cars of %.1f m" % [t.n_cars, t.car_len])
	trams.set_vintage(t, false)
	trams._pose(t)
	var back := 0
	for k in 2:
		back += int((t.cars[k].get_child(0) as MeshInstance3D).mesh == own[k])
	if back != 2 or absf(t.car_len - Fleet.PAIR_CAR) > 0.01 or t.tail.get_parent() != t.cars[1] or t.cars[2].visible:
		problems.append("vintage off: the pair's look not back (%d meshes, %.1f m)" % [back, t.car_len])
	digest.append("vintage swap on a pair and back")


func _check_running(trams: Trams, digest: PackedStringArray) -> void:
	var start: Array[Vector2] = []
	for t in trams.trams:
		start.append(trams.body_point(t, 0.0))
	for f in 3600:
		trams._process(1.0 / 60.0)
	var moved := 0
	for i in trams.trams.size():
		var t: Trams.Tram = trams.trams[i]
		if trams.body_point(t, 0.0).distance_to(start[i]) > 20.0:
			moved += 1
		var len := Trams.length_of(t)
		var want := t.n_cars * t.car_len + (t.n_cars - 1) * t.joint
		if absf(len - want) > 0.01:
			problems.append("running: tram %d's length %.1f, want %.1f" % [i, len, want])
	if moved < Trams.COUNT - 2:
		problems.append("running: only %d of %d trams moved 20 m in a minute" % [moved, Trams.COUNT])
	digest.append("%d of %d moved in a minute" % [moved, Trams.COUNT])


## A body that leaves the posing range disappears and comes back at its new simulated position.
func _check_visibility(trams: Trams) -> void:
	var t := trams.trams[0]
	var body := t.cars[0]
	trams.player_on_road = true
	trams.player_pos = t.pos
	trams._process(1.0 / 60.0)
	var there := body.global_position
	if not body.is_visible_in_tree() or body.collision_layer == 0:
		problems.append("CH-01e tram body was hidden or inactive while in posing range")
	trams.player_pos = t.pos + Vector3(800.0, 0.0, 800.0)
	var stayed_hidden := true
	for k in 60 * 30:
		trams._process(1.0 / 60.0)
		stayed_hidden = stayed_hidden and not body.is_visible_in_tree() and body.collision_layer == 0
	if not stayed_hidden:
		problems.append("CH-01e an unposed tram body kept its visibility or collider")
	trams.player_pos = t.pos
	trams._process(1.0 / 60.0)
	if not body.is_visible_in_tree() or body.collision_layer == 0 or body.global_position.distance_to(there) < 1.0 \
			or body.global_position.distance_to(t.pos) > t.car_len:
		problems.append("CH-01e tram body did not reappear at the simulated tram")
