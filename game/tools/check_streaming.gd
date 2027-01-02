extends SceneTree
## Loop 3c: the city in sectors is the city it was (docs/DEMO.md 2.4, risks 2 and 3).
##
## (c) identity: builds the city whole (map_builder.gd `build`, from centrum.json) and every
##     sector from its file (`build_sector`), and compares them: each 256 m tile's ground and
##     building meshes (every vertex, normal, colour and UV), each 512 m tile's MultiMeshes
##     (every instance), the colliders' faces, the roof and picking grids and the landmark cards.
## parked requires a refreshed bake and readable MultiMesh buffers. parked-legacy checks runtime
## slots and compatibility with an older untagged bake, including under the headless renderer.
## tangents checks the saved city meshes and proxies against the materials that draw them.
## (a) pixels: renders SPOTS (10, five of them on sector borders: kerbs and markings, a bridge
##     deck over the river, the water, the stadium) in the real game twice, with --monolithic
##     and with the prebuilt sectors streamed (the car jumps to each spot, --spots), the same
##     frames, no traffic, a fixed time and weather; counts the pixels that differ (any channel)
##     at the phone's 2868 x 1320; at most MAX_CHANGED of them per spot.
## (b) soak: the game with --stream-soak (the car on autopilot over every sector, the view
##     widening and narrowing, the helicopter for the last third), --fixed-fps 60: no frame may
##     miss the car's sector or a sector the view needs, the main thread's streaming time a
##     frame (99th percentile of the frames that streamed) at most BUDGET_MS, and no frame that
##     streamed over 33 ms. Prints the numbers.
## (d) passes (loop 3d-2b): the helicopter at its highest and fastest west to east across the map,
##     and the car at 45 m/s (162 km/h) in its widest view east to west (--stream-pass): no frame may
##     miss a sector the view needs (the look-ahead's job), none load at once; prints the slowest
##     frame while a sector loaded (the pieces one a frame: no load-end hitch) against the median.
##     The loading fix (2026-10-31) adds five: heli-low (the helicopter at 45 m, full speed, four
##     turns) and switch (the car at 45 m/s, then the helicopter): as strict; start (the helicopter
##     off at once from the first frame, no waiting for the ring), look (looks at targets 0.6-3 km
##     off, as a new rescue or delivery target gets) and jump (the car put somewhere new, as a tow
##     does): no frame may show proxies over PROXY_SHARE of the view's ground (a proxy close up),
##     jump may load at once. Each prints the frames with a proxy in the view, the nearest's
##     distance from the view's centre and the most of the view's ground they covered.
## stats and oracle run headless. The pixel and mesh checks need a renderer.
##   godot --headless --path game --script res://tools/check_streaming.gd --quit-after 1000 -- --nosave --only=oracle
##   godot --path game --resolution 1280x720 --script res://tools/check_streaming.gd
##       [-- --only=stats,oracle,identity,blocks,parked,parked-legacy,tangents,pixels,soak,pass --passes=heli,car,... --soak=MINUTES --keep=DIR --size=WxH
##       --barriers=classic|typed|panels (W2, W4: the whole city, the sectors and the game runs in that look; bake
##       the prebuilt city in it first)]
## Prints `check_streaming: OK` (exit 0) or the problems (exit 1). --soak=15 is the 15-minute
## run (docs/DEVELOPMENT.md "Sectors and streaming"); tools/verify.sh runs 3 minutes.

const MapBuilder := preload("res://scripts/map_builder.gd")
const HouseRelief := preload("res://scripts/house_relief.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const Models := preload("res://scripts/models.gd")
const Solidity := preload("res://scripts/solidity.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const SoftThings := preload("res://scripts/soft_things.gd")
const BakeCity := preload("res://tools/bake_city.gd")
const BlockCity := preload("res://scripts/block_city.gd")
const Tiers := preload("res://scripts/tiers.gd")
const ErrorTrap := preload("res://scripts/error_trap.gd")
## x, z, heading (degrees: the camera looks that way): the spawn, then sector borders.
const SPOTS := [
	[-911.6, 278.6, 0.0],     # the spawn (Plac Defilad), inside sector -2,0
	[-512.0, 360.0, 90.0],    # x = -512: Nowy Świat's kerbs, islands and markings
	[-1000.0, 512.0, 0.0],    # z = 512: Al. Jerozolimskie's markings by Centralna
	[-1536.0, 690.0, 45.0],   # x = -1536: a deck and the markings by Dworzec Ochota
	[512.0, 0.0, 60.0],       # four sectors' corner: Most Poniatowskiego's viaduct, tram, footways
	[1024.0, -170.0, 72.0],   # x = 1024: the bridge's deck over the river (water, AO, piers)
	[1536.0, -190.0, 120.0],  # x = 1536: the bridge's east end, Rondo Waszyngtona
	[512.0, -740.0, 0.0],     # x = 512: Most Świętokrzyski's deck and the boulevards
	[1024.0, -880.0, 180.0],  # x = 1024, the map's north: the river's edge
	[1536.0, -560.0, 200.0],  # x = 1536, z = -512: Stadion Narodowy across two borders
]
const MAX_CHANGED := 0.005
## Loop 3d-1: per-spot limits where a spot's differences are known and judged (spot number: share).
## Spot 8 (Most Świętokrzyski's west end and the boulevards): 0.79 % of the pixels differ, 0.14 %
## by more than 8/255. Measured in the game at that view (shots/spot8): the streamed sectors
## (12 loaded) against every sector loaded differ in 0.38 % (0.07 % visible), all single texels
## of lamp-pole and railing shadow edges along the boulevards, nowhere a moved shadow: the sun's
## shadow fits its depth range to the casters it sees, and the reference (the whole city) and the
## sectors after the check's eight jumps see different sets. Nothing a player sees moves.
const SPOT_MAX := {8: 0.01}
const BUDGET_MS := 3.0
const SPOT_FRAMES := 150

var problems: Array[String] = []
## What the OK line says (each part's result).
var notes: Array[String] = []
var only: PackedStringArray = ["oracle", "identity", "blocks", "parked", "tangents", "pixels", "soak", "pass"]
## The passes part (d) runs (--passes=): the strict ones (no frame may miss a sector in the view,
## none load at once) and the loading fix's (no proxy over PROXY_SHARE of the view's ground).
var passes: PackedStringArray = ["heli", "car", "heli-low", "switch", "start", "look", "jump"]
const STRICT := ["heli", "car", "heli-low", "switch"]
const PROXY_SHARE := 0.05
var soak_minutes := 3.0
var keep := ""
var size := Vector2i(2868, 1320)


func _initialize() -> void:
	# W2 of the walls look: --barriers=classic|typed|panels builds the city in that look (the palette's by default).
	Solidity.barrier_look_from(OS.get_cmdline_user_args())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
		elif a.begins_with("--passes="):
			passes = a.trim_prefix("--passes=").split(",")
		elif a.begins_with("--soak="):
			soak_minutes = float(a.trim_prefix("--soak="))
		elif a.begins_with("--keep="):
			keep = a.trim_prefix("--keep=")
		elif a.begins_with("--size="):
			var v := a.trim_prefix("--size=").split("x")
			size = Vector2i(int(v[0]), int(v[1]))
	_run()


func _run() -> void:
	await process_frame
	if only != PackedStringArray(["oracle"]):
		await _runtime_stats()
	if "oracle" in only:
		_selection_oracle()
		_car_sector_drops()
	if "identity" in only:
		_identity()
	if "blocks" in only:
		_blocks_whole()
	if "parked" in only:
		_parked_sectors(false)
	if "parked-legacy" in only:
		_parked_sectors(true)
	if "tangents" in only:
		_prebuilt_tangents()
	if "pixels" in only:
		_pixels()
	if "soak" in only:
		_soak()
	if "pass" in only:
		for kind in passes:
			_pass(kind)
	if problems.is_empty():
		print("check_streaming: OK (%s)" % "; ".join(notes))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("check_streaming: %d problems" % problems.size())
		quit(1)


func _prebuilt_tangents() -> void:
	var paths: Array[String] = ["res://map/proxies.scn"]
	for file in DirAccess.get_files_at("res://map/sectors"):
		if file.begins_with("s_") and file.ends_with(".scn"):
			paths.append("res://map/sectors/".path_join(file))
	if paths.size() == 1:
		problems.append("tangents: no prebuilt sector scenes")
		return
	var surfaces := 0
	var shaders := {}
	for path in paths:
		var packed := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
		if packed == null:
			problems.append("tangents: cannot load " + path)
			continue
		var sector := packed.instantiate() as Node3D
		var uses := BakeCity.mesh_tangent_uses(sector, shaders)
		for mesh: ArrayMesh in uses:
			var keep: PackedByteArray = uses[mesh]
			for i in mesh.get_surface_count():
				surfaces += 1
				var format := mesh.surface_get_format(i)
				if format & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES:
					continue  # the proxies: normal and tangent share their bytes there, nothing to save
				if format & Mesh.ARRAY_FORMAT_TANGENT and not keep[i]:
					problems.append("unused tangents: %s surface %d" % [mesh.resource_path, i])
		sector.free()
	if surfaces == 0:
		problems.append("tangents: no city mesh surfaces found")
	notes.append("%d prebuilt mesh surfaces checked for tangents" % surfaces)


## Leave a sector pending so the counters can be exercised without loading map assets.
class StatsFixture extends SectorStreamer:
	func _poll_worker(_focus: Vector3) -> bool:
		return true


## Keep the missing-sector count in play and collect detailed diagnostics on demand.
func _runtime_stats() -> void:
	var s := StatsFixture.new()
	root.add_child(s)
	s.map = MapBuilder.new()
	s.add_child(s.map)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(640, 360)
	s.add_child(viewport)
	var cam := Camera3D.new()
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	viewport.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 60.0
	var focus := Vector3(200, 0, 200)
	cam.position = focus + Vector3.UP * 200.0
	cam.rotation_degrees.x = -90.0
	await process_frame
	var key := Vector2i.ZERO
	s.keys.append(key)
	s._state[key] = {"s": SectorStreamer.WANTED}
	var car := Vector3(2000, 0, 2000)
	for i in 10:
		s.update(focus, car, cam)
	if not s.stream_usec.is_empty() or not s.frame_usec.is_empty() or not s.busy_usec.is_empty():
		problems.append("D09 ordinary streaming stored %d/%d/%d frame timing samples" % [
				s.stream_usec.size(), s.frame_usec.size(), s.busy_usec.size()])
	if s.missing_frames != 10:
		problems.append("D14 needed 10 missing frames, got %d" % s.missing_frames)
	if s.proxy_share > 0.0:
		problems.append("D14 ordinary streaming measured proxy coverage with capture off")
	for log: bool in [true, false]:
		s.reset_stats()
		s.log = log
		s.capture_stats = not log
		s.update(focus, car, cam)
		var mode := "stream log" if log else "scripted capture"
		if s.stream_usec.size() != 1 or s.frame_usec.size() != 1 or s.busy_usec.size() != 1:
			problems.append("D09 the %s did not record its frame timings" % mode)
		if s.missing_frames != 1 or s.proxy_share < 0.9:
			problems.append("D14 the %s did not measure the visible proxy" % mode)
	s.free()
	notes.append("frame and proxy diagnostics")


## A sloped surface for the screen-centre ray and slot bookkeeping without GPU textures.
class SelectionMaps extends SectorStreamer.CityMaps:
	func _set_table(_key: Vector2i, _value: int) -> void:
		pass


## Use empty sectors and a scripted handover so both scans see exactly the same worker timings.
class SelectionFixture extends SectorStreamer:
	var forced_requests: Array[Vector2i] = []
	var release_requests: Array[Vector2i] = []
	var worker_choice: Variant
	var loading_key: Variant
	var reach_tests := 0
	var centre_calls := 0

	func seed(at: Vector3) -> void:
		map = MapBuilder.new()
		# One sloped plane under every sector: 24 m at the origin, rising to the east and the north.
		map._terrain = {"x0": -8000.0, "z0": -8000.0, "step": 16000.0, "nx": 2, "nz": 2}
		map._t_h = PackedFloat32Array([40.0, 136.0, -88.0, 8.0])
		add_child(map)
		map.city_maps = SelectionMaps.new()
		_sectors = Node3D.new()
		add_child(_sectors)
		capture_stats = true
		for x in range(7, -8, -1):
			for z in range(-4, 4):
				var key := Vector2i(x, z)
				keys.append(key)
				_state[key] = {"s": QUEUED}
				map.sector_heights[key] = Vector2(-15 + z, 35 + posmod(x + z, 4) * 55)
				map.sector_ground[key] = 35.0
				if _in_reach(key, at, CAR_REACH):
					_load_now(key)
		var far_key := Vector2i(7, 0)
		_state[far_key] = {"s": WANTED, "ahead": 2}
		_state[Vector2i(7, -1)]["ahead"] = 1
		loading_key = Vector2i(7, 1)
		_state[loading_key]["s"] = LOADING
		_start_adding(Vector2i(7, 2), Node3D.new())
		_load_now(Vector2i(7, 3))
		_last_focus = at - Vector3(3, 0, 0)
		_focus_vel = Vector3(90, 0, 0)

	func begin_frame() -> void:
		forced_requests.clear()
		release_requests.clear()
		worker_choice = null
		reach_tests = 0
		centre_calls = 0

	func _in_reach(key: Vector2i, at: Vector3, reach: float) -> bool:
		if reach == LOAD_REACH and at == _focus:
			reach_tests += 1
		return super._in_reach(key, at, reach)

	func _view_centre() -> Vector2:
		centre_calls += 1
		return super._view_centre()

	func _make(key: Vector2i) -> void:
		_task_root = Node3D.new()
		_task_root.name = MapBuilder.sector_name(key)

	func _load_now(key: Vector2i) -> void:
		forced_requests.append(key)
		super._load_now(key)

	func _unload(key: Vector2i) -> void:
		release_requests.append(key)
		super._unload(key)

	func _poll_worker(focus: Vector3) -> bool:
		if loading_key != null or _any_adding():
			return true
		var best := INF
		for key in keys:
			if _state[key]["s"] == WANTED:
				var priority: float = _state[key].get("prio", (Vector2(key) + Vector2(0.5, 0.5)).distance_squared_to(
						Vector2(focus.x, focus.z) / SECTOR))
				if priority < best:
					worker_choice = key
					best = priority
		return true

	func advance_worker() -> void:
		if loading_key != null:
			if frame % 4 == 0:
				if _state[loading_key]["s"] == LOADING:
					_load_for_adding(loading_key)
				loading_key = null
			return
		if _any_adding():
			if frame % 3 == 0:
				for key in keys:
					if _state[key]["s"] == ADDING:
						_finish(key)
						break
		elif worker_choice != null:
			loading_key = worker_choice
			_state[loading_key]["s"] = LOADING

	## The exhaustive update from 5dcc8f4b1da5, with an explicit typed assignment for no camera.
	func update_exhaustive(focus: Vector3, car: Vector3, cam: Camera3D) -> void:
		var t0 := Time.get_ticks_usec()
		_focus = focus
		_car = car
		# Astra bug hunt 2026-12-07 D09: keep per-frame timing samples only for a requested capture.
		var capture := log or capture_stats
		if capture:
			frame_usec.append(t0 - _last_tick)
		_last_tick = t0
		frame += 1
		_open_gate()
		if capture and _window_on and frame > WARM_UP:
			_window_max = maxi(_window_max, frame_usec[-1])
		if log:
			if _thread != null:
				_task_ticks.append(t0)
				_task_phases.append(_stamps.duplicate())
			_stamps.fill(0)
		_worked = false
		if load_all:
			if capture:
				stream_usec.append(0)
				busy_usec.append(0)
			return
		var switching := not _switch_keys.is_empty()
		if switching:
			_view_ok = false
			_view_planes = []
		else:
			_switch_source = []
			if cam != null:
				_view_planes = cam.get_frustum()
			else:
				_view_planes = []
			_view_box(cam)
		_look_ahead(focus)
		var focus2 := focus + ahead
		var car_key := MapBuilder.sector_of(car.x, car.z)
		var missing := false
		# The car's own sector must be in, and any within CAR_REACH of it (their colliders): load them
		# now if a jump put the car somewhere new.
		for key in keys:
			if _state[key]["s"] != IN and (key == car_key or _in_reach(key, car, CAR_REACH)):
				missing = true
				forced += 1
				_load_now(key)
				_jump_left = JUMP_FRAMES
		_clock += get_process_delta_time()
		while not _expect.is_empty() and float(_expect[0][1]) < _clock:
			_expect.pop_front()
		var centre := _view_centre()
		var first_waits := false
		if proxies_only:
			if capture:
				stream_usec.append(Time.get_ticks_usec() - t0)
				busy_usec.append(stream_usec[-1] if _worked else 0)
			return
		var in_full := 0
		var shown: Array[Vector2i] = []
		for ki in keys.size():
			var key := keys[ki]
			var st: Dictionary = _state[key]
			if st["s"] == IN or st["s"] == ADDING:
				in_full += 1
			# Loop 3d-2b: the cheap square tests first, the view's only where they don't decide (the
			# view tests were most of the streamer's frame once the look-ahead doubled them).
			# The car's own too (loaded above): it can be far from the focus (a car put somewhere while a venue off the map has the view).
			var near: bool = _in_reach(key, focus, LOAD_REACH) or st["s"] == IN and _in_reach(key, car, CAR_REACH)
			var want := near
			var keep := near or _in_reach(key, focus, KEEP_REACH)
			var seen := false
			# The loading fix: the view's rectangle first (cheap), the planes only for a sector over it.
			if _rect_meets(key, VIEW_KEEP, _view_rect):
				if (not want or st["s"] != IN) and _rect_meets(key, VIEW_GROW, _view_rect) and _in_view(key, VIEW_GROW):
					want = true
					seen = st["s"] != IN and _in_view(key, 0.0)  # in the view itself: it shows its proxy
				if not keep and (want or _in_view(key, VIEW_KEEP)):
					keep = true
			var expected := switching and _switch_keys.has(key)
			var expect_prio := 0.0 if expected else INF
			if expected:
				want = true
				keep = true
			for e: Array in _expect:
				var order: Variant = (e[0] as Dictionary).get(key)
				if order != null:
					expected = true
					expect_prio = minf(expect_prio, float(e[2]) * 100.0 + float(order))
					want = true
					keep = true
			# And where the focus will be: its square, the view moved there. A quarter of the sectors a
			# frame (the answer is seconds ahead; a frame's delay is nothing), kept in between.
			var later: int = st.get("ahead", 0)
			if ahead == Vector3.ZERO:
				later = 0
			elif (ki + frame) % AHEAD_EVERY == 0:
				var ahead_range := _rect_meets(key, VIEW_KEEP, Rect2(_view_rect.position + Vector2(ahead.x, ahead.z), _view_rect.size))
				later = 0
				if _in_reach(key, focus2, LOAD_REACH) or (ahead_range and _in_view(key, VIEW_GROW, _ahead_planes)):
					later = 2
				elif _in_reach(key, focus2, KEEP_REACH) or (ahead_range and _in_view(key, VIEW_KEEP, _ahead_planes)):
					later = 1
			st["ahead"] = later
			want = want or later == 2
			keep = keep or want or later >= 1
			st["want"] = want
			# The loading fix: which wanted sector loads first: one in the view now (nearest the view's
			# centre), then one a coming view needs, then the nearest the focus ahead.
			var mid := Vector2(key) + Vector2(0.5, 0.5)
			if seen:
				st["prio"] = FIRST_SEEN + mid.distance_squared_to(centre / SECTOR)
			elif expected:
				st["prio"] = FIRST_EXPECTED + expect_prio
			else:
				st["prio"] = FIRST_REST + mid.distance_squared_to(Vector2(focus2.x, focus2.z) / SECTOR)
			if want and st["s"] == QUEUED:
				_state[key] = {"s": WANTED, "t0": Time.get_ticks_usec(), "ms": 0.0, "want": true, "prio": st["prio"], "ahead": later}
			elif not keep and st["s"] != QUEUED:
				_unload(key)
			elif seen and st["s"] != IN and _jump_left > 0 and ground_in_view(key, 0.0, 25.0, _view_planes):
				# The loading fix: just after a jump, a sector whose ground is in the view loads at once
				# (the frame of the cut is already a stall: better the city than its proxy for a second).
				forced += 1
				jump_loads += 1
				_load_now(key)
			elif seen and st["s"] != IN:
				missing = true
				# Astra bug hunt 2026-12-07 D14: clipping the proxy footprint is capture-only.
				if capture:
					shown.append(key)
			if _state[key]["s"] == WANTED and float(_state[key].get("prio", FIRST_REST)) < FIRST_REST:
				first_waits = true
			if capture and (not seen or st["s"] == IN):
				st.erase("vis_from")
		if not shown.is_empty():
			_count_proxies(shown)
		if missing:
			missing_frames += 1
		if switching:
			_switch_keys.clear()
		_jump_left = maxi(_jump_left - 1, 0)
		var urgent := missing or first_waits or (_thread != null and _state.has(_task_key) \
				and float(_state[_task_key].get("prio", FIRST_REST)) < FIRST_REST)
		_pieces_per_frame = HURRY_PIECES if hurry else (URGENT_PIECES if urgent else CALM_PIECES)
		_check_abort(first_waits)
		max_loaded = maxi(max_loaded, in_full)
		var t1 := Time.get_ticks_usec()
		# One step a frame: a finished sector handed over (its state applied, its nodes queued), or
		# its queued nodes added within the budget.
		if not _poll_worker(focus):
			_add_nodes(t0)
		var t2 := Time.get_ticks_usec()
		if capture:
			stream_usec.append(t2 - t0)
			busy_usec.append(t2 - t0 if _worked else 0)
		_window_on = capture and (_thread != null or _any_adding())
		if log and t2 - t0 > BUDGET_USEC:
			print("stream: frame %d took %.2f ms (the tests %.2f, loading and adding %.2f)" % [frame, (t2 - t0) / 1000.0,
					(t1 - t0) / 1000.0, (t2 - t1) / 1000.0])


## Compare decisions per key, including queued prediction. Queued priorities cannot reach the worker.
func _selection_difference(old: SelectionFixture, new: SelectionFixture) -> String:
	var defaults := {"s": SectorStreamer.QUEUED, "want": false, "ahead": 0}
	var adding := 0
	for key in old.keys:
		var a: Dictionary = old._state[key]
		var b: Dictionary = new._state[key]
		for field in defaults:
			var default: Variant = defaults[field]
			if a.get(field, default) != b.get(field, default):
				return "%s %s was %s, got %s" % [key, field, a.get(field, default), b.get(field, default)]
		if a["s"] != SectorStreamer.QUEUED and a.get("prio") != b.get("prio"):
			return "%s priority was %s, got %s" % [key, a.get("prio"), b.get("prio")]
		adding += int(b["s"] == SectorStreamer.ADDING)
	if new._adding_count != adding:
		return "adding count was %d, expected %d" % [new._adding_count, adding]
	for field in ["worker_choice", "forced_requests", "release_requests", "missing_frames", "missing_log",
			"proxy_near", "proxy_share", "proxy_share_frames", "proxy_run", "proxy_run_key", "max_loaded",
			"forced", "jump_loads", "_jump_left", "_pieces_per_frame", "_switch_keys", "_switch_source", "_expect"]:
		if old.get(field) != new.get(field):
			return "%s was %s, got %s" % [field, str(old.get(field)), str(new.get(field))]
	return ""


## Cover exact edges and both sides, then moves that change yaw, speed, altitude and focus independently.
func _selection_oracle() -> void:
	var errors := ErrorTrap.new()
	OS.add_logger(errors)
	var start := Vector3(-512, 0, -512)
	var distant := Vector3(2250, 0, -1180)
	var landing := Vector3(-2600, 0, 1250)
	var old := SelectionFixture.new()
	var new := SelectionFixture.new()
	for s in [old, new]:
		root.add_child(s)
		s.seed(start)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(640, 360)
	root.add_child(viewport)
	var camera := Camera3D.new()
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.far = 1550.0
	viewport.add_child(camera)

	# [case, focus, vehicle, camera position, pitch, yaw, ortho size (0 for perspective)]
	var steps: Array[Array] = []
	for offset in [-0.25, 0.0, 0.25]:
		var car := start + Vector3(offset - SectorStreamer.CAR_REACH, 0, offset)
		steps.append(["car reach edge", start, car, Vector3.INF, 0.0, 0.0, 0.0])
	for i in 36:
		var x := 8.0 * (i if i < 18 else 36 - i)
		var at := start + Vector3(x, 0, i * 3.0)
		steps.append(["accelerate, turn, reverse", at, at, at + Vector3(0, 28, 20), -32.0, i * 11.0, 0.0])
	for i in 8:
		steps.append(["stationary yaw", start, start, start + Vector3(0, 35, 0), -35.0, i * 45.0, 0.0])
	for i in 12:
		var at := start + Vector3(i * 12.0, 45.0 + i * 50.0, 0)
		steps.append(["helicopter climb", at, at, at + Vector3(0, 40, 70), -58.0, i * 15.0, 0.0])
	steps.append(["expected shot", start, start, start + Vector3.UP * 200, -90.0, 0.0, 90.0])
	steps.append(["cancel and expire", start, start, start + Vector3.UP * 200, -90.0, 0.0, 90.0])
	steps.append(["lens switch", start, start, distant + Vector3.UP * 200, -75.0, 20.0, 230.0])
	steps.append(["remote camera", start, start, distant + Vector3.UP * 200, -70.0, 20.0, 400.0])
	steps.append(["remote focus", distant, start, distant + Vector3.UP * 200, -70.0, 20.0, 400.0])
	for i in 4:
		steps.append(["race jump", landing, landing, landing + Vector3.UP * 200, -90.0, 0.0, 900.0])
	for i in 48:
		var at := landing + Vector3(i * 0.1, 0, 0)
		steps.append(["settling" if i < 36 else "settled", at, at, at + Vector3.UP * 200, -90.0, 0.0, 60.0])
	steps.append(["upward view", landing, landing, landing + Vector3.UP * 500, 80.0, 0.0, 0.0])
	steps.append(["proxies only", start, start, start + Vector3.UP * 200, -90.0, 0.0, 90.0])
	steps.append(["load all", distant, distant, distant + Vector3.UP * 200, -90.0, 0.0, 90.0])

	var pred_phases := {}
	var asks: Array[Array] = []
	var skipped := old.keys.size()
	var settled_frames := 0
	var seen_samples := 0
	var switch_consumed := false
	var failure := ""
	for step in steps:
		var label: String = step[0]
		var focus: Vector3 = step[1]
		var car: Vector3 = step[2]
		var eye: Vector3 = step[3]
		var lens: Camera3D = camera if eye.is_finite() else null
		if lens != null:
			camera.position = eye
			camera.rotation_degrees = Vector3(step[4], step[5], 0)
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL if step[6] > 0.0 else Camera3D.PROJECTION_PERSPECTIVE
			if camera.projection == Camera3D.PROJECTION_ORTHOGONAL:
				camera.size = step[6]
		match label:
			"expected shot":
				for s in [old, new]:
					asks.append([s._add_expect({Vector2i(6, -4): 0.0, Vector2i(6, 3): 1.0}, 10.0, 1),
							s._add_expect({Vector2i(6, -4): 2.0}, 10.0, 0)])
			"cancel and expire":
				for i in 2:
					var s: SelectionFixture = [old, new][i]
					var requests: Array[Array] = []
					requests.assign(asks[i])
					s.drop_expected(requests)
					s._add_expect({Vector2i(7, -4): 0.0}, -1.0, 0)
			"lens switch":
				var planes := camera.get_frustum()
				if old.prepare_switch(planes) != new.prepare_switch(planes) or old.resident(planes) != new.resident(planes):
					failure = "switch readiness differs"
					break
				switch_consumed = not new._switch_keys.is_empty()
			"settling", "settled":
				old.look_ahead = false
				new.look_ahead = false
			"proxies only":
				old.proxies_only = true
				new.proxies_only = true
			"load all":
				old.load_all = true
				new.load_all = true
		old.begin_frame()
		new.begin_frame()
		old.update_exhaustive(focus, car, lens)
		new.update(focus, car, lens)
		var difference := _selection_difference(old, new)
		if not difference.is_empty():
			failure = "frame %d (%s), %s" % [new.frame, label, difference]
			break
		if new.ahead != Vector3.ZERO:
			pred_phases[new.frame % SectorStreamer.AHEAD_EVERY] = true
		if label == "lens switch":
			switch_consumed = switch_consumed and new._switch_keys.is_empty()
		if new.centre_calls > 1:
			failure = "frame %d sampled the ground centre more than once" % new.frame
			break
		seen_samples += new.centre_calls
		if label == "settled":
			if new.centre_calls != 0:
				failure = "frame %d sampled the ground centre with the view settled" % new.frame
				break
			settled_frames += 1
			skipped = mini(skipped, old.reach_tests - new.reach_tests)
		old.advance_worker()
		new.advance_worker()
	if failure.is_empty() and not errors.errors.is_empty():
		failure = errors.errors[0]["text"]
	if failure.is_empty() and (pred_phases.size() != SectorStreamer.AHEAD_EVERY or not switch_consumed
			or new.jump_loads == 0 or new.missing_frames == 0 or seen_samples == 0 or settled_frames == 0 or skipped < new.keys.size() / 2.0):
		failure = "coverage: %d prediction phases, switch consumed %s, %d jump loads, %d missing frames, %d centre samples, %d skips over %d settled frames" % [
				pred_phases.size(), switch_consumed, new.jump_loads, new.missing_frames, seen_samples, skipped, settled_frames]
	if failure.is_empty():
		notes.append("selection oracle: %d frames, at least %d of %d sectors skipped on each of %d settled frames" % [
				new.frame, skipped, new.keys.size(), settled_frames])
	else:
		problems.append("selection oracle: " + failure)
	old.free()
	new.free()
	viewport.free()
	OS.remove_logger(errors)


## Record deliberately injected drop errors separately from unexpected engine errors.
class DropFixture extends SelectionFixture:
	var required_drops: Array[Vector2i] = []

	func _report_car_drop(key: Vector2i) -> void:
		required_drops.append(key)


## Jumps can release and reload a sector freely. A real release under a parked car (or just
## across the border from it) must be reported, even with the view far away.
func _car_sector_drops() -> void:
	var s := DropFixture.new()
	root.add_child(s)
	var home := Vector3(256, 0, 256)
	var far := Vector3(2250, 0, -1180)
	var key := Vector2i.ZERO
	s.seed(home)
	var errors := ErrorTrap.new()
	OS.add_logger(errors)
	var released_and_loaded := true
	for i in 6:
		s.update(far, far, null)
		released_and_loaded = released_and_loaded and s._state[key]["s"] == SectorStreamer.QUEUED
		s.update(far, home, null)
		released_and_loaded = released_and_loaded and s._state[key]["s"] == SectorStreamer.IN
	if not released_and_loaded or errors.total > 0 or not s.required_drops.is_empty():
		problems.append("car sector jumps: expected clean releases and reloads, got %d errors and %d required drops" % [
				errors.total, s.required_drops.size()])
	for car: Vector3 in [home, Vector3(SectorStreamer.SECTOR + SectorStreamer.CAR_REACH - 1.0, 0, home.z)]:
		s.update(far, car, null)
		if s._state[key]["s"] != SectorStreamer.IN:
			problems.append("parked car: the remote view released the car's colliders")
			continue
		s.required_drops.clear()
		s._unload(key)
		if s.required_drops != [key] or s._state[key]["s"] != SectorStreamer.QUEUED:
			problems.append("parked car at %s: a forced drop in reach must report one error" % car)
	OS.remove_logger(errors)
	s.free()
	notes.append("car sector drops and returns")


# --- (c) identity ---------------------------------------------------------------------------

## The monolithic diagnostic goes through the same Blocks conversion as the sectors.
func _blocks_whole() -> void:
	var before := Tiers.blocks
	Tiers.blocks = true
	var whole := MapBuilder.new()
	whole.solo_site = "hotel_warszawa"  # Exercise the whole-map builder with one real landmark.
	root.add_child(whole)
	whole.build("res://map/centrum.json", ShaderMaterial.new(), ShaderMaterial.new())
	var buildings := 0
	var detailed := 0
	for child in whole.get_children():
		var node := child as MeshInstance3D
		if BlockCity.is_building(node, whole.building_material):
			buildings += 1
			if not node.mesh.has_meta(BlockCity.BUILT):
				detailed += 1
	if buildings == 0 or detailed != 0:
		problems.append("monolithic Blocks: %d buildings, %d still detailed" % [buildings, detailed])
	else:
		notes.append("monolithic Blocks: %d converted building meshes" % buildings)
	whole.free()
	Tiers.blocks = before


func _identity() -> void:
	var t0 := Time.get_ticks_msec()
	var whole: Node3D = MapBuilder.new()
	root.add_child(whole)
	whole.build("res://map/centrum.json", ShaderMaterial.new(), ShaderMaterial.new())
	var t_whole := Time.get_ticks_msec() - t0
	var relief: Vector4i = whole._relief_counts
	var facade_triangles: int = relief.w + whole._section_triangles
	if relief.w <= 0 or facade_triangles > HouseRelief.CITY_LIMIT or facade_triangles > whole._relief_metres * HouseRelief.TRIS_PER_METRE:
		problems.append("identity: facades added %d triangles along %.1f m of eligible walls" % [facade_triangles, whole._relief_metres])
	var a := {}
	var faces_a := {}
	_collect(whole, whole, a, faces_a)
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var parts: Node3D = MapBuilder.new()
	root.add_child(parts)
	parts.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var b := {}
	var faces_b := {}
	var t1 := Time.get_ticks_msec()
	for k: Array in index["sectors"]["keys"]:
		var sector: Node3D = parts.build_sector(Vector2i(int(k[0]), int(k[1])))
		parts.add_child(sector)
		_collect(sector, parts, b, faces_b)
	_collect_edges(parts, faces_b)
	var t_parts := Time.get_ticks_msec() - t1
	var bad := 0
	for key in a:
		if not b.has(key):
			problems.append("identity: %s is in the whole city but in no sector" % key)
			bad += 1
		elif a[key] != b[key]:
			problems.append("identity: %s differs: whole %s, sectors %s" % [key, a[key], b[key]])
			bad += 1
	for key in b:
		if not a.has(key):
			problems.append("identity: %s is in a sector but not in the whole city" % key)
			bad += 1
	var face_diff := 0
	for h in faces_a:
		face_diff += absi(int(faces_a[h]) - int(faces_b.get(h, 0)))
	for h in faces_b:
		if not faces_a.has(h):
			face_diff += int(faces_b[h])
	if face_diff > 0:
		problems.append("identity: %d collider faces differ" % face_diff)
	var grids: bool = whole.get("_roof") == parts.get("_roof") and whole.get("_pick") == parts.get("_pick")
	if not grids:
		problems.append("identity: the roof or picking grid differs")
	if var_to_str(whole.landmark_info) != var_to_str(parts.landmark_info):
		problems.append("identity: the landmark cards differ")
	var n_faces := 0
	for h in faces_a:
		n_faces += int(faces_a[h])
	print("identity: %d meshes and MultiMeshes, %d collider faces, the roof and picking grids: %s (whole city %d ms, %d sectors %d ms)" % [
			a.size(), n_faces, "the same" if bad == 0 and face_diff == 0 and grids else "%d differ" % (bad + face_diff),
			t_whole, index["sectors"]["keys"].size(), t_parts])
	notes.append("%d sectors = the whole city (%d meshes and MultiMeshes, %d collider faces)" % [
			index["sectors"]["keys"].size(), a.size(), n_faces])
	whole.free()
	parts.free()


## Capture the producer's rows before the dummy RenderingServer drops instance data.
class ParkedBuilder extends MapBuilder:
	var parked_tiles := {}

	func _tile_multimesh(mesh: Mesh, spots: Array[Transform3D], colours: Array[Color], custom: Array[Color],
			members: Array) -> MultiMesh:
		if mesh == _shared.get("parked"):
			var rows := []
			for i: int in members:
				rows.append([spots[i], colours[i]])
			var origin := spots[members[0]].origin
			parked_tiles[instance_cell(origin)] = rows
		return super._tile_multimesh(mesh, spots, colours, custom, members)


func _parked_sectors(legacy_compatibility: bool) -> void:
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var builder := ParkedBuilder.new()
	builder.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var half := PackedByteArray([0, 0])
	for code in 16:
		var alpha := (255.0 - code) / 255.0
		half.encode_half(0, alpha)
		if roundi((1.0 - half.decode_half(0)) * 255.0) != code or roundi((1.0 - alpha) * 255.0) != code:
			problems.append("parked: preset %d did not round-trip through instance colour alpha" % code)
	var total := 0
	var legacy := 0
	var codes := {}
	for key: Vector2i in [Vector2i(-2, 0), Vector2i(-2, 2)]:
		builder.parked_tiles.clear()
		var sector := builder.build_sector(key)
		var look := builder.parked_tiles.duplicate(true)
		var rows: Dictionary = sector.get_meta(&"soft_cars", {})
		_check_parked_bays(sector, rows, look)
		_check_parked_tiles(sector, look)
		sector.free()
		builder.parked_tiles.clear()
		var again := builder.build_sector(key)
		if builder.parked_tiles != look or again.get_meta(&"soft_cars", {}) != rows:
			problems.append("parked %s: reloading runtime sector changed bay rows or looks" % key)
		again.free()
		for tile: Vector2i in look:
			for row: Array in look[tile]:
				total += 1
				var colour: Color = row[1]
				codes[roundi((1.0 - colour.a) * 255.0)] = true
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
		if not ResourceLoader.exists(path):
			problems.append("parked %s: missing prebuilt sector" % key)
			continue
		var scene := load(path) as PackedScene
		if scene == null or not scene.can_instantiate():
			problems.append("parked %s: unreadable prebuilt sector" % key)
			continue
		var prebuilt := scene.instantiate()
		var baked_rows: Dictionary = prebuilt.get_meta(&"soft_cars", {})
		if legacy_compatibility:
			legacy += _check_parked_tiles(prebuilt, _legacy_parked_rows(prebuilt, baked_rows), true)
		else:
			legacy += _check_parked_tiles(prebuilt, look, false, true)
			if baked_rows != rows:
				problems.append("parked %s: runtime and baked bay IDs, transforms or slots differ" % key)
		prebuilt.free()
	builder.free()
	if total == 0 or codes.size() < 8:
		problems.append("parked: expected two occupied test sectors with varied presets")
	if legacy_compatibility and legacy == 0:
		problems.append("parked-legacy: expected at least one legacy tile")
	var mode := "parked-legacy" if legacy_compatibility else "parked"
	notes.append("%s: %d bays, %d presets, %d legacy tiles" % [mode, total, codes.size(), legacy])


func _check_parked_bays(sector: Node, rows: Dictionary, expected: Dictionary) -> void:
	var owned_slots := {}
	for part: String in ["cars", "guard"]:
		var list: PackedFloat64Array = rows.get(part, PackedFloat64Array())
		for o in range(0, list.size(), MapBuilder.CAR_STRIDE):
			if list[o + 4] < 0.5:
				continue
			var tile := Vector2i(int(list[o + 5]), int(list[o + 6]))
			var slot := int(list[o + 7])
			var drawn: Array = expected.get(tile, [])
			var id := SoftThings.car_id(list[o], list[o + 1])
			if slot < 0 or slot >= drawn.size():
				problems.append("parked %s: %s %s has no drawn slot %d in tile %s" % [sector.name, part, id, slot, tile])
				continue
			var key := Vector3i(tile.x, tile.y, slot)
			if owned_slots.has(key):
				problems.append("parked %s: %s %s reuses slot %d in tile %s" % [sector.name, part, id, slot, tile])
			owned_slots[key] = true
			var xf: Transform3D = drawn[slot][0]
			if not SoftThings.bay_of(list, o).is_equal_approx(xf):
				problems.append("parked %s: %s %s bay transform differs from drawn slot %d in tile %s" % [
						sector.name, part, id, slot, tile])
	var drawn_count := 0
	for tile: Vector2i in expected:
		drawn_count += (expected[tile] as Array).size()
	if drawn_count == 0 or owned_slots.size() != drawn_count:
		problems.append("parked %s: %d owned records for %d drawn slots" % [sector.name, owned_slots.size(), drawn_count])


## Check an older snapshot against its own slots. Its bay counts and stored yaw can predate
## the current split and builder.
func _legacy_parked_rows(sector: Node, rows: Dictionary) -> Dictionary:
	var tiles := {}
	for part: String in ["cars", "guard"]:
		var list: PackedFloat64Array = rows.get(part, PackedFloat64Array())
		for o in range(0, list.size(), MapBuilder.CAR_STRIDE):
			if list[o + 4] < 0.5:
				continue
			var tile := Vector2i(int(list[o + 5]), int(list[o + 6]))
			var slot := int(list[o + 7])
			var slots: Dictionary = tiles.get_or_add(tile, {})
			if slots.has(slot):
				problems.append("parked-legacy %s: duplicate slot %d in tile %s" % [sector.name, slot, tile])
			slots[slot] = [SoftThings.bay_of(list, o), Color.WHITE]
	var out := {}
	for tile: Vector2i in tiles:
		var slots: Dictionary = tiles[tile]
		var expected := []
		for slot in slots.size():
			if not slots.has(slot):
				problems.append("parked-legacy %s: missing bay record for slot %d in tile %s" % [sector.name, slot, tile])
				break
			expected.append(slots[slot])
		out[tile] = expected
	return out


func _check_parked_tiles(sector: Node, expected: Dictionary, allow_legacy := false, require_readback := false) -> int:
	var tiles := {}
	var legacy := 0
	for child in sector.get_children():
		var mmi := child as MultiMeshInstance3D
		if mmi == null or not mmi.has_meta(MapBuilder.PARKED_TILE):
			continue
		var key: Vector2i = mmi.get_meta(MapBuilder.PARKED_TILE)
		if tiles.has(key) or not expected.has(key):
			problems.append("parked %s: duplicate or unexpected tile %s" % [sector.name, key])
			continue
		tiles[key] = true
		var mm := mmi.multimesh
		var mesh := mm.mesh as ArrayMesh if mm != null else null
		if mesh == null or mesh.get_surface_count() != 1:
			problems.append("parked %s: tile %s needs one mesh surface" % [sector.name, key])
			continue
		var rows: Array = expected[key]
		var uv: Variant = mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		var tagged := uv is PackedVector2Array and (uv as PackedVector2Array).has(Vector2(Models.PARKED_ROOF, 0.0))
		var old := not tagged and mesh.surface_get_array_index_len(0) == 120
		legacy += int(old)
		if old and not allow_legacy:
			problems.append("parked %s: tile %s is legacy and needs a refreshed bake" % [sector.name, key])
		if mm.instance_count != rows.size() or not mm.use_colors or mm.use_custom_data \
				or (not old and (not tagged or mesh.surface_get_array_index_len(0) != Models.parked_mesh().surface_get_array_index_len(0))):
			problems.append("parked %s: tile %s changed its instance layout or surface budget" % [sector.name, key])
			continue
		# The dummy renderer can drop the buffer. Refreshed bakes require actual readback.
		var buffer := mm.buffer
		if buffer.is_empty():
			if require_readback:
				problems.append("parked %s: tile %s has no readable MultiMesh buffer" % [sector.name, key])
			continue
		if buffer.size() != rows.size() * 16:
			problems.append("parked %s: tile %s does not have 16 floats per instance" % [sector.name, key])
			continue
		for slot in rows.size():
			var o := 16 * slot
			var xf: Transform3D = rows[slot][0]
			var stored_xf := Transform3D(
					Vector3(buffer[o], buffer[o + 4], buffer[o + 8]),
					Vector3(buffer[o + 1], buffer[o + 5], buffer[o + 9]),
					Vector3(buffer[o + 2], buffer[o + 6], buffer[o + 10]),
					Vector3(buffer[o + 3], buffer[o + 7], buffer[o + 11]))
			var paint: Color = rows[slot][1]
			var stored := Color(buffer[o + 12], buffer[o + 13], buffer[o + 14], buffer[o + 15])
			var code := roundi((1.0 - stored.a) * 255.0)
			var matches := code == roundi((1.0 - paint.a) * 255.0) \
					and absf(stored.r - paint.r) <= 1.0 / 255.0 and absf(stored.g - paint.g) <= 1.0 / 255.0 \
					and absf(stored.b - paint.b) <= 1.0 / 255.0
			var transform_matches := stored_xf.origin.is_equal_approx(xf.origin) if allow_legacy else stored_xf.is_equal_approx(xf)
			var paint_matches := code == 0 if old else allow_legacy or matches
			if not transform_matches or not paint_matches:
				problems.append("parked %s: tile %s lost transform, paint or preset at slot %d" % [sector.name, key, slot])
				break
	if tiles.size() != expected.size():
		problems.append("parked %s: expected one MultiMesh per occupied tile" % sector.name)
	return legacy


## Every mesh (by kind and tile), MultiMesh (by kind, mesh, 512 m tile) and collider face.
func _collect(node: Node, builder: Node3D, out: Dictionary, faces: Dictionary) -> void:
	for n in node.find_children("*", "", true, false):
		var mi := n as MeshInstance3D
		if mi != null and (mi.is_in_group(MapBuilder.TRAM_LOOK_NEW) or mi.is_in_group(MapBuilder.TRAM_LOOK_OLD)) and not mi.visible:
			continue
		if mi != null and mi.mesh is ArrayMesh:
			var arrays := (mi.mesh as ArrayMesh).surface_get_arrays(0)
			var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			# The meshes share their corners (chunked_surface.gd `index_arrays`): the first triangle by its indices.
			var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array([0, 1, 2])
			var c := (v[ix[0]] + v[ix[1]] + v[ix[2]]) / 3.0
			var key := "mesh %s tile %d,%d" % [_kind(mi.material_override, builder), floori(c.x / Chunked.TILE), floori(c.z / Chunked.TILE)]
			if mi.is_in_group(MapBuilder.TRAM_LOOK_NEW) or mi.is_in_group(MapBuilder.TRAM_LOOK_OLD):
				key += " tram %s" % str(MapBuilder.sector_of(c.x, c.z))
			out[key] = [v.size(), hash(arrays)]
			continue
		var mmi := n as MultiMeshInstance3D
		if mmi != null and mmi.multimesh.instance_count > 0:
			var mm := mmi.multimesh
			var o := mm.get_instance_transform(0).origin
			if _kind(mmi.material_override, builder) == "panel":
				# W4: a panel piece belongs to the tile of its middle (city_barriers.gd `_panel_piece`).
				o += mm.get_instance_transform(0).basis.x * 0.5
			var mesh_n := (mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var key := "multimesh %s %s (%d vertices) tile %d,%d" % [_kind(mmi.material_override, builder),
					n.get_parent().name if n.get_parent().name in ["LampHalos", "Neon"] else "", mesh_n,
					floori(o.x / MapBuilder.INSTANCE_CELL), floori(o.z / MapBuilder.INSTANCE_CELL)]
			out[key] = [mm.instance_count, hash(mm.buffer)]
			continue
		var cs := n as CollisionShape3D
		if cs != null and cs.shape is ConcavePolygonShape3D:
			var f := (cs.shape as ConcavePolygonShape3D).get_faces()
			for i in range(0, f.size() - 2, 3):
				var h := hash([f[i], f[i + 1], f[i + 2]])
				faces[h] = int(faces.get(h, 0)) + 1
		elif cs != null and cs.shape is BoxShape3D:
			var h := hash([cs.position, (cs.shape as BoxShape3D).size])
			faces[h] = int(faces.get(h, 0)) + 1


## The streamed map's edge walls (on the index, not in a sector).
func _collect_edges(builder: Node3D, faces: Dictionary) -> void:
	var edges := builder.get_node_or_null("Edges")
	if edges != null:
		_collect(edges, builder, {}, faces)


func _kind(m: Material, builder: Node3D) -> String:
	if m == builder.flat_material:
		return "ground"
	if m == builder.building_material:
		return "buildings"
	if m == builder.leaf_material:
		return "leaves"
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		return (m as ShaderMaterial).shader.resource_path.get_file().get_basename()
	return m.get_class() if m != null else "none"


# --- (a) pixels ------------------------------------------------------------------------------

func _pixels() -> void:
	var dir := keep if keep != "" else OS.get_user_data_dir().path_join("check_streaming")
	DirAccess.make_dir_recursive_absolute(dir)
	var spots := PackedStringArray()
	var frames := PackedStringArray()
	for k in SPOTS.size():
		spots.append("%s,%s,%s" % SPOTS[k])
		frames.append(str(120 + SPOT_FRAMES * (k + 1)))
	var runs := {"whole": ["--monolithic"], "sectors": ["--prebuilt"]}
	for name: String in runs:
		var out_dir := dir.path_join(name)
		DirAccess.make_dir_recursive_absolute(out_dir)
		for f in DirAccess.get_files_at(out_dir):
			DirAccess.remove_absolute(out_dir.path_join(f))
		# --nohud: the speech bubbles' lines differ from run to run (2026-11-01), not the city.
		var args := ["--path", ProjectSettings.globalize_path("res://"), "--rendering-method", "mobile",
				"--resolution", "%dx%d" % [size.x, size.y], "--fixed-fps", "60", "--",
				"--nosave", "--notitle", "--no-traffic", "--free", "--time=day", "--weather=clear", "--governor=off", "--no-input", "--nohud",
				"--spots=" + "/".join(spots), "--shots=" + ",".join(frames), "--out=" + out_dir]
		args.append_array(runs[name])
		args.append("--barriers=%s" % Solidity.barrier_look())  # W2: the runs in the check's look
		var output := []
		var t := Time.get_ticks_msec()
		var code := OS.execute(OS.get_executable_path(), args, output, true)
		var log_text := "".join(output)
		FileAccess.open(dir.path_join(name + ".log"), FileAccess.WRITE).store_string(log_text)
		print("pixels: the %s city rendered %d spots in %d ms (exit %d)" % [name, SPOTS.size(), Time.get_ticks_msec() - t, code])
		if code != 0:
			problems.append("pixels: the %s run exited %d (%s)" % [name, code, dir.path_join(name + ".log")])
			return
	var worst := 0.0
	for k in SPOTS.size():
		var file := "shot_%04d.png" % (120 + SPOT_FRAMES * (k + 1))
		var a := Image.load_from_file(dir.path_join("whole").path_join(file))
		var b := Image.load_from_file(dir.path_join("sectors").path_join(file))
		if a == null or b == null or a.get_size() != b.get_size():
			problems.append("pixels: spot %d: missing or different-sized shots (%s)" % [k + 1, dir])
			continue
		if keep != "":
			# Side by side at half size, the whole city left, the streamed sectors right (to look at).
			var half := a.get_size() / 2
			var left := a.duplicate() as Image
			var right := b.duplicate() as Image
			left.resize(half.x, half.y, Image.INTERPOLATE_NEAREST)
			right.resize(half.x, half.y, Image.INTERPOLATE_NEAREST)
			var pair := Image.create(half.x * 2, half.y, false, left.get_format())
			pair.blit_rect(left, Rect2i(Vector2i.ZERO, half), Vector2i.ZERO)
			pair.blit_rect(right, Rect2i(Vector2i.ZERO, half), Vector2i(half.x, 0))
			pair.save_png(dir.path_join("pair_%02d.png" % (k + 1)))
		var counts := _changed(a, b, dir.path_join("diff_%02d.png" % (k + 1)))
		var share := float(counts.x) / float(a.get_width() * a.get_height())
		worst = maxf(worst, share)
		print("pixels: spot %2d (%7.1f, %7.1f, %3.0f°): %.3f %% of the pixels differ (%d; %d by more than 8/255)" % [
				k + 1, SPOTS[k][0], SPOTS[k][1], SPOTS[k][2], share * 100.0, counts.x, counts.y])
		var limit: float = SPOT_MAX.get(k + 1, MAX_CHANGED)
		if share > limit:
			problems.append("pixels: spot %d differs in %.3f %% of the pixels (at most %.1f %%): %s" % [k + 1, share * 100.0,
					limit * 100.0, dir])
	print("pixels: at most %.3f %% of a shot's pixels differ (images in %s)" % [worst * 100.0, dir])
	notes.append("%d spots at %dx%d: at most %.3f %% of the pixels differ" % [SPOTS.size(), size.x, size.y, worst * 100.0])


## Pixels that differ in any channel, and by more than 8/255: whole rows compared first. Where
## any differ, `mask` gets the whole city's shot dimmed with them in magenta.
func _changed(a: Image, b: Image, mask: String) -> Vector2i:
	a.convert(Image.FORMAT_RGB8)
	b.convert(Image.FORMAT_RGB8)
	var da := a.get_data()
	var db := b.get_data()
	var w := a.get_width()
	var row := w * 3
	var any := 0
	var big := 0
	var marks := PackedInt32Array()
	for y in a.get_height():
		var ra := da.slice(y * row, (y + 1) * row)
		var rb := db.slice(y * row, (y + 1) * row)
		if ra == rb:
			continue
		for x in w:
			var i := x * 3
			var d := maxi(absi(ra[i] - rb[i]), maxi(absi(ra[i + 1] - rb[i + 1]), absi(ra[i + 2] - rb[i + 2])))
			if d > 0:
				any += 1
				marks.append(y * w + x)
				if d > 8:
					big += 1
	if any > 0:
		var img := a.duplicate() as Image
		img.adjust_bcs(0.6, 1.0, 0.3)
		for m in marks:
			img.set_pixel(m % w, m / w, Color.MAGENTA)
		img.save_png(mask)
	elif FileAccess.file_exists(mask):
		DirAccess.remove_absolute(mask)
	return Vector2i(any, big)


# --- (b) soak --------------------------------------------------------------------------------

func _soak() -> void:
	var text := _run_stream("soak", ["--stream-soak=%s" % soak_minutes], int(soak_minutes * 3600.0) + 600)
	var t: int = _run_t
	var code: int = _run_code
	var line := ""
	var stats: Variant = null
	for l in text.split("\n"):
		if l.begins_with("stream soak:"):
			line = l
		elif l.begins_with("stream soak stats: "):
			stats = JSON.parse_string(l.trim_prefix("stream soak stats: "))
	if code != 0 or line == "" or not stats is Dictionary:
		problems.append("soak: exit %d, no 'stream soak:' lines" % code)
		return
	print("soak: %s (%d s)" % [line.trim_prefix("stream soak: "), (Time.get_ticks_msec() - t) / 1000])
	_judge_load_frames("soak", stats)
	var missing := int(stats["missing_frames"])
	var forced := int(stats["forced"])
	var busy99 := float(stats["busy_p99_ms"])
	var worst := float(stats["slowest_busy_frame_ms"])
	if missing > 0:
		problems.append("soak: %d frames missed the car's sector or a sector the view needs" % missing)
	if forced > 0:
		problems.append("soak: %d sectors had to be loaded at once" % forced)
	# The times are the Mac's and move with whatever else runs on it (other Godot processes): they
	# are reported against the budget, not failed on; the phone's are the ones that count.
	var lf: Dictionary = stats.get("load_frame_ms", {})
	notes.append("soak %.0f min: 0 missing, %d loads, streaming %.2f ms p99 / %.2f ms max a frame that streamed%s, slowest such frame %.1f ms%s, slowest frame while a sector loaded %.1f ms (median %.1f), at most %d sectors in full, governor %s" % [
			soak_minutes, int(stats["loads"]), busy99, float(stats["max_ms"]),
			" (over the %.0f ms budget)" % BUDGET_MS if busy99 > BUDGET_MS else "", worst,
			" (over 33 ms)" if worst > 33.0 else "", float(lf.get("max", 0.0)), float(lf.get("median", 0.0)),
			int(stats.get("max_loaded", 0)), stats.get("governor", "-")])
	for l in text.split("\n"):
		if l.begins_with("ERROR") or l.begins_with("SCRIPT ERROR") or l.begins_with("WARNING"):
			problems.append("soak: " + l.substr(0, 160))


var _run_t := 0
var _run_code := 0


## Loop 3d-2b: a streaming run of the prebuilt game (the soak or a pass), its output.
func _run_stream(name: String, flags: Array, frames: int) -> String:
	var args := ["--path", ProjectSettings.globalize_path("res://"), "--rendering-method", "mobile",
			"--resolution", "1280x720", "--fixed-fps", "60", "--quit-after", str(frames), "--",
			"--nosave", "--notitle", "--prebuilt"]
	args.append_array(flags)
	args.append("--barriers=%s" % Solidity.barrier_look())  # W2: the look the sectors were baked in
	var output := []
	_run_t = Time.get_ticks_msec()
	_run_code = OS.execute(OS.get_executable_path(), args, output, true)
	var text := "".join(output)
	if keep != "":
		FileAccess.open(keep.path_join(name + ".log"), FileAccess.WRITE).store_string(text)
	return text


## Loop 3d-2b (d): one pass (heli or car), judged on its missing frames and forced loads.
func _pass(kind: String) -> void:
	var text := _run_stream("pass_" + kind, ["--stream-pass=" + kind], 30000)
	var stats: Variant = null
	for l in text.split("\n"):
		if l.begins_with("stream soak stats: "):
			stats = JSON.parse_string(l.trim_prefix("stream soak stats: "))
	if _run_code != 0 or not stats is Dictionary:
		problems.append("pass %s: exit %d, no 'stream soak stats:' line" % [kind, _run_code])
		return
	var missing := int(stats["missing_frames"])
	if missing > 0 and kind in STRICT:
		problems.append("pass %s: %d frames missed a sector the view needs (first: %s)" % [kind, missing,
				", ".join(PackedStringArray(stats.get("missing_log", []).slice(0, 3)))])
	if int(stats["forced"]) > 0 and kind != "jump":
		problems.append("pass %s: %d sectors had to be loaded at once" % [kind, int(stats["forced"])])
	if float(stats.get("proxy_share_max", 0.0)) >= PROXY_SHARE:
		problems.append("pass %s: proxies covered up to %.0f %% of the view's ground (%d frames over %.0f %%; first: %s)" % [kind,
				float(stats["proxy_share_max"]) * 100.0, int(stats.get("proxy_share_frames", 0)), PROXY_SHARE * 100.0,
				", ".join(PackedStringArray(stats.get("missing_log", []).slice(0, 3)))])
	var lf: Dictionary = stats.get("load_frame_ms", {})
	print("pass %s: %d loads, %d missing, %d forced, at most %d sectors in full, slowest frame while a sector loaded %.1f ms (median %.1f; frames' median %.1f) (%d s)" % [
			kind, int(stats["loads"]), missing, int(stats["forced"]), int(stats.get("max_loaded", 0)),
			float(lf.get("max", 0.0)), float(lf.get("median", 0.0)), float(stats.get("frame_median_ms", 0.0)),
			(Time.get_ticks_msec() - _run_t) / 1000])
	print("pass %s: proxies in the view: %s" % [kind, _proxy_line(stats)])
	notes.append("%s pass: %s, %d loads, slowest load frame %.1f ms" % [kind, "0 missing" if missing == 0 else
			"%d frames with a proxy in the view, none close" % missing, int(stats["loads"]), float(lf.get("max", 0.0))])
	_judge_load_frames("pass " + kind, stats)
	for l in text.split("\n"):
		if l.begins_with("ERROR") or l.begins_with("SCRIPT ERROR") or l.begins_with("WARNING"):
			problems.append("pass %s: %s" % [kind, l.substr(0, 160)])


## The loading fix: what the player saw of the proxies in a run.
static func _proxy_line(stats: Dictionary) -> String:
	if int(stats.get("missing_frames", 0)) == 0:
		return "none"
	return "%d frames, the nearest %.0f m from the view's centre, at most %.0f %% of the view's ground (%d frames over 5 %%), one sector at most %d frames" % [
			int(stats["missing_frames"]), float(stats.get("proxy_near_m", -1.0)), float(stats.get("proxy_share_max", 0.0)) * 100.0,
			int(stats.get("proxy_share_frames", 0)), int(stats.get("proxy_run_frames", 0))]


## Loop 3d-2b: a frame while a sector loads over 33 ms is reported (the Mac's times move with
## whatever else runs on it; the phone's are the ones that count), not failed on.
func _judge_load_frames(name: String, stats: Dictionary) -> void:
	var lf: Dictionary = stats.get("load_frame_ms", {})
	if float(lf.get("max", 0.0)) > 33.0:
		print("%s: NOTE a frame while a sector loaded took %.1f ms (over 33)" % [name, float(lf["max"])])
