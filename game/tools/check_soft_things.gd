extends SceneTree
## The city objects plan, step 7 (docs/design/drivable-city-build.md item 3, section 5): the soft
## things (scripts/soft_things.gd) on pure cases, then the map's soft lists on both city paths.
##   T1 the box against a segment: the swept hull and the clip (crossing, missing, end-on, inside);
##   T2 a crossing costs Solidity.smash_cost per panel (fence 6 %, hedge 10 %), from both sides the
##      same, the panels under the car's width and no more; two lines at one centroid have distinct IDs;
##   T3 the cap: at most SMASH_CAP within SMASH_CAP_TIME s however many panels go (a long diagonal);
##   T4 a broken panel costs nothing and says nothing the second time; the other line can still break;
##   T5 grinding along a line: GRIND_COST a second, the car nudged out at GRIND_NUDGE m/s, the
##      panels touched go down without their crossing cost; repeating the same grind is free;
##   T6 no sweep under MIN_SPEED, with the collision mask 0 (the boat, the helicopter, the testing
##      autopilots), or with the car on a deck over the fence;
##   T7 rule B: a panel is repaired only far (over REPAIR_FAR m), out of the camera's view and
##      REPAIR_AFTER s or a dawn after it broke; `repair_near`, `reset`, MEMORY (the oldest goes);
##   T8 the contact log writes a smash as a `soft` contact line, apart from the hard ones;
##   T10 the fence-v2 audit (PR #1801): legacy lines (no `tiers`) give the base code's golden sweeps,
##      panels, speeds and `broke` arguments and no `impact`, a legacy creep sweeps nothing; with a
##      tiered sector a parked or standing car sweeps nothing, and unload or `set_soft(false)` forget
##      its tiered sectors and lines; a long tiered grind keeps one `impact` per IMPACT_GAP; a car
##      standing against a tiered fence with a few cm of jitter breaks its panel once and goes quiet;
##   M1 in SECTORS, the runtime build's soft list (map_builder.gd build_sector, the root's "soft"
##      meta) is the prebuilt sector's, number for number, and only S fences, hedges and (the low
##      walls, 2026-12-03) walls are in it (centrum.json `sc`); every source fence, hedge and wall
##      has a unique damage ID at centimetre precision;
##   M2 `--no-soft`: the builder's faces with CityBarriers.soft_off are the build's own, class by class
##      (TD-26: the sector carries its soft lines' colliders, `SoftHard_<class>` bodies on), and those
##      bodies hold exactly SoftThings.hard_faces of its soft list (the build's faces with them off plus
##      the restore are the --no-soft faces: the prebuilt path's hard fences are exact);
##   M3 the settings row (Łamliwe płoty, 2026-11-14), live: a sector loaded with the fences hard (the
##      default) has the --no-soft build's fence and hedge faces, on both paths; `set_soft(true)` turns
##      the soft lines' bodies off (the faces that collide are the build's without them, the sector
##      swept) and `set_soft(false)` on again (the --no-soft faces again, nothing swept, every broken
##      panel standing); TD-26: the sector's load makes no faces (no `harden`, only a layer flip).
## Step 8a (drivable-city-build.md item 4), the parked cars that are pushed:
##   P1 end-on: square into a car's end the player keeps 0.75 of its speed, the car slides along its
##      length Solidity.push_slide of PUSH_SHARE of it, no spin, one `pushed`, one soft contact line;
##   P2 side: square into its side the same, the car slides sideways; brushing along its side at 5 deg
##      keeps push_keep(sin 5 deg) (0.98) and barely moves it; a hit near an end turns it the way it was
##      pushed (that end goes further than the other); a creep at 1 m/s still moves it, a little;
##   P3 wedged: a wall a hand behind it (the slide clamped under PUSH_WEDGED): nothing pushed, the
##      player's speed untouched, a `parked` box collider where the car stands (car.gd answers it as a
##      wall with the preset's rules), gone once the player is HARD_NEAR m away;
##   P4 a chain of two: the first car slides into the one behind it, which slides on; the two end apart;
##   P5 rest never in a lane: pushed toward a lane it stops short, clear of every lane; with the only
##      clear rest under PUSH_WEDGED (a lane at its nose) it cannot move: a wall; its bay in the lanes
##      and lanes all the way, it is `towed` and hidden out of view; pushed away from the lane it slides
##      as friction stops it;
##   P6 its tile slot follows the shove, unload and reload, return by rule B (far, out of view, 10 min),
##      and reset. With a renderer, the slot keeps its paint and packed preset throughout;
##   P7 settings off (`no_soft`): the cars' colliders are the builder's `Solid_parked`, on, none
##      swept; turned on live that body goes off (layer 0) and a push moves a car; off again it is on,
##      the car in its bay;
##   M4 in SECTORS, the runtime and prebuilt "soft_cars" lists are the same and every own car has its
##      instance in its tile's MultiMesh (both paths); M2 and M3 hold the `parked` faces too: the build
##      files every parked collider as main did; swept, only the landmark guard's cars collide;
##   M5 the lane rule over the map's cars (SECTORS; --all every sector): each car pushed off both sides
##      and both ends at 8 m/s, no walls: its rest in a lane counted with friction alone (the defect
##      class) and with the rule (what is left is towed); its bay in a lane counted apart (8b's matter).
##   M6 the cost, the prebuilt sector -2,0: three cars sliding, then the player driving past its cars,
##      each under 0.1 ms a frame.
##   M7 an unnamed whole-city root can be swept, so the monolithic build breaks fences too.
## Prints `check_soft_things: OK (...)` (exit 0) or the problems (exit 1). The map part needs the
## sector split and the prebuilt sectors (tools/setup_map.sh); --all compares every sector (slow).
##   godot --headless --path game --script res://tools/check_soft_things.gd [-- --all --sectors=i,j;i,j --verbose]

const SoftThings := preload("res://scripts/soft_things.gd")
const Solidity := preload("res://scripts/solidity.gd")
const BarrierRules := preload("res://scripts/barrier_rules.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const ContactLog := preload("res://scripts/contact_log.gd")
const Car := preload("res://scripts/car.gd")
const Fakes := preload("res://tools/fakes.gd")
const Models := preload("res://scripts/models.gd")
const MapBuilder := preload("res://scripts/map_builder.gd")
const Chunked := preload("res://scripts/chunked_surface.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")

## The stadium's grounds (3,-1: 127 hedges and 35 fences), Marszałkowska and the spawn (-2,0),
## Powiśle and the river (0,-1), the Old Town (-2,-3).
const SECTORS: Array[Vector2i] = [Vector2i(3, -1), Vector2i(-2, 0), Vector2i(0, -1), Vector2i(-2, -3)]
const DT := 1.0 / 60.0

## The dummy renderer discards per-slot writes. Capture the arguments sent to the renderer in P6.
class SlotRecordingSoftThings extends SoftThings:
	var written_mesh: MultiMesh
	var written_slot := -1
	var written_xf := Transform3D()
	## Every slot's last transform (P8): slot -> Transform3D.
	var written := {}

	func _set_parked_slot_transform(mm: MultiMesh, slot: int, xf: Transform3D) -> void:
		written_mesh = mm
		written_slot = slot
		written_xf = xf
		written[slot] = xf
		super(mm, slot, xf)


## A ground that climbs to the south, for a parked car on a slope.
static func _ramp_height(_x: float, z: float) -> float:
	return (z - 100.0) * 0.2


var problems: Array[String] = []
var verbose := false
## M3: the time the hard restores took (soft_things.gd harden_usec) and how many were made.
var _m3_usec := 0
var _m3_hardens := 0
var _broke: Array = []
var _impacts: Array = []
var _impact_sfx: Fakes.Sfx
var _repaired: Array = []
var _car: Car
var _soft: SlotRecordingSoftThings
## Step 8a: the pushes seen ([id, at, dir, speed]) and the cars back in their bays.
var _pushed: Array = []
var _returned: Array = []
## M5's counts.
## M4: parked cars kept hard by the landmark guard (map_builder.gd soft_cars_guarded), over the sectors.
var _guarded := 0
var _m5 := {"cars": 0, "pushes": 0, "natural": 0, "ruled": 0, "wedged": 0, "bays": 0, "usec": 0}


func _initialize() -> void:
	# W2 of the walls look: --barriers=classic|typed builds the city in that look (the palette's by default).
	Solidity.barrier_look_from(OS.get_cmdline_user_args())
	CityBarriers.fence_v2 = "--fence-v2" in OS.get_cmdline_user_args()
	var all := false
	var cases_only := false
	var only: Array[Vector2i] = []
	for a in OS.get_cmdline_user_args():
		if a == "--verbose":
			verbose = true
		elif a == "--cases":
			cases_only = true
		elif a == "--all":
			all = true
		elif a.begins_with("--sectors="):
			for part in a.trim_prefix("--sectors=").split(";"):
				var v := part.split_floats(",")
				only.append(Vector2i(int(v[0]), int(v[1])))
	await process_frame  # the root is in the tree from the first frame on (global transforms)
	var t0 := Time.get_ticks_msec()
	_t1_clip()
	_t2_crossing()
	_t3_cap()
	_t4_twice()
	_t5_grind()
	_t6_skips()
	_t9_fence_feel()
	_t10_audit()
	_t7_rule_b()
	_t8_log()
	_p1_end_on()
	_p2_side()
	await _p3_wedged()
	_p4_chain()
	_p5_lanes()
	_parked_mesh()
	_p6_bay()
	_p7_settings()
	_p8_keep_clear()
	_placement_occupancy()
	_whole_city()
	var cases_ms := Time.get_ticks_msec() - t0
	var map_note := "no map part (--cases)" if cases_only else _map_part(all, only)
	if not cases_only and CityBarriers.prebuilt_rules_issue() == "":
		var before := problems.size()
		var m6 := await _m6_cost(SECTORS[1])
		for _try in 2:
			if problems.size() == before:
				break
			problems.resize(before)  # timing on a shared machine: measured again, up to three times
			m6 = await _m6_cost(SECTORS[1])
		map_note += "; M6 " + m6
	if problems.is_empty():
		print("check_soft_things: OK (the cases in %d ms; %s; %d ms)" % [cases_ms, map_note, Time.get_ticks_msec() - t0])
		quit(0)
	else:
		for p in problems:
			print("PROBLEM %s" % p)
		print("check_soft_things: %d problems" % problems.size())
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)
	elif verbose:
		print("   ok  %s" % what)


# --- the pure cases ------------------------------------------------------------------------------

## A fence (or hedge) along x from x0 to x1 at z, its foot at y0, `panels` of 2 m.
static func _line(kind: String, x0: float, x1: float, z: float, y0 := 0.0, height := 1.6, id := "test") -> Dictionary:
	var length := x1 - x0
	return {"ids": PackedStringArray([id]), "kinds": PackedStringArray([kind]), "mats": PackedStringArray(["leaf" if kind == "hedge" else "metal"]),
			"panels": PackedInt32Array([ceili(length / CityBarriers.PANEL)]),
			"segs": PackedFloat64Array([0.0, x0, z, x1, z, y0, y0, 0.05, height, 0.0, 1.0])}


## A fresh soft_things with one sector holding `soft`, a real car (car.gd, its own physics off: the
## case moves it) at `at`, heading `yaw`.
func _setup(soft: Dictionary, at: Vector3, yaw: float) -> void:
	if _soft != null:
		_soft.free()
	if _car != null:
		_car.free()
	_soft = SlotRecordingSoftThings.new()
	root.add_child(_soft)
	_soft.set_physics_process(false)
	if not soft.is_empty():
		var sec := Node3D.new()
		sec.name = "s_0_0"
		sec.set_meta(&"soft", soft)
		_soft.add_sector(sec)
		sec.free()  # its list is kept (a root leaving the tree drops it; this one never was in)
	_car = Car.new()
	root.add_child(_car)
	_car.set_physics_process(false)
	_car.global_position = at
	_car.rotation.y = yaw
	_soft.car = _car
	_broke.clear()
	_impacts.clear()
	_repaired.clear()
	_soft.broke.connect(func(id: String, panel: int, kind: StringName, _at: Vector3, _d: Vector3, _s: float) -> void: _broke.append([id, panel, kind]))
	_soft.repaired.connect(func(id: String, panel: int) -> void: _repaired.append([id, panel]))


## Drives the car at velocity `v` for `frames` frames (it moves by its own vel, as car.gd leaves it).
func _drive(v: Vector3, frames: int) -> void:
	_car.vel = v
	_soft.step(DT)  # the first frame only remembers where the car was
	for _i in frames:
		_car.global_position += _car.vel * DT
		_soft.step(DT)


func _t1_clip() -> void:
	var still := Transform3D(Basis(), Vector3(0, 0, 0))
	var hull := SoftThings.swept_hull(still, Transform3D(Basis(), Vector3(0, 0, -1)), Vector2(0.9, 2.0))
	_expect(hull.size() >= 4, "T1 the swept hull has corners (%d)" % hull.size())
	var across := SoftThings.clip(Vector2(-5, 0), Vector2(5, 0), hull)
	_expect(is_equal_approx(across.x, 0.41) and is_equal_approx(across.y, 0.59), "T1 a segment across the car is cut to its width: %s" % across)
	var miss := SoftThings.clip(Vector2(-5, 4), Vector2(5, 4), hull)
	_expect(miss.x < 0.0, "T1 a segment 4 m off misses: %s" % miss)
	var inside := SoftThings.clip(Vector2(-0.2, -0.5), Vector2(0.2, -0.5), hull)
	_expect(is_equal_approx(inside.x, 0.0) and is_equal_approx(inside.y, 1.0), "T1 a segment inside the hull is whole: %s" % inside)
	var end_on := SoftThings.clip(Vector2(0, 5), Vector2(0, 1.5), hull)
	_expect(end_on.x >= 0.0 and end_on.x < 1.0 and is_equal_approx(end_on.y, 1.0), "T1 a segment ending in the box is cut at the box: %s" % end_on)
	# The swept part counts: the box moved 3 m in one frame covers a segment it jumped over.
	var jump := SoftThings.swept_hull(still, Transform3D(Basis(), Vector3(0, 0, -3)), Vector2(0.9, 2.0))
	_expect(SoftThings.clip(Vector2(-5, -2.5), Vector2(5, -2.5), jump).x >= 0.0, "T1 the hull covers the frame's motion")


func _feel_line(kind: String, tier: int, material := "metal", z := 0.0) -> Dictionary:
	var data := _line(kind, -3.0, 3.0, z, 0.0, 0.6, kind)
	data["mats"] = PackedStringArray([material])
	if tier >= 0:
		data["tiers"] = PackedByteArray([tier])
	return data


func _capture_impacts() -> void:
	_impact_sfx = Fakes.Sfx.new()
	_soft.add_child(_impact_sfx)
	_soft.connect("impact", func(sound: String, _kind: StringName, at: Vector3, gain: float, ms: int, strength: float) -> void:
		_impact_sfx.play_at(sound, at, gain)
		_impacts.append([sound, gain, ms, strength]))


func _t9_fence_feel() -> void:
	var low := CityBarriers.BarrierRules.Tier.LOW
	var light := CityBarriers.BarrierRules.Tier.LIGHT
	var start := Vector3(0, 0, 2)
	# The same one-panel iron crossing keeps the original class prices without tier data.
	for kind: String in ["wall", "fence"]:
		var keep: float = 0.88 if kind == "wall" else 0.94
		_setup(_feel_line(kind, -1), start, 0.0)
		_drive(Vector3(0, 0, -15), 1)
		_expect(_broke.size() == 1 and _car.vel.is_equal_approx(Vector3(0, 0, -15 * keep)),
				"T9 default unchanged: %s keeps its original velocity after one iron panel" % kind)
		for speed: float in [0.0, 0.2, 1.99, 2.0, 5.0, 15.0, 30.0]:
			_setup(_feel_line(kind, light), start, 0.0)
			_capture_impacts()
			_drive(Vector3(0, 0, -speed), 1)
			var label := "T9 LIGHT iron %s at %.2f m/s" % [kind, speed]
			_expect(_broke.size() == int(speed > 0.0), label + " folds on the first moving tick")
			_expect(_car.vel.is_equal_approx(Vector3(0, 0, -speed * (1.0 if speed < 2.0 else 0.94))),
					label + " keeps the expected velocity")
			_expect(_impact_sfx.played.size() == int(speed > 0.0), label + " plays one sound per impact")
			if speed > 0.0:
				var gain := -8.0 if speed < 2.0 else clampf((speed - 12.0) * 0.25, -4.0, 2.0)
				var want := [["smash_fence_metal", gain, 0 if speed < 2.0 else 25, 0.0 if speed < 2.0 else 0.25]]
				_expect(_impacts == want, label + " uses the expected gain and buzz")
	var materials: Array[Array] = [[low, "stone", 0.02, "smash_stone", -4.0, 15, 0.15],
			[low, "leaf", 0.02, "smash_hedge", -4.0, 15, 0.15],
			[light, "leaf", 0.08, "smash_hedge", 0.0, 25, 0.25],
			[light, "wood", 0.06, "smash_fence_wood", 0.0, 25, 0.25],
			[light, "sheet", 0.06, "smash_fence_metal", 0.0, 25, 0.25]]
	for row: Array in materials:
		var tier: int = row[0]
		var material: String = row[1]
		var price: float = row[2]
		_setup(_feel_line("wall", tier, material), start, PI)
		_capture_impacts()
		_drive(Vector3(0, 0, -12), 1)
		_expect(_car.vel.is_equal_approx(Vector3(0, 0, -12 * (1.0 - price))) and _broke.size() == 1,
				"T9 reverse %s crossing charges the tier and material price" % material)
		_expect(_impacts == [[row[3], row[4], row[5], row[6]]], "T9 %s selects its material sound and tier feedback" % material)
	_t9_grind(low, light)
	_t9_budget(low, light)
	_t9_creep(light)


func _t9_grind(low: int, light: int) -> void:
	for tier: int in [low, light]:
		for angle: float in [14.9, 15.0]:
			var way := Vector3(cos(deg_to_rad(angle)), 0, -sin(deg_to_rad(angle)))
			var velocity := way * 12.0
			var start := Vector3(0, 0, 0.1)
			_setup(_feel_line("wall", tier), start, atan2(-way.x, -way.z))
			_drive(velocity, 1)
			if angle < 15.0:
				var rate := 0.01 if tier == low else 0.03
				var target := 0.10 if tier == low else 0.30
				_expect(is_equal_approx(_car.vel.x, velocity.x * (1.0 - rate * DT))
						and is_equal_approx(_car.vel.z, velocity.z * (1.0 - rate * DT) + target)
						and _car.vel.dot(way) > 0.0 and _broke.size() > 0,
						"T9 tier %d at 14.9 degrees pays one grind and a clamped outward impulse" % tier)
			else:
				var price := 0.02 if tier == low else 0.06
				var window: Array[Vector2] = []
				var keep := 1.0
				for _panel in _broke.size():
					keep *= 1.0 - SoftThings.cap_take(window, 0.0, price)
				_expect(_broke.size() > 0 and _car.vel.is_equal_approx(velocity * keep),
						"T9 tier %d at 15 degrees crosses without a nudge" % tier)
			_broke.clear()
			_car.global_position = start
			_soft.reset_motion()
			_drive(velocity, 1)
			_expect(_broke.is_empty() and _car.vel.is_equal_approx(velocity), "T9 an immediate second pass is free")


func _t9_budget(low: int, light: int) -> void:
	var data := _feel_line("wall", low, "stone")
	data["ids"] = PackedStringArray(["wall", "fence", "hedge"])
	data["kinds"] = PackedStringArray(["wall", "fence", "hedge"])
	data["mats"] = PackedStringArray(["stone", "metal", "leaf"])
	data["tiers"] = PackedByteArray([low, light, light])
	data["panels"] = PackedInt32Array([3, 3, 3])
	data["segs"] = PackedFloat64Array([0, -3, 0, 3, 0, 0, 0, 0.05, 0.6, 0, 1,
			1, -3, 0, 3, 0, 0, 0, 0.05, 0.6, 0, 1, 2, -3, 0, 3, 0, 0, 0, 0.05, 0.6, 0, 1])
	_setup(data, Vector3(0, 0, 2), 0.0)
	_capture_impacts()
	_drive(Vector3(0, 0, -15), 1)
	_expect(_broke.size() == 3 and is_equal_approx(_car.vel.z, -15 * 0.98 * 0.94 * 0.93),
			"T9 overlapping lines keep per-panel damage and share the 15% cap")
	_expect(_impact_sfx.played.size() == 1 and _impacts == [["smash_hedge", 0.75, 25, 0.25]],
			"T9 the strongest overlapping impact gets one sound and buzz")
	var debris := _soft.get_node_or_null(^"SmashDebris") as GPUParticles3D
	_expect(debris != null and roundi(debris.amount * debris.amount_ratio) == 18, "T9 the strongest hit gets the LIGHT burst")
	_settle(7)
	_expect(_soft.smash_near(Vector2(-2.0, 0), Vector2.UP, 1.0) == 1 and _impact_sfx.played.size() == 1,
			"T9 debug smash breaks another panel inside the shared feedback window")
	_expect(debris != null and roundi(debris.amount * debris.amount_ratio) == 18, "T9 the suppressed debug hit also skips its burst")
	_settle(1)
	_expect(_soft.smash_near(Vector2(2.0, 0), Vector2.UP, 1.0) == 1 and _impact_sfx.played.size() == 2,
			"T9 debug smash can give feedback again after 120 ms")
	_expect(debris != null and debris.amount == 18 and roundi(debris.amount * debris.amount_ratio) == 8, "T9 the LOW burst reuses the LIGHT emitter")
	var segs: PackedFloat64Array = data["segs"]
	for o: int in [11, 22]:
		segs[o + 2] = 0.6
		segs[o + 4] = 0.6
	data["segs"] = segs
	_setup(data, Vector3(0, 0, 0.2), -PI * 0.5)
	_drive(Vector3(12, 0, 0), 1)
	_expect(is_equal_approx(_car.vel.x, 12 * (1.0 - 0.03 * DT)), "T9 overlapping grinds pay the greatest rate once")
	_expect(is_equal_approx(_car.vel.z, 0.10), "T9 the nearest intact panel supplies the one outward nudge")


func _t9_creep(light: int) -> void:
	var data := _feel_line("wall", light)
	_setup(data, Vector3(0, 0, 1.5), PI * 0.5)
	_soft.step(DT)
	_car.vel = Vector3(0, 0, -5)
	_car.rotate_y(-PI * 0.5)
	_soft.step(DT)
	_expect(_broke.is_empty(), "T9 steering in place does not fold a panel")
	_car.vel = Vector3.ZERO
	_car.global_position.z -= 0.01
	_soft.step(DT)
	_expect(_broke.size() == 1 and _car.vel == Vector3.ZERO, "T9 displacement alone establishes creep")
	for skip: String in ["parked", "mask", "jump", "deck"]:
		_setup(data, Vector3(0, 4.0 if skip == "deck" else 0.0, 2.0), 0.0)
		_car.parked = skip == "parked"
		if skip == "mask":
			_car.collision_mask = 0
		_soft.step(DT)
		_car.global_position.z -= 4.1 if skip == "jump" else 0.01
		_soft.step(DT)
		_expect(_broke.is_empty(), "T9 creep skips " + skip)


## T10's golden case, from the base code (git show 3802670:game/scripts/soft_things.gd, run from a temp
## copy through this same scenario on 2026-12-21; PR #1801 printed the same lines): a slanted crossing of
## a fence and a hedge at 14 m/s, a grind along the fence at 10 m/s, a 1.5 m/s creep through it.
## Per phase: the running sweeps and panels, the car's velocity, then each `broke` (id, panel, kind, at,
## direction, speed). The base had no `impact` signal, so any "impact" line is a difference.
const GOLDEN := [
	"sweeps 50 panels 4 vel (-1.2856, 0.0000, -11.9993)",
	"broke gf 4 fence (-1.000, 0.000, 0.000) (-0.107, 0.000, -0.994) 14.080",
	"broke gf 5 fence (1.000, 0.000, 0.000) (-0.107, 0.000, -0.994) 14.080",
	"broke gh 4 hedge (-1.000, 0.000, -4.000) (-0.107, 0.000, -0.994) 12.441",
	"broke gh 5 hedge (1.000, 0.000, -4.000) (-0.107, 0.000, -0.994) 12.441",
	"sweeps 90 panels 8 vel (9.8019, 0.0000, 0.3000)",
	"broke gf 0 fence (-9.000, 0.000, 0.000) (1.000, 0.000, 0.000) 10.000",
	"broke gf 1 fence (-7.000, 0.000, 0.000) (1.000, 0.000, 0.000) 10.000",
	"broke gf 2 fence (-5.000, 0.000, 0.000) (1.000, 0.000, 0.030) 9.975",
	"broke gf 3 fence (-3.000, 0.000, 0.000) (1.000, 0.000, 0.030) 9.915",
	"sweeps 90 panels 8 vel (0.0000, 0.0000, -1.5000)"]


func _t10_audit() -> void:
	_t10_golden()
	_t10_standing()
	_t10_forget()
	_t10_grind_window()
	_t10_jitter()


## The default path (legacy lines, no `tiers`, --fence-v2 off) against the base code's golden lines.
func _t10_golden() -> void:
	var v2 := CityBarriers.fence_v2
	CityBarriers.fence_v2 = false
	var data := {"ids": PackedStringArray(["gf", "gh"]), "kinds": PackedStringArray(["fence", "hedge"]),
			"mats": PackedStringArray(["metal", "leaf"]), "panels": PackedInt32Array([10, 10]),
			"segs": PackedFloat64Array([0.0, -10.0, 0.0, 10.0, 0.0, 0.0, 0.0, 0.05, 1.6, 0.0, 1.0,
					1.0, -10.0, -4.0, 10.0, -4.0, 0.0, 0.0, 0.05, 1.6, 0.0, 1.0])}
	_setup(data, Vector3.ZERO, 0.0)
	_expect(_soft._tiered_ids.is_empty() and _soft._tiered_sectors.is_empty() and not _soft.has_tier("gf")
			and not _soft.has_tier("gh"), "T10 legacy lines are not tiered")
	var log: Array[String] = []
	_soft.broke.connect(func(id: String, panel: int, kind: StringName, at: Vector3, d: Vector3, s: float) -> void:
		log.append("broke %s %d %s (%.3f, %.3f, %.3f) (%.3f, %.3f, %.3f) %.3f" % [id, panel, kind, at.x, at.y, at.z, d.x, d.y, d.z, s]))
	_soft.impact.connect(func(_a: String, _b: StringName, _c: Vector3, _d: float, _e: int, _f: float) -> void: log.append("impact"))
	var got: Array[String] = []
	for phase: Array in [[Vector3(0.3, 0, 5.0), atan2(1.5, 14.0), Vector3(-1.5, 0, -14.0), 50],
			[Vector3(-9.0, 0, 0.6), -PI * 0.5, Vector3(10.0, 0, 0), 40],
			[Vector3(5.0, 0, 1.5), 0.0, Vector3(0, 0, -1.5), 120]]:
		_car.global_position = phase[0]
		_car.rotation.y = phase[1]
		_soft.reset_motion()
		_drive(phase[2], int(phase[3]))
		got.append("sweeps %d panels %d vel (%.4f, %.4f, %.4f)" % [_soft.sweeps, _soft.panels_broken, _car.vel.x, _car.vel.y, _car.vel.z])
		got.append_array(log)
		log.clear()
	_expect(got == Array(GOLDEN, TYPE_STRING, &"", null), "T10 the legacy crossing, grind and creep match the base code: %s" % "\n  ".join(got))
	CityBarriers.fence_v2 = v2


## With a tiered sector in, a parked car and a standing one (no motion, even with speed on its vel) sweep nothing.
func _t10_standing() -> void:
	var light := CityBarriers.BarrierRules.Tier.LIGHT
	for how: String in ["parked", "still", "spinning wheels"]:
		_setup(_feel_line("fence", light), Vector3(0, 0, 2.0), 0.0)
		_car.parked = how == "parked"
		_car.vel = Vector3(0, 0, -6.0) if how == "spinning wheels" else Vector3.ZERO
		_soft.step(DT)
		for i in 120:
			if how == "parked":
				_car.global_position.z -= 0.01  # a parked car is never swept, even moved
			_soft.step(DT)
		_expect(_soft.sweeps == 0 and _broke.is_empty(), "T10 a %s car by a tiered fence sweeps nothing (%d sweeps, %d broke)"
				% [how, _soft.sweeps, _broke.size()])


## An unload and the settings row off drop the sector's tiered lines with it.
func _t10_forget() -> void:
	var light := CityBarriers.BarrierRules.Tier.LIGHT
	_setup(_feel_line("fence", light), Vector3(0, 0, 2.0), 0.0)
	_expect(_soft.has_tier("fence") and _soft._tiered_sectors.has(Vector2i.ZERO), "T10 a tiered sector registers its lines")
	_soft.remove_sector(Vector2i.ZERO)
	_expect(_soft._tiered_sectors.is_empty() and _soft._tiered_ids.is_empty() and not _soft.has_tier("fence"),
			"T10 an unload forgets the tiered sector and its lines (%s, %s)" % [_soft._tiered_sectors, _soft._tiered_ids])
	_setup({}, Vector3(0, 0, 2.0), 0.0)
	var sec := Node3D.new()
	sec.name = "s_0_0"
	sec.set_meta(&"soft", _feel_line("fence", light))
	_soft.add_sector(sec)
	_expect(_soft.has_tier("fence") and _soft._tiered_sectors.size() == 1, "T10 a live tiered sector registers its lines")
	var next := Node3D.new()  # a damage id spans tiles (ADR-0048): the neighbour's unload keeps it tiered
	next.name = "s_1_0"
	next.set_meta(&"soft", _feel_line("fence", light))
	_soft.add_sector(next)
	_soft.add_sector(sec)  # a re-watch counts nothing twice
	_soft.remove_sector(Vector2i(1, 0))
	_expect(_soft.has_tier("fence") and _soft._tiered_sectors.size() == 1,
			"T10 a line shared with an unloaded neighbour stays tiered (%s, %s)" % [_soft._tiered_sectors, _soft._tiered_ids])
	_soft._roots.erase(Vector2i(1, 0))  # an unload outside the tree: its root leaves with it
	next.free()
	_soft.set_soft(false)
	_expect(_soft._tiered_sectors.is_empty() and _soft._tiered_ids.is_empty() and not _soft.has_tier("fence"),
			"T10 set_soft(false) forgets the tiered sectors and lines (%s, %s)" % [_soft._tiered_sectors, _soft._tiered_ids])
	_soft.set_soft(true)
	_expect(_soft.has_tier("fence") and _soft._tiered_sectors.size() == 1, "T10 set_soft(true) registers them again")
	_soft.free()
	_soft = null
	sec.free()


## A 3 s grind along a tiered fence at 25 m/s (a fresh panel every 0.08 s) keeps one `impact` per IMPACT_GAP.
func _t10_grind_window() -> void:
	var light := CityBarriers.BarrierRules.Tier.LIGHT
	var data := _feel_line("fence", light)
	data["panels"] = PackedInt32Array([50])
	data["segs"] = PackedFloat64Array([0.0, -50.0, 0.0, 50.0, 0.0, 0.0, 0.0, 0.05, 0.6, 0.0, 1.0])
	_setup(data, Vector3(-45.0, 0, 0.6), -PI * 0.5)
	var times: Array[float] = []
	_soft.impact.connect(func(_a: String, _b: StringName, _c: Vector3, _d: float, _e: int, _f: float) -> void: times.append(_soft.clock()))
	_soft.step(DT)
	for i in 180:
		_car.vel = Vector3(25.0, 0, 0)  # scripted: the grind's cost and nudge are put back each frame
		_car.global_position = Vector3(-45.0 + 25.0 * DT * (i + 1), 0, 0.6)
		_soft.step(DT)
	var gap := INF
	for i in range(1, times.size()):
		gap = minf(gap, times[i] - times[i - 1])
	var most := ceili(3.0 / SoftThings.IMPACT_GAP) + 1
	_expect(_broke.size() >= 30 and times.size() >= 10 and times.size() <= most and gap >= SoftThings.IMPACT_GAP - 0.0001,
			"T10 a 3 s grind: %d panels, %d impacts (at most %d), closest %.3f s apart (want >= %.2f)"
			% [_broke.size(), times.size(), most, gap, SoftThings.IMPACT_GAP])
	if verbose:
		print("T10 grind: %d panels, %d impacts, closest %.3f s" % [_broke.size(), times.size(), gap])


## A car standing against a tiered fence, its body jittering a few cm a frame for 10 s: the panel it
## touches folds once, no other panel goes, and the impacts stop with it.
func _t10_jitter() -> void:
	var light := CityBarriers.BarrierRules.Tier.LIGHT
	for nose: float in [0.01, -0.02]:  # 1 cm short of the line, 2 cm over it
		_setup(_feel_line("fence", light), Vector3.ZERO, 0.0)
		var base := _soft._half().y + nose
		_car.global_position = Vector3(0, 0, base)
		var count := [0]
		_soft.impact.connect(func(_a: String, _b: StringName, _c: Vector3, _d: float, _e: int, _f: float) -> void: count[0] += 1)
		var rng := RandomNumberGenerator.new()
		rng.seed = 1801
		_soft.step(DT)
		var late := 0
		for i in 600:
			_car.vel = Vector3.ZERO
			_car.global_position = Vector3(rng.randf_range(-0.03, 0.03), 0, base + rng.randf_range(-0.03, 0.03))
			var before: int = _broke.size() + count[0]
			_soft.step(DT)
			if i >= 60 and _broke.size() + count[0] > before:
				late += 1
		_expect(_broke.size() <= 1 and count[0] <= 1 and late == 0 and _repaired.is_empty(),
				"T10 jitter %+.2f m at a tiered fence: %d panels, %d impacts, %d after the first second, %d repaired"
				% [nose, _broke.size(), count[0], late, _repaired.size()])
		if verbose:
			print("T10 jitter %+.2f: %d panels, %d impacts" % [nose, _broke.size(), count[0]])


## Check the crossing cost from each side and the builder's IDs for lines sharing a centroid.
func _t2_crossing() -> void:
	for kind in ["fence", "hedge"]:
		var keep_by_side: Array[float] = []
		for side in [1.0, -1.0]:
			_setup(_line(kind, -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0 * side), 0.0 if side > 0.0 else PI)
			_drive(Vector3(0, 0, -15.0 * side), 50)
			var keep := Vector2(_car.vel.x, _car.vel.z).length() / 15.0
			keep_by_side.append(keep)
			var c := Solidity.smash_cost(StringName(kind))
			var want := (1.0 - c) * (1.0 - minf(c, Solidity.SMASH_CAP - c))
			_expect(_broke.size() == 2, "T2 %s from side %+d: two panels under the car's 1.8 m (%d: %s)" % [kind, int(side), _broke.size(), _broke])
			_expect(absf(keep - want) < 0.002, "T2 %s from side %+d: kept %.4f of the speed, want %.4f" % [kind, int(side), keep, want])
		_expect(absf(keep_by_side[0] - keep_by_side[1]) < 0.0005, "T2 %s: both directions cost the same (%s)" % [kind, keep_by_side])
	var soft := _centroid_pair()
	var ids: PackedStringArray = soft.get("ids", PackedStringArray())
	_expect(ids.size() == 2 and ids[0] != ids[1], "T2 two soft fences sharing a centroid have distinct IDs: %s" % [ids])


## Build perpendicular fences with the same centroid so either can be reached alone at panel 0.
func _centroid_pair() -> Dictionary:
	var map := MapBuilder.new()
	map._in_sector = true
	map._sector = Vector2i(5, 5)
	map._sector_rect = Rect2(2560.0, 2560.0, 512.0, 512.0)
	map.data = {"lines": [
		{"k": "fence", "p": [2990.0, 3000.0, 3010.0, 3000.0], "ty": "chain_link", "sc": "S"},
		{"k": "fence", "p": [3000.0, 2990.0, 3000.0, 3010.0], "ty": "chain_link", "sc": "S"},
	]}
	map.barriers.build_barriers(Chunked.new())
	var soft: Dictionary = map.barriers.soft_data()
	map.free()
	return soft


func _t3_cap() -> void:
	var w: Array[Vector2] = []
	var taken := [SoftThings.cap_take(w, 0.0, 0.06), SoftThings.cap_take(w, 0.1, 0.06), SoftThings.cap_take(w, 0.2, 0.06),
			SoftThings.cap_take(w, 0.3, 0.06)]
	_expect(is_equal_approx(taken[0], 0.06) and is_equal_approx(taken[1], 0.06) and is_equal_approx(taken[2], 0.03)
			and is_equal_approx(taken[3], 0.0), "T3 the cap: %s (want 0.06, 0.06, 0.03, 0)" % [taken])
	_expect(is_equal_approx(SoftThings.cap_take(w, 0.75, 0.06), 0.06), "T3 the window lets go after %.1f s" % Solidity.SMASH_CAP_TIME)
	# A long diagonal through a hedge (at 20 deg): many panels, still at most the cap.
	_setup(_line("hedge", -30.0, 30.0, 0.0), Vector3(0, 0, 2.0), 0.0)
	var dir := Vector3(-sin(deg_to_rad(70.0)), 0, -cos(deg_to_rad(70.0)))
	_car.rotation.y = atan2(-dir.x, -dir.z)
	_drive(dir * 20.0, 28)
	var keep := Vector2(_car.vel.x, _car.vel.z).length() / 20.0
	_expect(_broke.size() >= 3, "T3 the diagonal broke several panels (%d)" % _broke.size())
	_expect(keep >= 1.0 - Solidity.SMASH_CAP - 0.0005, "T3 the diagonal kept %.3f of the speed (at least %.2f)" % [keep, 1.0 - Solidity.SMASH_CAP])


## Repeat an ordinary crossing, then check independent break memory using the same panel index.
func _t4_twice() -> void:
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0), 0.0)
	_drive(Vector3(0, 0, -15.0), 50)
	var first := _broke.size()
	_broke.clear()
	_car.global_position = Vector3(0.1, 0, 5.0)
	_soft.reset_motion()
	_drive(Vector3(0, 0, -15.0), 50)
	_expect(first == 2 and _broke.is_empty(), "T4 the second pass breaks nothing (first %d, then %d)" % [first, _broke.size()])
	_expect(is_equal_approx(Vector2(_car.vel.x, _car.vel.z).length(), 15.0), "T4 the second pass costs nothing (%.3f m/s)" % _car.vel.length())
	_expect(_soft.is_broken("test", 4) and _soft.is_broken("test", 5) and not _soft.is_broken("test", 6),
			"T4 is_broken names the panels under the car (4, 5)")
	var soft := _centroid_pair()
	var ids: PackedStringArray = soft.get("ids", PackedStringArray())
	if ids.size() != 2:
		problems.append("T4 expected two soft fences")
		return
	_setup({}, Vector3(2991, 0, 3005), 0.0)
	var sec := Node3D.new()
	sec.name = "s_5_5"
	sec.set_meta(&"soft", soft)
	root.add_child(sec)
	_soft.add_sector(sec)
	_drive(Vector3(0, 0, -15), 50)
	_expect(_broke == [[ids[0], 0, &"fence"]] and not _soft.is_broken(ids[1], 0),
			"T4 the first crossing breaks only the first fence: %s" % [_broke])
	_broke.clear()
	_car.global_position = Vector3(3005, 0, 2991)
	_car.rotation.y = PI * 0.5
	_soft.reset_motion()
	_drive(Vector3(-15, 0, 0), 50)
	_expect(_broke == [[ids[1], 0, &"fence"]] and _soft.is_broken(ids[0], 0) and _soft.is_broken(ids[1], 0),
			"T4 the second fence breaks independently: %s" % [_broke])
	_expect(_soft.repair_near(Vector3(2991, 0, 3000), 2.0) == 1 and not _soft.is_broken(ids[0], 0)
			and _soft.is_broken(ids[1], 0), "T4 a local repair leaves the other fence broken")
	sec.free()


## Sweep the same path twice so only the fresh grind can slow, nudge or emit break signals.
func _t5_grind() -> void:
	var start := Vector3(-20.0, 0, 0.6)
	var velocity := Vector3(10.0, 0, 0)
	_setup(_line("fence", -40.0, 40.0, 0.0), start, -PI * 0.5)
	_drive(velocity, 1)
	var want := 10.0 * (1.0 - Solidity.GRIND_COST * DT)
	_expect(is_equal_approx(_car.vel.x, want), "T5 fresh grind costs one frame of grind (%.5f m/s, want %.5f)" % [_car.vel.x, want])
	_expect(is_equal_approx(_car.vel.z, Solidity.GRIND_NUDGE), "T5 fresh grind nudges out at %.2f m/s" % _car.vel.z)
	_expect(_broke.size() >= 2, "T5 fresh grind knocked %d panels down" % _broke.size())
	# A sustained grind along intact panels pays every frame (the panels it breaks on the way stay
	# "fresh" for SoftThings.GRIND_FRESH s), not only on the frames a new panel goes down.
	_setup(_line("fence", -40.0, 40.0, 0.0), start, -PI * 0.5)
	var frames := 30
	_drive(velocity, frames)
	var sustained := 10.0 * pow(1.0 - Solidity.GRIND_COST * DT, frames)
	_expect(absf(_car.vel.x - sustained) < 0.001, "T5 sustained grind pays every frame (%.5f m/s, want %.5f)" % [_car.vel.x, sustained])
	_broke.clear()
	_settle(int(SoftThings.GRIND_FRESH / DT) + 5)  # the pass is over: its panels are no longer fresh
	_car.global_position = start
	_soft.reset_motion()
	_drive(velocity, 1)
	_expect(_car.vel.is_equal_approx(velocity) and _broke.is_empty(),
			"T5 repeat grind leaves velocity and signals untouched: %s, %s" % [_car.vel, _broke])


func _t6_skips() -> void:
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 0, 2.5), 0.0)
	_drive(Vector3(0, 0, -1.5), 200)
	_expect(_broke.is_empty(), "T6 under MIN_SPEED nothing breaks (%d)" % _broke.size())
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0), 0.0)
	_car.collision_mask = 0
	_drive(Vector3(0, 0, -15.0), 50)
	_expect(_broke.is_empty(), "T6 with the collision mask 0 nothing breaks (%d)" % _broke.size())
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 6.0, 5.0), 0.0)
	_drive(Vector3(0, 0, -15.0), 50)
	_expect(_broke.is_empty(), "T6 a car on a deck 6 m over the fence breaks nothing (%d)" % _broke.size())
	_setup(_line("fence", -10.0, 10.0, 0.0, 0.0, 1.6), Vector3(0.1, 0.4, 5.0), 0.0)
	_drive(Vector3(0, 0, -15.0), 50)
	_expect(_broke.size() == 2, "T6 a car a little over the fence's foot (a kerb, a slope) still breaks it (%d)" % _broke.size())


func _t7_rule_b() -> void:
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0), 0.0)
	_drive(Vector3(0, 0, -15.0), 50)
	var near := Vector3(0, 0, 100.0)
	var far := Vector3(0, 0, 200.0)
	var where := [near]
	_soft.focus_at = func() -> Vector3: return where[0]
	_soft.car = null
	for _i in int(SoftThings.REPAIR_AFTER * 0.5):
		_soft.step(1.0)
	where[0] = far
	_soft.step(1.0)
	_soft.step(1.0)
	_expect(_repaired.is_empty() and _soft.broken_count() == 2, "T7 not repaired before REPAIR_AFTER s (%d left)" % _soft.broken_count())
	where[0] = near
	for _i in int(SoftThings.REPAIR_AFTER * 0.6):
		_soft.step(1.0)
	_expect(_repaired.is_empty(), "T7 not repaired within %.0f m (%d repaired)" % [SoftThings.REPAIR_FAR, _repaired.size()])
	# In the camera's view, far: still standing (a headless camera has no frustum: the view test is
	# the case's own).
	var seen := [true]
	_soft.view_test = func(_at: Vector3) -> bool: return seen[0]
	where[0] = far
	_soft.step(1.0)
	_soft.step(1.0)
	_expect(_repaired.is_empty(), "T7 not repaired in the camera's view (%d repaired)" % _repaired.size())
	seen[0] = false
	_soft.step(1.0)
	_soft.step(1.0)
	_expect(_repaired.size() == 2 and _soft.broken_count() == 0, "T7 far, out of view and old: repaired (%d)" % _repaired.size())
	# A dawn instead of the ten minutes.
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0), 0.0)
	_drive(Vector3(0, 0, -15.0), 50)
	_soft.car = null
	_soft.focus_at = func() -> Vector3: return far
	_soft.step(1.0)
	_soft.step(1.0)
	_expect(_repaired.is_empty(), "T7 a fresh break stays before the dawn")
	_soft.on_dawn()
	_soft.step(1.0)
	_soft.step(1.0)
	_expect(_repaired.size() == 2, "T7 a dawn later, far and out of view: repaired (%d)" % _repaired.size())
	# repair_near, reset, MEMORY.
	_setup(_line("fence", -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0), 0.0)
	_drive(Vector3(0, 0, -15.0), 50)
	_expect(_soft.repair_near(Vector3(0, 0, 0), 5.0) == 2 and _soft.broken_count() == 0, "T7 repair_near makes the spot whole")
	for i in SoftThings.MEMORY + 5:
		_soft._remember("line%d#0" % i, "line%d" % i, 0, Vector3(i, 0, 0))
	_expect(_soft.broken_count() == SoftThings.MEMORY and not _soft.is_broken("line0", 0) and _soft.is_broken("line%d" % (SoftThings.MEMORY + 4), 0),
			"T7 at most %d remembered, the oldest repaired first (%d)" % [SoftThings.MEMORY, _soft.broken_count()])
	_soft.reset()
	_expect(_soft.broken_count() == 0, "T7 reset makes the city whole")


func _t8_log() -> void:
	_setup(_line("hedge", -10.0, 10.0, 0.0), Vector3(0.1, 0, 5.0), 0.0)
	var log := ContactLog.new()
	_soft.contacts = log
	_car.vel = Vector3(0, 0, -15.0)
	_soft.step(DT)
	for _i in 120:
		log.observe(_car, DT)
		_car.global_position += _car.vel * DT
		_soft.step(DT)
	log.flush()
	var soft_lines := 0
	var hard := 0
	for line: String in log.lines:
		if line.begins_with("contact\t"):
			if line.contains("flags=soft") and line.contains("class=hedge") and line.contains("panels=2"):
				soft_lines += 1
			else:
				hard += 1
	_expect(soft_lines == 1 and hard == 0, "T8 one soft contact line for the hedge (%d soft, %d other): %s" % [soft_lines, hard, log.lines])
	var parsed := ContactLog.parse(log.lines[0]) if not log.lines.is_empty() else {}
	_expect(float(parsed.get("in", "0")) > 14.9 and float(parsed.get("low", "99")) < 14.0, "T8 its speeds in and after: %s" % parsed)
	if _soft != null:
		_soft.free()
		_soft = null
	if _car != null:
		_car.free()
		_car = null


# --- step 8a: the parked cars ------------------------------------------------------------------

## A "soft_cars" list of cars [x, z, yaw, optional slot], all owned by sector s_0_0.
static func _cars(list: Array) -> Dictionary:
	var out := PackedFloat64Array()
	for c: Array in list:
		out.append_array([float(c[0]), float(c[1]), float(c[2]), 0.0, 1.0, 0.0, 0.0, float(c[3]) if c.size() > 3 else -1.0])
	return {"cars": out}


## A fresh soft_things with a sector s_0_0 holding `cars`, and a real car (its own physics off)
## at `at` heading `yaw`. The sector stays in the tree when given a `parent`.
func _setup_cars(cars: Array, at: Vector3, yaw: float, parent: Node3D = null) -> Node3D:
	_setup({}, at, yaw)
	_soft.pushed.connect(func(id: String, p: Vector3, d: Vector3, sp: float) -> void: _pushed.append([id, p, d, sp]))
	_soft.car_returned.connect(func(id: String) -> void: _returned.append(id))
	_pushed.clear()
	_returned.clear()
	var sec := Node3D.new()
	sec.name = "s_0_0"
	sec.set_meta(&"soft_cars", _cars(cars))
	if parent != null:
		parent.add_child(sec)
	_soft.add_sector(sec)
	if parent == null:
		sec.free()
		return null
	return sec


## The parked car at x, z in the case's soft_things.
func _parked(x: float, z: float) -> SoftThings.Parked:
	return _soft.parked(SoftThings.car_id(x, z))


## The case's car's speed on the map.
func _speed() -> float:
	return Vector2(_car.vel.x, _car.vel.z).length()


## Drives the car at `v` (it moves by its own vel) until something changes its speed (the push), at
## most `frames` frames, and returns its speed then.
func _drive_to_hit(v: Vector3, frames: int) -> float:
	_car.vel = v
	_soft.step(DT)
	var s0 := v.length()
	for _i in frames:
		_car.global_position += _car.vel * DT
		_soft.step(DT)
		if absf(_speed() - s0) > 0.01:
			return _speed()
	return _speed()


## The player stops where it is; the soft things run on for `frames` frames.
func _settle(frames: int) -> void:
	_car.vel = Vector3.ZERO
	for _i in frames:
		_soft.step(DT)


func _p1_end_on() -> void:
	# A car at the origin along z; the player 9 m behind its back (+z) heading -z at 10 m/s.
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(0, 0, 9.0), 0.0)
	var log := ContactLog.new()
	_soft.contacts = log
	var kept := 0.0
	_car.vel = Vector3(0, 0, -10.0)
	_soft.step(DT)
	for _i in 120:
		log.observe(_car, DT)
		_car.global_position += _car.vel * DT
		_soft.step(DT)
		if kept == 0.0 and absf(_speed() - 10.0) > 0.01:
			kept = _speed() / 10.0
			_car.vel = Vector3.ZERO  # the player stops at once, the car slides on alone
	for _i in 90:
		log.observe(_car, DT)
		_soft.step(DT)
	log.flush()
	_expect(_pushed.size() == 1, "P1 end-on: one push (%d)" % _pushed.size())
	_expect(absf(kept - Solidity.push_keep(1.0)) < 0.002, "P1 end-on: kept %.3f of the speed, want %.3f" % [kept, Solidity.push_keep(1.0)])
	var p := _parked(0.0, 0.0)
	_settle(240)
	var moved := p.xf.origin - p.bay.origin
	var want := Solidity.push_slide(10.0 * Solidity.PUSH_SHARE)
	_expect(moved.z < 0.0 and absf(moved.z + want) < 0.35 and absf(moved.x) < 0.01,
			"P1 end-on: slid %.2f m along its length (want about %.2f), %.2f aside" % [-moved.z, want, moved.x])
	_expect(absf(p.xf.basis.get_euler().y) < 0.001, "P1 end-on: square on, no spin (%.3f rad)" % p.xf.basis.get_euler().y)
	_expect(p.state == SoftThings.MOVED and _soft.off_bay_count() == 1, "P1 end-on: at rest off its bay (state %d)" % p.state)
	var soft_lines := 0
	for line: String in log.lines:
		if line.begins_with("contact\t") and line.contains("class=parked") and line.contains("soft\tpanels"):
			soft_lines += 1
	_expect(soft_lines == 1, "P1 end-on: one soft contact line of class parked (%s)" % [log.lines])


func _p2_side() -> void:
	# Square into its right side (+x) heading -x.
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(6.0, 0, 0.0), PI * 0.5)
	var kept := _drive_to_hit(Vector3(-10.0, 0, 0), 120) / 10.0
	_expect(_pushed.size() == 1 and absf(kept - Solidity.push_keep(1.0)) < 0.002, "P2 side: pushed once, kept %.3f (want %.3f)" % [kept, Solidity.push_keep(1.0)])
	var p := _parked(0.0, 0.0)
	_settle(240)
	var moved := p.xf.origin - p.bay.origin
	_expect(moved.x < -1.5 and absf(moved.z) < 0.01, "P2 side: slid %.2f m sideways, %.2f along" % [-moved.x, moved.z])
	# Brushing along its side: 5 deg into it, the player's side just over the car's side.
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(1.85, 0, 0.5), 0.0)
	var a := deg_to_rad(5.0)
	_car.rotation.y = a
	kept = _drive_to_hit(Vector3(-sin(a), 0, -cos(a)) * 12.0, 120) / 12.0
	p = _parked(0.0, 0.0)
	_settle(240)
	_expect(absf(kept - Solidity.push_keep(sin(a))) < 0.003, "P2 brushing at 5 deg: kept %.3f (want %.3f)" % [kept, Solidity.push_keep(sin(a))])
	_expect((p.xf.origin - p.bay.origin).length() < 0.35, "P2 brushing: moved it %.2f m" % (p.xf.origin - p.bay.origin).length())
	# At a corner: square into its side near its front end (-z): that end swings further.
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(6.0, 0, -1.6), PI * 0.5)
	_drive_to_hit(Vector3(-10.0, 0, 0), 120)
	p = _parked(0.0, 0.0)
	_settle(240)
	var front_moved := (p.xf * Vector3(0, 0, -2.1)) - (p.bay * Vector3(0, 0, -2.1))
	var back_moved := (p.xf * Vector3(0, 0, 2.1)) - (p.bay * Vector3(0, 0, 2.1))
	_expect(front_moved.x < back_moved.x - 0.05 and absf(p.xf.basis.get_euler().y) > 0.01,
			"P2 corner: the hit end went further (%.2f) than the other (%.2f), turned %.3f rad" % [-front_moved.x, -back_moved.x, p.xf.basis.get_euler().y])
	# A creep at 1 m/s: still a push, a little.
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(2.5, 0, 0.0), PI * 0.5)
	_drive_to_hit(Vector3(-1.0, 0, 0), 120)
	p = _parked(0.0, 0.0)
	_expect(_pushed.size() == 1 and p.state != SoftThings.BAY and p.hard == null, "P2 a creep at 1 m/s pushes it (%d pushes, state %d)" % [_pushed.size(), p.state])


func _p3_wedged() -> void:
	# A wall 0.3 m beyond the car's left side (-x): pushed from +x it cannot move.
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(6.0, 0, 0.0), PI * 0.5)
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.4, 3.0, 12.0)
	cs.shape = box
	wall.add_child(cs)
	root.add_child(wall)
	wall.global_position = Vector3(-0.9 - 0.3 - 0.2, 1.5, 0.0)
	await physics_frame
	await physics_frame
	var kept := _drive_to_hit(Vector3(-10.0, 0, 0), 40) / 10.0
	var p := _parked(0.0, 0.0)
	_expect(_pushed.is_empty() and _soft.wedges == 1, "P3 wedged: not pushed (%d pushes, %d wedged)" % [_pushed.size(), _soft.wedges])
	_expect(is_equal_approx(kept, 1.0), "P3 wedged: soft_things left the speed alone (%.3f): car.gd answers the wall" % kept)
	var ok := p.hard != null and is_instance_valid(p.hard) and StringName(p.hard.get_meta(&"solid", "")) == &"parked" \
			and p.hard.global_position.distance_to(p.bay.origin + Vector3(0, SoftThings.CAR_HIGH * 0.5, 0)) < 0.01
	_expect(ok, "P3 wedged: a parked-class box collider stands where the car is")
	_car.global_position = Vector3(30.0, 0, 0)
	_soft.reset_motion()
	_soft.step(DT)
	_expect(p.hard == null, "P3 wedged: the collider goes once the player is away")
	wall.free()


func _p4_chain() -> void:
	# Two cars in a row along z, 1.4 m apart; the player from behind the first (+z), 14 m/s.
	_setup_cars([[0.0, 0.0, 0.0], [0.0, -5.6, 0.0]], Vector3(0, 0, 9.0), 0.0)
	_drive_to_hit(Vector3(0, 0, -14.0), 120)
	_settle(300)
	var a := _parked(0.0, 0.0)
	var b := _parked(0.0, -5.6)
	_expect(_soft.chains == 1 and _pushed.size() == 2, "P4 chain: the first car pushed the second (%d chains, %d pushes)" % [_soft.chains, _pushed.size()])
	_expect(b.xf.origin.z < b.bay.origin.z - 0.3, "P4 chain: the second car slid %.2f m" % (b.bay.origin.z - b.xf.origin.z))
	_expect(not SoftThings.polys_meet(SoftThings.box_of(a.xf, SoftThings.CAR_HALF), SoftThings.box_of(b.xf, SoftThings.CAR_HALF)),
			"P4 chain: the two end apart (at z %.2f and %.2f)" % [a.xf.origin.z, b.xf.origin.z])


## A one-way road heading +x, its centreline at z = `z`, `lanes` lanes of 3 m to its right (+z: the
## lanes span z .. z + 3 × lanes), on a flat map.
func _road(z: float, lanes: int, flat: Node3D) -> LaneGraph:
	var g := {"nodes": [-60.0, z, 60.0, z], "scc": [0, 0], "ctrl": [],
			"edges": [{"a": 0, "b": 1, "p": [-60.0, z, 60.0, z], "s0": 0.0, "s1": 120.0, "n": lanes, "o": 1.5, "lw": 3.0,
				"v": 14.0, "k": "residential"}]}
	return LaneGraph.new(g, flat)


func _p5_lanes() -> void:
	var flat := Fakes.FlatMap.new()  # the hand-made lane graph's map (P5)
	root.add_child(flat)
	# A lane from z -7 to -4 (its centreline at -7, the lane to its right): the car (along z, -2.1 ..
	# 2.1) pushed 3 m back would rest half in it: it stops short, clear of it.
	var near := _road(-7.0, 1, flat)
	var segs := SoftThings.corridor_segments(near, Vector2.ZERO, 30.0, 0.0)
	_expect(not segs.is_empty() and SoftThings.in_corridor(Transform3D(Basis(), Vector3(0, 0, -5.0)), segs)
			and not SoftThings.in_corridor(Transform3D(), segs), "P5 the lane's corridor is found (%d segments)" % (segs.size() / 6))
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(0, 0, 9.0), 0.0)
	_soft.graph = near
	_drive_to_hit(Vector3(0, 0, -10.0), 120)
	_settle(300)
	var p := _parked(0.0, 0.0)
	_expect(p.state == SoftThings.MOVED and not SoftThings.in_corridor(p.xf, segs) and p.xf.origin.z < -1.0,
			"P5 pushed toward a lane: stops short of it at z %.2f (state %d)" % [p.xf.origin.z, p.state])
	# A lane 0.4 m off its nose: the only clear rest is under PUSH_WEDGED: it cannot move, a wall.
	var close := _road(-5.5, 1, flat)
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(0, 0, 9.0), 0.0)
	_soft.graph = close
	var kept := _drive_to_hit(Vector3(0, 0, -10.0), 40) / 10.0
	p = _parked(0.0, 0.0)
	_expect(_pushed.is_empty() and _soft.lane_wedges == 1 and p.hard != null and is_equal_approx(kept, 1.0),
			"P5 a lane at its nose: not pushed, a wall (%d pushes, %d lane wedges)" % [_pushed.size(), _soft.lane_wedges])
	# Its bay in the lanes already (a bake defect) and lanes all the way: towed, hidden once out of view.
	var wide := _road(-15.0, 5, flat)  # its lanes from z -15 to 0
	_setup_cars([[0.0, 0.0, 0.0]], Vector3(0, 0, 9.0), 0.0)
	_soft.graph = wide
	_soft.view_test = func(_at: Vector3) -> bool: return false
	_drive_to_hit(Vector3(0, 0, -10.0), 120)
	_settle(300)
	p = _parked(0.0, 0.0)
	_soft.step(SoftThings.REPAIR_EVERY)  # rule B's tick hides a towed car out of view
	_expect(p.state == SoftThings.TOWED and p.hidden and _soft.towed == 1, "P5 lanes all the way: towed and hidden (state %d, hidden %s)" % [p.state, p.hidden])
	# Pushed away from the lane (the player on the lane's side, heading +z): it just slides.
	_setup_cars([[0.0, 0.5, 0.0]], Vector3(0, 0, -9.0), PI)
	_soft.graph = close
	_drive_to_hit(Vector3(0, 0, 10.0), 120)
	_settle(300)
	p = _parked(0.0, 0.5)
	_expect(p.state == SoftThings.MOVED and absf(p.xf.origin.z - p.bay.origin.z - Solidity.push_slide(6.0)) < 0.35,
			"P5 pushed away from the lane: slid %.2f m as friction stops it" % (p.xf.origin.z - p.bay.origin.z))
	flat.free()


func _parked_mesh() -> void:
	var mesh := Models.parked_mesh()
	var arrays := mesh.surface_get_arrays(0)
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var triangles := indices.size() / 3
	_expect(mesh.get_surface_count() == 1 and triangles <= 176, "parked mesh: one surface within 176 triangles")
	for i in uv.size():
		_expect((uv[i].x >= -36.0 and uv[i].x <= -32.0 or uv[i].x == Models.FIXED) and colours[i].a == 1.0,
				"parked mesh: parked paint roles and fixed, unlit details")
	print("parked mesh: %d triangles per outline" % triangles)
	_parked_far(mesh, arrays)
	for outline in 4:
		var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX].duplicate()
		var packed: PackedFloat32Array
		if outline > 0:
			packed = arrays[Mesh.ARRAY_CUSTOM0 + outline - 1]
			_expect(packed.size() == pos.size() * 4, "parked mesh: preset %d morph channel" % outline)
			if packed.size() != pos.size() * 4:
				continue
			for i in pos.size():
				pos[i] = Vector3(packed[4 * i], packed[4 * i + 1], packed[4 * i + 2])
		var bounds := AABB(pos[0], Vector3.ZERO)
		var roof_min := INF
		var roof_max := -INF
		for i in pos.size():
			bounds = bounds.expand(pos[i])
			if uv[i].x == Models.PARKED_ROOF:
				roof_min = minf(roof_min, pos[i].z)
				roof_max = maxf(roof_max, pos[i].z)
		var profile: Array = Models.PARKED_OUTLINES[outline]
		_expect(bounds.size.x <= 1.8 and bounds.size.z <= 4.2 and bounds.size.y <= 1.5 and bounds.position.y == 0.0
				and is_equal_approx(roof_min, profile[0]) and is_equal_approx(roof_max, profile[1]),
				"parked mesh: preset %d fits the collider, with its roof span and wheels on the ground" % outline)
		var normal_ok := true
		for i in range(0, indices.size(), 3):
			var a := indices[i]
			var b := indices[i + 1]
			var c := indices[i + 2]
			var n := (pos[c] - pos[a]).cross(pos[b] - pos[a])
			normal_ok = normal_ok and n.length_squared() > 1e-8
			if outline > 0:
				normal_ok = normal_ok and n.normalized().dot(_parked_normal(packed[4 * a + 3])) > 0.999
			else:
				normal_ok = normal_ok and n.normalized().dot(arrays[Mesh.ARRAY_NORMAL][a]) > 0.999
		_expect(normal_ok, "parked mesh: preset %d has nondegenerate faces with matching normals" % outline)


## The far forms of a batch the camera doesn't stand in: fewer triangles each step, the same ones facing the same
## way, and the silhouette still whole (roof, both ends, tyres on the ground).
func _parked_far(mesh: ArrayMesh, arrays: Array) -> void:
	var saved: Array = RenderingServer.mesh_get_surface(mesh.get_rid(), 0).get("lods", [])
	_expect(saved.size() == 2, "parked mesh: two far forms (%d)" % saved.size())
	var pos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var whole := AABB(pos[0], Vector3.ZERO)
	for p in pos:
		whole = whole.expand(p)
	var limit := [96, 74]
	for k in saved.size():
		var raw: PackedByteArray = saved[k]["index_data"]
		var count := raw.size() / 2
		_expect(count / 3 <= limit[k], "parked mesh: far form %d within %d triangles (%d)" % [k, limit[k], count / 3])
		var box := AABB(pos[raw.decode_u16(0)], Vector3.ZERO)
		var facing := true
		for i in range(0, count, 3):
			var a := raw.decode_u16(i * 2)
			var b := raw.decode_u16(i * 2 + 2)
			var c := raw.decode_u16(i * 2 + 4)
			facing = facing and (pos[c] - pos[a]).cross(pos[b] - pos[a]).normalized().dot(nrm[a]) > 0.999
			box = box.expand(pos[a]).expand(pos[b]).expand(pos[c])
		_expect(facing, "parked mesh: far form %d faces outwards" % k)
		_expect((box.size - whole.size).length() < 0.06 and is_zero_approx(box.position.y),
				"parked mesh: far form %d keeps the car's size %s of %s" % [k, box.size, whole.size])


func _parked_normal(packed: float) -> Vector3:
	var hi := floorf(packed / 4096.0)
	var e := Vector2(hi, packed - hi * 4096.0) / 4095.0 * 2.0 - Vector2.ONE
	var n := Vector3(e.x, e.y, 1.0 - absf(e.x) - absf(e.y))
	if n.z < 0.0:
		n.x = (1.0 - absf(e.y)) * (1.0 if e.x >= 0.0 else -1.0)
		n.y = (1.0 - absf(e.x)) * (1.0 if e.y >= 0.0 else -1.0)
	return n.normalized()


func _p6_bay() -> void:
	var at := Vector3.ZERO
	var yaw := 0.63
	var bay := Transform3D(Basis(Vector3.UP, yaw), at)
	var other := Vector3(20.0, 0.0, 20.0)
	var start := at + bay.basis.x * 6.0
	var velocity := -bay.basis.x * 10.0
	# Match SectorStreamer: slot writes reach the renderer without waiting for an interpolation frame.
	var sectors := Node3D.new()
	sectors.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(sectors)
	var sec := _setup_cars([[other.x, other.z, 0.0, 0], [at.x, at.z, yaw, 1]], start, yaw + PI * 0.5, sectors)
	var mesh := Models.parked_mesh()
	var paint := Models.parked_paint(at.x, at.z, 3)
	paint.a = (255.0 - paint.a) / 255.0
	var mmi := MultiMeshInstance3D.new()
	var builder := MapBuilder.new()
	mmi.multimesh = builder._tile_multimesh(mesh, [Transform3D(Basis.IDENTITY, other), bay], [Color.WHITE, paint], [], [0, 1])
	builder.free()
	mmi.set_meta(MapBuilder.PARKED_TILE, Vector2i.ZERO)
	var cached := mmi.multimesh
	sec.add_child(mmi)
	_expect(not mmi.is_physics_interpolated(), "P6 the tile inherits the streamer's interpolation mode")
	_drive_to_hit(velocity, 120)
	_settle(240)
	var p := _parked(at.x, at.z)
	var rest := p.xf
	_expect(p.state == SoftThings.MOVED and not rest.is_equal_approx(bay), "P6 settled away from its bay")
	_p6_slot(p, cached, paint, "after the shove")
	# The sector leaves and comes in again: the car lies where it was left.
	var meta: Dictionary = sec.get_meta(&"soft_cars")
	sec.free()
	_expect(_soft.car_count() == 0, "P6 the sector left with its cars (%d)" % _soft.car_count())
	_expect(p.xf.is_equal_approx(bay), "P6 unload puts the cached car back at its bay")
	_p6_slot(p, cached, paint, "after unload")
	var again := Node3D.new()
	again.name = "s_0_0"
	again.set_meta(&"soft_cars", meta)
	var reload_mmi := MultiMeshInstance3D.new()
	reload_mmi.multimesh = cached
	reload_mmi.set_meta(MapBuilder.PARKED_TILE, Vector2i.ZERO)
	again.add_child(reload_mmi)
	sectors.add_child(again)
	_soft.add_sector(again)
	p = _parked(at.x, at.z)
	_expect(p != null and p.xf.is_equal_approx(rest) and p.state == SoftThings.MOVED, "P6 loaded again: where it was left (%s)" % (p.xf.origin if p != null else Vector3.INF))
	if p == null:
		sectors.free()
		return
	_p6_slot(p, cached, paint, "after reload")
	# Rule B: within REPAIR_FAR it stays; far and out of view, ten minutes on, it is back in its bay.
	var where := [Vector3(40, 0, 0)]
	_soft.focus_at = func() -> Vector3: return where[0]
	_soft.view_test = func(_at: Vector3) -> bool: return false
	_soft.car = null
	for _i in int(SoftThings.REPAIR_AFTER) + 5:
		_soft.step(1.0)
	_expect(p.state == SoftThings.MOVED and _returned.is_empty(), "P6 within %.0f m it stays pushed" % SoftThings.REPAIR_FAR)
	where[0] = Vector3(400, 0, 0)
	_soft.step(1.0)
	_soft.step(1.0)
	_expect(p.state == SoftThings.BAY and p.xf.is_equal_approx(bay) and _returned.size() == 1,
			"P6 far, out of view, old: back at the drawn bay heading")
	_p6_slot(p, cached, paint, "after the far return")
	# reset: every car back.
	_soft.car = _car
	_car.global_position = start
	_soft.reset_motion()
	_drive_to_hit(velocity, 120)
	_settle(240)
	_expect(p.state == SoftThings.MOVED and not p.xf.is_equal_approx(bay), "P6 settled away from its bay again")
	_p6_slot(p, cached, paint, "after the second shove")
	_soft.reset()
	_expect(p.state == SoftThings.BAY and p.xf.is_equal_approx(bay) and _soft.off_bay_count() == 0,
			"P6 reset puts it back in its bay")
	_p6_slot(p, cached, paint, "after reset")
	sectors.free()


func _p6_slot(p: SoftThings.Parked, mm: MultiMesh, paint: Color, phase: String) -> void:
	_expect(_soft.written_mesh == mm and _soft.written_slot == 1 and mm.use_colors and not mm.use_custom_data,
			"P6 %s uses colour slot 1" % phase)
	_expect(_soft.written_xf.is_equal_approx(p.xf),
			"P6 %s sends the car transform (sent %s, wanted %s)" % [phase, _soft.written_xf, p.xf])
	if DisplayServer.get_name() != "headless":
		var stored := mm.get_instance_color(1)
		var drawn := mm.get_instance_transform(1)
		_expect(stored.r8 == paint.r8 and stored.g8 == paint.g8 and stored.b8 == paint.b8 and stored.a8 == paint.a8,
				"P6 %s keeps its paint and packed preset (stored %s, wanted %s)" % [phase, stored, paint])
		_expect(drawn.is_equal_approx(p.xf), "P6 %s draws the car transform (stored %s, wanted %s)" % [phase, drawn, p.xf])


func _p7_settings() -> void:
	var list := [[100.0, 100.0, 0.0, 0], [110.0, 104.0, 1.2]]
	var sec := Node3D.new()
	sec.name = "s_0_0"
	sec.set_meta(&"soft_cars", _cars(list))
	var bay := Transform3D(Basis.IDENTITY, Vector3(100.0, 0.0, 100.0))
	var draw_pose := MapBuilder.parked_draw_pose(bay, _ramp_height)
	var mmi := MultiMeshInstance3D.new()
	mmi.set_meta(MapBuilder.PARKED_TILE, Vector2i.ZERO)
	mmi.multimesh = MultiMesh.new()
	mmi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mmi.multimesh.instance_count = 1
	mmi.multimesh.set_instance_transform(0, draw_pose)
	sec.add_child(mmi)
	var want := PackedVector3Array()
	for c: Array in list:
		want.append_array(MapBuilder.parked_faces(Transform3D(Basis(Vector3.UP, c[2]), Vector3(c[0], 0.0, c[1]))))
	# The builder's body, as map_builder.gd files it (`_solid_body`).
	var solid := StaticBody3D.new()
	solid.name = "Solid_parked"
	solid.set_meta(&"solid", &"parked")
	var cs := CollisionShape3D.new()
	var concave := ConcavePolygonShape3D.new()
	concave.set_faces(want)
	cs.shape = concave
	solid.add_child(cs)
	sec.add_child(solid)
	root.add_child(sec)
	_setup({}, Vector3(106.0, 0, 100.0), PI * 0.5)
	_soft.ground_at = _ramp_height
	_soft.no_soft = true
	_soft.add_sector(sec)
	var w := _keys(want)
	w.sort()
	_expect(_parked_faces(sec) == w and _soft.car_count() == 0, "P7 settings off: the cars' colliders are the builder's (%d faces, want %d), none swept" % [
			_parked_faces(sec).size(), w.size()])
	_soft.set_soft(true)
	_expect(_parked_faces(sec).is_empty() and _soft.car_count() == 2, "P7 turned on live: no collider, both cars swept (%d)" % _soft.car_count())
	_pushed.clear()
	_soft.pushed.connect(func(id: String, p: Vector3, d: Vector3, sp: float) -> void: _pushed.append([id, p, d, sp]))
	_drive_to_hit(Vector3(-10.0, 0, 0), 120)
	_expect(_pushed.size() == 1, "P7 on: a push moves it (%d)" % _pushed.size())
	_soft.set_soft(false)
	_expect(_parked_faces(sec) == w and _soft.car_count() == 0 and _soft.off_bay_count() == 0, "P7 off again: the builder's colliders back, the car in its bay")
	_expect(not draw_pose.is_equal_approx(bay) and _soft.written_slot == 0 and _soft.written_xf.is_equal_approx(draw_pose),
			"P7 off again: the parked car recovers its original sloped draw pose")
	sec.free()
	_soft.free()
	_soft = null
	_car.free()
	_car = null


## A street kept clear for a rally (`keep_clear`): the cars it names are neither drawn nor hit, with the fences soft and hard,
## the others stay; let go, each is in its bay, drawn and pushed as before.
func _p8_keep_clear() -> void:
	var near := Vector3(0.0, 0.0, 0.0)
	var far := Vector3(30.0, 0.0, 8.0)  # whole on its sector's ground
	for hard in [false, true]:
		var sectors := Node3D.new()
		root.add_child(sectors)
		_setup({}, Vector3(6.0, 0, 0), PI * 0.5)
		_soft.no_soft = hard
		var sec := Node3D.new()
		sec.name = "s_0_0"
		var lists := _cars([[near.x, near.z, 0.0, 0], [far.x, far.z, 0.0, 1]])
		lists["guard"] = _cars([[near.x, near.z + 5.0, 0.0, 2], [far.x, far.z + 5.0, 0.0, 3]])["cars"]  # by a landmark: hard bodies in both settings
		sec.set_meta(&"soft_cars", lists)
		var solid := StaticBody3D.new()
		solid.name = "Solid_parked"
		solid.set_meta(&"solid", &"parked")
		var cs := CollisionShape3D.new()
		var concave := ConcavePolygonShape3D.new()
		var whole := SoftThings.car_faces(lists, Rect2())
		whole.append_array(SoftThings.car_faces(lists, Rect2(), "guard"))
		concave.set_faces(whole)
		cs.shape = concave
		solid.add_child(cs)
		sec.add_child(solid)
		var mmi := MultiMeshInstance3D.new()
		var builder := MapBuilder.new()
		mmi.multimesh = builder._tile_multimesh(Models.parked_mesh(), [Transform3D(Basis.IDENTITY, near), Transform3D(Basis.IDENTITY, far)], [Color.WHITE, Color.WHITE], [], [0, 1])
		builder.free()
		mmi.set_meta(MapBuilder.PARKED_TILE, Vector2i.ZERO)
		sec.add_child(mmi)
		sectors.add_child(sec)
		_soft.add_sector(sec)
		var word := "hard" if hard else "soft"
		var gone: Array[Vector3] = []
		_soft.keep_clear(func(p: Vector2) -> bool: return p.length() < 10.0, func(bay: Transform3D) -> void: gone.append(bay.origin))
		var guard := sec.get_node_or_null(^"SoftHard_parked") as CollisionObject3D
		_expect(gone.size() == 2 and (guard == null or guard.collision_layer == 0), "P8 %s: %d bays told of, or the landmark's cars stay solid" % [word, gone.size()])
		var drawn: Transform3D = _soft.written.get(0, Transform3D.IDENTITY)
		_expect((drawn.basis.get_scale().length() < 0.1 or drawn.origin.y < -10.0) and not _soft.written.has(1), "P8 %s: the wrong cars are drawn" % word)
		var stay := MapBuilder.parked_faces(Transform3D(Basis.IDENTITY, far + Vector3(0, 0, 5.0)))
		if hard:
			stay.append_array(MapBuilder.parked_faces(Transform3D(Basis.IDENTITY, far)))
		var want := _keys(stay)
		want.sort()
		_expect(_parked_faces(sec) == want, "P8 %s: the solid cars are not just those that stay" % word)
		var pushed := _soft.parked(SoftThings.car_id(near.x, near.z))
		if pushed != null:  # pushed before the street was shut, its time to stand in its bay again comes meanwhile
			_soft._return_car(SoftThings.car_id(near.x, near.z))
			_expect(pushed.hidden, "P8 %s: a repaired car comes back into a street kept clear" % word)
		_expect(is_equal_approx(_drive_to_hit(Vector3(-10.0, 0, 0), 120), 10.0), "P8 %s: a car that is away is hit" % word)
		_soft.keep_clear(Callable())
		_expect(hard or guard != null and guard.collision_layer != 0, "P8 %s: the landmark's cars stay soft" % word)
		drawn = _soft.written.get(0, Transform3D(Basis.IDENTITY, far))
		_expect(drawn.origin.is_equal_approx(near) and drawn.basis.get_scale().x > 0.9, "P8 %s: the car is not back in its bay" % word)
		if hard:
			_expect(not _parked_faces(sec).is_empty(), "P8 hard: the cars are not solid again")
		else:
			_car.global_position = Vector3(6.0, 0, 0)
			_expect(_drive_to_hit(Vector3(-10.0, 0, 0), 120) < 9.99, "P8 soft: the car back in its bay is driven through")
		_soft.free()
		_soft = null
		_car.free()
		_car = null
		sectors.free()


## Occupancy uses the full rotated box and its current position and height.
func _placement_occupancy() -> void:
	var half := SoftThings.CAR_HALF
	var yaw := atan2(half.y, half.x)
	_setup_cars([[8.04, 4.0, yaw]], Vector3.ZERO, 0.0)
	var size := Vector3(0.03, 1.0, 0.1)
	var corner := Transform3D(Basis.IDENTITY, Vector3(5.8, 0.9, 4.0))
	_expect(_soft.overlaps_car_box(corner, size), "C08 the corner of a rotated bay car crosses the grid boundary")
	var p := _parked(8.04, 4.0)
	p.state = SoftThings.MOVED
	p.xf.origin.x += 8.0
	_soft._off_bay.append(p)
	_expect(not _soft.overlaps_car_box(corner, size), "C04 a moved car leaves its bay free")
	corner.origin.x += 8.0
	_expect(_soft.overlaps_car_box(corner, size), "C08 the rotated corner of an off-bay car is found")
	corner.origin.y += 4.0
	_expect(not _soft.overlaps_car_box(corner, size), "C04 the deck above a parked car is free")
	corner.origin.y -= 4.0
	p.state = SoftThings.TOWED
	_expect(_soft.overlaps_car_box(corner, size), "C04 a towed car still in view occupies its spot")
	p.hidden = true
	_expect(not _soft.overlaps_car_box(corner, size), "C04 a hidden towed car leaves its spot free")


## Every `parked` collider face under `node`, as sorted byte keys.
func _parked_faces(node: Node) -> PackedStringArray:
	var keys := PackedStringArray()
	for n in node.find_children("*", "CollisionShape3D", true, false):
		var body := n.get_parent()
		if body == null or StringName(str(body.get_meta(&"solid", ""))) != &"parked" \
				or (body is CollisionObject3D and (body as CollisionObject3D).collision_layer == 0):
			continue
		var shape := (n as CollisionShape3D).shape as ConcavePolygonShape3D
		if shape != null:
			keys.append_array(_keys(shape.get_faces()))
	keys.sort()
	return keys


# --- the map ------------------------------------------------------------------------------------

## Register an unnamed root away from the origin so the sweep has to visit the whole-city hash.
func _whole_city() -> void:
	_setup({}, Vector3(1025, 0, 1029), 0.0)
	var city := Node3D.new()
	city.set_meta(&"soft", _line("fence", 1020.0, 1030.0, 1024.0))
	root.add_child(city)
	_soft.add_sector(city)
	_drive(Vector3(0, 0, -15), 50)
	_expect(_broke == [["test", 2, &"fence"]], "M7 the unnamed whole-city root breaks the crossed panel once: %s" % [_broke])
	city.free()


## Census all source barriers for ID collisions, and return the ones eligible for the soft lists.
func _damage_census() -> Dictionary:
	var centrum: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	var source: Array = centrum.get("lines", [])
	var seen := {}
	var soft := {}
	for i in source.size():
		var line: Dictionary = source[i]
		var kind: String = line["k"]
		if kind not in ["fence", "hedge", "wall"]:
			continue
		var id := CityBarriers.damage_id(kind, line["p"])
		if seen.has(id):
			problems.append("M1 duplicate damage ID for centrum.json lines %d and %d (%s)" % [seen[id], i, kind])
		seen[id] = i
		if CityBarriers.fence_v2:
			var record := BarrierRules.read(line, false)
			if record["response"] == "S":
				soft[id] = record["tier"]
		elif str(line.get("sc", "")) == "S":
			soft[id] = true
	return soft


func _map_part(all: bool, only: Array[Vector2i]) -> String:
	var issue := CityBarriers.prebuilt_rules_issue()
	if issue != "":
		problems.append("M1 " + issue)
		return "incompatible city"
	var s_ids := _damage_census()
	if not FileAccess.file_exists("res://map/index.json") or not ResourceLoader.exists("res://map/index.res"):
		problems.append("M1 no sector split or prebuilt city: run tools/setup_map.sh")
		return "no map"
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var keys: Array[Vector2i] = []
	if not only.is_empty():
		keys = only
	elif all:
		for k: Array in index["sectors"]["keys"]:
			keys.append(Vector2i(int(k[0]), int(k[1])))
	else:
		keys = SECTORS
	var runtime: Node3D = MapBuilder.new()
	root.add_child(runtime)
	runtime.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var segs := 0
	var lines := 0
	var cars_n := 0
	# M5: one soft_things with the map's lane graph, for the lane rule.
	runtime.data = runtime.index_data
	var m5 := SoftThings.new()
	m5.graph = LaneGraph.new(runtime.index_data["graph"], runtime)
	root.add_child(m5)
	for key in keys:
		CityBarriers.soft_off = false
		var built: Node3D = runtime.build_sector(key)
		var guarded: int = runtime.soft_cars_guarded
		var soft: Dictionary = built.get_meta(&"soft", {})
		var cars: Dictionary = built.get_meta(&"soft_cars", {})
		var built_faces := _class_faces(built)
		var soft_faces := _class_faces(built, true)  # TD-26: the soft lines' bodies off
		var soft_bodies := _soft_body_faces(built)
		var drawn_rt := _car_instances(built, cars)
		built.free()
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
		if not ResourceLoader.exists(path):
			problems.append("M1 %s: no prebuilt sector" % key)
			continue
		var inst := (load(path) as PackedScene).instantiate()
		var pre: Dictionary = inst.get_meta(&"soft", {})
		var pre_cars: Dictionary = inst.get_meta(&"soft_cars", {})
		var drawn_pb := _car_instances(inst, pre_cars)
		if CityBarriers.fence_v2:
			_expect(_same_faces(built_faces, _class_faces(inst)), "M1 %s: prebuilt and runtime hard faces match" % [key])
		inst.free()
		var same := soft.size() == pre.size()
		for k: String in soft:
			same = same and pre.has(k) and soft[k] == pre[k]
		_expect(same, "M1 %s: the runtime and prebuilt soft lists are the same (%d and %d segments)" % [key,
				(soft.get("segs", PackedFloat64Array()) as PackedFloat64Array).size() / CityBarriers.SOFT_STRIDE,
				(pre.get("segs", PackedFloat64Array()) as PackedFloat64Array).size() / CityBarriers.SOFT_STRIDE])
		# M4: the parked cars' lists and their instances, both paths.
		var n_cars := (cars.get("cars", PackedFloat64Array()) as PackedFloat64Array).size() / MapBuilder.CAR_STRIDE
		_expect(cars.size() == pre_cars.size() and cars == pre_cars,
				"M4 %s: the runtime and prebuilt parked-car lists are the same (%d and %d cars)" % [key, n_cars,
				(pre_cars.get("cars", PackedFloat64Array()) as PackedFloat64Array).size() / MapBuilder.CAR_STRIDE])
		_expect(drawn_rt == "" and drawn_pb == "", "M4 %s: every own car has its instance in its tile's MultiMesh (runtime: %s; prebuilt: %s)" % [
				key, "ok" if drawn_rt == "" else drawn_rt, "ok" if drawn_pb == "" else drawn_pb])
		var guard_n := (cars.get("guard", PackedFloat64Array()) as PackedFloat64Array).size() / MapBuilder.CAR_STRIDE
		_expect(guard_n == guarded, "M4 %s: the landmark guard's cars are the list's \"guard\" part (%d, want %d)" % [key, guard_n, guarded])
		var parked_faces_n := (soft_faces.get(&"parked", PackedStringArray()) as PackedStringArray).size()
		_expect(parked_faces_n > 0 or n_cars + guarded == 0,
				"M4 %s: the build files the parked cars' colliders as main did (%d faces; %d cars, %d by a landmark)" % [
				key, parked_faces_n, n_cars, guarded])
		_guarded += guarded
		cars_n += n_cars
		_m5_sector(m5, cars)
		if soft.is_empty() and cars.is_empty():
			continue
		if not soft.is_empty():
			var mismatches := 0
			var ids: PackedStringArray = soft["ids"]
			var tiers: PackedByteArray = soft.get("tiers", PackedByteArray())
			_expect(tiers.size() == (ids.size() if CityBarriers.fence_v2 else 0),
					"M1 %s: candidate soft lists pack one tier byte per line" % [key])
			for i in ids.size():
				if not s_ids.has(ids[i]):
					mismatches += 1
				elif CityBarriers.fence_v2 and i < tiers.size() and tiers[i] != s_ids[ids[i]]:
					mismatches += 1
			_expect(mismatches == 0, "M1 %s: every soft line matches its S source answer and tier (%d mismatches)" % [key, mismatches])
			lines += ids.size()
			segs += (soft["segs"] as PackedFloat64Array).size() / CityBarriers.SOFT_STRIDE
		# M2: the builder with --no-soft against the soft build plus the restore.
		CityBarriers.soft_off = true
		var hard: Node3D = runtime.build_sector(key)
		CityBarriers.soft_off = false
		var want := _class_faces(hard)
		var hard_meta := hard.has_meta(&"soft") or hard.has_meta(&"soft_cars")
		hard.free()
		var rect := Rect2(Vector2(key) * MapBuilder.SECTOR, Vector2(MapBuilder.SECTOR, MapBuilder.SECTOR))
		var restored := SoftThings.hard_faces(soft, rect) if not soft.is_empty() else {}
		# Swept, the parked faces that collide are the landmark guard's only (Solid_parked off).
		var soft_live := soft_faces.duplicate()
		var guard_keys := _keys(SoftThings.car_faces(cars, rect, "guard"))
		guard_keys.sort()
		soft_live[&"parked"] = guard_keys
		_expect(not hard_meta, "M2 %s: no soft list with --no-soft" % key)
		# TD-26: the build files the soft lines' colliders itself (bodies of their own, on), the restore's faces.
		for cls: StringName in SAME_CLASSES:
			var w: PackedStringArray = want.get(cls, PackedStringArray())
			_expect(built_faces.get(cls, PackedStringArray()) == w, "M2 %s %s: the build's faces (its soft lines' bodies on) are the --no-soft build's (%d, want %d)" % [
					key, cls, (built_faces.get(cls, PackedStringArray()) as PackedStringArray).size(), w.size()])
			var r := _keys(restored.get(cls, PackedVector3Array()))
			r.sort()
			_expect(soft_bodies.get(cls, PackedStringArray()) == r, "M2 %s %s: the sector's SoftHard body holds the soft list's hard faces (%d, want %d)" % [
					key, cls, (soft_bodies.get(cls, PackedStringArray()) as PackedStringArray).size(), r.size()])
		for cls: StringName in SAME_CLASSES:
			var got: PackedStringArray = soft_faces.get(cls, PackedStringArray()).duplicate()
			got.append_array(_keys(restored.get(cls, PackedVector3Array())))
			got.sort()
			var w: PackedStringArray = want.get(cls, PackedStringArray())
			_expect(got == w, "M2 %s %s: the soft build's faces + the restored ones = the --no-soft build's (%d + restored = %d, want %d)" % [
					key, cls, (soft_faces.get(cls, PackedStringArray()) as PackedStringArray).size(), got.size(), w.size()])
		# M3: the setting turned over on a loaded sector, the runtime build's and the prebuilt one.
		var again: Node3D = runtime.build_sector(key)
		root.add_child(again)
		_m3_toggle(again, key, "runtime", want, soft_live, not soft.is_empty(), n_cars)
		again.free()
		var pre_again := (load(path) as PackedScene).instantiate() as Node3D
		root.add_child(pre_again)
		_m3_toggle(pre_again, key, "prebuilt", want, soft_live, not soft.is_empty(), n_cars)
		pre_again.free()
		if verbose:
			print("   %s: %d soft lines, %d segments, %d parked cars" % [key, (soft.get("ids", PackedStringArray()) as PackedStringArray).size(), segs, n_cars])
	m5.free()
	runtime.free()
	print("check_soft_things: M5 the lane rule over %d parked cars (%d pushes off their sides and ends at 8 m/s, no walls): rests in a lane %d with friction alone -> %d with the rule (towed), %d walls instead (the only clear rest under %.1f m); bays in a lane %d; %.2f ms a plan" % [
			_m5["cars"], _m5["pushes"], _m5["natural"], _m5["ruled"], _m5["wedged"], Solidity.PUSH_WEDGED, _m5["bays"],
			_m5["usec"] / 1000.0 / maxf(_m5["pushes"], 1)])
	return "%d sectors on both paths: %d soft lines, %d segments, %d parked cars; the hard restore %.1f ms a sector on average; lane rule: %d of %d pushes rest in a lane (%d with friction alone, %d walls)" % [
			keys.size(), lines, segs, cars_n, _m3_usec / 1000.0 / maxf(_m3_hardens, 1), _m5["ruled"], _m5["pushes"], _m5["natural"], _m5["wedged"]]


## M6, the script's cost: the prebuilt sector `key` loaded, its parked cars watched with the map's lane
## graph; three of them pushed (sliding together), then the player driving through the sector at
## 12 m/s past its first car: the step's microseconds a frame each way (the brief: under 0.1 ms).
func _m6_cost(key: Vector2i) -> String:
	var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
	if not ResourceLoader.exists(path) or not FileAccess.file_exists("res://map/index.json"):
		return "no prebuilt sector %s" % key
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var runtime: Node3D = MapBuilder.new()
	root.add_child(runtime)
	runtime.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	runtime.data = runtime.index_data
	var sec := (load(path) as PackedScene).instantiate() as Node3D
	root.add_child(sec)
	await physics_frame
	await physics_frame  # the sector's colliders in the space for the slide's casts
	var st := SoftThings.new()
	st.graph = LaneGraph.new(runtime.index_data["graph"], runtime)
	root.add_child(st)
	st.set_physics_process(false)
	st.add_sector(sec)
	var cars: Array = st._car_sectors.get(key, {}).get("cars", [])
	if cars.size() < 3:
		st.free()
		sec.free()
		runtime.free()
		problems.append("M6 %s has %d parked cars" % [key, cars.size()])
		return "no cars"
	var started := 0
	for i in 3:
		var p: SoftThings.Parked = cars[i * (cars.size() / 3)]
		var side := Vector2(p.xf.basis.x.x, p.xf.basis.x.z).normalized()
		if st._start_slide(p, side, 6.0, 0.4) or st._start_slide(p, -side, 6.0, 0.4):
			started += 1
	var slide: Array[float] = []
	while not st._sliding.is_empty() and slide.size() < 600:
		var t0 := Time.get_ticks_usec()
		st.step(DT)
		slide.append(Time.get_ticks_usec() - t0)
	var frames := slide.size()
	var slide_mean := _mean(slide)
	slide.sort()
	var slide_us := slide[frames / 2] if frames > 0 else 0.0
	var c := Car.new()
	root.add_child(c)
	c.set_physics_process(false)
	var first: SoftThings.Parked = cars[0]
	var along := -Vector3(first.bay.basis.z.x, 0.0, first.bay.basis.z.z).normalized()
	var aside := Vector3(first.bay.basis.x.x, 0.0, first.bay.basis.x.z).normalized()
	c.global_position = first.bay.origin + aside * 3.0 - along * 40.0
	c.look_at(c.global_position + along, Vector3.UP)
	st.car = c
	c.vel = along * 12.0
	st.step(DT)
	var drive: Array[float] = []
	var pushes0 := st.pushes
	for _i in 300:
		c.global_position += c.vel * DT
		c.vel = along * 12.0
		var t1 := Time.get_ticks_usec()
		st.step(DT)
		drive.append(Time.get_ticks_usec() - t1)
	var drive_mean := _mean(drive)
	drive.sort()
	var drive_us := drive[150]
	var drive_pushes := st.pushes - pushes0
	st.free()
	c.free()
	sec.free()
	runtime.free()
	_expect(started > 0 and slide_us < 100.0, "M6 %s: %d cars sliding cost %.0f us a frame (the median; under 100)" % [key, started, slide_us])
	_expect(drive_us < 100.0, "M6 %s: driving among the cars costs %.0f us a frame (the median; under 100)" % [key, drive_us])
	return "%s: %d cars sliding %.0f us a frame (median; mean %.0f with the chain pushes' casts, worst %.0f) over %d frames; driving among %d cars %.0f us (mean %.0f, worst %.0f, %d pushes)" % [
			key, started, slide_us, slide_mean, slide[frames - 1] if frames > 0 else 0.0, frames, cars.size(), drive_us, drive_mean, drive[299], drive_pushes]


func _mean(xs: Array[float]) -> float:
	var t := 0.0
	for x in xs:
		t += x
	return t / maxf(xs.size(), 1)


## M4: "" when every own car of `cars` has its instance (slot) in the parked MultiMesh of its tile under
## `sector`, else what is wrong.
func _car_instances(sector: Node, cars: Dictionary) -> String:
	if cars.is_empty():
		return ""
	var by_tile := {}
	for c in sector.get_children():
		var mmi := c as MultiMeshInstance3D
		if mmi != null and mmi.has_meta(MapBuilder.PARKED_TILE):
			by_tile[mmi.get_meta(MapBuilder.PARKED_TILE)] = mmi.multimesh
	var list: PackedFloat64Array = cars.get("cars", PackedFloat64Array()) + cars.get("guard", PackedFloat64Array())
	var own_by_tile := {}
	for o in range(0, list.size(), MapBuilder.CAR_STRIDE):
		if list[o + 4] < 0.5:
			continue
		var tile := Vector2i(int(list[o + 5]), int(list[o + 6]))
		own_by_tile[tile] = int(own_by_tile.get(tile, 0)) + 1
		var mm: MultiMesh = by_tile.get(tile)
		if mm == null:
			return "no MultiMesh for tile %s" % tile
		if int(list[o + 7]) < 0 or int(list[o + 7]) >= mm.instance_count:
			return "car at %.1f, %.1f: instance %d of %d" % [list[o], list[o + 1], int(list[o + 7]), mm.instance_count]
	for tile: Vector2i in own_by_tile:
		if (by_tile[tile] as MultiMesh).instance_count != int(own_by_tile[tile]):
			return "tile %s draws %d cars, %d own" % [tile, (by_tile[tile] as MultiMesh).instance_count, own_by_tile[tile]]
	return ""


## M5: every own car of `cars` pushed off its two sides and two ends at 8 m/s (PUSH_SHARE of it), no
## walls: where friction alone would stop it, and where the lane rule rests it, in a lane or not.
func _m5_sector(st: SoftThings, cars: Dictionary) -> void:
	if cars.is_empty():
		return
	var list: PackedFloat64Array = cars.get("cars", PackedFloat64Array())
	for o in range(0, list.size(), MapBuilder.CAR_STRIDE):
		if list[o + 4] < 0.5:
			continue
		var bay := SoftThings.bay_of(list, o)
		_m5["cars"] += 1
		var at := Vector2(bay.origin.x, bay.origin.z)
		var near := SoftThings.corridor_segments(st.graph, at, 12.0, bay.origin.y)
		if SoftThings.in_corridor(bay, near):
			_m5["bays"] += 1
		var right := Vector2(bay.basis.x.x, bay.basis.x.z).normalized()
		var back := Vector2(bay.basis.z.x, bay.basis.z.z).normalized()
		for d: Vector2 in [right, -right, back, -back]:
			var speed := 8.0 * Solidity.PUSH_SHARE
			var natural := bay
			natural.origin += Vector3(d.x, 0.0, d.y) * Solidity.push_slide(speed)
			if SoftThings.in_corridor(natural, near):
				_m5["natural"] += 1
			var p := SoftThings.Parked.new()
			p.bay = bay
			p.xf = bay
			p.dir = d
			p.speed = speed
			p.speed0 = speed
			p.limit = INF
			var t0 := Time.get_ticks_usec()
			var friction := st._plan_rest(p)
			_m5["usec"] += Time.get_ticks_usec() - t0
			_m5["pushes"] += 1
			if p.target >= 0.0 and p.target < Solidity.PUSH_WEDGED and p.target < friction - 0.01:
				_m5["wedged"] += 1  # it would stop on the spot: a wall instead
			elif p.in_lane:
				_m5["ruled"] += 1
			else:
				var rest := bay
				rest.origin += Vector3(d.x, 0.0, d.y) * p.target
				var segs := SoftThings.corridor_segments(st.graph, Vector2(rest.origin.x, rest.origin.z), 4.0, bay.origin.y)
				_expect(not SoftThings.in_corridor(rest, segs), "M5 the lane rule's rest for the car at %.1f, %.1f is clear of the lanes" % [at.x, at.y])


## M3: sector `sector` (in the tree) loaded with the soft things hard, then turned soft and hard again;
## its fence, hedge and parked faces each time against `hard` (the --no-soft build's) and `soft_faces`
## (the soft build's); `lines` (it has soft lines) and `cars` (its parked cars) say what is swept.
func _m3_toggle(sector: Node3D, key: Vector2i, path: String, hard: Dictionary, soft_faces: Dictionary, lines: bool, cars: int) -> void:
	var original: Dictionary = sector.get_meta(&"soft", {})
	var record := var_to_bytes(original) if CityBarriers.fence_v2 else PackedByteArray()
	var st := SoftThings.new()
	st.no_soft = true
	root.add_child(st)
	st.add_sector(sector)
	_expect(_same_faces(_class_faces(sector), hard), "M3 %s %s: loaded with the soft things hard, its faces are the --no-soft build's" % [key, path])
	_expect(st.segment_count() == 0 and st.car_count() == 0, "M3 %s %s: nothing swept while hard (%d segments, %d cars)" % [key, path, st.segment_count(), st.car_count()])
	_expect(st.harden_count == (1 if lines else 0) and st.harden_made == 0, "M3 %s %s: TD-26, loaded hard it made no faces (%d sectors hardened, %d with faces made)" % [
			key, path, st.harden_count, st.harden_made])
	var n := st.set_soft(true)
	_expect(n == 1 and _same_faces(_class_faces(sector), soft_faces), "M3 %s %s: soft live, the soft lines' bodies are off (%d sectors turned)" % [key, path, n])
	_expect((st.segment_count() > 0) == lines and (st.car_count() > 0) == (cars > 0), "M3 %s %s: soft live, the sector is swept (%d segments, %d cars)" % [
			key, path, st.segment_count(), st.car_count()])
	st._remember("x#0", "x", 0, Vector3.ZERO)
	n = st.set_soft(false)
	_expect(n == 1 and _same_faces(_class_faces(sector), hard), "M3 %s %s: hard again live, the --no-soft faces are back" % [key, path])
	_expect(st.segment_count() == 0 and st.car_count() == 0 and st.broken_count() == 0, "M3 %s %s: hard again, nothing swept and nothing left broken" % [key, path])
	_expect(st.set_soft(false) == 0 and _same_faces(_class_faces(sector), hard), "M3 %s %s: hard twice adds nothing" % [key, path])
	if CityBarriers.fence_v2:
		_expect(var_to_bytes(sector.get_meta(&"soft", {})) == record,
				"M3 %s %s: toggling hard and soft preserves the packed soft record" % [key, path])
	_m3_usec += st.harden_usec
	_m3_hardens += 2
	st.free()


## The classes the soft things restore (step 7's fences and hedges, step 8a's parked cars, the low
## walls' walls and stairs' balustrades of 2026-12-03).
const SAME_CLASSES: Array[StringName] = [&"fence", &"hedge", &"parked", &"wall", &"stair_wall"]


## Fence, hedge and parked faces the same in `a` and `b` (sorted byte keys by class).
static func _same_faces(a: Dictionary, b: Dictionary) -> bool:
	for cls: StringName in SAME_CLASSES:
		if a.get(cls, PackedStringArray()) != b.get(cls, PackedStringArray()):
			return false
	return true


## Every collider face of a sector root by class, as sorted byte keys (fence, hedge and parked only);
## `no_soft_bodies`: without the soft lines' `SoftHard_<class>` bodies (TD-26: as with the fences soft).
func _class_faces(node: Node, no_soft_bodies := false) -> Dictionary:
	var out := {}
	for n in node.find_children("*", "CollisionShape3D", true, false):
		var body := n.get_parent()
		if body == null or not body.has_meta(&"solid") or (body is CollisionObject3D and (body as CollisionObject3D).collision_layer == 0):
			continue
		if no_soft_bodies and _is_soft_body(body):
			continue
		var cls := StringName(body.get_meta(&"solid"))
		if not cls in SAME_CLASSES:
			continue
		var shape := (n as CollisionShape3D).shape as ConcavePolygonShape3D
		if shape == null:
			continue
		var keys: PackedStringArray = out.get(cls, PackedStringArray())
		keys.append_array(_keys(shape.get_faces()))
		out[cls] = keys
	for cls: StringName in out.keys():
		var keys: PackedStringArray = out[cls]
		keys.sort()
		out[cls] = keys
	return out


## TD-26: a soft lines' body of the builder's (`SoftHard_<class>`, not the parked cars' guard).
static func _is_soft_body(body: Node) -> bool:
	return String(body.name).begins_with(CityBarriers.SOFT_BODY) and StringName(body.get_meta(&"solid", &"")) != &"parked"


## TD-26: the faces of the soft lines' bodies of a sector root by class, as sorted byte keys.
func _soft_body_faces(node: Node) -> Dictionary:
	var out := {}
	for body in node.get_children():
		if not _is_soft_body(body):
			continue
		var cls := StringName(body.get_meta(&"solid"))
		var keys: PackedStringArray = out.get(cls, PackedStringArray())
		for cs in body.get_children():
			var shape := (cs as CollisionShape3D).shape as ConcavePolygonShape3D if cs is CollisionShape3D else null
			if shape != null:
				keys.append_array(_keys(shape.get_faces()))
		keys.sort()
		out[cls] = keys
	return out


static func _keys(f: PackedVector3Array) -> PackedStringArray:
	var out := PackedStringArray()
	for i in range(0, f.size() - 2, 3):
		out.append(PackedVector3Array([f[i], f[i + 1], f[i + 2]]).to_byte_array().hex_encode())
	return out
