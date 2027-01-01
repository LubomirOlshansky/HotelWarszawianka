extends SceneTree
## Promo Mode (promo_mode.gd, F 2026-11-20: framing tools for the trailer and the Reels) and its clock
## nudge (game_time.gd `nudge`, time_of_day.gd `shift_clock`). No map, no game window. Checks that:
## - -15 / +15 move the game clock a quarter hour either way, past midnight too (the weekday with
##   it), and the light follows the new hour;
## - off, Promo Mode builds nothing and leaves the camera to the game (`frame` false, the car free);
## - CAR: the camera rides on the car, its yaw the car's heading plus the offset, at the tilt and
##   view chosen, looking at the focus from the game's distance;
## - FREE: the car waits (`holds_car`), a finger's drag moves the focus over the ground by what the
##   finger covered, GLIDE eases in and goes on, the clock's speeds reach the clock and turning
##   Promo Mode off gives the game its own speed and camera back;
## - a saved shot comes back exactly with NEXT, and COPY's flags render the same frame (--cam is
##   the focus, follow_camera.gd `parse_free` reads it; --pitch is the game's minus the tilt);
## - VERTICAL takes the 9:16 guide and keeps the view's metres per pixel as the screen turns,
##   HORIZONTAL and PROMO OFF turn it back;
## - the frame: the guide's frame is a share of the screen's view (9:16 on a screen taller than that
##   is smaller than VIEW), COPY's --size is that frame's height, FULL leaves it the screen's;
## - the stamp (promo_stamp.gd): a screenshot carrying the code in the band outside the guide reads
##   back with tools/promo_shot.py to the same camera, clock and frame, also resized and as a JPEG
##   of 70 quality when Pillow is there, and a screenshot without it (or with the panel over it)
##   says so and exits 1;
## - real touches (Input, with their mouse copies) on the panel over the real HUD, on an iPhone's
##   screen: each of -15, +15, VERTICAL, PROMO, COPY, the readout and CLEAN fires once and nothing
##   under it does (the minimap's map, the wheel, a pedal), also with a thumb already on GAS; off
##   the panel the minimap still opens the map;
## - --promo=free,grid,9:16 sets those switches;
## - the video rigs (`make_video_rigs`, main.gd's one call): no flags build nothing and return null;
##   --promo-heli alone returns the PromoHeli placed at its start and height, as make_heli did, and
##   builds no reel; a --reel that is not saski builds nothing either.
## - the Powiśle rig turns the everyday riders off only while it lives: CityLife.no_riders is back to
##   false once the rig leaves the tree (audit of #1531).
##   godot --headless --path game --script res://tools/check_promo.gd

const PromoMode := preload("res://scripts/promo_mode.gd")
const GameTime := preload("res://scripts/game_time.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Pacer := preload("res://scripts/pacer.gd")
const Settings := preload("res://scripts/settings.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const Fakes := preload("res://tools/fakes.gd")
const PromoStamp := preload("res://scripts/promo_stamp.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Hud := preload("res://scripts/hud.gd")

var _fails: Array[String] = []


## What Promo Mode reads of main.gd.
class Game extends Node:
	var cam: Camera3D
	var cam_focus := Vector3.ZERO
	var cam_yaw := 45.0
	var cam_yaw_target := 45.0
	var camera_pitch := -30.0
	var top_down := false
	var flying := false
	var car: Node3D
	var heli: Node3D
	var map: Node3D
	var tod: Node
	var weather: Node
	var hud: CanvasLayer
	var settings := Settings.new()
	var sv: SubViewport
	var cuts := 0
	var moved_to := Vector2.INF

	func _cut_camera() -> void:
		cuts += 1

	func _teleport_from_map(p: Vector2) -> void:
		moved_to = p


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_clock()
	_promo()
	_video_rigs()
	_still_reels()
	_bare_winter_crown()
	_light_dances()
	_riders_back()
	await _touches_reach_the_panel()
	if _fails.is_empty():
		print("check_promo: OK")
		quit(0)
	else:
		for f in _fails:
			print("check_promo: FAIL %s" % f)
		quit(1)


## map_builder.gd as the promo helicopter reads it (heli.gd `set_map`): the flat map with a box outline.
class VideoMap extends Fakes.FlatMap:
	var bounds := Rect2(-2000.0, -2000.0, 4000.0, 4000.0)
	var outside: Array[Rect2] = []

	func tallest_near(_x: float, _z: float, _reach: float) -> float:
		return 0.0

	func _outside_grown(o: Rect2, _d: float) -> Rect2:
		return o


## The flags make_video_rigs reads (dev_flags.gd `promo_heli`, `reel`).
class VideoFlags extends RefCounted:
	var promo_heli := PackedFloat32Array()
	var reel := PackedStringArray()


func _video_rigs() -> void:
	var map := VideoMap.new()
	var world := Node3D.new()
	root.add_child(world)
	var f := VideoFlags.new()
	var m := Node.new()
	_expect(PromoMode.make_video_rigs(f, map, world, m) == null and world.get_child_count() == 0, "no video flags still built a rig")
	f.reel = PackedStringArray(["other"])
	_expect(PromoMode.make_video_rigs(f, map, world, m) == null and world.get_child_count() == 0, "a --reel that is not saski built something")
	f.reel = PackedStringArray()
	f.promo_heli = PackedFloat32Array([10.0, 20.0, 110.0, 20.0, 60.0])
	var h := PromoMode.make_video_rigs(f, map, world, m)
	_expect(h != null and h.name == "PromoHeli" and world.get_child_count() == 1, "--promo-heli did not return the one promo helicopter")
	if h != null:
		_expect(h.global_position.distance_to(Vector3(10.0, 60.0, 20.0)) < 0.5 and h.auto_to == Vector2(110.0, 20.0), "the promo helicopter is not at its start, height and goal: %s" % h.global_position)
	world.free()
	map.free()
	m.free()


## Flat ground with one fence along z = 0.
class FencedCity extends Fakes.FlatMap:
	var data := {"lines": [{"p": [-20.0, 0.0, 20.0, 0.0]}], "walls": [], "buildings": []}


## Every still-shot reel (data/still_reels/*.json): the loop closes (one with a hard cut has none), every figure has a place, and no store
## build carries it. What touches or pops up needs the real map (heights, a way over a bridge
## and one under it): a take prints it; here small casts exercise the layout rules.
func _still_reels() -> void:
	var dir := "res://data/still_reels/"
	var files := DirAccess.get_files_at(dir)
	_expect(not files.is_empty(), "no still reels found in %s" % dir)
	_still_mesh_names()
	for file in files:
		var rig: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
		root.add_child(rig)
		rig.call("setup", JSON.parse_string(FileAccess.get_file_as_string(dir + file)), null)
		_expect((rig.call("jumps") as PackedStringArray).is_empty(), "%s: %s" % [file, "; ".join(rig.call("jumps"))])
		_expect((rig.get("view") as PackedFloat32Array).size() == 6, "%s: no view, so nothing looks for things that appear in plain sight" % file)
		for t: float in [0.0, 5.0, 11.0]:
			for f: Array in rig.call("figures", t):
				_expect((f[3] as Transform3D).is_finite(), "%s: %s has no place at %.0f s" % [file, f[0], t])
		rig.free()
	# A car that drives in, parks and drives off as a second way: seen whole, and caught when it leaves a gap.
	for stay: float in [6.0, 5.0]:
		var rig: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
		root.add_child(rig)
		rig.call("setup", {"frames": 300, "fps": 30, "view": [0, 0, 0, 0, -30, 100], "cast": [],
				"roads": {"in": {"pts": [-60, 0, 0, 0, 0, 0]}, "out": {"pts": [0, 0, 0, 60, 0, 0]}},
				"movers": [{"id": "in", "mesh": "car", "road": "in", "start": 0, "speed": [[0, 15]], "stay": stay},
						{"id": "out", "mesh": "car", "road": "out", "start": 6, "speed": [[0, 15]]}]}, null)
		var pops: PackedStringArray = rig.call("pops")
		_expect(pops.is_empty() == (stay == 6.0), "a parked car that stays until %.0f s and drives off at 6 s: %s" % [stay, pops])
		rig.free()
	# Towarowa's tram ends its route off camera. Judge a disappearance using the picture that last drew it.
	for moving: bool in [false, true]:
		var rig: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
		root.add_child(rig)
		var spec := {"frames": 90, "fps": 30, "take": [0, 2], "view": [0, 0, 0, 0, -30, 100], "roads": {}, "movers": [],
				"cast": [{"id": "car", "mesh": "car", "keys": [[0, 0, 0, 0, 0, 0]], "hide": [1, 3]}]}
		if moving:
			spec["cam"] = [[0.0, [0, 0, 0], 100], [0.5, [100, 0, 0], 100], [2.0, [100, 0, 0], 100]]
		rig.call("setup", spec, null)
		var pops: PackedStringArray = rig.call("pops")
		_expect(pops.is_empty() == moving, "a car vanishing with moving camera %s: %s" % [moving, pops])
		rig.free()
	# A sledge tied to somebody the cast has lost glides by itself: said, and only then.
	for puller: String in ["boar", "nobody"]:
		var rig: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
		root.add_child(rig)
		rig.call("setup", {"frames": 300, "fps": 30, "take": [0, 3], "view": [0, 0, 0, 0, -30, 100], "cast": [],
				"roads": {"way": {"pts": [-60, 0, 0, 60, 0, 0]}},
				"movers": [{"id": "boar", "mesh": "boar", "road": "way", "at": 50, "start": 0, "speed": [[0, 4]]},
						{"id": "sledge", "mesh": "tow_sledge", "road": "way", "at": 40, "start": 0, "speed": [[0, 4]], "on": puller}]}, null)
		var alone: PackedStringArray = rig.call("faults")
		_expect(alone.is_empty() == (puller == "boar"), "a sledge tied to %s: %s" % [puller, alone])
		rig.free()
	# A tram is one mover in the file and all its cars on the track, each behind the one before it.
	var tram: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
	root.add_child(tram)
	tram.call("setup", {"frames": 300, "fps": 30, "view": [0, 0, 0, 0, -30, 100], "cast": [],
			"roads": {"track": {"pts": [-200, 0, 0, 200, 0, 0]}},
			"movers": [{"id": "tram", "mesh": "tram_smile", "road": "track", "start": 0, "speed": [[0, 6]]}]}, null)
	var at := {}
	for f: Array in tram.call("figures", 5.0):
		if not at.has(f[0]):  # the first of its copies
			at[f[0]] = (f[3] as Transform3D).origin.x
	var x := at.values()
	_expect(x.size() >= 3 and x[0] - x[1] > 5.0 and x[1] - x[2] > 5.0, "a tram's cars do not follow each other: %s" % at)
	tram.free()
	# A show car in another factory colour really is that colour, and its own coat stays on the plain one.
	var other := Color("#5f8fb4")
	for id: String in ["show_maluch", "show_maluch#5f8fb4"]:
		var body: ArrayMesh = (load("res://scripts/still_reel.gd") as GDScript).call("_mesh", id)
		var painted := false
		for c: Color in body.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
			painted = painted or (absf(c.r - other.r) + absf(c.g - other.g) + absf(c.b - other.b) < 0.02)
		_expect(painted == ("#" in id), "%s: painted #5f8fb4 is %s" % [id, painted])
	# A dog that runs through a fence is caught, one that stays on its side is not.
	for z: float in [0.0, 8.0]:
		var rig: Node3D = (load("res://scripts/still_reel.gd") as GDScript).new()
		var city := FencedCity.new()
		root.add_child(rig)
		rig.call("setup", {"frames": 300, "fps": 30, "view": [0, 0, 0, 0, -30, 100], "cast": [],
				"roads": {"run": {"pts": [0, z - 5.0, 0, 0, z + 5.0, 0]}},
				"movers": [{"id": "dog", "mesh": "dog", "road": "run", "start": 0, "speed": [[0, 4]]}]}, city)
		var through: PackedStringArray = rig.call("crossings")
		_expect(through.is_empty() == (z == 8.0), "a dog's run round z %.0f past a fence at z 0: %s" % [z, through])
		rig.free()
		city.free()
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	for line in presets.split("\n"):
		if line.begins_with("exclude_filter="):
			_expect("scripts/still_reel.gd" in line and "scripts/still_reel_future.gd" in line and "data/still_reels/*" in line,
					"an export preset carries the still reels or their Towarowa props")


## Every light choreography of the Młotek reel (data/promo/mlotek_*.json): it reads, each cue finds a light
## of a kind the rig has and starts inside the loop, no light jumps at the loop's seam, and no store build
## carries the files.
## A winter reel's trees are boughs built with map_builder.gd's own `_limb` (still_reel_winter.gd). A change of
## that function's arguments once left every winter reel with bare poles, and only a script error in the log said so.
func _bare_winter_crown() -> void:
	var map: Node = (load("res://scripts/map_builder.gd") as GDScript).new()
	var arrays: Array = (load("res://scripts/still_reel_winter.gd") as GDScript).call("_bare_crown", map)
	_expect(arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] != null
			and (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() > 500, "a winter reel's trees have no boughs")
	map.free()


func _light_dances() -> void:
	var dance_script := load("res://scripts/promo_dance.gd") as GDScript
	var kinds := ["tower", "smolna", "offices", "head", "gates", "shop", "sign", "station", "belfry_s", "belfry_n",
			"city", "awake", "cars_front", "cars_back"]
	var found := 0
	for file in DirAccess.get_files_at("res://data/promo/"):
		if not file.begins_with("mlotek_"):
			continue
		found += 1
		var dance: Dictionary = dance_script.call("read", file.trim_prefix("mlotek_").trim_suffix(".json"))
		_expect(not dance.is_empty() and float(dance.get("length", 0.0)) > 0.0, "%s: not a dance" % file)
		if dance.is_empty():
			continue
		var length: float = dance["length"]
		var items: Array[Dictionary] = []
		for who: String in kinds:
			items.append({"who": who, "x": 0.5, "y": 0.5, "u": 0.5, "rand": 0.5, "floor": 5})
		for cue: Dictionary in dance["cues"]:
			var who: Variant = cue["who"]
			for name: String in (who if who is Array else [who]):
				_expect(name == "all" or name in kinds, "%s: a cue for %s, which is no light of the rig" % [file, name])
			_expect(float(cue["t"]) >= 0.0 and float(cue["t"]) < length, "%s: a cue at %s, outside its %.2f s" % [file, cue["t"], length])
			cue.erase("pick")   # single windows and floors need the built city
		var plan: Array = dance_script.call("compile", dance, items)
		for i in items.size():
			var before: float = dance_script.call("level", plan[i], length - 0.0005, length)
			var after: float = dance_script.call("level", plan[i], 0.0, length)
			_expect(absf(before - after) < 0.1, "%s: %s jumps from %.2f to %.2f at the loop's seam" % [file, items[i]["who"], before, after])
	_expect(found > 0, "no light dances found")
	for line in FileAccess.get_file_as_string("res://export_presets.cfg").split("\n"):
		if line.begins_with("exclude_filter="):
			_expect("scripts/promo_reel_mlotek.gd" in line and "data/promo/mlotek_*" in line, "an export preset carries the light reel")


## Each prop's name belongs to one file of the rig: `_mesh` asks the place files (their IDS) before its own list, so a
## name used twice draws the other place's prop without a word (2026-12-24: POLIN's exercise mats came out as Plac Zamkowy's crash mats).
func _still_mesh_names() -> void:
	var owner := {}
	for file in DirAccess.get_files_at("res://scripts/"):
		if file.begins_with("still_reel_") and file.ends_with(".gd"):
			for id: String in (load("res://scripts/" + file) as GDScript).get_script_constant_map().get("IDS", []):
				_expect(not owner.has(id), "the reel prop \"%s\" is in %s and in %s" % [id, owner.get(id, ""), file])
				owner[id] = file
	var code := FileAccess.get_file_as_string("res://scripts/still_reel.gd").get_slice("static func _mesh(", 1).get_slice("\nstatic func ", 0)
	var names := RegEx.create_from_string("(?m)^\\t\\t\"(\\w+)\":").search_all(code)
	_expect(names.size() > 20, "the reel's own props are not found in still_reel.gd _mesh (%d)" % names.size())
	for m in names:
		var id := m.get_string(1)
		_expect(not owner.has(id), "the reel prop \"%s\" is in %s and in still_reel.gd" % [id, owner.get(id, "")])
		owner[id] = "still_reel.gd"


## The guide's frame, COPY's --size and the stamp a screenshot carries, read back by promo_shot.py.
func _frame_and_stamp(p: PromoMode) -> void:
	var screen := p.get_viewport().get_visible_rect().size
	p.size = 160.7
	p.guide = 0
	_expect(is_equal_approx(p.frame_size(), 160.7), "FULL: the frame is not the screen's view")
	p.guide = 2
	var want := 160.7 * minf(screen.x, screen.y * 9.0 / 16.0) / (9.0 / 16.0) / screen.y
	_expect(absf(p.frame_size() - want) < 0.01 and absf(p.frame_ratio() - 9.0 / 16.0) < 0.001,
			"9:16: the frame is %.2f m, not %.2f" % [p.frame_size(), want])
	_expect(("--size=%.2f" % p.frame_size()) in p.shot_flags(), "COPY's --size is not the guide's frame: %s" % p.shot_flags())

	# A phone-shaped screenshot: the game's picture grey, the code in the lower band.
	p.focus = Vector3(175.3, -14.1, -972.8)
	p.yaw = 165.6
	p.pitch = 14.1
	var bytes := p.stamp_bytes()
	var shot := Image.create(1320, 2868, false, Image.FORMAT_RGB8)
	shot.fill(Color(0.35, 0.4, 0.3))
	var code := PromoStamp.image(bytes, 1320)
	shot.blit_rect(code, Rect2i(Vector2i.ZERO, code.get_size()), Vector2i(0, 2868 - 260 + (260 - code.get_height()) / 2))
	var dir := OS.get_temp_dir().path_join("check_promo_stamp")
	DirAccess.make_dir_recursive_absolute(dir)
	var png := dir.path_join("shot.png")
	shot.save_png(png)
	var tool_py := ProjectSettings.globalize_path("res://").path_join("../tools/promo_shot.py").simplify_path()
	var out := _run_tool(tool_py, png)
	_expect(out.size() == 2 and out[0] == 0, "promo_shot.py did not read the stamp: %s" % str(out))
	if out.size() == 2 and out[0] == 0:
		var s: Variant = JSON.parse_string(out[1])
		_expect(s is Dictionary, "promo_shot.py --json is not a dictionary: %s" % out[1])
		if s is Dictionary:
			_expect(absf(float(s["x"]) - 175.3) < 0.01 and absf(float(s["z"]) + 972.8) < 0.01 and absf(float(s["yaw"]) - 165.6) < 0.01
					and absf(float(s["tilt"]) - 14.1) < 0.01 and absf(float(s["frame_m"]) - p.frame_size()) < 0.001
					and absf(float(s["screen_m"]) - 160.7) < 0.001 and absf(float(s["ratio"]) - 9.0 / 16.0) < 0.001,
					"the stamp read back as another shot: %s" % out[1])
			_expect(str(s["render"]) == "1080x1920" and ("--size=%.2f" % p.frame_size()) in str(s["flags"])
					and str(s["flags"]).begins_with("--cam=175.30,-14.10,-972.80 --yaw=165.60 --pitch=-14.10"), "the render size or flags are off: %s" % out[1])
	# A smaller copy of the same picture reads the same; a screenshot with no code says so.
	var small := shot.duplicate() as Image
	small.resize(990, 2151, Image.INTERPOLATE_BILINEAR)
	small.save_png(dir.path_join("small.png"))
	var o2 := _run_tool(tool_py, dir.path_join("small.png"))
	_expect(o2.size() == 2 and o2[0] == 0, "a resized screenshot did not read: %s" % str(o2))
	var blank := Image.create(1320, 2868, false, Image.FORMAT_RGB8)
	blank.fill(Color(0.1, 0.1, 0.1))
	blank.save_png(dir.path_join("blank.png"))
	var o3 := _run_tool(tool_py, dir.path_join("blank.png"))
	_expect(o3.size() == 2 and o3[0] == 1, "a screenshot with no stamp did not exit 1: %s" % str(o3))
	# 2026-12-12 (Codex review): a letterbox edge above the stamp must not hide it, and a fixed
	# look (game_clock off, e.g. --time=night) still renders at its hour, not as Day.
	var fixed := PromoStamp.pack({"x": 1.0, "y": 2.0, "z": 3.0, "yaw": 10.0, "tilt": 20.0, "frame": 50.0, "screen": 90.0,
			"ratio": 9.0 / 16.0, "hour": 22.5, "date": 20261212, "weather": 0, "game_clock": false})
	var decoy := shot.duplicate() as Image
	decoy.fill_rect(Rect2i(0, 80, 1320, 10), Color.WHITE)
	decoy.fill_rect(Rect2i(0, 90, 1320, 10), Color.BLACK)
	var fcode := PromoStamp.image(fixed, 1320)
	decoy.blit_rect(fcode, Rect2i(Vector2i.ZERO, fcode.get_size()), Vector2i(0, 2868 - 260 + (260 - fcode.get_height()) / 2))
	decoy.save_png(dir.path_join("decoy.png"))
	var o4 := _run_tool(tool_py, dir.path_join("decoy.png"))
	_expect(o4.size() == 2 and o4[0] == 0, "a border above the stamp hid it: %s" % str(o4))
	if o4.size() == 2 and o4[0] == 0:
		var s4: Variant = JSON.parse_string(o4[1])
		_expect(s4 is Dictionary and "--clock=22:30" in str(s4["flags"]) and "--game-clock" in str(s4["flags"]),
				"a fixed-look shot lost its hour (rendered as Day): %s" % o4[1])
	# The packed bytes: the check and the filler.
	_expect(bytes.size() == PromoStamp.BYTES and bytes[PromoStamp.PACKED + 4] == 0xA5, "the stamp's bytes are not the layout's")


## python3 -I promo_shot.py PNG --json: [exit code, stdout], or [] when python3 is missing.
func _run_tool(tool_py: String, png: String) -> Array:
	var output: Array = []
	var code := OS.execute("python3", ["-I", tool_py, png, "--json"], output, true)
	if code == -1:
		return []
	return [code, str(output[0]).strip_edges() if output.size() > 0 else ""]


func _expect(fact: bool, what: String) -> void:
	if not fact:
		_fails.append(what)


func _clock_tod() -> TimeOfDay:
	var t := TimeOfDay.new()
	root.add_child(t)
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	t.setup(Environment.new(), sun, ShaderMaterial.new(), -50.0)
	t.start_clock(20261120)
	return t


func _clock() -> void:
	var t := _clock_tod()
	var h0 := float(t.local_clock()["hour"])
	_expect(GameTime.nudge(t, 15.0), "nudge refused a clock")
	var h1 := float(t.local_clock()["hour"])
	_expect(absf(h1 - h0 - 0.25) < 0.01, "+15 moved the clock from %.3f to %.3f" % [h0, h1])
	GameTime.nudge(t, -15.0)
	_expect(absf(float(t.local_clock()["hour"]) - h0) < 0.01, "-15 did not come back to %.3f" % h0)
	# Past midnight, both ways: Friday 23:50 + 15 is Saturday 00:05, and back.
	t.set_hour(23.0 + 50.0 / 60.0, true)
	var wd := int(t.local_clock()["weekday"])
	GameTime.nudge(t, 15.0)
	var c := t.local_clock()
	_expect(absf(float(c["hour"]) - (5.0 / 60.0)) < 0.01 and int(c["weekday"]) == wd % 7 + 1,
			"23:50 + 15 min is not 00:05 the next day: %s (was weekday %d)" % [c, wd])
	GameTime.nudge(t, -15.0)
	c = t.local_clock()
	_expect(absf(float(c["hour"]) - (23.0 + 50.0 / 60.0)) < 0.01 and int(c["weekday"]) == wd, "00:05 - 15 min is not 23:50 back: %s" % [c])
	# The light follows at once: noon is the day's, 23:00 the night's.
	t.set_hour(12.0, true)
	GameTime.nudge(t, 11.0 * 60.0)
	_expect(t.look_mode() == TimeOfDay.NIGHT, "+11 h from noon is not night's light (%d)" % t.look_mode())
	_expect(not GameTime.nudge(null, 15.0), "nudge without a clock said yes")


func _game() -> Game:
	var g := Game.new()
	g.cam = Camera3D.new()
	g.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	g.cam.size = 80.0
	g.cam.near = 1.0
	g.add_child(g.cam)
	g.car = Node3D.new()
	g.heli = Node3D.new()
	g.add_child(g.car)
	g.add_child(g.heli)
	g.map = Fakes.FlatMap.new()
	g.add_child(g.map)
	g.tod = _clock_tod()
	g.settings.persistent = false
	root.add_child(g)
	return g


func _promo() -> void:
	var g := _game()
	var p := PromoMode.new()
	p.game = g
	p.log_on = false
	g.add_child(p)
	_expect(not p.frame(0.016) and not p.holds_car() and p.get_child_count() == 0, "Promo Mode off still placed the camera or built its panel")

	# CAR: on the car, its heading plus the offset.
	g.car.global_position = Vector3(100.0, 0.0, -50.0)
	g.car.rotation.y = deg_to_rad(30.0)
	p.set_on(true)
	_expect(p.on and p.get_child_count() > 0, "set_on did not build the panel")
	p.yaw_offset = 90.0
	p.pitch = 45.0
	p.size = 120.0
	p._snap = true
	_expect(p.frame(0.016), "frame did not place the camera")
	_expect(p.focus.distance_to(g.car.global_position) < 0.01, "CAR: the focus %s is not the car %s" % [p.focus, g.car.global_position])
	_expect(absf(wrapf(p.yaw - 120.0, -180.0, 180.0)) < 0.01, "CAR: yaw %.1f is not heading 30 + offset 90" % p.yaw)
	_expect(is_equal_approx(g.cam.size, 120.0) and is_equal_approx(g.camera_pitch, -45.0), "the camera's view or tilt is not the panel's")
	var back := g.cam.global_position - p.focus
	_expect(back.normalized().dot(g.cam.global_transform.basis.z) > 0.9999 and back.length() >= 499.0,
			"the camera does not look at the focus from the game's distance")
	_expect(g.cam.far > back.length() + 60.0, "the far plane %.0f stops short of the ground" % g.cam.far)
	_expect(not p.holds_car(), "CAR held the car")

	# FREE: the car waits; a drag moves the focus over the ground by the finger's way.
	p._set_cam(PromoMode.Cam.FREE)
	_expect(p.holds_car(), "FREE did not park the car")
	p.yaw = 0.0
	p.pitch = 30.0
	p.size = 100.0
	var f0 := p.focus
	var h := maxf(p.get_viewport().get_visible_rect().size.y, 1.0)
	p._pan(Vector2(0.0, h * 0.5))  # half the screen down: the camera goes forward (north at yaw 0)
	var moved := p.focus - f0
	_expect(absf(moved.x) < 0.01 and absf(moved.z + 100.0) < 0.5,
			"a drag of half the screen at 100 m and 30 degrees moved the focus %s, not 100 m north" % moved)
	p.move = Vector3(PromoMode.GLIDE_STEP * 4.0, 0.0, 0.0)
	var f1 := p.focus
	for i in 120:
		p.frame(1.0 / 60.0)
	var glided := f1.z - p.focus.z
	_expect(glided > 0.5 and glided < PromoMode.GLIDE_STEP * 4.0 * p.size * 2.0, "GLIDE did not ease forward (%.2f m in 2 s)" % glided)
	p._stop_moves()

	# The clock's speed reaches the clock, and off gives the game's back.
	p.speed_i = 0
	p._apply_speed()
	_expect(g.tod.speed == 0.0, "PAUSE did not stop the clock")
	p.speed_i = 4
	p._apply_speed()
	_expect(g.tod.speed == PromoMode.SPEEDS[4], "600x did not reach the clock")

	# A saved shot comes back with NEXT; COPY's flags are the frame.
	p.focus = Vector3(-845.0, 0.0, 415.0)
	p.yaw = 12.0
	p.pitch = 32.0
	p.size = 60.0
	p._save_shot()
	_expect(g.settings.promo_shots.size() == 1, "SAVE kept %d shots" % g.settings.promo_shots.size())
	var flags := p.shot_flags()
	p.focus = Vector3.ZERO
	p.yaw = 200.0
	p.size = 300.0
	p.shot_i = -1
	p._next_shot()
	_expect(p.focus.distance_to(Vector3(-845.0, 0.0, 415.0)) < 0.1 and absf(p.yaw - 12.0) < 0.1 and absf(p.pitch - 32.0) < 0.1 \
			and absf(p.size - 60.0) < 0.1, "NEXT did not bring the shot back: %s %.1f %.1f %.1f" % [p.focus, p.yaw, p.pitch, p.size])
	var cam := ""
	for part in flags.split(" "):
		if part.begins_with("--cam="):
			cam = part.trim_prefix("--cam=")
	var xyz := FollowCamera.parse_free(cam)
	_expect(xyz.size() == 3 and absf(float(xyz[0]) + 845.0) < 0.1 and absf(float(xyz[2]) - 415.0) < 0.1,
			"COPY's --cam does not read back as the focus: %s" % flags)
	_expect("--pitch=-32.0" in flags and "--yaw=12.0" in flags and "--size=60.0" in flags and "--game-clock" in flags \
			and "--clock=" in flags and "--date=2026" in flags, "COPY's flags are not the frame: %s" % flags)
	p._drop_shot()
	_expect(g.settings.promo_shots.is_empty(), "DELETE kept the shot")

	# The flag's switches.
	p.use_flag("free,grid,9:16,ghost")
	_expect(p.cam_mode == PromoMode.Cam.FREE and p.grid and str(PromoMode.GUIDES[p.guide][0]) == "9:16" \
			and p.hud_show == PromoMode.HudShow.GHOST, "--promo=free,grid,9:16,ghost did not set them")

	# VERTICAL: the guide goes 9:16, the view keeps its metres per pixel when the screen's height
	# changes, HORIZONTAL brings the full screen back.
	_expect(PromoMode.can_turn(), "a desktop build may not turn")
	p.guide = 0
	p.set_portrait(true)
	_expect(p.portrait and str(PromoMode.GUIDES[p.guide][0]) == "9:16" and (p._buttons["rotate"] as Button).text == "HORIZONTAL",
			"VERTICAL did not take the 9:16 guide or its button")
	p.size = 80.0
	p._last_h = p.get_viewport().get_visible_rect().size.y * 0.5
	p._place_panel()
	_expect(is_equal_approx(p.size, 160.0), "a screen twice as tall did not double the view's height (%.1f m)" % p.size)
	p.set_portrait(false)
	_expect(not p.portrait and p.guide == 0, "HORIZONTAL did not bring the full screen back")
	p.set_portrait(true)

	_frame_and_stamp(p)

	# Off: the game's camera, speed and car back (and the screen landscape).
	var cuts := g.cuts
	# Promo Mode's buttons need the taps: the HUD's first-drive lesson swallows every non-pedal tap,
	# so it must stand down while Promo Mode is open (F 2026-12-17, VERTICAL did nothing).
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	var allowed_at := hud_src.find("func lesson_allowed()")
	if allowed_at < 0 or not hud_src.substr(allowed_at, 400).contains("promo_up"):
		_fails.append("hud.gd lesson_allowed() ignores promo_up: the lesson swallows the promo buttons' taps")
	p.set_on(false)
	_expect(not p.frame(0.016) and not p.holds_car() and g.cuts == cuts + 1, "off did not give the camera back")
	_expect(is_equal_approx(g.tod.speed, Pacer.num("time", "speed")), "off left the clock at %.0fx" % g.tod.speed)
	_expect(is_equal_approx(g.camera_pitch, -g.settings.pitch), "off left the tilt at %.1f" % g.camera_pitch)
	_expect(not p.portrait, "off left the screen vertical")


## The Powiśle rig sets CityLife.no_riders (no bikes through F's frame); its _exit_tree gives the
## riders back, so a scene that goes on without the reel is never left without cyclists.
func _riders_back() -> void:
	var rig: Node3D = (load("res://scripts/promo_powisle.gd") as GDScript).new()
	rig.set_process(false)
	CityLife.no_riders = true
	root.add_child(rig)
	if CityLife.rider_count(12.0) != 0:
		_fails.append("the Powiśle rig's riders switch does not stop the riders")
	root.remove_child(rig)
	rig.free()
	if CityLife.no_riders:
		_fails.append("CityLife.no_riders stays on after the Powiśle rig leaves the tree")


func _finger(index: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await process_frame


## F 2026-12-22: the panel lies over the minimap, and the HUD reads its touches before the GUI does.
## One finger drawn 60 px across the screen; how far the camera's focus went.
func _drag(p: PromoMode, index: int, from: Vector2) -> float:
	var before := p.focus
	await _finger(index, from, true)
	for k in 3:
		var d := InputEventScreenDrag.new()
		d.index = index
		d.relative = Vector2(20.0, 0.0)
		d.position = from + d.relative * (k + 1)
		Input.parse_input_event(d)
		Input.flush_buffered_events()
		await process_frame
	var went := p.focus.distance_to(before)
	await _finger(index, from + Vector2(60.0, 0.0), false)
	p._glide = Vector2.ZERO
	return went


## FREE: one finger flies the camera from anywhere off the panel, upright and lying, and nothing in
## the car or the map hears it; a finger whose release was lost must not turn it into a pinch (F
## 2026-12-22: on the phone the view zoomed and turned but the camera never left the car).
func _free_flies(p: PromoMode, hud: CanvasLayer) -> void:
	var maps := [0]
	var count := func() -> void: maps[0] += 1
	hud.map_pressed.connect(count)
	for size: Vector2i in [Vector2i(2868, 1320), Vector2i(1320, 2868)]:
		root.size = size
		p.portrait = size.y > size.x
		p._panel_open = p.portrait
		p._set_cam(PromoMode.Cam.FREE)
		_expect(not p._panel.visible, "%s: the open panel covers the ground FREE flies over" % size)
		for i in 3:
			await process_frame
		var screen := Vector2(size)
		for at: Vector2 in [screen * 0.5, screen * Vector2(0.2, 0.85), hud._gas_centre(), hud._strip_hint_centre(),
				Vector2(hud._minimap.get_global_rect().get_center().x, hud._minimap.get_global_rect().end.y - 6.0)]:
			if p.control_at(at) != null:
				continue
			var went: float = await _drag(p, 0, at)
			_expect(went > 0.5, "%s: a finger at %s does not fly the camera" % [size, at])
			_expect(not hud.gas and hud._stick_index == -1 and maps[0] == 0, "%s: FREE's finger at %s also drove or opened the map" % [size, at])
		# Lost releases: in a pause, when iOS takes the screen, and with no word at all.
		for how: String in ["pause", "focus", "silent"]:
			await _finger(0, screen * 0.5, true)
			await _finger(1, screen * 0.6, true)
			match how:
				"pause":
					paused = true
					await _finger(1, screen * 0.6, false)
					await _finger(0, screen * 0.5, false)
					paused = false
				"focus":
					p.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				"silent":
					await _finger(0, screen * 0.5, false)
					p._touch_ms[1] = Time.get_ticks_msec() - PromoMode.FINGER_STALE - 1
			var view := p.size
			var went: float = await _drag(p, 0, screen * 0.5)
			_expect(went > 0.5 and is_equal_approx(p.size, view), "%s: after a release lost to %s one finger no longer flies" % [size, how])
			p._drop_fingers()
		# Two fingers still pinch, the first one resting for a while.
		var wide := p.size
		await _finger(0, screen * 0.5, true)
		p._touch_ms[0] = Time.get_ticks_msec() - PromoMode.FINGER_STALE - 1
		await _finger(1, screen * 0.7, true)
		for k in 4:
			var d := InputEventScreenDrag.new()
			d.index = k % 2
			d.relative = Vector2(0.0, 30.0 if d.index == 1 else -30.0)
			d.position = screen * (0.7 if d.index == 1 else 0.5) + d.relative * (1 + k / 2)
			Input.parse_input_event(d)
			Input.flush_buffered_events()
			await process_frame
		_expect(p.size < wide, "%s: two fingers no longer pinch" % size)
		await _finger(0, screen * 0.5, false)
		await _finger(1, screen * 0.7, false)
		_expect(p._touches.is_empty() and p._touch_lost.is_empty(), "%s: a lifted finger is still held" % size)
	hud.map_pressed.disconnect(count)
	p._set_cam(PromoMode.Cam.CAR)
	root.size = Vector2i(2868, 1320)
	p.set_portrait(false)
	for i in 3:
		await process_frame


func _touches_reach_the_panel() -> void:
	var was := root.size
	root.size = Vector2i(2868, 1320)
	var hud: CanvasLayer = Hud.new()
	root.add_child(hud)
	hud.setup_minimap({"areas": [], "roads": [{"p": [-200.0, 0.0, 200.0, 0.0], "k": "primary", "w": 12.0}],
			"bounds": [-900.0, -600.0, 900.0, 600.0], "landmarks": []})
	hud.set_scheme(1)
	var g := _game()
	g.hud = hud
	var p := PromoMode.new()
	p.game = g
	p.log_on = false
	g.add_child(p)
	p.set_on(true)
	var maps := [0]
	hud.map_pressed.connect(func() -> void:
		maps[0] += 1
		paused = true)  # as main.gd does under the full map
	var city := [0]
	hud.tapped.connect(func(_at: Vector2) -> void: city[0] += 1)
	for i in 3:
		await process_frame
	var mini: Rect2 = hud._minimap.get_global_rect()
	_expect(mini.intersects((p._buttons["minus15"] as Button).get_global_rect()), "the panel is off the minimap: this test no longer covers a tap over it")
	for thumb in [false, true]:
		var finger := 1 if thumb else 0
		if thumb:
			await _finger(0, hud._gas_centre(), true)
			_expect(hud.gas, "the thumb is not on GAS")
		p.set_portrait(false)
		p._panel_open = false
		p._refresh()
		for key: String in ["minus15", "plus15", "rotate", "panel", "copy", "readout", "clean"]:
			var what := "%s%s" % [key, " with a thumb on GAS" if thumb else ""]
			var fired := [0]
			var count := func() -> void: fired[0] += 1
			var c: Control = p._readout_box if key == "readout" else p._buttons[key]
			if key != "readout":
				(c as Button).pressed.connect(count)
			_expect(c.is_visible_in_tree(), "%s is not on screen" % what)
			var at := c.get_global_rect().get_center()
			if key == "readout":
				at = Vector2(mini.get_center().x, c.get_global_rect().end.y - 6.0)
				_expect(mini.has_point(at), "the readout is off the minimap")
				_expect(p.control_at(at) == c, "the readout does not take its own touch")
			maps[0] = 0
			city[0] = 0
			await _finger(finger, at, true)
			_expect(hud._stick_index == -1 and not hud.brake and hud.gas == thumb, "%s also steered or pressed a pedal" % what)
			await _finger(finger, at, false)
			if key != "readout":
				_expect(fired[0] == 1, "a tap on %s fired it %d times" % [what, fired[0]])
				(c as Button).pressed.disconnect(count)
			_expect(maps[0] == 0 and city[0] == 0, "a tap on %s also tapped the minimap or the city under it" % what)
			paused = false
		_expect(p.portrait and p._panel_open and p.clean, "the taps did not turn the screen, open the panel and clean it")
		p.clean = false
		p._refresh()
		if thumb:
			await _finger(0, hud._gas_centre(), false)
	await _free_flies(p, hud)
	# Off the panel the game keeps its touches.
	maps[0] = 0
	var bare := Vector2(mini.get_center().x, mini.end.y - 6.0)
	_expect(p.control_at(bare) == null, "the panel takes the bare minimap's touch")
	await _finger(0, bare, true)
	await _finger(0, bare, false)
	_expect(maps[0] == 1, "a tap on the bare minimap no longer opens the map")
	paused = false
	p.set_on(false)
	g.free()
	hud.free()
	root.size = was
