extends SceneTree
## The road works kit (works_kit.gd): a site fits the lane it is given on a straight and on a bent, sloping kerb,
## the barriers close it, the mark, the boards and the digger keep out of the next lane, it is laid out a part a
## frame, stands in nobody's way once cleared, and the crew notices the player.
##   godot --headless --path game --script res://tools/check_works_kit.gd

const Kit := preload("res://scripts/works_kit.gd")

var _bad := 0


func _expect(ok: bool, what: String) -> void:
	if not ok:
		_bad += 1
		printerr("check_works_kit: ", what)


func _initialize() -> void:
	var kit := Kit.new()
	root.add_child(kit)
	var bends := [0.0, 0.012, -0.012]
	var hill := func(x: float, z: float) -> float: return 0.04 * z + 0.01 * x
	for bend: float in bends:
		var kerb := PackedVector2Array()
		for k in 13:
			var s := k * 4.0
			kerb.append(Vector2(bend * s * s * 0.5, -s))
		for long: float in [10.0, Kit.SHORTEST, 32.0, 90.0]:
			for seed_value in 12:
				_site(kit, kerb, long, seed_value, hill)
	_parts_a_frame(kit)
	_crew(kit)
	kit.free()
	if _bad == 0:
		print("check_works_kit: OK")
	quit(1 if _bad > 0 else 0)


func _site(kit: Kit, kerb: PackedVector2Array, long: float, seed_value: int, hill: Callable) -> void:
	var tag := "long %.0f seed %d: " % [long, seed_value]
	kit.place(kerb, long, seed_value, hill, true)
	_expect(kit.visible and kit.length >= Kit.SHORTEST and kit.length <= Kit.LONGEST, tag + "length %.1f" % kit.length)
	for f: int in [Kit.FLOW, Kit.POSTS]:
		_expect(kit._used[f] < Kit.CAPS[f], tag + "family %d is full" % f)
	# No drawn thing reaches past DEEP (the crossed-out dashes before the site lie on the lane line itself).
	for f in 3:
		var buf: PackedFloat32Array = kit._bufs[f]
		for i in kit._used[f]:
			var b := i * 16
			var at := Vector3(buf[b + 3], buf[b + 7], buf[b + 11])
			var p := _on_site(kit, at)
			var shape := f * 4 + int(buf[b + 15])
			if shape == Kit.LINE and p.x < 0.0:
				continue
			_expect(p.y > -Kit.DEEP, tag + "shape %d is %.2f m into the road" % [shape, -p.y])
			_expect(p.y < 1.95, tag + "shape %d is %.2f m over the pavement" % [shape, p.y])
			_expect(p.x < kit.length + 0.8, tag + "shape %d stands %.1f m past the end" % [shape, p.x - kit.length])
			_expect(absf(at.y - float(hill.call(at.x, at.z))) < 4.5, tag + "shape %d floats" % shape)
	# The row starts and ends at the kerb with no gap a car could enter.
	var row := Kit.row(kit.length)
	_expect(row[0].y > -0.3 and row[row.size() - 1].y > -0.9, tag + "the row is open at an end")
	for i in range(1, row.size()):
		_expect(row[i].distance_to(row[i - 1]) < Kit.STEP + 0.05, tag + "a gap in the row")
	# The digger, its counterweight and all, clears the row that closes behind it.
	for i in range(1, row.size()):
		var gap := (row[i] - Vector2(Kit.YARD_AT + Kit.DIGGER_AT, Kit.DIGGER_ACROSS)).abs() - Vector2(1.85, 1.12)
		_expect(maxf(gap.x, gap.y) > 0.2, tag + "the digger stands in the barriers at %.1f" % row[i].x)
	var solid := 0
	for c in kit._boxes:
		solid += 0 if c.disabled else 1
	_expect(solid >= 6 and solid <= kit._boxes.size(), tag + "%d solid boxes" % solid)
	_expect(kit._solids * 3 * Kit.STEP >= kit.length, tag + "the bodies don't cover the row")


## (along, across) of a point, by the nearest metre of the kerb.
func _on_site(kit: Kit, at: Vector3) -> Vector2:
	var best := Vector2(INF, 0.0)
	var near := INF
	var s := -8.0
	while s < 50.0:
		var q := kit.spot(Vector2(s, 0.0))
		var d := Vector2(q.x - at.x, q.z - at.z).length_squared()
		if d < near:
			near = d
			var way := kit._way(s)
			var off := Vector2(at.x - q.x, at.z - q.z)
			best = Vector2(s, off.dot(Vector2(-way.y, way.x)))
		s += 0.25
	return best


func _parts_a_frame(kit: Kit) -> void:
	var kerb := PackedVector2Array([Vector2(0, 0), Vector2(0, -50)])
	var flat := func(_x: float, _z: float) -> float: return 0.0
	kit.place(kerb, 30.0, 4, flat)
	_expect(not kit.visible, "it shows before it is laid out")
	var worst := 0
	for i in 6:
		var t := Time.get_ticks_usec()
		kit.step(0.016, Vector3(0, 0, 60), Callable())
		worst = maxi(worst, Time.get_ticks_usec() - t)
		if not kit.visible:
			for box: CollisionShape3D in kit._boxes:
				_expect(box.disabled, "a barrier became solid before the kit appeared")
	_expect(kit.visible, "six steps did not lay it out")
	print("check_works_kit: the longest part took %d us" % worst)
	kit.clear()
	_expect(not kit.visible and kit.length == 0.0, "it stays after clear()")
	for c in kit._boxes:
		_expect(c.disabled, "a body stays after clear()")
	# Cleared half way: nothing of it comes back.
	kit.place(kerb, 30.0, 4, flat)
	kit.step(0.016, Vector3.ZERO, Callable())
	kit.clear()
	for i in 8:
		kit.step(0.016, Vector3.ZERO, Callable())
	_expect(not kit.visible, "a site cleared half way came back")


func _crew(kit: Kit) -> void:
	kit.place(PackedVector2Array([Vector2(0, 0), Vector2(0, -50)]), 30.0, 4, func(_x: float, _z: float) -> float: return 0.0, true)
	var beats: Array[Vector3] = []
	kit.hammered.connect(func(at: Vector3) -> void: beats.append(at))
	var seen := {}
	var figure := func(i: int, at: Vector3, yaw: float, _hop: float, _pose: int, _vest: Color) -> void: seen[i] = [at, yaw]
	for i in 700:
		kit.step(1.0 / 60.0, Vector3(-3, 0, 40), figure)
	_expect(beats.size() >= 3 and beats.size() <= 6, "%d bursts in 11 s" % beats.size())
	_expect(seen.size() == Kit.CREW, "%d of the crew were drawn" % seen.size())
	# Beside him: the noise stops and everybody looks at the car.
	beats.clear()
	var me := kit.crew[0] + Vector3(-4, 0, 1)
	for i in 400:
		kit.step(1.0 / 60.0, me, figure)
	_expect(beats.is_empty(), "he works on with the player beside him")
	for i in Kit.CREW:
		var look := Vector3(-sin(seen[i][1]), 0, -cos(seen[i][1]))
		_expect(look.dot((me - kit.crew[0]).normalized()) > 0.95, "worker %d looks away" % i)
