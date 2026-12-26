extends SceneTree
## Long-haul lorries (scripts/lorries.gd, lorry_model.gd, F 2026-12-23): headless, from the committed
## map (map/centrum.json); seeded:
##   1. the lorry is the BUS family's fourth shape in one surface (no draw call of its own), never a
##      random bus, and the shader's counts agree with fleet_looks.gd's liveries;
##   2. every haulier has a name (Polish and English) that fits its plate and is no real brand;
##   3. the lorry roads: main roads and slip roads only, none where the city bans lorries (its 5 t and 10 t
##      zones, single signs), and from each a lorry can go on for RUN m by turns it can make, never into
##      a banned street at the end;
##   4. real traffic round Rondo Radosława and on Wisłostrada, with many lorries wanted: they come, never
##      more than `most`, stay on their roads, fold in bends (never past FOLD) without a jump in sight,
##      and neither the tractor nor the trailer stays inside another car (a short brush is town traffic's own);
##   5. near the player a lorry's body is two boxes where its tractor and trailer are, the next car's one;
##      buses.gd never gets a lorry for a bus; with `most` 0 there are none.
## Prints "check_lorries: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_lorries.gd [-- --verbose]

const Traffic := preload("res://scripts/traffic.gd")
const Lorries := preload("res://scripts/lorries.gd")
const LorryModel := preload("res://scripts/lorry_model.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")
const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Fakes := preload("res://tools/fakes.gd")
const Tiers := preload("res://scripts/tiers.gd")

const PLACES := [Vector2(-2790.0, -2260.0), Vector2(982.0, 84.0)]
const SECONDS := 45
const STEP := 1.0 / 30.0
## Town cars cut the corners of a big junction into each other (about 3 pairs a round for over BRUSH s),
## and now and then into a lorry waiting at the line: 1 round in 15, 3.4 s at most (68 seeded rounds,
## 2026-12-25). Cars that don't see a lorry at a junction stay in it for 9 to 23 s. So a drive may have
## BRUSHES pairs over BRUSH s, and none over INSIDE s.
const BRUSH := 1.0
const BRUSHES := 2
const INSIDE := 5.0

var problems: Array[String] = []
var verbose := false


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	Models.rich_road = false
	var digest := PackedStringArray()
	_check_mesh()
	_check_names()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map, data)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 90.0
	root.add_child(cam)
	var traffic := Traffic.new()
	root.add_child(traffic)
	traffic.set_process(false)
	traffic.set_physics_process(false)
	await traffic.setup(g, map, cam, data)
	_check_roads(traffic.lorries, digest)
	_check_works(g, digest)
	traffic.lorries.eager = 8.0
	var folded := 0.0
	var seen := {}
	for at: Vector2 in PLACES:
		folded = maxf(folded, _drive_round(traffic, cam, at, seen))
	if seen.size() < 4:
		problems.append("only %d lorries came in %d s" % [seen.size(), SECONDS * PLACES.size()])
	if folded < 0.25:
		problems.append("no lorry folded in a bend (most %.2f rad)" % folded)
	digest.append("%d lorries, folding up to %.2f rad" % [seen.size(), folded])
	_check_bodies(traffic)
	_check_waiting(traffic.lorries)
	traffic.lorries.most = 0
	traffic.refill()
	for f in 60:
		traffic._process(STEP)
	if traffic.lorries.out != 0:
		problems.append("%d lorries out with none wanted" % traffic.lorries.out)
	for c in root.get_children():
		c.queue_free()
	await process_frame
	if problems.is_empty():
		print("check_lorries: OK (%s)" % " · ".join(digest))
		quit(0)
		return
	print("check_lorries: %d problems" % problems.size())
	for p in problems:
		print("  ", p)
	quit(1)


## Who waits long at a crossing: a lorry and a town car for each other, never one of them for a racer or
## a crazy driver (the three stood 67 s in one of Kebabulo's races).
func _check_waiting(l: Lorries) -> void:
	var lorry := Traffic.Driver.new()
	var car := Traffic.Driver.new()
	lorry.lorry = true
	lorry.cross_traffic = car.get_instance_id()
	car.cross_traffic = lorry.get_instance_id()
	if not l.between(lorry) or not l.between(car):
		problems.append("a lorry and a town car do not wait for each other")
	car.race_accel = 5.0
	car.crazy = 1
	if l.between(lorry):
		problems.append("a lorry waits its long wait for a crazy driver, who gives way to nobody")


func _check_mesh() -> void:
	for rich: bool in [false, true]:
		var mesh := Models.bus_mesh(rich)
		if mesh.get_surface_count() != 1:
			problems.append("the bus family has %d surfaces" % mesh.get_surface_count())
	var shapes: Array = Models.TRAFFIC[Traffic.Kind.BUS]
	if shapes.size() != 4 or shapes[Models.BUS_LORRY]["name"] != "lorry" or shapes[Models.BUS_LORRY]["share"] != 0.0:
		problems.append("the lorry is not the BUS family's reserved fourth shape")
	if absf(shapes[Models.BUS_LORRY]["size"].z - Lorries.LENGTH) > 0.01 or LorryModel.FRONT != Lorries.FRONT or LorryModel.REAR != Lorries.REAR:
		problems.append("the lorry's model, its size and lorries.gd disagree about its length")
	var liveries := FleetLooks.LIVERIES.size() - 1 + FleetLooks.LORRY_LIVERIES.size()
	var actor := FileAccess.get_file_as_string("res://shaders/actor.gdshader")
	var part := FileAccess.get_file_as_string("res://shaders/lorry.gdshaderinc")
	for want: Array in [[actor, "courier_accent[%d]" % liveries], [actor, "courier_ink[%d]" % liveries],
			[actor, "NAME_ROWS = %d.0" % liveries], [actor, "lorry_cabs[%d]" % FleetLooks.LORRY_CABS.size()],
			[part, "LORRY_LIVERY = %d;" % FleetLooks.LIVERIES.size()], [part, "/ %d.0 - 0.5" % int(Lorries.FOLD_STEPS)],
			[part, "LORRY_REAR = %.1f" % Lorries.REAR]]:
		if not String(want[0]).contains(want[1]):
			problems.append("the shaders do not have \"%s\"" % want[1])


func _check_names() -> void:
	var rows: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/chains.json"))["hauliers"]
	var deny: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/brand_denylist.json"))
	var shares := 0
	for i in FleetLooks.LORRY_LIVERIES.size():
		var row: Dictionary = FleetLooks.LORRY_LIVERIES[i]
		shares += row["share"]
		var text := FleetLooks.courier_name(FleetLooks.LIVERIES.size() + i)
		if text.is_empty() or String(rows.get(row["id"], {}).get("en", "")).is_empty():
			problems.append("haulier %s has no name in Polish and English" % row["id"])
		if PixelFont.width(text) > FleetLooks.NAME_COLS:
			problems.append("%s is wider than its plate" % text)
		if text.to_lower() in deny["names"] or text.to_lower() in deny["rejected"]:
			problems.append("%s is a real brand" % text)
	if shares != 100:
		problems.append("the hauliers' shares make %d, not 100" % shares)


func _check_roads(l: Lorries, digest: PackedStringArray) -> void:
	var g := l.graph
	var metres := 0.0
	for e in g.e_a.size():
		if l.roads[e] == 0:
			continue
		metres += g.e_len[e]
		if g.e_class[e] != 0 and g.e_through[e] != 2 or g.e_name[e] in l.keep_off:
			problems.append("%s (edge %d) is a lorry road" % [g.e_name[e], e])
		if g.e_name[e] not in l.border:
			for s: float in [0.1, 0.3, 0.5, 0.7, 0.9]:
				for zone in l.zones:
					if Geometry2D.is_point_in_polygon(g.point_at(e, g.e_len[e] * s, 0.0), zone):
						problems.append("%s (edge %d) is a lorry road in a zone closed to lorries" % [g.e_name[e], e])
		var onward := false
		for f in g.node_out[g.e_b[e]]:
			onward = onward or f != g.e_reverse[e]
			if l.closed[f] != 0 and l.liking(e, f) > 0.0:
				problems.append("a lorry on %s may turn into %s, closed to it" % [g.e_name[e], g.e_name[f]])
		if onward and not Array(g.node_out[g.e_b[e]]).any(func(f: int) -> bool: return f != g.e_reverse[e] and l.liking(e, f) > Lorries.UNFIT):
			problems.append("a lorry on %s (edge %d) has no way on that it fits" % [g.e_name[e], e])
		# Walk on: the way with the longest run each time.
		var gone := 0.0
		var at := e
		while gone < Lorries.RUN and at >= 0:
			gone += g.e_len[at]
			var best := -1
			for f in g.node_out[g.e_b[at]]:
				if l.run[f] > 0.0 and l.can_turn(at, f) and (best < 0 or l.run[f] > l.run[best]):
					best = f
			at = best
		if gone < Lorries.RUN and l.run[e] == INF:
			problems.append("a lorry on edge %d (%s) is stuck after %.0f m" % [e, g.e_name[e], gone])
	for street: String in ["Aleje Jerozolimskie", "Aleja „Solidarności”", "Aleja Jana Pawła II"]:
		if not _banned_in_centre(l, street):
			problems.append("%s is open to lorries in the centre" % street)
	if metres < 25000.0:
		problems.append("only %.0f km of lorry roads" % (metres / 1000.0))
	digest.append("%.0f km of roads" % (metres / 1000.0))
	# The Blocks level draws no lorry (its buses are cubes of the first three shapes), so none may come.
	var road := l.roads.find(2)
	var middle := (l.graph.e_s0[road] + l.graph.e_s1[road]) * 0.5
	Tiers.blocks = true
	for i in 500:
		if l.wants(road, middle):
			problems.append("a lorry comes at the Blocks level, where none is drawn")
			break
	Tiers.blocks = false


## The same with every road shut at the map's edge, as the game's roadworks leave it.
func _check_works(g: LaneGraph, digest: PackedStringArray) -> void:
	var before := g.e_shut.duplicate()
	for e in g.e_a.size():
		if g.node_out[g.e_b[e]].size() == int(g.e_reverse[e] >= 0):
			g.e_shut[e] = 0.0
	var l := Lorries.new()
	l.setup(g)
	digest.append("with the roadworks at the edge")
	_check_roads(l, digest)
	g.e_shut = before


## Whether a street the city closes to lorries in the centre is closed here (a zone file read wrong, or not
## in the map's metres, would open it): every edge of it between Towarowa and the river.
func _banned_in_centre(l: Lorries, street: String) -> bool:
	var g := l.graph
	var seen := 0
	for e in g.e_a.size():
		var at := g.point_at(e, g.e_len[e] * 0.5, 0.0)
		if g.e_name[e] == street and at.x > -2300.0 and at.x < 300.0 and at.y > -1700.0:
			seen += 1
			if l.closed[e] == 0:
				return false
	return seen > 0


## Traffic for SECONDS with the view at `at`; the furthest a lorry in sight folded (rad).
func _drive_round(traffic: Traffic, cam: Camera3D, at: Vector2, seen: Dictionary) -> float:
	var focus := Vector3(at.x, 0.0, at.y)
	cam.look_at_from_position(focus + Vector3(0.0, 80.0, 60.0), focus, Vector3.UP)
	traffic.player_on_road = false
	traffic.refill()
	var g := traffic.graph
	var folded := 0.0
	var before := {}
	var inside := {}
	for f in roundi(SECONDS / STEP):
		traffic._process(STEP)
		var n := 0
		for d in traffic.drivers():
			if not d.lorry:
				continue
			n += 1
			seen[d.generation] = true
			if traffic.lorries.roads[d.edge] == 0 or (d.in_conn and traffic.lorries.roads[d.next_edge] == 0):
				problems.append("a lorry left its roads for %s" % g.e_name[d.edge])
			var fold := absf(angle_difference(d.cab_yaw, d.trail_yaw))
			if fold > Lorries.FOLD + 0.01:
				problems.append("a lorry folded %.2f rad" % fold)
			if d.visible:
				folded = maxf(folded, fold)
				if before.has(d.generation) and d.hitch.distance_to(before[d.generation]) > d.v * STEP + 0.6:
					problems.append("a lorry jumped %.1f m in sight on %s" % [d.hitch.distance_to(before[d.generation]), g.e_name[d.edge]])
				_look_inside(traffic, d, inside)
			before[d.generation] = d.hitch
		if n != traffic.lorries.out or n > traffic.lorries.most:
			problems.append("%d lorries out, counted %d, at most %d" % [n, traffic.lorries.out, traffic.lorries.most])
		for bus in traffic.buses():
			if bus.lorry:
				problems.append("a lorry among the buses")
		if problems.size() > 12:
			break
	var brushes := PackedStringArray()
	for pair: String in inside:
		var time: float = inside[pair] * STEP
		if time > INSIDE:
			problems.append("%s for %.1f s" % [pair, time])
		elif time > BRUSH:
			brushes.append("%s for %.1f s" % [pair, time])
	if brushes.size() > BRUSHES:
		problems.append("%d cars brushed a lorry: %s" % [brushes.size(), ", ".join(brushes)])
	return folded


func _look_inside(traffic: Traffic, d: Traffic.Driver, inside: Dictionary) -> void:
	var g := traffic.graph
	var parts := Lorries.boxes(d)
	var trailer: Transform3D = parts[0]
	var cab: Transform3D = trailer * (parts[2] as Transform3D)
	for q in traffic.drivers():
		# The map here is flat: a car on a deck over this road is not in its way.
		if q == d or q.ghost or g.e_dk[q.edge] != g.e_dk[d.edge] or g.e_bridge[q.edge] != g.e_bridge[d.edge] or g.e_tn[q.edge] != g.e_tn[d.edge]:
			continue
		for box: Array in [[trailer, parts[1]], [cab, parts[3]]]:
			var pose: Transform3D = box[0]
			var size: Vector3 = box[1]
			var rel := Vector2(q.pos.x - pose.origin.x, q.pos.z - pose.origin.z)
			if rel.length() < 18.0 and Traffic._sat(Vector2(pose.basis.z.x, pose.basis.z.z), size.z, size.x,
					Vector2(-sin(q.yaw), -cos(q.yaw)), q.length, q.size.x, rel, 0.2):
				var pair := "car %d (kind %d) in lorry %d on %s" % [q.generation, q.kind, d.generation, g.e_name[d.edge]]
				inside[pair] = int(inside.get(pair, 0)) + 1
				break


func _check_bodies(traffic: Traffic) -> void:
	var lorry: Traffic.Driver
	for d in traffic.drivers():
		if d.lorry:
			lorry = d
	if lorry == null:
		problems.append("no lorry to stand by")
		return
	traffic.player_on_road = true
	traffic.player_pos = lorry.pos + Vector3(4.0, 0.0, 0.0)
	traffic._bodies_step(STEP)
	var k := traffic._body_driver.find(lorry)
	if k < 0:
		problems.append("the lorry beside the player has no body")
		return
	var body := traffic._bodies[k]
	var trailer: CollisionShape3D = body.get_child(0)
	var cab: CollisionShape3D = body.get_child(1)
	var nose := lorry.hitch - Vector2(sin(lorry.cab_yaw), cos(lorry.cab_yaw)) * Lorries.FRONT
	var tail := lorry.hitch + Vector2(sin(lorry.trail_yaw), cos(lorry.trail_yaw)) * Lorries.REAR
	var cab_nose := cab.global_transform * Vector3(0.0, 0.0, -(cab.shape as BoxShape3D).size.z * 0.5)
	var trailer_tail := trailer.global_transform * Vector3(0.0, 0.0, (trailer.shape as BoxShape3D).size.z * 0.5)
	if cab.disabled or Vector2(cab_nose.x, cab_nose.z).distance_to(nose) > 0.05 or Vector2(trailer_tail.x, trailer_tail.z).distance_to(tail) > 0.05:
		problems.append("the lorry's boxes are not where it is drawn")
	for i in Traffic.BODIES:
		var other: Traffic.Driver = traffic._body_driver[i]
		if other != null and not other.lorry and not (traffic._bodies[i].get_child(1) as CollisionShape3D).disabled:
			problems.append("a car has a lorry's cab for a body")
	traffic.player_on_road = false
