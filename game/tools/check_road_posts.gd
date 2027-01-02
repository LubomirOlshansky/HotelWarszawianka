extends SceneTree
## Roadside posts at the normal SoftThings entry points, with a real car, and a streamed city tile.
## Headless uses the saved draw links and pure tip geometry. A physics query checks the live pool.
## `--fixtures-only` runs the geometry and physics fixtures without building the city tile.

const Posts := preload("res://scripts/road_posts.gd")
const Soft := preload("res://scripts/soft_things.gd")
const Car := preload("res://scripts/car.gd")
const Map := preload("res://scripts/map_builder.gd")
const Wet := preload("res://scripts/wet_streaks.gd")
const DT := 1.0 / 60.0
const KEY := Vector2i(-1, 0)

var _problems := PackedStringArray()
var _soft: Soft
var _car: Car
var _sector: Node3D
var _wet: Wet
var _layout: Posts.Layout
var _impacts := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_classes()
	_merged_post_ownership()
	_leaning_tree_ownership()
	_bollards()
	_make_scene()
	_bollards_lie_ahead()
	_fall_and_repair()
	await _pool()
	_timing()
	_sector.free()
	_soft.free()
	_car.free()
	_wet.free()
	if "--fixtures-only" not in OS.get_cmdline_user_args():
		_city()
	if _problems.is_empty():
		print("check_road_posts: OK")
		quit()
	else:
		for problem in _problems:
			push_error("check_road_posts: " + problem)
		quit(1)


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_problems.append(what)


func _classes() -> void:
	var roads := Posts.Layout.new()
	roads.road(PackedVector2Array([Vector2(-3, -2), Vector2(3, -2), Vector2(3, 2), Vector2(-3, 2)]))
	for probe: Vector3 in [Vector3(0, 8.999, Posts.FALL_TREE), Vector3(8, 9, Posts.HOLD_TREE),
			Vector3(0, 9, Posts.FALL_TREE), Vector3(3.29, 12, Posts.FALL_TREE),
			Vector3(3.31, 12, Posts.HOLD_TREE)]:
		var row := roads.tree(Vector3(probe.x, 0, 0), probe.y, 0.0, 3.0)
		_expect(roads.rows[row + 5] == probe.z, "tree class at x %.2f, height %.3f" % [probe.x, probe.y])
	var hull := Soft.swept_hull(Transform3D.IDENTITY, Transform3D.IDENTITY, Vector2(0.9, 2.0))
	_expect(Posts.circle_meets_hull(Vector2.ZERO, 0.01, hull) and
			not Posts.circle_meets_hull(Vector2(1.2, 0), 0.2, hull), "hull detects an interior and rejects a miss")
	_expect(Posts.flag_override(PackedStringArray(["--nosave"])) == -1, "posts follow the soft setting by default")
	_expect(Posts.flag_override(PackedStringArray(["--no-soft", "--posts=on", "--posts=bogus"])) == 1, "explicit on")
	_expect(Posts.flag_override(PackedStringArray(["--posts=on", "--posts=off"])) == 0, "last explicit override")
	var xf := Transform3D(Basis.IDENTITY, Vector3(4, 3, 2))
	var foot := Vector3(4, 1, 2)
	var half := Posts.tip_transform(xf, foot, Vector3.FORWARD, 0.5)
	var flat := Posts.tip_transform(xf, foot, Vector3.FORWARD, 1.0)
	_expect(half.origin.x > 4 and half.origin.y > 1 and flat.origin.is_equal_approx(Vector3(6, 1, 2)),
			"piece rotates away from the car about the common foot")


## street_details.gd draws every bollard that road_posts.gd doesn't take, and no other.
func _bollards() -> void:
	var spots := Posts.bollard_spots()
	var seen := {}
	for at in spots:
		seen[at.snapped(Vector2(0.05, 0.05))] = true
	_expect(spots.size() > 100 and seen.size() == spots.size(), "bollards are listed once each (%d of %d)" % [seen.size(), spots.size()])
	_expect(not Posts.sign_poles().is_empty() and Posts.bollard_mesh().get_aabb().size.y <= 1.0, "sign poles listed, bollard mesh in metres")


## A builder draws past its sector's edge, so its masts are filed by where they stand: one sector each.
func _merged_post_ownership() -> void:
	var feet := {}
	for side in 2:
		var map := Map.new()
		map._in_sector = true
		map._sector_rect = Rect2(side * Map.SECTOR, 0, Map.SECTOR, Map.SECTOR)
		var st := Map.Chunked.new()
		for x: float in [500.0, 510.0, 514.0, 520.0]:
			map._tram_pole(st, Vector2(x, 10), 0, 6)
			map._mast(st, Vector2(x, 30), Vector2.RIGHT, Vector2.UP, 0)
		for row in range(0, map._posts.rows.size(), Posts.STRIDE):
			var foot := Vector2(map._posts.rows[row], map._posts.rows[row + 2])
			_expect(map._sector_rect.has_point(foot), "sector %d files the mast at %s" % [side, foot])
			_expect(not feet.has(foot), "the mast at %s is filed twice" % foot)
			feet[foot] = true
		map.free()
	_expect(feet.size() == 8, "every mast by a border holds the car in one sector (%d of 8)" % feet.size())


## A leaning broadleaf's foot is west of the seam and its trunk centre is east of it.
func _leaning_tree_ownership() -> void:
	var foot := Vector2(Map.SECTOR - 0.125, 24.0)
	var ok := true
	for side in 2:
		var map := Map.new()
		map._out = map
		map._in_sector = true
		map._sector = Vector2i(side, 0)
		map._sector_rect = Rect2(Vector2(map._sector) * Map.SECTOR, Vector2.ONE * Map.SECTOR)
		map.data = {"trees3d": [foot.x, foot.y, 8.8, 2.8, 4.4, 0], "trees3d_kind": [Map.TreeKind.LIME]}
		map._build_trees()
		if side == 0:
			var seed := fposmod(sin(foot.x * 12.9898 + foot.y * 78.233) * 43758.5453, 1.0)
			var stem_lean := map._tree_lean(seed) * Vector3.UP * (4.4 + (8.8 - 4.4) * 0.3) * 0.5
			_expect(foot.x + stem_lean.x > Map.SECTOR, "leaning tree fixture crosses the seam")
			map._posts.save(map)
			var meta: Dictionary = map.get_meta(Posts.META, {})
			var rows: PackedFloat32Array = meta.get("rows", PackedFloat32Array())
			ok = rows.size() == Posts.STRIDE and Vector2(rows[0], rows[2]).is_equal_approx(foot)
			if ok:
				ok = rows[5] == Posts.FALL_TREE and _city_rows(map, meta)[Posts.FALL_TREE] == 1
				var links: PackedInt32Array = meta["links"]
				var batches := Posts.draw_batches(map, meta["batches"])
				var pieces: Array[StringName] = []
				var link := int(rows[6])
				while link >= 0:
					var batch := batches[links[link]]
					pieces.append(&"shadow" if batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
							else batch.get_meta(Posts.KIND_META))
					link = links[link + 2]
				ok = ok and &"trunk" in pieces and &"crown" in pieces and &"shadow" in pieces
		else:
			ok = ok and map._posts.rows.is_empty() and map.get_child_count() == 0
		map.free()
	_expect(ok, "leaning tree's fitted-foot sector owns its trunk, crown, shadow and post")


func _make_scene() -> void:
	_soft = Soft.new()
	_soft.no_soft = true
	root.add_child(_soft)
	_soft.set_physics_process(false)
	_soft.impact.connect(func(_sound: String, _kind: StringName, _at: Vector3, _gain: float,
			_buzz_ms: int, _strength: float) -> void: _impacts += 1)
	_car = Car.new()
	root.add_child(_car)
	_car.set_physics_process(false)
	_soft.car = _car
	_wet = Wet.new()
	root.add_child(_wet)

	_layout = Posts.Layout.new()
	_layout.add(Vector3.ZERO, 0.2, 2.5, Posts.FALL_TREE)
	_layout.add(Vector3(0, 6, 0), 0.08, 2.5, Posts.FALL_METAL)
	_layout.add(Vector3(0, 0, 10), 0.08, 2.5, Posts.FALL_METAL)
	for i in 10:
		_layout.add(Vector3((i - 4) * 0.42, 0, 20), 0.2, 2.5, Posts.HOLD_TREE if i % 2 == 0 else Posts.HOLD_MAST)
	_layout.add(Vector3(4, 6, 20), 0.2, 2.5, Posts.HOLD_MAST)
	_layout.add(Vector3(0, 0, 35), 0.2, 2.5, Posts.HOLD_TREE)
	for x: float in [-1.0, 0.0, 1.0]:
		_layout.add(Vector3(x, 0, 14), 0.08, 2.5, Posts.FALL_METAL)

	_sector = Node3D.new()
	_sector.name = "s_0_0"
	# Three pieces of the tree, one lamp and its halo. Their sources share a transform and a
	# prototype resource deliberately, so the copy-on-first-write path is exercised.
	var prototype := MultiMesh.new()
	prototype.transform_format = MultiMesh.TRANSFORM_3D
	prototype.mesh = BoxMesh.new()
	prototype.instance_count = 1
	prototype.set_instance_transform(0, Transform3D(Basis.IDENTITY, Vector3.UP))
	for i in 5:
		var draw := MultiMeshInstance3D.new()
		draw.multimesh = prototype
		_sector.add_child(draw)
		draw.owner = _sector
		var row := 0 if i < 3 else 2 * Posts.STRIDE
		_layout.draw(draw, [0], PackedInt32Array([row]), PackedInt32Array([0]) if i == 4 else PackedInt32Array())
	_layout.save(_sector)
	_sector.set_meta(&"wet_lamps", PackedFloat32Array([0, 6, 10, 0, 1, 1, 1]))
	root.add_child(_sector)
	_wet.add_sector(_sector)
	_soft.add_sector(_sector)
	_soft.posts.set_physics_process(false)


func _drive_across(y: float, z: float) -> void:
	_car.global_position = Vector3(-3, y, z)
	_car.vel = Vector3(12, 0, 0)
	_soft.reset_motion()
	_soft.step(DT)
	for x: float in [-1.5, 0.0, 1.5, 3.0]:
		_car.global_position.x = x
		_soft.step(DT)


func _bollards_lie_ahead() -> void:
	for speed: float in [3.0, 8.0, 14.0, 18.0]:
		var lasts := Posts.fall_lasts(Posts.BOLLARD_HIGH, speed)
		for i in range(1, 10):
			var part := i / 10.0
			var tip := Posts.tip_transform(Transform3D(Basis.IDENTITY, Vector3.UP * Posts.BOLLARD_HIGH),
					Vector3.ZERO, Vector3.UP.cross(Vector3.FORWARD), sqrt(part)).origin
			_expect(-tip.z >= speed * lasts * part - 0.01 or lasts == Posts.FALL_TIME,
					"a bollard's tip stays ahead of a car at %d m/s" % speed)


func _fall_and_repair() -> void:
	var posts := _soft.posts
	var prototype := (_sector.get_child(0) as MultiMeshInstance3D).multimesh
	_drive_across(0.0, 0.0)
	posts.sync_solids(DT)
	_expect(not posts.has_fallen() and posts.get_child_count() == 0 and _car.vel.length() == 12.0
			and (_sector.get_child(0) as MultiMeshInstance3D).multimesh == prototype,
			"switch off leaves speed, transforms, memory and bodies alone")
	_soft.set_soft(true)
	posts.set_physics_process(false)
	_drive_across(0.0, 0.0)
	_expect(is_equal_approx(_car.vel.length(), 12.0 * 0.94) and _impacts == 1, "one fence-sized cost and impact for the tree")
	var sec: Posts.Sector = posts._sectors[_sector.name]
	_expect(sec.down.has(0) and not sec.down.has(Posts.STRIDE), "deck lamp stays up under the same sweep")
	if sec.down.has(0):
		_expect(sec.down[0].draws.size() == 3 and sec.copies.size() == 3,
				"trunk, crown and shadow each use a private instance batch")
	_expect(prototype.instance_count == 1, "no slot added or removed")
	_drive_across(0.0, 0.0)
	_expect(_car.vel.length() == 12.0 and _impacts == 1, "driving back over the fallen tree costs nothing")
	_soft.step(Posts.FALL_TIME)
	_expect(posts._tipping.is_empty() and sec.down.has(0), "after 0.4 s the tree stays down")
	_expect(_soft.repair_near(Vector3.ZERO, 1.0) == 1 and not posts.has_fallen(), "activity restores the tree")

	_car.collision_mask = 0
	_drive_across(0.0, 0.0)
	_expect(not posts.has_fallen(), "vehicle without a road mask passes through")
	_car.collision_mask = 1
	_drive_across(0.0, 10.0)
	_expect(posts.has_fallen() and not _wet.lamp_over(Vector2(0, 10), Vector2.RIGHT, Vector2.ONE),
			"lamp fall hides its recorded head from wet reflections")
	var scene := PackedScene.new()
	# Save the standing prototype, as bake_city does, before exercising an unload.
	for i in 5:
		(_sector.get_child(i) as MultiMeshInstance3D).multimesh = prototype
	_expect(scene.pack(_sector) == OK, "sector with packed post rows and batch IDs")
	_sector.free()
	_sector = scene.instantiate() as Node3D
	_sector.visible = false
	_wet.add_sector(_sector)
	_soft.add_sector(_sector)
	_expect(not posts._sectors.has(_sector.name), "hidden, partially added sectors cannot hit the car")
	for i in _sector.get_child_count():
		_sector.get_child(i).name = "part_%d" % i
	root.add_child(_sector)
	_sector.visible = true
	_wet.add_sector(_sector)
	_soft.add_sector(_sector)
	sec = posts._sectors[_sector.name]
	_expect(sec.down.has(2 * Posts.STRIDE) and sec.down[2 * Posts.STRIDE].draws.size() == 2,
			"streamed-back lamp stays down and both batch IDs survive renaming")
	_expect(not _wet.lamp_over(Vector2(0, 10), Vector2.RIGHT, Vector2.ONE), "streamed-back head remains dark")
	_soft.focus_at = func() -> Vector3: return Vector3(200, 6, 0)
	_soft.view_test = func(_at: Vector3) -> bool: return true
	_soft.on_dawn()
	_soft.step(1.0)
	_expect(posts.has_fallen(), "rule B keeps a distant, old post down in view")
	_soft.view_test = func(_at: Vector3) -> bool: return false
	_soft.focus_at = func() -> Vector3: return Vector3(0, 6, 11)
	_soft.step(1.0)
	_expect(posts.has_fallen(), "rule B keeps a near post down")
	_soft.focus_at = func() -> Vector3: return Vector3(200, 6, 0)
	_soft.step(1.0)
	_expect(not posts.has_fallen() and _wet.lamp_over(Vector2(0, 10), Vector2.RIGHT, Vector2.ONE),
			"rule B restores the lamp and its reflection after a dawn, far and out of view")
	_drive_across(6.0, 0.0)
	_expect(posts.has_fallen() and sec.down.has(Posts.STRIDE), "same height hits the deck lamp")
	_soft.reset()
	_expect(not posts.has_fallen(), "reset restores all falls")
	_drive_across(0.0, 14.0)
	_expect(sec.down.size() == 3 and is_equal_approx(_car.vel.length(), 12.0 * 0.94 * 0.94 * 0.97),
			"three falls share the fifteen-percent rolling cap")
	_soft.reset()


func _pool() -> void:
	var posts := _soft.posts
	_car.global_position = Vector3(0, 0, 20)
	_car.vel = Vector3.ZERO
	_car.relocated.emit()
	posts.sync_solids(DT)
	var n := 0
	for body in posts._bodies:
		if body.collision_layer == 1:
			n += 1
			_expect(absf(body.global_position.x) > 0.9 and body.global_position.y < 3.0,
					"overlapping spawn and other level are excluded from the pool")
	_expect(posts.get_child_count() == 6 and n > 0, "six reused bodies, some active beside the car")

	_car.global_position = Vector3(0, 0, 16.8)
	_car.vel = Vector3(0, 0, 20)
	posts.sync_solids(DT)
	await physics_frame
	await physics_frame
	var collision := _car.move_and_collide(Vector3(0, 0, 3), true)
	_expect(collision != null and collision.get_collider() in posts._bodies and
			collision.get_collider().get_meta(&"solid") in [&"mast", &"trunk"],
			"once clear, a held post blocks the real car on the wall layer")
	_car.global_position = Vector3(0, 0, 31.8)
	_car.relocated.emit()
	posts.sync_solids(DT)
	await physics_frame
	await physics_frame
	var hit := _car.move_and_collide(Vector3(0, 0, 3))
	_expect(hit != null and hit.get_collider() in posts._bodies, "the car reaches a solid trunk")
	posts.sync_solids(DT)
	await physics_frame
	await physics_frame
	var next := _car.move_and_collide(Vector3(0, 0, 0.4), true)
	_expect(hit != null and next != null and next.get_collider() == hit.get_collider(),
			"the same solid trunk blocks the car again after contact")
	_car.global_position = Vector3(0, 0, 20)
	_car.relocated.emit()
	posts.sync_solids(DT)
	for body in posts._bodies:
		_expect(body.collision_layer == 0 or absf(body.global_position.x) > 0.9, "tow does not arm inside the car")
	_car.collision_mask = 0
	posts.sync_solids(DT)
	for body in posts._bodies:
		_expect(body.collision_layer == 0, "the pool is idle off the road")
	_car.collision_mask = 1
	_soft.set_soft(false)
	_expect(posts.get_child_count() == 0, "live switch off removes the pool")
	_soft.set_soft(true)
	posts.set_physics_process(false)


func _timing() -> void:
	var samples := 2400
	var start := Time.get_ticks_usec()
	for i in samples:
		_car.global_position = Vector3(sin(i * 0.06) * 1.5, 0, 16.5)
		_car.vel = Vector3(0, 0, 20)
		_soft.posts.sync_solids(DT)
		_soft.posts.step(_soft.clock(), 0)
	var moving := float(Time.get_ticks_usec() - start) / samples
	_car.vel = Vector3.ZERO
	_soft.posts.sync_solids(DT)
	start = Time.get_ticks_usec()
	for i in samples:
		_soft.posts.sync_solids(DT)
		_soft.posts.step(_soft.clock(), 0)
	var stopped := float(Time.get_ticks_usec() - start) / samples
	print("road posts timing: %.2f µs moving near ten holds, %.2f µs stopped (headless)" % [moving, stopped])


func _city() -> void:
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	if not index is Dictionary:
		_expect(false, "map index missing (run tools/bake_sectors.py)")
		return
	var map := Map.new()
	root.add_child(map)
	map.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var sec := map.build_sector(KEY, false, false)
	if not sec.has_meta(Posts.META):
		_expect(false, "runtime sector has no post rows")
		sec.free()
		map.free()
		return
	var meta: Dictionary = sec.get_meta(Posts.META)
	var counts := _city_rows(sec, meta)
	print("road posts sector %s: fall trees %d, fall lamps %d, bollards %d, hold trees %d, hold masts/signals %d" %
			[KEY, counts[0], counts[1], counts[2], counts[3], counts[4]])
	_expect(counts[0] > 0 and counts[1] > 0 and counts[3] > 0 and counts[4] > 0, "runtime sector exercises all post classes")
	var path := "res://map/sectors/%s.scn" % Map.sector_name(KEY)
	if ResourceLoader.exists(path):
		var baked := (load(path) as PackedScene).instantiate() as Node3D
		var packed: Dictionary = baked.get_meta(Posts.META, {})
		_expect(not packed.is_empty() and meta["rows"] == packed.get("rows") and meta["links"] == packed.get("links"),
				"runtime and prebuilt rows and slot links agree")
		if not packed.is_empty():
			_city_rows(baked, packed)
		baked.free()
	else:
		print("road posts sector parity: prebuilt scene absent")
	sec.free()
	map.free()


func _city_rows(sec: Node3D, meta: Dictionary) -> PackedInt32Array:
	var counts := PackedInt32Array([0, 0, 0, 0, 0])
	var rows: PackedFloat32Array = meta["rows"]
	var links: PackedInt32Array = meta["links"]
	var batches := Posts.draw_batches(sec, meta["batches"])
	for row in range(0, rows.size(), Posts.STRIDE):
		var kind := int(rows[row + 5])
		counts[kind] += 1
		var link := int(rows[row + 6])
		var n := 0
		while link >= 0:
			var batch := batches[links[link]]
			_expect(batch != null and links[link + 1] < batch.multimesh.instance_count, "valid saved draw slot")
			if batch != null and links[link + 3] < 0:  # a halo has no kind
				_expect(StringName(batch.get_meta(Posts.KIND_META, &"")) in ([&"trunk", &"crown"] if kind == Posts.FALL_TREE else [&"lamp"] if kind == Posts.FALL_METAL else [&"bollard"]),
						"a fallen thing's batch says what it draws")
			link = links[link + 2]
			n += 1
		if kind == Posts.FALL_TREE:
			_expect(n == 2 or n == 3, "falling tree owns every drawn piece")
		elif kind == Posts.FALL_METAL:
			_expect(n >= 2, "falling lamp owns its mesh and at least one halo")
		elif kind == Posts.FALL_LOW:
			_expect(n == 1, "falling bollard owns its one instance")
		else:
			_expect(n == 0, "hold has no draw link")
	return counts
