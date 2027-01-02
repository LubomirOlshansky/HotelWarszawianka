extends SceneTree
## Loop 3b (docs/DEMO.md 4.5): can traffic and the player drive every lane without hitting
## anything? The city is every sector (loop 3c) built by the real map builder (or the prebuilt
## sector scenes with --prebuilt), the lanes are the real lane graph's.
##
##  1. Every lane of every lane-graph edge (between the junctions' trims, where cars drive
##     the lane itself; a metre short of a dead end), every STEP metres at the lane's own height
##     (lane_graph.gd `height`: its deck, its tunnel or the terrain): a car box (2.0 x 1.6 x 4.4 m)
##     and, on the roads buses drive (BUS_CLASS), a bus box
##     (2.6 x 3.2 x 12 m), placed like the vehicle (its axles half its length apart on the lane,
##     the body along the line between them; cut to the lane at an edge's ends, so a box doesn't
##     reach across the junction) and lifted LIFT off the road, are tested for
##     overlap with the static colliders (walls, parapets, guard rails, piers, retaining walls,
##     tunnel walls and portals, landmarks, barriers, solid props). Stepped overlap tests, not
##     cast_motion (it misses thin walls of the city's one big concave shape: BACKLOG "From
##     loop 10a"). The map's invisible edge walls are left out (traffic slides out under the
##     rim there: the last RIM metres), and the stretches behind the edge roadworks' barriers
##     (lane_graph.gd `e_shut` / `e_open`: no car drives there).
##  2. The player's car on autopilot (as main.gd's: carried along the route, its height from
##     map.drive_height every frame like car.gd's, from the height it had) over ROUTES fixed
##     routes across the bridges and tunnels (both ways over each deck group and tunnel: its
##     longest edge each way, ~150 m on either side by the straightest way) at 24 m/s: every
##     frame whose height jumps
##     more than JUMP from the frame before, or (G6) on a deck's lane more than UNDER under it.
##  3. G6: the car driven onto every ramp's foot across the deck's whole width, straight and
##     turned ENTRY_TURN either way: a frame more than UNDER under the slab (it drove under it).
##
## Prints each finding (with its --at=) and `check_drive: OK` when there is none, else the
## counts and exit 1. ~20 s (6 of it building the city).
##   godot --headless --path game --script res://tools/check_drive.gd [-- --prebuilt --verbose --dump=FILE --debug=X,Z --no-allow --routes=N]
## --verbose lists the routes, --dump writes every collision's contact points (an absolute path),
## --debug prints the autopilot's frames near a point. Loop 3e: --no-allow ignores
## tools/check_drive_allow.json (every finding counts: the before/after of a class), --routes=N
## drives N routes instead of ROUTES. --platforms and --tram-beds use the survey without baking the city.

const ChunkedForCheck := preload("res://scripts/chunked_surface.gd")
const TramLook := preload("res://scripts/tram_look.gd")
const Trams := preload("res://scripts/trams.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")

const CAR := Vector3(2.0, 1.6, 4.4)
const BUS := Vector3(2.6, 3.2, 12.0)
const LIFT := 0.3          # the boxes' bottom over the lane's height
const STEP := 4.0          # metres between the sweep's samples
const RIM := 14.0          # samples this close to the map's edge are left out (the edge walls,
                           # 5 m in, and half a bus)
## Loop 3e: every structure both ways (the demo map's 55 deck groups and 10 tunnels: 98 routes,
## ~2 s); 20 before, which the tunnels alone filled. Map north: 61 deck groups and the SPOTS.
const ROUTES := 150
## Map north (2026-10-31): routes through every lane edge that passes within SPOT_REACH of these
## places too (both ways where the road has both), driven first: Rondo Radosława's ring and its
## approaches (Jana Pawła II from the old map's edge and up to its viaduct, Okopowa, Słomińskiego,
## Andersa's start), [x, z, what].
const SPOTS := [
	[-2833.0, -2238.0, "Rondo Radosława, the ring's north side"], [-2778.0, -2292.0, "Rondo Radosława, the ring's east side"],
	[-2833.0, -2346.0, "Rondo Radosława, the ring's south side"], [-2885.0, -2292.0, "Rondo Radosława, the ring's west side"],
	[-2768.0, -2180.0, "Jana Pawła II south of the ring"], [-2770.0, -2080.0, "Jana Pawła II at the old north edge"],
	[-2905.0, -2560.0, "Jana Pawła II north of the ring"], [-2900.0, -2180.0, "Okopowa"],
	[-2650.0, -2380.0, "Słomińskiego by Arkadia"], [-1880.0, -2560.0, "Andersa's start"],
	# Rondo Dmowskiego (2026-11-02, landmarks.gd RONDO_*): its ring past the dressed island and the
	# blue tubes over the underpass stairs, and Marszałkowska by the south-east stairs (PT-4).
	[-848.2, 428.1, "Rondo Dmowskiego, the ring's north side"], [-803.4, 449.4, "Rondo Dmowskiego, the ring's east side"],
	[-824.5, 494.0, "Rondo Dmowskiego, the ring's south side"], [-869.4, 472.7, "Rondo Dmowskiego, the ring's west side"],
	[-798.0, 500.0, "Marszałkowska by the south-east stairs (PT-4)"],
]
const SPOT_REACH := 8.0
const ROUTE_REACH := 150.0 # each route runs this far on either side of its structure
const FRAME := 0.4         # metres per frame on the autopilot (24 m/s at 60 fps)
const JUMP := 0.3          # a height jump over this between two frames is a finding
## G6 (F, 2026-11-01: "when I was entering the bridge I went down under it"): a car that never
## climbs onto a deck has no jump, it drives on under it. A frame on a deck's lane whose own
## height (lane_graph.gd `height`) is this far over the car's is a finding too ("under").
const UNDER := 1.0
const DEAD_END := 1.0      # a vehicle stops this short of a dead end's end
## The bus is swept on the roads buses drive (lane_graph.gd classes 0 and 1: main roads,
## links, tertiary): they spawn on main roads only and turn into a residential or living
## street with a 5 % weight (traffic.gd _choose_next), where a rigid 12 m box at OpenStreetMap's
## square corners says little; the car is swept everywhere.
const BUS_CLASS := 1

var map: Node3D
var graph: LaneGraph
var space: PhysicsDirectSpaceState3D
var prebuilt := false
var verbose := false
var _frames := 0
var _t0 := 0
var _query_car: PhysicsShapeQueryParameters3D
var _query_bus: PhysicsShapeQueryParameters3D
## --dump=FILE: every collision's contact points (kind edge lane s x z cx cy cz), for an overlay.
var dump_path := ""
## --debug=X,Z: print every autopilot frame within 6 m of that point (terrain, decks, height).
var debug_at := Vector2.INF
var _dump: PackedStringArray = []
## Loop 3d-1: tools/check_drive_allow.json, the places a finding is allowed (each with its reason:
## structures loop 3e builds, docs/DEMO.md 4.6): [kind ("lane", "jump" or "under"), centre, radius].
var _allow: Array = []
var allowed := 0
## Loop 3e: --no-allow (count every finding) and --routes=N (more routes than ROUTES).
var no_allow := false
## --who: print the colliders each lane hit meets (parent/name), to see which piece a bus brushes.
var who := false
var routes_max := ROUTES


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	verbose = "--verbose" in args
	if "--platforms" in args or "--tram-beds" in args:
		var bad := 0
		if "--tram-beds" in args:
			bad += _check_city_tram_beds(true)
		if "--platforms" in args:
			var whole: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
			var builder := MapBuilder.new()
			builder._setup(whole, ShaderMaterial.new(), ShaderMaterial.new())
			builder._index_decks()
			bad += _check_platforms(builder)
			builder.free()
		quit(0 if bad == 0 else 1)
		return
	for a in OS.get_cmdline_user_args():
		if a == "--prebuilt":
			prebuilt = true
		elif a == "--verbose":
			verbose = true
		elif a.begins_with("--dump="):
			dump_path = a.trim_prefix("--dump=")
		elif a == "--no-allow":
			no_allow = true
		elif a == "--who":
			who = true
		elif a.begins_with("--routes="):
			routes_max = int(a.trim_prefix("--routes="))
		elif a.begins_with("--debug="):
			var xz := a.trim_prefix("--debug=").split(",")
			debug_at = Vector2(float(xz[0]), float(xz[1]))
	_t0 = Time.get_ticks_msec()
	var allow_path := ProjectSettings.globalize_path("res://").path_join("../tools/check_drive_allow.json")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(allow_path)) if FileAccess.file_exists(allow_path) else null
	if parsed is Dictionary and not no_allow:
		for a: Dictionary in parsed.get("allow", []):
			_allow.append([String(a["kind"]), Vector2(a["at"][0], a["at"][1]), float(a["r"])])
	# Loop 3c: the streamed city, every sector: the prebuilt sector scenes (--prebuilt) or the
	# sectors built from their files (the runtime path).
	map = SectorStreamer.open_whole(root, prebuilt)
	graph = LaneGraph.new(map.data["graph"], map)
	_query_car = _query(CAR)
	_query_bus = _query(BUS)
	print("check_drive: %s in %d ms" % ["the prebuilt sectors loaded" if prebuilt else "the sectors built", Time.get_ticks_msec() - _t0])


## Load the surveyed ground and test the tram geometry without building the city.
func _check_city_tram_beds(budget := false) -> int:
	var builder := MapBuilder.new()
	var whole: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	builder._setup(whole, ShaderMaterial.new(), ShaderMaterial.new())
	builder._prepare_tram_looks(whole, TramLook.MEASURE_BATCH)
	builder._index_decks()
	builder._index_raised()
	var bad := _check_tram_beds(builder, budget) + _check_track_trees(builder)
	builder.free()
	return bad


## Sweep the car along and across each listed bed, including the two ramp feet, flush
## gaps and the outer kerb. Cast a vertical segment against the triangles the builder emits.
func _check_tram_beds(builder: MapBuilder, budget: bool) -> int:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bias := builder._drape_bias
	builder._drape_bias = 0.46
	builder._build_trams(st)
	builder._drape_bias = bias
	var arrays := st.commit_to_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var tops := {}
	for i in range(0, vertices.size() - 2, 3):
		if uv[i].y not in [TramLook.L_SLABS, MapBuilder.L_BALLAST, MapBuilder.L_GRAVEL, MapBuilder.L_GREEN, MapBuilder.L_ISLAND]:
			continue
		var a := Vector2(vertices[i].x, vertices[i].z)
		var b := Vector2(vertices[i + 1].x, vertices[i + 1].z)
		var c := Vector2(vertices[i + 2].x, vertices[i + 2].z)
		var box := Rect2(a, Vector2.ZERO).expand(b).expand(c)
		for z in range(floori(box.position.y / MapBuilder.RAISE_CELL), floori(box.end.y / MapBuilder.RAISE_CELL) + 1):
			for x in range(floori(box.position.x / MapBuilder.RAISE_CELL), floori(box.end.x / MapBuilder.RAISE_CELL) + 1):
				var cell := Vector2i(x, z)
				if not tops.has(cell):
					tops[cell] = PackedInt32Array()
				tops[cell].append(i)
	var seen := {}
	var bad := _check_tram_coverage(builder, tops, vertices)
	var peak := Vector3.ZERO
	var samples := 0
	for runs: Array in builder._tram_runs.values():
		for run: TramLook.Run in runs:
			if run.kind == TramLook.Kind.OLD:
				continue
			var along := PackedVector2Array()
			for i in run.line.size() - 1:
				var a := run.line[i]
				var b := run.line[i + 1]
				var n := maxi(1, ceili(a.distance_to(b) / 0.25))
				for k in n:
					along.append(a.lerp(b, float(k) / n))
				if not run.bed:
					continue
				var inside := run.inside[i].lerp(run.inside[i + 1], 0.5)
				var outside := run.outside[i].lerp(run.outside[i + 1], 0.5)
				var dir := inside.direction_to(outside)
				var from := inside - dir
				var to := outside + dir
				var across := PackedVector2Array()
				for k in 36:
					across.append(from.lerp(to, k / 35.0))
				var result := _tram_drive(builder, across, tops, vertices, TramLook.bed_height(run.kind))
				bad += int(result.x > 0.12 or result.y > 0.02 or result.z == 0.0 or result.w > 0.003)
				peak = peak.max(Vector3(result.x, result.y, result.w))
				samples += across.size()
			if along.is_empty():
				continue
			var entry := along[0] - run.line[0].direction_to(run.line[1]) * 0.15
			var exit := run.line[-1] + run.line[-2].direction_to(run.line[-1]) * 0.15
			along.insert(0, entry)
			along.append(exit)
			var result := _tram_drive(builder, along, tops, vertices, TramLook.bed_height(run.kind))
			bad += int(result.x > 0.12 or result.y > 0.02 or result.z == 0.0 or result.w > 0.003)
			peak = peak.max(Vector3(result.x, result.y, result.w))
			samples += along.size()
			if run.bed:
				for stretch: Dictionary in builder._tram_bed_table["stretches"]:
					if Geometry2D.is_point_in_polygon(along[along.size() / 2], stretch["ring"]):
						seen[stretch["name"]] = true
	for stretch: Dictionary in builder._tram_bed_table["stretches"]:
		if not seen.has(stretch["name"]):
			print("check_drive: no raised tram bed found on ", stretch["name"])
			bad += 1
	print("check_drive: tram beds %s • %d stretches, %d samples • max step %.3f m, mesh error %.3f m, edge excess %.3f m, %d failed passes" %
			["OK" if bad == 0 else "FAIL", seen.size(), samples, peak.x, peak.y, peak.z, bad])
	bad += _check_tram_pose(builder, tops, vertices)
	builder._index_platforms()
	var mesh_sets := _tram_mesh_sets(builder)
	bad += _check_tram_switch(builder, mesh_sets)
	if budget:
		_tram_sector_budget(builder, mesh_sets)
	return bad


func _tram_drive(builder: MapBuilder, line: PackedVector2Array, tops: Dictionary,
		vertices: PackedVector3Array, bed_height: float) -> Vector4:
	var peak := Vector4.ZERO
	for reverse: bool in [false, true]:
		var y := NAN
		var previous := Vector2.INF
		for i in line.size():
			var p := line[line.size() - 1 - i if reverse else i]
			var g := builder.terrain_height(p.x, p.y)
			var next := builder.drive_height(p.x, p.y, g if is_nan(y) else y)
			if not is_nan(y):
				var step := absf(next - y)
				if verbose and step > maxf(0.12, peak.x):
					print("check_drive: tram step %.3f m, %s to %s, height %.3f to %.3f, grade %.3f to %.3f, old raise %.3f to %.3f" %
							[step, previous, p, y, next, builder.terrain_height(previous.x, previous.y), g,
							builder.raise_at(previous.x, previous.y, false), builder.raise_at(p.x, p.y, false)])
				peak.x = maxf(peak.x, step)
			y = next
			previous = p
			var legacy := builder.raise_at(p.x, p.y, false)
			var drawn := _drawn_tram_top(p, g, tops, vertices)
			if drawn > -INF:
				peak.z += 1.0
				# Where an existing raised island carries the car, compare the bed
				# under it with its own mesh. The island's height has its own check.
				var driven := builder._tram_ground(p.x, p.y, g) if legacy > 0.0 and y <= g + legacy else y
				var error := absf(driven - drawn)
				if verbose and error > maxf(peak.y, 0.02):
					print("check_drive: tram mesh under --at=%.2f,%.2f driven %.3f drawn %.3f ground %.3f" % [p.x, p.y, driven, drawn, g])
				peak.y = maxf(peak.y, error)
				var excess := driven - g - MapBuilder.Y_ROAD - TramLook.PAVING_LIFT - bed_height
				if excess > 0.0:
					var dip := _tram_terrain_dip(builder, p, g, tops, vertices)
					peak.w = maxf(peak.w, excess - dip)
	return peak


## Interpolate the terrain alone across each covering face to measure its chord's
## height above a dip, independently of the bed and its lift.
func _tram_terrain_dip(builder: MapBuilder, p: Vector2, grade: float, tops: Dictionary,
		vertices: PackedVector3Array) -> float:
	var cell := Vector2i(floori(p.x / MapBuilder.RAISE_CELL), floori(p.y / MapBuilder.RAISE_CELL))
	var dip := 0.0
	for k: int in tops.get(cell, PackedInt32Array()):
		var a := Vector2(vertices[k].x, vertices[k].z)
		var b := Vector2(vertices[k + 1].x, vertices[k + 1].z)
		var c := Vector2(vertices[k + 2].x, vertices[k + 2].z)
		var chord := MapBuilder._tri_height(p, a, b, c, builder.terrain_height(a.x, a.y),
				builder.terrain_height(b.x, b.y), builder.terrain_height(c.x, c.y))
		if not is_nan(chord):
			dip = maxf(dip, chord - grade)
	return dip


## Probe the full gap between closely paired tracks, including paved flush runs.
func _check_tram_coverage(builder: MapBuilder, tops: Dictionary, vertices: PackedVector3Array) -> int:
	var runs: Array[TramLook.Run] = []
	for pieces: Array in builder._tram_runs.values():
		for run: TramLook.Run in pieces:
			if run.kind != TramLook.Kind.OLD:
				runs.append(run)
	var samples := Vector2i.ZERO
	var holes := 0
	for run in runs:
		for i in run.line.size() - 1:
			var a := run.line[i]
			var b := run.line[i + 1]
			var dir := a.direction_to(b)
			var count := maxi(1, ceili(a.distance_to(b) / 0.5))
			for n in count:
				var p := a.lerp(b, (n + 0.5) / count)
				var end := p + dir.orthogonal() * 4.2
				var paired := Vector2.INF
				for other in runs:
					for j in other.line.size() - 1:
						var c := other.line[j]
						var d := other.line[j + 1]
						if dir.dot(c.direction_to(d)) > -0.85:
							continue
						var hit: Variant = Geometry2D.segment_intersects_segment(p, end, c, d)
						if hit != null and p.distance_to(hit) < p.distance_to(paired):
							paired = hit
				if not paired.is_finite():
					continue
				var width := maxi(1, ceili(p.distance_to(paired) / 0.1))
				for k in width + 1:
					var q := p.lerp(paired, float(k) / width)
					samples[int(not run.bed)] += 1
					if _drawn_tram_top(q, builder.terrain_height(q.x, q.y), tops, vertices) == -INF:
						if verbose and holes < 12:
							print("check_drive: bare road between tram tracks at ", q)
						holes += 1
	print("check_drive: paired tram beds • %d raised, %d flush samples, %d uncovered" % [samples.x, samples.y, holes])
	return int(holes > 0 or mini(samples.x, samples.y) == 0)


## No tree grows between the rails: every trunk of the scan within a tram's half width (1.3 m)
## of a street track is left out.
func _check_track_trees(builder: MapBuilder) -> int:
	var lines: Array[PackedVector2Array] = []
	var boxes: Array[Rect2] = []
	for t: Dictionary in builder.data["trams"]:
		if int(t.get("dk", -1)) < 0:
			lines.append(builder._pts(t["p"]))
			boxes.append(builder._poly_box(lines[-1]).grow(1.3))
	var trees: Array = builder.data["trees3d"]
	var standing := 0
	for i in range(0, trees.size() - 5, 6):
		var p := Vector2(trees[i], trees[i + 1])
		for k in lines.size():
			if not boxes[k].has_point(p):
				continue
			var near := INF
			for j in lines[k].size() - 1:
				near = minf(near, p.distance_to(Geometry2D.get_closest_point_to_segment(p, lines[k][j], lines[k][j + 1])))
			if near < 1.3 and not builder._tree_blocked(p.x, p.y):
				print("check_drive: a tree on the tram track --at=%.1f,%.1f" % [p.x, p.y])
				standing += 1
				break
	print("check_drive: track trees %s • %d standing" % ["OK" if standing == 0 else "FAIL", standing])
	return standing


## Cast against the mesh of the bed itself, below the raised rail heads.
func _drawn_tram_top(p: Vector2, grade: float, tops: Dictionary,
		vertices: PackedVector3Array) -> float:
	var cell := Vector2i(floori(p.x / MapBuilder.RAISE_CELL), floori(p.y / MapBuilder.RAISE_CELL))
	var drawn := -INF
	for k: int in tops.get(cell, PackedInt32Array()):
		var hit: Variant = Geometry3D.segment_intersects_triangle(Vector3(p.x, grade + 1.0, p.y),
				Vector3(p.x, grade - 1.0, p.y), vertices[k], vertices[k + 1], vertices[k + 2])
		if hit != null:
			drawn = maxf(drawn, hit.y)
	return drawn


## Sweep a real tram pose with both stock car lengths. The boxed meshes aren't needed to
## measure the body transform's datum. Load the height samples through the saved index fields.
func _check_tram_pose(builder: MapBuilder, tops: Dictionary,
		vertices: PackedVector3Array) -> int:
	var index := PackedScene.new()
	if index.pack(builder) != OK:
		return 1
	var saved := index.instantiate() as MapBuilder
	var trams := Trams.new()
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false  # else a running tree hands back the old pose until the next physics step
	body.add_child(Node3D.new())
	trams.add_child(body)
	root.add_child(trams)
	trams.set_process(false)
	saved.data = builder.data
	trams.map = saved
	trams._load_routes(saved.data)
	var tram := Trams.Tram.new()
	tram.cars.append(body)
	tram.n_cars = 1
	var peak := 0.0
	var checks := 0
	var bytes := 0
	var head_peak := 0.0
	for route: int in saved.tram_height_profiles:
		bytes += (saved.tram_height_profiles[route] as PackedFloat32Array).size() * 4
		trams._start_trail(tram, route)
		var length := trams._len[route]
		for i in ceili(length * 5.0):
			var s := i / 5.0
			var p := trams._point(route, s)
			var g := builder.terrain_height(p.x, p.y)
			var surface := _drawn_tram_top(p, g, tops, vertices)
			if surface > -INF:
				var error := absf(trams._height(route, s) - surface)
				if verbose and error > maxf(head_peak, 0.02):
					print("tram head probe ", p, " ground ", g, " surface ", surface, " height ", trams._height(route, s))
				head_peak = maxf(head_peak, error)
		for car_len: float in [Trams.CAR, Trams.Fleet.PAIR_CAR]:
			tram.car_len = car_len
			for i in ceili((length + car_len) * 5.0):
				tram.s = i / 5.0
				trams._pose(tram)
				if not body.visible:
					continue
				var p := Vector2(body.position.x, body.position.z)
				var g := builder.terrain_height(p.x, p.y)
				var surface := _drawn_tram_top(p, g, tops, vertices)
				if surface == -INF:
					continue
				# Compare the rigid car's rail datum against the slab under its centre,
				# including ramps and the gaps between raised runs.
				peak = maxf(peak, absf(body.position.y - surface))
				checks += 1
	var ok := checks > 0 and maxf(peak, head_peak) <= 0.02 and saved._tram_planner == null and saved._tram_runs.is_empty() \
			and saved._tram_support_switch == builder._tram_support_switch and saved._tram_kerb_switch == builder._tram_kerb_switch
	print("check_drive: tram pose %s • %d bed samples, max body %.3f m and head %.3f m error, %d bytes of baked heights on %d routes" %
			["OK" if ok else "FAIL", checks, peak, head_peak, bytes, saved.tram_height_profiles.size()])
	trams.free()
	saved.free()
	return int(not ok)


## Build just the tram surfaces, using the same ordinary ground and wall passes.
func _tram_mesh_sets(builder: MapBuilder) -> Array[ChunkedForCheck]:
	var ground := ChunkedForCheck.new()
	var walls := ChunkedForCheck.new()
	var new_ground := ChunkedForCheck.new()
	var old_ground := ChunkedForCheck.new()
	var new_walls := ChunkedForCheck.new()
	var old_walls := ChunkedForCheck.new()
	var bias := builder._drape_bias
	builder._drape_bias = 0.35
	builder._build_tram_sleepers(ground, old_ground)
	builder._drape_bias = 0.46
	builder._build_trams(ground, new_ground, old_ground)
	builder._drape_bias = -1.0
	builder._build_platforms(walls, new_walls, old_walls)
	builder._drape_bias = bias
	return [ground, walls, new_ground, new_walls, old_ground, old_walls]


## The comparison reuses the original pavement and rails, and only one look can be visible.
func _check_tram_switch(builder: MapBuilder, mesh_sets: Array[ChunkedForCheck]) -> int:
	var sector := Node3D.new()
	var previous := builder._out
	builder._out = sector
	builder._add_tram_look(mesh_sets[2], mesh_sets[4], builder.flat_material, "Ground")
	builder._add_tram_look(mesh_sets[3], mesh_sets[5], builder.building_material, "Walls")
	builder._out = previous
	var counts := Vector2i.ZERO
	var vertices := Vector2i.ZERO
	var indices := Vector2i.ZERO
	var ok := true
	for child: MeshInstance3D in sector.get_children():
		var old := child.is_in_group(MapBuilder.TRAM_LOOK_OLD)
		ok = ok and child.visible != old and child.process_mode == Node.PROCESS_MODE_DISABLED
		if old:
			ok = ok and child.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		counts[int(old)] += 1
		vertices[int(old)] += (child.mesh as ArrayMesh).surface_get_array_len(0)
		indices[int(old)] += (child.mesh as ArrayMesh).surface_get_array_index_len(0)
	ok = ok and mini(counts.x, counts.y) > 0
	MapBuilder.tram_look_old = true
	MapBuilder.show_tram_look_in(sector)
	for child: MeshInstance3D in sector.get_children():
		ok = ok and child.visible == child.is_in_group(MapBuilder.TRAM_LOOK_OLD)
	var old_trams := Trams.new()
	old_trams.map = builder
	old_trams._load_routes(builder.data)
	ok = ok and old_trams._slab_routes.is_empty()
	old_trams.free()
	var hidden := 0
	for run_list: Array in builder._tram_runs.values():
		for run: TramLook.Run in run_list:
			if run.kind == TramLook.Kind.OLD or not run.bed:
				continue
			var k := run.lift.find(Array(run.lift).max())
			if run.lift[k] < 0.04:
				continue
			var p := run.line[k]
			var g := builder.terrain_height(p.x, p.y)
			var old := builder.deck_height(-1, p.x, p.y)
			if run.batch == TramLook.MEASURE_BATCH:
				ok = ok and is_equal_approx(old, g)
				ok = ok and is_equal_approx(builder.raise_at(p.x, p.y), builder.raise_at(p.x, p.y, false))
				hidden += 1
	ok = ok and hidden > 0
	MapBuilder.tram_look_old = false
	MapBuilder.show_tram_look_in(sector)
	sector.free()
	print("check_drive: tram switch %s • new/old meshes %s, vertices %s, indices %s" %
			["OK" if ok else "FAIL", counts, vertices, indices])
	return int(not ok)


## Compare only tram geometry with the live batch and the original map, using the sector builder's
## triangle ownership and indexing. Vertex bytes include position, normal, colour and both UVs.
func _tram_mesh_budget(mesh_sets: Array[ChunkedForCheck], signatures: Dictionary, old := false) -> Dictionary:
	var totals := {}
	for layer in range(4, 6) if old else range(4):
		var surface := mesh_sets[layer]
		var sectors := {}
		for tile: Vector2i in surface._tools:
			var key := Vector2i((Vector2(tile) / ChunkedForCheck.PER_SECTOR).floor())
			if not sectors.has(key):
				sectors[key] = ChunkedForCheck.new()
			sectors[key]._tools[tile] = surface._tools[tile]
		for key: Vector2i in sectors:
			var size: Vector3i = totals.get(key, Vector3i.ZERO)
			var meshes: Array = sectors[key].sector_meshes() if layer >= 2 \
					else sectors[key].meshes(true)
			var signature := HashingContext.new()
			signature.start(HashingContext.HASH_SHA256)
			for mesh: ArrayMesh in meshes:
				signature.update(var_to_bytes(mesh.surface_get_arrays(0)))
				var vertices := mesh.surface_get_array_len(0)
				var indices := mesh.surface_get_array_index_len(0)
				var format := mesh.surface_get_format(0)
				var vertex_stride := RenderingServer.mesh_surface_get_format_vertex_stride(format, vertices) \
						+ RenderingServer.mesh_surface_get_format_normal_tangent_stride(format, vertices) \
						+ RenderingServer.mesh_surface_get_format_attribute_stride(format, vertices)
				var tris := indices / 3
				size += Vector3i(tris, vertices * vertex_stride + indices * (2 if vertices <= 65536 else 4),
						tris if layer % 2 == 1 else 0)
			totals[key] = size
			if not signatures.has(key):
				signatures[key] = []
			signatures[key].append([layer, signature.finish()])
	return totals


## Variant payload estimate for the index fields affected by the tram beds.
func _tram_index_bytes(builder: MapBuilder) -> Vector2i:
	var payload := var_to_bytes([builder._tram_support, builder._tram_support_cells, builder._kerb_segs,
			builder._kerb_cells, builder.tram_height_profiles, builder._tram_support_switch, builder._tram_kerb_switch])
	return Vector2i(payload.size(), payload.compress(FileAccess.COMPRESSION_ZSTD).size())


func _tram_sector_budget(builder: MapBuilder, mesh_sets: Array[ChunkedForCheck]) -> void:
	var shipping_signatures := {}
	var shipping := _tram_mesh_budget(mesh_sets, shipping_signatures)
	var old := _tram_mesh_budget(mesh_sets, {}, true)
	var index_bytes := _tram_index_bytes(builder)
	builder._prepare_tram_looks(builder.data, TramLook.MEASURE_BATCH - 1)
	builder._index_raised()
	var baseline_signatures := {}
	var trial := _tram_mesh_budget(_tram_mesh_sets(builder), baseline_signatures)
	var trial_index_bytes := _tram_index_bytes(builder)
	var changes := []
	var total := Vector3i.ZERO
	var sectors := trial.duplicate()
	sectors.merge(shipping)
	for key: Vector2i in sectors:
		if shipping_signatures.get(key) == baseline_signatures.get(key):
			continue
		var change: Vector3i = shipping.get(key, Vector3i.ZERO) - trial.get(key, Vector3i.ZERO)
		changes.append([key, change])
		total += change
	changes.sort_custom(func(a: Array, b: Array) -> bool:
		if a[1].x != b[1].x:
			return a[1].x > b[1].x
		return a[0] < b[0])
	print("tram sector budget: live stretch minus the original map, ranked by added triangles")
	for i in changes.size():
		var row: Array = changes[i]
		var optional: Vector3i = old.get(row[0], Vector3i.ZERO)
		print("tram sector %s: %+d tris, %+d mesh bytes (%+d stop tris), OLD asset %d tris / %d bytes" %
				[row[0], row[1].x, row[1].y, row[1].z, optional.x, optional.y])
	print("tram sector budget: %d sectors with byte-identical tram meshes" % (sectors.size() - changes.size()))
	var index_delta := index_bytes - trial_index_bytes
	print("tram sector budget: %+d tris, %+d mesh bytes, index.res estimate %+d raw bytes and %+d bytes with Zstd" %
			[total.x, total.y, index_delta.x, index_delta.y])


## A platform supported by a deck must follow that level. A ground carriageway must have a
## way through under it. Test a transverse crossing of the full road, away from kerb overlaps.
func _check_platforms(builder: MapBuilder) -> int:
	var whole: Dictionary = builder.data
	var tracks := builder._ground_stop_tracks(whole)
	var roads := builder._platform_ground_roads(whole)
	var bad := 0
	var elevated := 0
	var platforms: Array = whole.get("platforms", [])
	for i in platforms.size():
		var pl: Dictionary = platforms[i]
		var poly := builder._pts(pl["p"])
		if poly.size() < 3:
			continue
		var deck := builder._platform_deck(poly, pl.has("tram"), tracks)
		var worst := -INF
		var sunk := 0
		var rests := 0  # spots that carry the slab: many in a railway cutting, a few in a stairwell
		var spots := 0
		var missing := 0
		var clearance := INF
		var crossing := false
		var box := builder._poly_box(poly)
		for x in range(floori(box.position.x), ceili(box.end.x)):
			for z in range(floori(box.position.y), ceili(box.end.y)):
				var p := Vector2(x + 0.5, z + 0.5)
				if not Geometry2D.is_point_in_polygon(p, poly):
					continue
				var top := builder.platform_top(p.x, p.y, deck.x >= 0, deck.x)
				if deck.x >= 0:
					spots += 1
					if not is_finite(top):
						missing += 1
						continue
					worst = maxf(worst, builder._deck_platform_level(deck, p) - top)
				elif not is_nan(top):
					spots += 1
					var foot := builder.terrain_height(p.x, p.y)
					sunk += int(top < foot - 0.1)
					rests += int(absf(top - foot) < 1.5)
				var segs: PackedVector2Array = roads.get(Vector2i(floori(p.x / 16.0), floori(p.y / 16.0)), PackedVector2Array())
				for s in range(0, segs.size(), 3):
					var a := segs[s]
					var b := segs[s + 1]
					var dir := (b - a).normalized()
					var q := Geometry2D.get_closest_point_to_segment(p, a, b)
					if p.distance_to(q) > 0.75 or q == a or q == b:
						continue
					var side := Vector2(-dir.y, dir.x) * segs[s + 2].x
					if Geometry2D.is_point_in_polygon(q + side, poly) and Geometry2D.is_point_in_polygon(q - side, poly):
						var road_y := builder.terrain_height(q.x, q.y) + MapBuilder.Y_ROAD
						if deck.x >= 0:
							clearance = minf(clearance, top - float(pl["h"]) - 0.1 - MapBuilder.PLATFORM_DECK_UNDERSIDE - road_y)
						else:
							crossing = crossing or (top >= road_y and top - road_y < 1.0)
		if deck.x >= 0:
			elevated += 1
			print("check_drive: platform %d %s • deck %d • max drop %.2f m • road clearance %.2f m" % [i, pl.get("name", ""), deck.x, worst, clearance])
			if spots == 0 or missing > 0:
				print("check_drive: FAIL platform %d • missing indexed deck height at %d of %d interior samples" % [i, missing, spots])
				bad += 1
		if sunk * 2 > spots and rests * 4 < spots:
			print("check_drive: FAIL platform %d %s • its slab lies under the ground at %d of %d spots" % [i, pl.get("name", ""), sunk, spots])
			bad += 1
		if worst > 1.0 or crossing or clearance < 4.0:
			print("check_drive: FAIL platform %d • top below deck by more than 1 m: %s • ground road obstructed: %s" % [i, worst > 1.0, crossing or clearance < 4.0])
			bad += 1
	print("check_drive: platforms %s • scanned %d, deck-supported %d, failing %d" % ["OK" if bad == 0 else "FAIL", platforms.size(), elevated, bad])
	return bad


func _query(size: Vector3) -> PhysicsShapeQueryParameters3D:
	var q := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = size
	q.shape = box
	q.collision_mask = 1
	return q


func _physics_process(_delta: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	if _frames == 3:
		space = map.get_world_3d().direct_space_state
		var t := Time.get_ticks_msec()
		var sweep := _sweep()
		print("check_drive: sweep in %d ms" % (Time.get_ticks_msec() - t))
		t = Time.get_ticks_msec()
		var jumps := _routes()
		print("check_drive: routes in %d ms" % (Time.get_ticks_msec() - t))
		t = Time.get_ticks_msec()
		jumps += _entries()
		print("check_drive: entries in %d ms" % (Time.get_ticks_msec() - t))
		jumps += _roof_drive()
		jumps += _kiosk_solid()
		if not dump_path.is_empty():
			var f := FileAccess.open(dump_path, FileAccess.WRITE)
			f.store_string("\n".join(_dump) + "\n")
			f.close()
		var platforms := _check_platforms(map)
		var tram_beds := _check_city_tram_beds()
		var bad := sweep + jumps + platforms + tram_beds
		if allowed > 0:
			print("check_drive: %d findings allowed (tools/check_drive_allow.json)" % allowed)
		print("check_drive: %s" % ("OK" if bad == 0 else "%d FAILED (%d lane spots in collision, %d height jumps or stretches under a deck, %d platforms, %d tram bed checks)" % [bad, sweep, jumps, platforms, tram_beds]))
		map.free()
		quit(0 if bad == 0 else 1)
	return false


## Loop 3d-1: whether a finding of this kind at p is in an allowed place.
func _allowed(kind: String, p: Vector2) -> bool:
	for a: Array in _allow:
		if a[0] == kind and p.distance_to(a[1]) <= float(a[2]):
			return true
	return false


# --- 1. every lane, a car and a bus ------------------------------------------------------

func _sweep() -> int:
	# Map north: the map's shape (map_builder.in_map: the bounds without the corner left outside).
	var samples := 0
	var lanes := 0
	var hits := {"car": [], "bus": []}
	for e in graph.e_a.size():
		var s0 := graph.e_s0[e]
		var s1 := graph.e_s1[e]
		# At a dead end (a street that stops at a gate or a wall) a vehicle stops a metre short.
		if _dead_end(graph.e_a[e], graph.e_reverse[e], true):
			s0 += DEAD_END
		if _dead_end(graph.e_b[e], graph.e_reverse[e], false):
			s1 -= DEAD_END
		# The edge roadworks (edge_roadworks.gd): a road that leaves the map stops at its barriers
		# (lane_graph.gd `e_shut` / `e_open`, where the traffic stops and starts).
		s1 = minf(s1, graph.e_shut[e])
		s0 = maxf(s0, graph.e_open[e])
		if s1 - s0 < 0.5:
			continue
		for k in graph.e_lanes[e]:
			lanes += 1
			var off := graph.lane_offset(e, k)
			var s := s0
			while true:
				var p := graph.point_at(e, s, off)
				if map.in_map(p, -RIM):
					samples += 1
					var y := graph.height(e, s)
					for kind in (["car", "bus"] if graph.e_class[e] <= BUS_CLASS else ["car"]):
						var size: Vector3 = CAR if kind == "car" else BUS
						var q: PhysicsShapeQueryParameters3D = _query_car if kind == "car" else _query_bus
						# Placed like the vehicle: its axles (half its length apart) on the lane at
						# s -+ a quarter of its length, the body along the line between them; at an
						# edge's ends the box is cut to the lane (it doesn't reach across the
						# junction past the edge's end).
						var sa := maxf(s - size.z * 0.25, s0)
						var sb := minf(s + size.z * 0.25, s1)
						var a := graph.point_at(e, sa, off)
						var b := graph.point_at(e, sb, off)
						var dir := (b - a).normalized() if a.distance_to(b) > 0.01 else graph.direction(e, s)
						var mid := (a + b) * 0.5
						var ms := (sa + sb) * 0.5
						var front := minf(size.z * 0.5, s1 - ms)
						var rear := minf(size.z * 0.5, ms - s0)
						var length := maxf(front + rear, 1.0)
						var centre := mid + dir * (front - rear) * 0.5
						((q.shape as BoxShape3D)).size = Vector3(size.x, size.y, length)
						q.transform = Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.y)), Vector3(centre.x, y + LIFT + size.y * 0.5, centre.y))
						if not space.intersect_shape(q, 1).is_empty():
							if who:
								var names: Array = []
								for r in space.intersect_shape(q, 6):
									var co: Object = r["collider"]
									names.append("%s/%s" % [co.get_parent().name if co is Node and (co as Node).get_parent() != null else "?", (co as Node).name if co is Node else "?"])
								print("  WHO %s (%.1f, %.1f) edge %d: %s" % [kind, p.x, p.y, e, ", ".join(names)])
							if _allowed("lane", p):
								allowed += 1
								continue
							(hits[kind] as Array).append([p, e, k, s])
							if not dump_path.is_empty():
								for c in space.collide_shape(q, 4):
									_dump.append("%s %d %d %.1f %.2f %.2f %.2f %.2f %.2f" % [kind, e, k, s, p.x, p.y, c.x, c.y, c.z])
				if s >= s1:
					break
				s = minf(s + STEP, s1)
	print("check_drive: sweep: %d lanes, %d spots every %.0f m, %d car and %d bus boxes in collision" % [
			lanes, samples, STEP, (hits["car"] as Array).size(), (hits["bus"] as Array).size()])
	var total := 0
	for kind in ["car", "bus"]:
		total += (hits[kind] as Array).size()
		for place in _places(hits[kind]):
			var h: Array = place[0]
			var p: Vector2 = h[0]
			print("  FINDING %s at (%.0f, %.0f) x%d: %s lane %d at s=%.0f, height %.1f  [--at=%.0f,%.0f]" % [kind, p.x, p.y,
					place[1], graph.e_name[h[1]] if graph.e_name[h[1]] != "" else "edge %d" % h[1], h[2], h[3],
					graph.height(h[1], h[3]), p.x, p.y])
	return total


## True when node n is a dead end for edge e: nothing else leaves it (end) or enters it
## (start) but e's own reverse.
func _dead_end(n: int, rev: int, start: bool) -> bool:
	for f in (graph.node_in[n] if start else graph.node_out[n]):
		if f != rev:
			return false
	return true


## Hits within 25 m of each other are one place: [[first hit, count], ...].
func _places(list: Array) -> Array:
	var out: Array = []
	for h in list:
		var found := false
		for place in out:
			if (place[0][0] as Vector2).distance_to(h[0]) < 25.0:
				place[1] += 1
				found = true
				break
		if not found:
			out.append([h, 1])
	return out


# --- 3. onto every deck, across its whole width (G6) -------------------------------------

## G6 (F, 2026-11-01: "when I was entering the bridge I went down under it"): the player drives
## anywhere across a ramp, not on its lanes. From every road deck piece's end that stands on the
## ground (not a joint with the next piece of its deck), the car drives straight onto it from
## ENTRY_RUN metres out, every ENTRY_STEP across the deck's width (and ENTRY_TURN either way),
## its height from map.drive_height like car.gd's: a frame where this piece's slab stands more
## than UNDER over the car is a finding ("under"). Ends whose slab stands over ENTRY_UP above
## the ground are no entry (a cut-off deck at the rim, a slab over a street).
const ENTRY_RUN := 24.0
const ENTRY_IN := 40.0
const ENTRY_STEP := 0.8
const ENTRY_TURN := 0.35
const ENTRY_UP := 1.2

func _entries() -> int:
	var decks: Array = map._decks
	if map._deck_cells.is_empty():
		map._index_decks()
	var tried := 0
	var found := 0
	var allowed_here := 0
	for i in decks.size():
		var d: Dictionary = decks[i]
		if String(d["k"]) != "road":
			continue
		var pts: PackedVector2Array = d["pts"]
		var hs: PackedFloat32Array = d["h"]
		var n := pts.size()
		if n < 2:
			continue
		for end in 2:
			if (map._deck_joints[i] & (1 if end == 0 else 2)) != 0:
				continue
			var p0 := pts[0] if end == 0 else pts[n - 1]
			var h0 := hs[0] if end == 0 else hs[n - 1]
			if not map.in_map(p0, -RIM - ENTRY_RUN):
				continue
			if h0 - map.terrain_height(p0.x, p0.y) > ENTRY_UP:
				continue
			var inward := ((pts[1] - pts[0]) if end == 0 else (pts[n - 2] - pts[n - 1])).normalized()
			var side := Vector2(-inward.y, inward.x)   # the piece's left (lat < 0 is d["l"])
			var lo := -float(d["l"]) if end == 0 else -float(d["r"])
			var hi := float(d["r"]) if end == 0 else float(d["l"])
			var worst: Array = []
			var lat := lo + 0.4
			while lat <= hi - 0.4:
				for turn in [0.0, -ENTRY_TURN, ENTRY_TURN]:
					var dir := inward.rotated(turn)
					var at := p0 + side * lat
					var start := at - dir * ENTRY_RUN
					var y: float = map.drive_height(start.x, start.y, map.terrain_height(start.x, start.y))
					var s := -ENTRY_RUN + FRAME
					var entered := false
					tried += 1
					while s <= ENTRY_IN:
						var p := at + dir * s
						y = map.drive_height(p.x, p.y, y)
						var want: float = _piece_height(d, p)
						s += FRAME
						if is_nan(want):
							if entered:
								break   # off the slab's side: what's under it after is not an entry
							continue
						if not entered and s > 3.0:
							break   # met the slab from its side, not over its end
						entered = true
						if want - y > UNDER:
							if worst.is_empty() or want - y > float(worst[1]):
								worst = [p, want - y, y, want, lat, turn]
							break
				lat += ENTRY_STEP
			if worst.is_empty():
				continue
			if _allowed("under", worst[0]):
				allowed_here += 1
				continue
			found += 1
			var q: Vector2 = worst[0]
			print("  FINDING under entering deck %d (piece %d's %s end at (%.0f, %.0f)) at (%.0f, %.0f): the car at %.1f m, %.1f m under the slab (%.1f), %.1f m off its middle, turned %.0f°; the end %.1f over the ground %.1f, the ground there %.1f  [--at=%.0f,%.0f]" % [
					int(d["g"]), i, "first" if end == 0 else "last", p0.x, p0.y, q.x, q.y, worst[2], worst[1], worst[3], worst[4], rad_to_deg(worst[5]),
					hs[0] if end == 0 else hs[n - 1], map.terrain_height(p0.x, p0.y), map.terrain_height(q.x, q.y), q.x, q.y])
	allowed += allowed_here
	print("check_drive: entries: %d drives onto the road decks' ground ends, %d ends where the car goes under the slab" % [tried, found])
	return found


## This piece's slab height at p, or NAN where p is outside it (map_builder._decks_at for one piece).
func _piece_height(d: Dictionary, p: Vector2) -> float:
	var pts: PackedVector2Array = d["pts"]
	var best := INF
	var out := NAN
	for k in pts.size() - 1:
		var ab := pts[k + 1] - pts[k]
		var l2 := maxf(ab.length_squared(), 0.000001)
		var u := (p - pts[k]).dot(ab) / l2
		if u < 0.0 or u > 1.0:
			continue
		var lat := ab.cross(p - pts[k]) / sqrt(l2)
		if lat < -float(d["l"]) or lat > float(d["r"]):
			continue
		var d2 := p.distance_squared_to(pts[k] + ab * u)
		if d2 < best:
			best = d2
			var hs: PackedFloat32Array = d["h"]
			out = lerpf(hs[k], hs[k + 1], u)
	return out


# --- 2. the player's car over the bridges and tunnels -----------------------------------

func _routes() -> int:
	# One structure each: the longest edge of every tunnel, then of every deck group.
	# Both ways over each structure: its longest edge, and the longest running the other way.
	var best := {}
	for e in graph.e_a.size():
		var key := ""
		if graph.e_tn[e] >= 0:
			key = "tunnel %d" % graph.e_tn[e]
		elif graph.e_dk[e] >= 0:
			key = "deck %d" % graph.e_dk[e]
		else:
			continue
		if not best.has(key) or graph.e_len[e] > graph.e_len[best[key]]:
			best[key] = e
	for key: String in best.keys():
		var first: int = best[key]
		var d0 := graph.point_at(first, graph.e_len[first]) - graph.point_at(first, 0.0)
		var back := -1
		for e in graph.e_a.size():
			var k2 := ("tunnel %d" % graph.e_tn[e]) if graph.e_tn[e] >= 0 else (("deck %d" % graph.e_dk[e]) if graph.e_dk[e] >= 0 else "")
			if k2 != key or e == first:
				continue
			var d1 := graph.point_at(e, graph.e_len[e]) - graph.point_at(e, 0.0)
			if d1.dot(d0) < 0.0 and (back < 0 or graph.e_len[e] > graph.e_len[back]):
				back = e
		if back >= 0:
			best[key + " back"] = back
	var keys: Array = best.keys()
	keys.sort_custom(func(a: String, b: String) -> bool:
		return (a.begins_with("tunnel") and not b.begins_with("tunnel")) or \
				(a.begins_with("tunnel") == b.begins_with("tunnel") and graph.e_len[best[a]] > graph.e_len[best[b]]))
	# Map north: the SPOTS' edges first.
	var spot_keys: Array = []
	for spot: Array in SPOTS:
		var at := Vector2(float(spot[0]), float(spot[1]))
		for e in graph.e_a.size():
			var near := false
			var s := 0.0
			while s <= graph.e_len[e]:
				if graph.point_at(e, s).distance_to(at) < SPOT_REACH:
					near = true
					break
				s += 2.0
			if near:
				var k := "%s, edge %d" % [spot[2], e]
				best[k] = e
				spot_keys.append(k)
	keys = spot_keys + keys
	# Up to ROUTES: then through the longest structure edges no route has crossed yet.
	var paths := {}
	var used := {}
	for key in keys:
		var path := _route_through(best[key])
		paths[key] = path
		for e in path:
			used[e] = true
	var rest: Array = []
	for e in graph.e_a.size():
		if (graph.e_tn[e] >= 0 or graph.e_dk[e] >= 0) and not used.has(e):
			rest.append(e)
	rest.sort_custom(func(a: int, b: int) -> bool: return graph.e_len[a] > graph.e_len[b])
	for e: int in rest:
		if keys.size() >= routes_max:
			break
		if used.has(e):
			continue
		var key := "%s %d, edge %d" % ["tunnel" if graph.e_tn[e] >= 0 else "deck", graph.e_tn[e] if graph.e_tn[e] >= 0 else graph.e_dk[e], e]
		var path := _route_through(e)
		paths[key] = path
		keys.append(key)
		for f in path:
			used[f] = true
	# Still short of ROUTES (every structure edge is on a route): the multi-lane ones again on
	# their outermost lane.
	var lanes := {}
	for key: String in keys.duplicate():
		if keys.size() >= routes_max:
			break
		var path: Array[int] = paths[key]
		var e0: int = path[0]
		if graph.e_lanes[e0] > 1:
			keys.append(key + ", outer lane")
			paths[key + ", outer lane"] = path
			lanes[key + ", outer lane"] = graph.e_lanes[e0] - 1
	var routes := 0
	var jumps := 0
	var unders := 0
	var frames := 0
	for key in keys:
		if routes >= routes_max:
			break
		var path: Array[int] = paths[key]
		var r := _drive(path, lanes.get(key, 0))
		routes += 1
		frames += r[0]
		var kept: Array = []
		for j: Array in r[1]:
			if _allowed("jump", j[0]):
				allowed += 1
			else:
				kept.append(j)
		r[1] = kept
		jumps += (r[1] as Array).size()
		var kept_under: Array = []
		for u: Array in r[2]:
			if _allowed("under", u[0]):
				allowed += 1
			else:
				kept_under.append(u)
		unders += kept_under.size()
		if verbose:
			print("  route %d (%s): %d edges, %d frames, %d jumps, %d under" % [routes, key, path.size(), r[0], (r[1] as Array).size(), kept_under.size()])
		for j: Array in r[1]:
			var p: Vector2 = j[0]
			print("  FINDING jump on route %d (%s) at (%.0f, %.0f): %.2f m in one frame (%.1f -> %.1f)  [--at=%.0f,%.0f]" % [
					routes, key, p.x, p.y, j[1], j[2], j[2] + j[1] * signf(j[3]), p.x, p.y])
		for u: Array in kept_under:
			var p: Vector2 = u[0]
			print("  FINDING under on route %d (%s) at (%.0f, %.0f): the car at %.1f m, %.1f m under its lane (%.1f)  [--at=%.0f,%.0f]" % [
					routes, key, p.x, p.y, u[2], u[1], u[3], p.x, p.y])
	print("check_drive: autopilot: %d routes over the bridges and tunnels, %d frames at %.0f m/s, %d height jumps over %.1f m, %d stretches under the lane's deck by over %.1f m" % [
			routes, frames, FRAME * 60.0, jumps, JUMP, unders, UNDER])
	return jumps + unders


## The edges of a route through edge e: back by the straightest way, e, then on.
func _route_through(e: int) -> Array[int]:
	var back: Array[int] = []
	var run := 0.0
	var cur := e
	while run < ROUTE_REACH:
		var prev := -1
		var turn := INF
		for g in graph.node_in[graph.e_a[cur]]:
			if g == graph.e_reverse[cur] or back.has(g) or g == e:
				continue
			var a := absf(graph.direction(g, graph.e_s1[g]).angle_to(graph.direction(cur, graph.e_s0[cur])))
			if a < turn:
				turn = a
				prev = g
		if prev < 0 or turn > 1.2:
			break
		back.append(prev)
		run += graph.e_len[prev]
		cur = prev
	back.reverse()
	var path: Array[int] = back.duplicate()
	path.append(e)
	run = 0.0
	cur = e
	while run < ROUTE_REACH:
		var nxt := -1
		var turn := INF
		for f in graph.node_out[graph.e_b[cur]]:
			if f == graph.e_reverse[cur] or path.has(f):
				continue
			var a := absf(graph.direction(cur, graph.e_s1[cur]).angle_to(graph.direction(f, graph.e_s0[f])))
			if a < turn:
				turn = a
				nxt = f
		if nxt < 0 or turn > 1.2:
			break
		path.append(nxt)
		run += graph.e_len[nxt]
		cur = nxt
	return path


## Drives a route from a lane of its first edge like main.gd's autopilot (lane to lane as
## traffic changes them at the junctions): [frames, [[p, jump, y, sign]]].
func _drive(path: Array[int], first_lane := 0) -> Array:
	var pts := PackedVector2Array()
	var want := PackedFloat32Array()   # the lane's own height at each frame (NAN in a junction)
	var lane := first_lane
	for i in path.size():
		var e: int = path[i]
		var off := graph.lane_offset(e, mini(lane, graph.e_lanes[e] - 1))
		var s := graph.e_s0[e]
		while s < graph.e_s1[e]:
			pts.append(graph.point_at(e, s, off))
			want.append(graph.height(e, s) if graph.e_dk[e] >= 0 else NAN)   # only a deck's lanes
			s += FRAME
		if i + 1 < path.size():
			var f: int = path[i + 1]
			var nl := graph.next_lane(e, mini(lane, graph.e_lanes[e] - 1), f)
			var c := graph.connector(e, mini(lane, graph.e_lanes[e] - 1), f, nl)
			var n := maxi(1, ceili(LaneGraph.bezier_length(c) / FRAME))
			for k in n:
				pts.append(LaneGraph.bezier(c, float(k) / n))
				want.append(NAN)
			lane = nl
	var jumps: Array = []
	if pts.is_empty():
		return [0, jumps, []]
	# The rim: a route starts and ends inside the map (past it a deck is cut off in the air).
	# Map north: the map's shape (map_builder.in_map: the bounds without the corner left outside).
	var keep := PackedVector2Array()
	var keep_want := PackedFloat32Array()
	for k in pts.size():
		if map.in_map(pts[k], -RIM):
			keep.append(pts[k])
			keep_want.append(want[k])
	pts = keep
	want = keep_want
	var unders: Array = []
	if pts.is_empty():
		return [0, jumps, unders]
	var y: float = map.drive_height(pts[0].x, pts[0].y, graph.height(path[0], graph.project(path[0], pts[0])))
	var below := false   # one finding per stretch under a deck
	for k in pts.size():
		var p := pts[k]
		var ny: float = map.drive_height(p.x, p.y, y)
		if debug_at != Vector2.INF and p.distance_to(debug_at) < 6.0:
			print("debug: (%.1f, %.1f) from %.2f -> %.2f; terrain %.2f, decks %s, tunnel %.2f" % [p.x, p.y, y, ny,
					map.terrain_height(p.x, p.y), map._decks_at(p.x, p.y), map.tunnel_floor(p.x, p.y, y)])
		if absf(ny - y) > JUMP:
			jumps.append([p, absf(ny - y), y, ny - y])
		var under := not is_nan(want[k]) and ny < want[k] - UNDER
		if under and not below:
			unders.append([p, want[k] - ny, ny, want[k]])
		below = under
		y = ny
	return [pts.size(), jumps, unders]

# --- 4. the grass roof of Pawilon 512 (PR 1688 audit) -------------------------------------------

## The roof is flush with the park's lawn, so a car may drive onto it from the park and along it. In outline
## coordinates d = x - z (the inland edge is d 1256, the river face 1264) and t = x + z (the roof runs from
## t -402 to -310). The car box (as the player's, CAR) is stepped along the roof's centre line (d 1260) and
## across the inland edge (d 1254 .. 1258, three places along it; further out, d 1253 and less, the park's service trench with its visible concrete walls stands, which is a real wall and a car does not cross it); any overlap with a static
## collider is a finding: an invisible wall at the lawn. The ends and the river face are left out (real walls).
func _roof_drive() -> int:
	var bad := 0
	var tests: Array = []
	var t := -392.0
	while t <= -320.0:
		tests.append([t, 1260.0, Vector2(0.7071, 0.7071)])
		t += 3.0
	for tt in [-380.0, -360.0, -340.0]:
		var d := 1254.0
		while d <= 1258.0:
			tests.append([tt, d, Vector2(-0.7071, 0.7071)])
			d += 1.0
	for row in tests:
		var d: float = row[1]
		var x: float = (float(row[0]) + d) * 0.5
		var z: float = (float(row[0]) - d) * 0.5
		var dir: Vector2 = row[2]
		var y: float = map.terrain_height(x, z)
		var q := _query_car
		q.transform = Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.y)), Vector3(x, y + LIFT + CAR.y * 0.5, z))
		if not space.intersect_shape(q, 1).is_empty():
			bad += 1
			print("  FINDING roof at (%.1f, %.1f) d %.0f: a car box meets a collider on Pawilon 512's roof  [--at=%.0f,%.0f]" % [x, z, d, x, z])
	print("check_drive: roof: %d car boxes on and across Pawilon 512's roof, %d in collision" % [tests.size(), bad])
	return bad


# --- 5. the pavilion by Park Odkrywców (PR 1799 audit) -------------------------------------------

## The kiosk at 441,-729 (OSM 10290, drawn from the outline since PR 1799) is solid: a car box centred
## on the middle of each of its four walls meets a collider. A free box there is a finding (the car
## would drive through the pavilion).
func _kiosk_solid() -> int:
	var bad := 0
	var spots: Array = [Vector2(443.5, -725.4), Vector2(438.85, -727.1), Vector2(438.2, -732.0), Vector2(442.85, -730.3)]
	for p: Vector2 in spots:
		var q := _query_car
		q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, map.terrain_height(p.x, p.y) + LIFT + CAR.y * 0.5, p.y))
		if space.intersect_shape(q, 1).is_empty():
			bad += 1
			print("  FINDING kiosk at (%.1f, %.1f): a car box meets no collider on the pavilion's wall  [--at=%.0f,%.0f]" % [p.x, p.y, p.x, p.y])
	print("check_drive: kiosk: %d car boxes on the pavilion's four walls, %d free" % [spots.size(), bad])
	return bad
