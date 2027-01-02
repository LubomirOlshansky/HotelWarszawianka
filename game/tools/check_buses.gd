extends SceneTree
## The night-buses loop (docs/design/vision.md 3.5, eggs E23-E25): scripts/buses.gd's rules,
## headless, from the committed map data (map/centrum.json: the lane graph and the shelters) and
## data/eggs.json; seeded, no clock of its own:
##   1. the N sign's window (22:30-05:00) and the bus with the sign (one surface, more vertices);
##   2. the hub's timing on a synthetic clock (a gathering every half hour from 22:30 to 04:30,
##      none by day) and its rings (5-8 buses, seeded, all standing together at ARRIVE + 1 s);
##   3. the hub's 8 bays on the real lane graph (two rows of 4 at the kerb by the station, within
##      60 m of the hub) and the bus stops from the real shelters (beside a bus road, the hub's own);
##   4. the stops' people: 1-2 by day, none at night away from the ring, at most
##      pedestrians.gd's STOPS figures in all (written through a stand-in);
##   5. the horn's rate limit (honk() on a synthetic clock; walkers startled through a stand-in);
##   6. E23 (the car at the ring with 5+ standing), E24 (a called bus pulling in) and E25 (the car
##      at the Palm first, no trap flash) on synthetic inputs, each found once with its respect.
## Prints "check_buses: OK (...)" or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_buses.gd [-- --verbose]

const Main := preload("res://scripts/main.gd")
const Buses := preload("res://scripts/buses.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Models := preload("res://scripts/models.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const EggBook := preload("res://scripts/egg_book.gd")
const Wallet := preload("res://scripts/wallet.gd")
const Fakes := preload("res://tools/fakes.gd")
const Hud := preload("res://scripts/hud.gd")
const Bubbles := preload("res://scripts/bubbles.gd")
const Dialogue := preload("res://scripts/dialogue.gd")
const Messages := preload("res://scripts/messages.gd")


var problems: Array[String] = []
var verbose := false
var veh: Array = [Vector3.ZERO, 0.0, false]


func _initialize() -> void:
	verbose = "--verbose" in OS.get_cmdline_user_args()
	_run()


func _run() -> void:
	await process_frame
	var digest := PackedStringArray()
	_check_sign(digest)
	_check_hub_clock(digest)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var g := LaneGraph.new(data["graph"], null)
	_check_places(g, data, digest)
	_check_removed_shelter(g, data)
	_check_people(digest)
	await _check_passing_stop(digest)
	_check_service(digest)
	_check_session_slots()
	_check_boarding_layout()
	await _check_visible_bays()
	_check_horn(digest)
	await _check_horn_reaction()
	_check_eggs(digest)
	await _check_stuck(data, digest)
	_map_jump(g)
	if problems.is_empty():
		print("check_buses: OK (%s)" % " · ".join(digest))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_buses: %d problems" % problems.size())
		quit(1)


func _check_sign(digest: PackedStringArray) -> void:
	var want := {14.0: false, 22.48: false, 22.5: true, 23.9: true, 0.0: true, 4.99: true, 5.0: false, 12.0: false}
	for h: float in want:
		if Buses.sign_on(h) != want[h]:
			problems.append("N sign at %.2f: %s, want %s" % [h, Buses.sign_on(h), want[h]])
	var mask := ["#..#", "##.#", "#.##", "#..#", "#..#"]
	for y in mask.size():
		for x in 4:
			var pixel := Vector2i(x, y)
			var on := Traffic.N_GLYPH.any(func(rect: Rect2i) -> bool: return rect.has_point(pixel))
			if on != (mask[y][x] == "#"):
				problems.append("N sign changed its pixel mask at %s" % pixel)
	for rich in [false, true]:
		var day := Models.bus_mesh(rich)
		var night := Traffic.night_bus_mesh(rich)
		var added := (night.surface_get_array_index_len(0) - day.surface_get_array_index_len(0)) / 3
		if night.get_surface_count() != 1 or added != 40:
			problems.append("night bus: %d surfaces, %d added triangles (want 1 and 40)" % [night.get_surface_count(), added])
		if Traffic.night_bus_mesh(rich) != night or Models.bus_mesh(rich) != day:
			problems.append("BUS day and night must be cached at each detail")
		_check_sign_emission(day, night, rich)
		for which in 3:
			_check_shell(which, rich)
			_check_sign_faces(which, rich)
	digest.append("N sign 22:30-05:00, four 10-triangle signs")


func _check_shell(which: int, rich: bool) -> void:
	var body := Models.bus_shape(which, rich)
	var span: Vector3 = Models.TRAFFIC[Traffic.Kind.BUS][which]["size"]
	var fire := which == Models.BUS_FIRE
	var artic := which == Models.BUS_ARTIC
	var axles := [-2.9, 2.0, 3.25] if fire else [-6.9, 0.4, 7.4] if artic else [-3.3, 2.6]
	var doors := 0
	var ribs := 0
	var bellows_min := Vector3.INF
	var bellows_max := -Vector3.INF
	var rungs := 0
	var tyres := {}
	var front := INF
	var rear := -INF
	for i in range(0, body.pos.size(), 3):
		if body.pos[i] == body.pos[i + 1]:
			continue
		var colour := body.col[i]
		for j in range(i, i + 3):
			var v := body.pos[j]
			front = minf(front, v.z)
			rear = maxf(rear, v.z)
			if colour == Models.TYRE:
				for axle: float in axles:
					if absf(v.z - axle) < 0.6:
						var key := Vector2(axle, signf(v.x))
						tyres[key] = minf(float(tyres.get(key, INF)), v.y)
			if colour == Color("#1c1d20"):
				bellows_min = bellows_min.min(v)
				bellows_max = bellows_max.max(v)
		if colour == Color("#2d3640") and body.pos[i].x > 1.25:
			doors += 1
		if colour == Color("#34363b") and body.pos[i].z > 3.0 and body.pos[i].z < 3.7:
			ribs += 1
		if colour == Color("#c9ccd1") and absf(body.pos[i].x) == absf(body.pos[i + 1].x) 				and absf(body.pos[i].x) > 0.44 and absf(body.pos[i].x) < 0.46:
			rungs += 1
	if absf(front + span.z * 0.5) > 0.18 or absf(rear - span.z * 0.5) > 0.18:
		problems.append("BUS shape %d: length %.2f (want %.2f plus bumper trim)" % [which, rear - front, span.z])
	if doors != (0 if fire else 6) or ribs != (8 if artic else 0) or rungs != (18 if fire else 0):
		problems.append("BUS shape %d: %d right-side door, %d bellows rib and %d rung triangles" % [which, doors, ribs, rungs])
	if artic:
		if not bellows_min.is_equal_approx(Vector3(-1.15, 0.9, 2.95)) \
				or not bellows_max.is_equal_approx(Vector3(1.15, 3.0, 3.75)):
			problems.append("articulated bus: bellows envelope is %s to %s" % [bellows_min, bellows_max])
	elif bellows_min != Vector3.INF:
		problems.append("BUS shape %d: bellows shell is visible" % which)
	for axle: float in axles:
		for side: float in [-1.0, 1.0]:
			var bottom: float = tyres.get(Vector2(axle, side), INF)
			if absf(bottom) > 0.001:
				problems.append("BUS shape %d: axle z=%.2f side %+.0f tyre bottom is %s" % [which, axle, side, bottom])


func _check_sign_faces(which: int, rich: bool) -> void:
	var body := Models.bus_shape(which, rich)
	var night := Traffic._night_bus_shape(which, rich)
	var first := body.pos.size()
	var last := night.pos.size()
	if last - first != 120:
		problems.append("BUS shape %d: wrong N sign allocation" % which)
		return
	for sign in 4:
		var i := first + sign * 30
		if which == Models.BUS_FIRE:
			for j in range(i, i + 30):
				if night.pos[j] != night.pos[i]:
					problems.append("fire engine: N sign is visible")
					return
			continue
		var out: Vector3 = [Vector3.LEFT, Vector3.RIGHT, Vector3.BACK, Vector3.FORWARD][sign]
		var plate := night.pos[i]
		var across := Vector3.BACK if sign < 2 else Vector3.RIGHT
		var footprint := Rect2(Vector2(plate.dot(across), plate.y), Vector2.ZERO)
		for j in range(i, i + 6):
			var v := night.pos[j]
			footprint = footprint.expand(Vector2(v.dot(across), v.y))
			if night.nrm[j].dot(out) < 0.99 or night.uv[j].x != Models.FIXED \
					or absf((v - plate).dot(out)) > 0.0001:
				problems.append("BUS shape %d: invalid N plate %d" % [which, sign])
				break
		var clearance := _plate_clearance(body, footprint, plate.dot(out), across, out)
		if clearance == INF or clearance < 0.001:
			problems.append("BUS shape %d: N plate %d has %s m exterior clearance" % [which, sign, clearance])
		for j in range(i + 6, i + 30):
			if night.uv[j].x != Models.LIT_SIGN or not is_equal_approx((night.pos[j] - plate).dot(out), 0.006):
				problems.append("BUS shape %d: N pixels missing or behind plate %d" % [which, sign])
				break


## Project shell triangles into the sign plane. The closest point of each
## overlap gives clearance, including glazing that covers only part of the plate.
func _plate_clearance(body: Models.Shape, plate: Rect2, depth: float, across: Vector3, out: Vector3) -> float:
	var corners := PackedVector2Array([plate.position, Vector2(plate.end.x, plate.position.y),
			plate.end, Vector2(plate.position.x, plate.end.y)])
	var clearance := INF
	for i in range(0, body.pos.size(), 3):
		var a := body.pos[i]
		var b := body.pos[i + 1]
		var c := body.pos[i + 2]
		var normal := (b - a).cross(c - a)
		var normal_depth := normal.dot(out)
		if absf(normal_depth) < 0.000001:
			continue
		var triangle := PackedVector2Array([Vector2(a.dot(across), a.y), Vector2(b.dot(across), b.y),
				Vector2(c.dot(across), c.y)])
		for overlap: PackedVector2Array in Geometry2D.intersect_polygons(corners, triangle):
			for point in overlap:
				var offset := across * point.x + Vector3.UP * point.y
				var surface_depth := normal.dot(a - offset) / normal_depth
				clearance = minf(clearance, depth - surface_depth)
	return clearance


func _check_sign_emission(day: ArrayMesh, night: ArrayMesh, rich: bool) -> void:
	var dv := (day.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var nv := (night.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	if night.get_surface_count() != 1 or nv <= dv:
		problems.append("night bus: %d surfaces, %d vertices (the day bus %d)" % [night.get_surface_count(), nv, dv])
	if Traffic.night_bus_mesh(rich) != night:
		problems.append("night bus: made again (not cached)")
	var base_indices: PackedInt32Array = day.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var arrays := night.surface_get_arrays(0)
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for shape in [Models.BUS_ARTIC, Models.BUS_SOLO, Models.BUS_FIRE]:
		var signs := 0
		for t in range(base_indices.size(), indices.size(), 3):
			var i := indices[t]
			if uv[i].x != Models.MORPH + Models.LIT_SIGN:
				continue
			var a := _bus_vertex(vertices, arrays, shape, i)
			var b := _bus_vertex(vertices, arrays, shape, indices[t + 1])
			var c := _bus_vertex(vertices, arrays, shape, indices[t + 2])
			if (b - a).cross(c - a).length_squared() > 1e-10:
				signs += 1
		if (signs > 0) != (shape != Models.BUS_FIRE):
			problems.append("night sign: shape %d has %d visible sign triangles" % [shape, signs])


func _bus_vertex(vertices: PackedVector3Array, arrays: Array, shape: int, index: int) -> Vector3:
	if shape == Models.BUS_ARTIC:
		return vertices[index]
	var data: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0 + shape - 1]
	var offset := index * 4
	return Vector3(data[offset], data[offset + 1], data[offset + 2])


func _check_hub_clock(digest: PackedStringArray) -> void:
	var cases := [[22.4, -1], [22.5, 0], [23.05, 1], [0.1, 3], [4.5, 12], [4.66, -1], [5.0, -1], [12.0, -1], [14.0, -1], [21.9, -1]]
	for c: Array in cases:
		var sl := Buses.slot_at(float(c[0]))
		if int(sl.x) != int(c[1]):
			problems.append("hub at %.2f: slot %d, want %d" % [c[0], int(sl.x), c[1]])
	var age := Buses.slot_at(23.05)
	if absf(age.y - 180.0) > 0.5:
		problems.append("hub at 23:03: %.0f s into the slot, want 180" % age.y)
	var sizes := {}
	var gatherings := 0
	for day in range(1, 8):
		for slot in Buses.SLOTS:
			var plan := Buses.ring_plan(day, slot)
			gatherings += 1
			if str(plan) != str(Buses.ring_plan(day, slot)):
				problems.append("ring %d/%d: not the same twice" % [day, slot])
			sizes[plan.size()] = int(sizes.get(plan.size(), 0)) + 1
			if plan.size() < Buses.RING.x or plan.size() > Buses.RING.y:
				problems.append("ring %d/%d: %d buses" % [day, slot, plan.size()])
			for b: Array in plan:
				if float(b[0]) > Buses.ARRIVE or float(b[1]) < Buses.WAIT.x or float(b[1]) > Buses.WAIT.y:
					problems.append("ring %d/%d: a bus %s" % [day, slot, b])
			if Buses.standing(plan, Buses.ARRIVE + 1.0) != plan.size():
				problems.append("ring %d/%d: %d of %d standing at %.0f s" % [day, slot, Buses.standing(plan, Buses.ARRIVE + 1.0), plan.size(), Buses.ARRIVE + 1.0])
			if Buses.standing(plan, Buses.ARRIVE + Buses.WAIT.y + 1.0) != 0:
				problems.append("ring %d/%d: buses still standing after the longest wait" % [day, slot])
	if sizes.size() < 3:
		problems.append("rings: sizes %s (want 5-8 spread)" % sizes)
	digest.append("%d gatherings a night, rings %s" % [Buses.SLOTS, sizes])
	var buses := Buses.new()
	for state: String in ["due", "coming", "parked", "forced"]:
		buses.ring = {}
		buses._last_key = -1
		buses._hub_tick(22.5, 1, Vector2.ZERO, Vector2.ZERO, false)
		buses.ring["forced"] = state == "forced"
		if state in ["coming", "parked"]:
			buses.ring["buses"][0]["state"] = state
		buses._now = 30.0
		buses._hub_tick(23.0, 1, Vector2.ZERO, Vector2.ZERO, false)
		var expected := 101 if state == "due" else 100
		if int(buses.ring["key"]) != expected:
			problems.append("hub: the next slot should %s a %s ring" % ["replace" if state == "due" else "keep", state])
	buses.free()


func _check_places(g: LaneGraph, data: Dictionary, digest: PackedStringArray) -> void:
	var bays := Buses.hub_bays(g)
	var east := 0
	for b: Dictionary in bays:
		var at: Vector3 = b["at"]
		east += int(b["east"])
		if Vector2(at.x, at.z).distance_to(Buses.HUB) > 85.0:  # the 18 m articulated buses stand 20 m apart
			problems.append("hub bay at %.0f, %.0f: %.0f m from the hub" % [at.x, at.z, Vector2(at.x, at.z).distance_to(Buses.HUB)])
		if g.e_class[int(b["e"])] > 1:
			problems.append("hub bay on a class %d edge" % g.e_class[int(b["e"])])
	for i in bays.size():
		for j in range(i + 1, bays.size()):
			var a: Vector3 = bays[i]["at"]
			var c: Vector3 = bays[j]["at"]
			if a.distance_to(c) < 12.5:
				problems.append("hub bays %d and %d %.1f m apart" % [i, j, a.distance_to(c)])
	if bays.size() != 8 or east != 4:
		problems.append("hub: %d bays (%d eastbound), want 8 (4)" % [bays.size(), east])
	var sh: Array = data["shelters"]
	var n := 0
	var hub_stop := false
	var off_kerb := 0
	for i in range(0, sh.size() - 2, 3):
		var st := Buses.stop_from(g, Vector2(float(sh[i]), float(sh[i + 1])))
		if st.is_empty():
			continue
		n += 1
		if float(st["out"]) > 3.5:
			off_kerb += 1  # G8: the shelter stands past the kerb lane's edge by more than the bake's furthest try
		var e: int = st["e"]
		if g.e_class[e] > 1:
			problems.append("stop at %s on a class %d edge" % [st["at"], g.e_class[e]])
		if (st["at"] as Vector2).distance_to(Buses.HUB) < 40.0:
			hub_stop = true
	if off_kerb * 8 > n:
		problems.append("bus stops: %d of %d shelters stand more than 3.5 m past the kerb lane (tools/snap_props.py)" % [off_kerb, n])
	if n < 100 or not hub_stop:
		problems.append("bus stops: %d of %d shelters (the hub's %s)" % [n, sh.size() / 3, hub_stop])
	# Sector by sector from the index's list: the same stops as all shelters at once, none before its sector.
	var whole := Buses.new()
	whole.graph = g
	whole.setup({"shelters": sh})
	var parts := Buses.new()
	parts.graph = g
	parts.setup({"shelter_footprints": sh})
	if not parts.stops.is_empty():
		problems.append("bus stops: %d before any sector is in" % parts.stops.size())
	for key: Vector2i in parts._shelters:
		var root := Node3D.new()
		root.name = "s_%d_%d" % [key.x, key.y]
		parts.on_sector_ready(root)
		root.free()
	if Buses.SECTOR != float(load("res://scripts/map_builder.gd").SECTOR):
		problems.append("bus stops: SECTOR %.0f is not the map's" % Buses.SECTOR)
	if parts.stops.size() != whole.stops.size() or whole.stops.is_empty():
		problems.append("bus stops: %d with every sector in, %d from the whole list" % [parts.stops.size(), whole.stops.size()])
	whole.free()
	parts.free()
	digest.append("hub 8 bays, %d bus stops of %d shelters" % [n, sh.size() / 3])


## The mapped shelter on the Andersa tram island is replaced by the landmark canopy.
func _check_removed_shelter(g: LaneGraph, data: Dictionary) -> void:
	var at := Vector2(-1576.7, -1183.8)
	var city := MapBuilder.new()
	city._marks = Landmarks.new(city, data)
	var rows: Array = data["shelters"]
	var open := MapBuilder._open_prop_rows(rows, city._marks.prop_free)
	var stop := Buses.stop_from(g, at)
	if rows.size() <= open.size() or stop.is_empty():
		problems.append("Andersa fixture needs a removed shelter in range of a road lane")
	# The prebuilt index stores packed platforms but no landmark builder object.
	var saved_city := MapBuilder.new()
	saved_city.index_data = {"platforms": data["platforms"].duplicate(true), "shelter_footprints": rows}
	IndexPack.pack(saved_city.index_data)
	var scene := PackedScene.new()
	if scene.pack(saved_city) != OK:
		problems.append("Andersa fixture could not pack its prebuilt index")
		saved_city.free()
		city.free()
		return
	saved_city.free()
	var prebuilt := scene.instantiate() as MapBuilder
	for path: String in ["whole", "runtime", "prebuilt"]:
		var buses := Buses.new()
		buses.map = prebuilt if path == "prebuilt" else city
		buses.graph = g
		buses.setup({"shelters": rows} if path == "whole" else prebuilt.index_data)
		if path != "whole":
			var sector := Node3D.new()
			var key := Vector2i((at / Buses.SECTOR).floor())
			sector.name = "s_%d_%d" % [key.x, key.y]
			buses.on_sector_ready(sector)
			sector.free()
		if buses.stops.any(func(row: Dictionary) -> bool: return (row["at"] as Vector2).distance_to(at) < 0.1):
			problems.append("traffic buses serve the removed Andersa shelter (%s)" % path)
		buses.free()
	prebuilt.free()
	city.free()


func _check_people(digest: PackedStringArray) -> void:
	var most := 0
	for key in 400:
		for h in range(0, 24):
			var p := Buses.stop_people(key * 7919, float(h) + 0.5)
			var day := float(h) + 0.5 >= Buses.DAY_FROM and float(h) + 0.5 < Buses.DAY_TO
			if (day and (p < 2 or p > 5)) or (not day and p != 0):
				problems.append("stop %d at %d:30: %d people" % [key, h, p])
				return
			most = maxi(most, p)
	var b: Buses = Buses.new()
	var w := Fakes.Walkers.new()
	b.walkers = w
	root.add_child(b)
	root.add_child(w)
	for k in 6:
		b.stops.append({"at": Vector2(100.0 + k * 20.0, 0.0), "key": k * 977 + 5, "side": Vector2.UP, "e": 0, "s": 0.0})
	b._pick_stops(Vector2(120.0, 0.0))
	var by_day := 0
	for h in [7.5, 8.0, 12.0, 16.0, 17.0]:
		b._stop_figures(h)
		by_day = maxi(by_day, w.stops.size())
		if w.stops.size() > Buses.WAIT_SLOTS or w.stops.size() < b._near.size():
			problems.append("stop figures at %.1f: %d for %d stops (cap %d)" % [h, w.stops.size(), b._near.size(), Buses.WAIT_SLOTS])
	# Under the shelter, clear of its frame and of each other, whatever the crowd (F, 31 Dec 2026:
	# people merged with one another and with the red posts). The frame: end posts 2.13 m either way
	# along, front posts 0.78 m out; the bench 0.43 m back.
	for full in range(1, 6):
		var spots: Array[Vector2] = []
		for k in full:
			var q := Vector2(Buses.wait_along(k, full), Buses.wait_depth(k))
			if absf(q.x) > 1.75 or q.y + 0.05 > 0.55 or q.y - 0.05 < -0.25:
				problems.append("stop of %d: waiting person %d at %s is in the shelter's frame or bench" % [full, k, q])
			for o in spots:
				if o.distance_to(q) < 0.8:
					problems.append("stop of %d: two waiting people %.2f m apart" % [full, o.distance_to(q)])
			spots.append(q)
	b._stop_figures(23.0)
	if not w.stops.is_empty():
		problems.append("stop figures at 23:00 with no ring: %d" % w.stops.size())
	b.free()
	w.free()
	digest.append("stops 2-5 people by day, ≤ %d waiting figures (%d seen)" % [Buses.WAIT_SLOTS, by_day])


## A stop with waiting figures gets a moving opportunity through the real HUD,
## dialogue and director. The occupied pool also owns the line's lifetime.
func _check_passing_stop(digest: PackedStringArray) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(844, 390)
	view.own_world_3d = true
	root.add_child(view)
	var hud := Hud.new()
	var cam := Camera3D.new()
	view.add_child(hud)
	view.add_child(cam)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.rotation_degrees.x = -4.0
	cam.fov = 56.0
	var speech := Bubbles.new()
	speech.pt = hud.pt
	speech.project = cam.unproject_position
	speech.kmh = func() -> float: return 40.0
	hud.add_speech(speech)
	speech.set_process(false)
	var dialogue := Dialogue.new()
	dialogue.bubbles = speech
	view.add_child(dialogue)
	var buses := Buses.new()
	var walkers := Fakes.Walkers.new()
	view.add_child(walkers)
	view.add_child(buses)
	buses.walkers = walkers
	buses.dialogue = dialogue
	var car := [Vector3(0.0, 0.0, -80.0)]
	hud.bind_street_camera(cam, func() -> Vector3: return car[0], speech.project)
	hud.set_street_zoom(true, false, true, true)
	hud.set_speed(40)
	hud.messages.driven = Messages.NEW_PLAYER_S
	cam.position = car[0] + Vector3(0, 1.35, 0.55)
	cam.force_update_transform()
	await process_frame
	buses.stops.append({"at": Vector2(11.0, -40.0), "key": 5, "side": Vector2.RIGHT})
	buses._pick_stops(Vector2.ZERO)
	buses._stop_figures(12.0)
	buses._stop_bubble(Vector2(0.0, -80.0), 40.0, false, 12.0)
	car[0] = Vector3.ZERO
	cam.position = Vector3(0, 1.35, 0.55)
	cam.force_update_transform()
	buses._stop_figures(23.0)
	buses._stop_bubble(Vector2.ZERO, 40.0, false, 23.0)
	if speech.count() != 0 or not buses._passed_bubbles.is_empty():
		problems.append("a rear or empty bus stop took the passing slot")
	buses._stop_figures(12.0)
	buses._stop_bubble(Vector2.ZERO, 40.0, false, 12.0)
	var rows := speech.layout()
	if rows.size() != 1 or (rows[0][3].para as TextParagraph).get_line_count() != 1:
		problems.append("occupied bus stop did not speak readably at 40 km/h")
	buses._stop_figures(23.0)
	speech._frame(0.0)
	if speech.count() != 0:
		problems.append("the empty stop kept speaking")
	speech.chatter.clock += 60.0
	hud.messages.tick(60.0, Messages.FREE, 40.0)
	buses._now += Buses.BUBBLE_GAP + 1.0
	buses._stop_figures(12.0)
	buses._stop_bubble(Vector2.ZERO, 40.0, false, 12.0)
	if speech.count() != 0:
		problems.append("repeat pass ignored the stop's own cooldown")
	view.free()
	digest.append("40 km/h pass, rear and empty stops, repeat cooldown")


func _check_horn(digest: PackedStringArray) -> void:
	var b: Buses = Buses.new()
	var w := Fakes.Walkers.new()
	b.walkers = w
	b.vehicle = func() -> Array: return veh
	root.add_child(b)
	root.add_child(w)
	var times := [0.0, 0.2, 0.59, 0.6, 0.65, 1.3, 5.0]
	var ok: Array = []
	for t: float in times:
		b._now = t
		ok.append(b.honk())
	if ok != [true, false, false, true, false, true, true] or b.honks != 4 or w.startled != 4:
		problems.append("horn: %s, %d honks, %d startles" % [ok, b.honks, w.startled])
	if not Buses.horn_ok(10.0, 9.375) or Buses.horn_ok(10.0, 9.5):
		problems.append("horn_ok: the gap is not %.1f s" % Buses.HORN_GAP)
	b.free()
	w.free()
	digest.append("horn once per %.1f s" % Buses.HORN_GAP)


func _check_horn_reaction() -> void:
	var walkers := preload("res://scripts/pedestrians.gd").new()
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	root.add_child(walkers)
	walkers.set_process(false)
	await walkers.setup(map, null, null, {"paths":[{"k":"foot", "p":[0,0,100,0], "w":3.0}]})
	walkers._spawn_on(0, 8.0, Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2(100, 100), true, 1.0)
	var slot := walkers._alive.find(1)
	if slot < 0:
		problems.append("horn reaction fixture has no walker")
	else:
		walkers._dir[slot] = -1
		var reactions := [0]
		walkers.person_disturbed.connect(func(): reactions[0] += 1)
		var bus := Buses.new()
		bus.walkers = walkers
		bus.vehicle = func(): return [Vector3.ZERO, 15.0, false]
		bus.honk()
		if reactions[0] != 1 or walkers._dir[slot] != 1:
			problems.append("an actual horn startle did not reach the road safety observer")
		bus.free()
	walkers.free()
	map.free()


func _check_eggs(digest: PackedStringArray) -> void:
	var wallet: Wallet = Wallet.new()
	wallet.persistent = false
	root.add_child(wallet)
	var book: EggBook = EggBook.new()
	book.wallet = wallet
	root.add_child(book)
	if not book.load_eggs():
		problems.append("no data/eggs.json")
		return
	for id in ["e23", "e24", "e25"]:
		var e: Dictionary = book.eggs[book.by_id[id]]
		if e.has("waits") or str(e["trigger"].get("kind", "")) != "event":
			problems.append("%s: not an event trigger (%s)" % [id, e["trigger"]])
	var s := {"pos": Vector3(Buses.HUB.x, 0.0, Buses.HUB.y), "hour": 1.5, "kmh": 0.0, "look": "Night"}
	# E23: the moment's rule, then the find.
	if not Buses.hub_moment(Buses.HUB, false, 5) or Buses.hub_moment(Buses.HUB, false, 4) \
			or Buses.hub_moment(Buses.HUB, true, 7) or Buses.hub_moment(Buses.HUB + Vector2(70, 0), false, 7):
		problems.append("E23: the hub moment's rule")
	var r0: int = wallet.respect
	var first := [book.fire("e23", s), book.fire("e23", s)]
	var r1: int = wallet.respect
	var e24 := [book.fire("e24", s), book.fire("e24", s)]
	var r2: int = wallet.respect
	if not Buses.race_won(true, 2, 2) or Buses.race_won(true, 2, 3) or Buses.race_won(false, 2, 2):
		problems.append("E25: the race's rule")
	var e25 := [book.fire("e25", s), book.fire("e25", s)]
	var r3: int = wallet.respect
	if first != [true, false] or r1 - r0 != 30:
		problems.append("E23: fired %s, +%d respect (want once, +30)" % [first, r1 - r0])
	if e24 != [true, false] or r2 - r1 != 15:
		problems.append("E24: fired %s, +%d respect (want once, +15)" % [e24, r2 - r1])
	if e25 != [true, false] or r3 - r2 != 30:
		problems.append("E25: fired %s, +%d respect (want once, +30)" % [e25, r3 - r2])
	book.free()
	wallet.free()
	digest.append("E23 E24 E25 once each (+%d respect)" % (r3 - r0))


## G8: the service rules (buses.gd): a stand lasts 8-12 s, a stop is only served from 14-90 m ahead by
## day and not twice within SERVE_GAP, 1-3 step off and at most 2 of the waiting board; the figure
## slots hold the waiting and the passengers apart.
func _check_service(digest: PackedStringArray) -> void:
	var lo := 1000.0
	var hi := 0.0
	for k in 300:
		var d := Buses.dwell_for(k * 7919, k % 8, k % 5)
		lo = minf(lo, d)
		hi = maxf(hi, d)
	if lo < Buses.DWELL.x or hi > Buses.DWELL.y or hi - lo < 1.0:
		problems.append("dwell %.1f-%.1f s, want %.0f-%.0f s varying" % [lo, hi, Buses.DWELL.x, Buses.DWELL.y])
	if not Buses.serve_ok(40.0, 200.0, 12.0) or Buses.serve_ok(5.0, 200.0, 12.0) or Buses.serve_ok(120.0, 200.0, 12.0) \
			or Buses.serve_ok(40.0, 60.0, 12.0) or Buses.serve_ok(40.0, 200.0, 23.0) or Buses.serve_ok(40.0, 200.0, 3.0):
		problems.append("serve_ok: the window, the gap or the day's hours are wrong")
	for k in 200:
		var waiting := k % 6
		var pax := Buses.passengers(k * 977, k % 8, k % 4, waiting)
		if pax.x < Buses.ALIGHT.x or pax.x > Buses.ALIGHT.y or pax.y < 0 or pax.y > Buses.BOARD_MAX or pax.y > waiting:
			problems.append("passengers %s for %d waiting" % [pax, waiting])
			return
		if waiting <= 3 and waiting > 0 and pax.y >= waiting:
			problems.append("everyone boarded from %d waiting" % waiting)
			return
	if Buses.WAIT_SLOTS + Buses.ALIGHT.y > Pedestrians.STOPS:
		problems.append("stop slots: %d waiting + %d passengers > %d" % [Buses.WAIT_SLOTS, Buses.ALIGHT.y, Pedestrians.STOPS])
	digest.append("service: stands %.1f-%.1f s, %d-%d step off, ≤ %d board" % [lo, hi, Buses.ALIGHT.x, Buses.ALIGHT.y, Buses.BOARD_MAX])


## Simultaneous buses share the pool without sharing ownership of a passenger figure.
func _check_session_slots() -> void:
	var b := Buses.new()
	var walkers := Fakes.Walkers.new()
	b.walkers = walkers
	for i in 3:
		var d := Traffic.Driver.new()
		d.slot = i
		var at := Vector2(20.0 * i, 0.0)
		d.pos = Vector3(at.x, 0.0, at.y)
		var key := -1
		for candidate in 128:
			if Buses.passengers(candidate, i, 1, 0).x == 3:
				key = candidate
				break
		if key < 0:
			problems.append("service: fixture could not find a three-passenger bus")
			b.free()
			walkers.free()
			return
		b.stops.append({"key": key, "at": at, "side": Vector2.DOWN})
		b._near.append(i)
		b._begin_session(d, i)
	b._now = 2.3
	b._session_tick()
	var first: Array = b.sessions[0]["off"]
	var second: Array = b.sessions[1]["off"]
	var slots := {}
	for f: Dictionary in first + second:
		slots[f["slot"]] = true
	if slots.size() != first.size() + second.size() or not (b.sessions[2]["off"] as Array).is_empty():
		problems.append("service: overlapping buses used the same alighting slots")
	var next_bus: Traffic.Driver = b.sessions[0]["d"]
	b._end_session(0)
	for f: Dictionary in second:
		if not walkers.stops.has(f["slot"]):
			problems.append("service: ending the first stop erased the second bus's passengers")
			break
	b._now = 30.0
	b._session_tick()
	b._begin_session(next_bus, 0)
	b._now += 2.3
	b._session_tick()
	b._end_session(0)
	for f: Dictionary in b.sessions[-1]["off"]:
		if not walkers.stops.has(f["slot"]):
			problems.append("service: a completed alighting passenger erased a reused slot")
			break
	b.free()
	walkers.free()


## Moving into range of another stop must lay it out while the first stop owns boarding slots.
func _check_boarding_layout() -> void:
	var b := Buses.new()
	var walkers := Fakes.Walkers.new()
	b.walkers = walkers
	b.stops.assign([
		{"key": 0, "at": Vector2.ZERO, "side": Vector2.DOWN},
		{"key": 0, "at": Vector2(20.0, 0.0), "side": Vector2.DOWN},
	])
	b._near.assign([0])
	b._stop_figures(12.0)
	var figures: Array = b._wait_fig[0]
	var d := Traffic.Driver.new()
	b._begin_session(d, 0)
	b._now = 3.1
	b._session_tick()
	var positions := walkers.stops.duplicate()
	b._near.assign([1, 0])
	b._stop_figures(12.0)
	if b._wait_fig.get(1, []).is_empty():
		problems.append("service: a second stop never got figures while the first was boarding")
	for f: Array in figures:
		var slot := int(f[0])
		if walkers.stops.get(slot) != positions.get(slot):
			problems.append("service: laying out a second stop moved a figure reserved by boarding")
	if not b._figures_sig.is_empty():
		problems.append("service: the layout cached a partial plan during boarding")
	b._now = 30.0
	b._session_tick()
	b._stop_figures(12.0)
	if b._figures_sig.is_empty() or (b._wait_fig[0] as Array).size() >= figures.size():
		problems.append("service: boarding ended without laying out the smaller crowd")
	b.free()
	walkers.free()


## At High, a bus 150 m ahead still belongs to the picture, whether driving or parked.
func _check_visible_bays() -> void:
	var map := Fakes.FlatMap.new()
	var g := LaneGraph.new({"nodes": [0.0, 0.0, 600.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 600.0, 0.0], "k": "primary", "n": 1, "lw": 3.25,
				"o": 1.6, "v": 13.9, "s0": 1.0, "s1": 599.0}]}, map)
	var b := Buses.new()
	var cam := Camera3D.new()
	var traffic := Traffic.new()
	for node: Node in [map, cam, traffic]:
		root.add_child(node)
	cam.rotation.y = -PI * 0.5
	cam.position.y = 2.0
	await traffic.setup(g, map, cam, {})
	traffic.set_process(false)
	traffic.set_physics_process(false)
	var level := Tiers.level
	Tiers.level = Tiers.HIGH
	traffic.street_view = true
	traffic._update_view()
	b.graph = g
	b.map = map
	b.traffic = traffic
	b.bays = [{"at": Vector3(150.0, 0.0, 1.6), "e": 0, "s": 150.0, "lane": 0, "yaw": -PI * 0.5, "pull": 0.0}]
	var d := traffic.add_bus(0, 0, 150.0)
	d.visible = traffic.on_screen(d.pos, d.size.y)
	if b._recruit() != null:
		problems.append("night bus: recruited a bus within High's clear street view")
	traffic.remove(d)
	var arriving := {"d": null, "slot": -1, "state": "due"}
	b._bring(0, arriving, false)
	if arriving["state"] == "parked":
		problems.append("night bus: appeared in a visible bay")
	if arriving["d"] != null:
		traffic.remove(arriving["d"])
	cam.rotate_y(PI)
	traffic._update_view()
	d = traffic.add_bus(0, 0, 150.0)
	d.visible = traffic.on_screen(d.pos, d.size.y)
	if b._recruit() != d:
		problems.append("night bus: could not recruit a bus with the camera turned away")
	arriving = {"d": null, "slot": -1, "state": "due"}
	b._bring(0, arriving, false)
	if arriving["state"] != "parked":
		problems.append("night bus: could not park in a bay outside the picture")
	if arriving["d"] != null:
		traffic.remove(arriving["d"])
	_hub_departure(b)
	Tiers.level = level
	for node: Node in [b, traffic, cam, map]:
		node.free()


## The game's clock rolls past several slots while a parked bus still has its real-time wait.
func _hub_departure(b: Buses) -> void:
	b.bays[0]["east"] = true
	b._palm = Vector2(600.0, 0.0)
	var book := EggBook.new()
	book.load_eggs()
	b.egg_book = book
	var first_key := -1
	var cut_short := false
	for second in 301:
		var hour := Buses.SLOT_FIRST + second * 30.0 / 3600.0
		b._now = float(second)
		b._hub_tick(fmod(hour, 24.0), 1 + int(hour >= 24.0), Buses.HUB, Buses.HUB, false)
		if second == 0:
			first_key = int(b.ring.get("key", -1))
		if second > 55 and second < int(Buses.WAIT.x):
			cut_short = cut_short or int(b.ring.get("key", -1)) != first_key or b.standing_now() == 0
	if cut_short or b.race.is_empty():
		problems.append("LS01 the next slot must let the waiting bus depart naturally and start the race")
	b.egg_book = null
	book.free()


## F 2026-12-17 (buses "stuck in the middle of the road"), on the real lane graph with a stalled car:
##   1. a bus (any town car) that has stood KNOT_STILL s behind a car that never moves, with no red
##      ahead and in view, drives through it (`knots_broken`), and not before: a queue is a queue;
##   2. a bus sent to a stop that cannot get into the street's kerb lane does not stand in an inner
##      lane: it gives the stop up (traffic.gd BUS_LANE_LAST).
func _check_stuck(data: Dictionary, digest: PackedStringArray) -> void:
	var map := Fakes.FlatMap.new()
	root.add_child(map)
	var g := LaneGraph.new(data["graph"], map)
	var e := -1
	for k in g.e_a.size():
		if g.e_class[k] == 0 and g.e_lanes[k] >= 2 and g.e_len[k] > 160.0 and g.e_stops[k].is_empty() and not g.e_access[k]:
			e = k
			break
	if e < 0:
		problems.append("stuck bus: no long street with two lanes and no light")
		return
	var at := g.point_at(e, g.e_s0[e] + 70.0, 0.0)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 80.0
	root.add_child(cam)
	var basis := Basis(Vector3.UP, deg_to_rad(45.0)) * Basis(Vector3.RIGHT, deg_to_rad(-45.0))
	cam.global_transform = Transform3D(basis, Vector3(at.x, 0.0, at.y) + basis.z * 80.0)
	var t := Traffic.new()
	root.add_child(t)
	await t.setup(g, map, cam, {})
	t.set_process(false)
	t.set_physics_process(false)
	t.spawning = false
	t.player_on_road = false
	t.player_pos = Vector3(at.x + 9000.0, 0.0, at.y)
	var lane := g.e_lanes[e] - 1
	var wall := t.add_car(e, lane, g.e_s0[e] + 70.0, 0, Color.WHITE)
	wall.held = true
	var bus := t.add_bus(e, lane, g.e_s0[e] + 40.0)
	if wall == null or bus == null:
		problems.append("stuck bus: no car or bus from the pools")
		return
	var early := false
	var through := -1.0
	var clock := 0.0
	while clock < 100.0:
		t._process(1.0 / 30.0)
		clock += 1.0 / 30.0
		if clock < Traffic.KNOT_STILL and bus.s > wall.s:
			early = true
		if through < 0.0 and bus.s > wall.s + 6.0 and bus.edge == e:
			through = clock
	if early:
		problems.append("stuck bus: went through the car in front before %.0f s" % Traffic.KNOT_STILL)
	if through < 0.0 or t.knots_broken < 1:
		problems.append("stuck bus: still behind a stalled car after 100 s (knots broken %d)" % t.knots_broken)
	# 2. a stop the bus cannot reach the kerb lane for.
	for k in 6:
		var side := t.add_car(e, lane, g.e_s0[e] + 108.0 + 9.0 * k, 0, Color.WHITE)
		side.held = true
	var inner := t.add_bus(e, 0, g.e_s0[e] + 95.0)
	var line := g.e_s0[e] + 140.0
	var seen_halting := false
	t.send_to_stop(inner, e, line, g.distances_to(g.e_b[e], 400.0), 10.0, 0.9)
	clock = 0.0
	while clock < 40.0 and inner.edge == e:
		t._process(1.0 / 30.0)
		clock += 1.0 / 30.0
		if inner.halting and inner.lane < g.e_lanes[e] - 1:
			seen_halting = true
	if seen_halting:
		problems.append("stuck bus: stood at a stop in lane %d of %d" % [inner.lane, g.e_lanes[e]])
	digest.append("a stalled car in view is driven through after %.0f s (%.0f s here), no stop stood in an inner lane" % [Traffic.KNOT_STILL, through])
	for n: Node in [t, cam, map]:
		n.free()


## Move the car to the Palm during a real bus race, with a water tow still pending.
func _map_jump(graph: LaneGraph) -> void:
	var game := JumpGame.new()
	game.graph = graph
	game.map = DryMap.new()
	game.car = Main.Car.new()
	root.add_child(game.car)
	game.buses = Buses.new()
	var b: Buses = game.buses
	b.graph = graph
	b.traffic = Traffic.new()
	b._palm = Vector2(0.0, 50.0)
	var wallets := Wallet.new()
	wallets.persistent = false
	var book := EggBook.new()
	book.wallet = wallets
	book.load_eggs()
	b.egg_book = book
	b.probe = func() -> Dictionary: return {"pos": game.car.global_position, "hour": 1.5, "kmh": 0.0, "look": "Night"}
	var bus := Traffic.Driver.new()
	bus.kind = Traffic.Kind.BUS
	bus.active = true
	bus.slot = 6
	bus.in_conn = true
	b._start_race(bus)
	game.car.in_water = true
	game.car.water_tow_wait = Main.TOW_DELAY
	game._teleport_from_map(b._palm)
	b._race_tick(Vector2(game.car.global_position.x, game.car.global_position.z), false)
	if wallets.respect != 0 or bus.persistent or not b.race.is_empty():
		problems.append("B-15 jumping to the Palm awards the night-bus race (+%d respect)" % wallets.respect)
	if game.car.in_water or game.car.water_tow_wait >= 0.0:
		problems.append("B-16 a successful map jump leaves the car sunk or the water tow armed")
	for node: Node in [b.traffic, b, book, wallets, game.car, game.map, game]:
		node.free()


## Every requested map point is a free dry lane, so the real jump can run without a city.
class JumpGame extends Main:
	func _lane_spot(at: Vector3, yaw: float) -> Array:
		return [at, yaw]

	func _free_car_spot(at: Vector3, _yaw: float) -> Vector3:
		return at


class DryMap extends Fakes.FlatMap:
	func in_water(_x: float, _z: float, _y: float) -> bool:
		return false
