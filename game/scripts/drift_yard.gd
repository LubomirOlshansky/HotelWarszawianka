extends RefCounted
## What the free drift car can touch on the stadium's floor (docs/plans/2026-12-26-drift-rebuild.md), read from the
## same builders that draw it (drift_venue.gd, drift_paddock.gd), so nothing solid is unseen:
##   - solid: the track wall with its tyre stacks, the two stages, the Turbo Tur can, the flame posts, the arch,
##     and the track's own things (drift_dress.gd);
##   - slow: the grass islands (less grip, more drag);
##   - knocked over: the zones' red and white boards and the cones (`Props`: they fly, land and stand again on the
##     next run). They stand next to the line on purpose: touching one costs nothing.

const Body := preload("res://scripts/drift_body.gd")
const DriftVenue := preload("res://scripts/drift_venue.gd")
const DriftDress := preload("res://scripts/drift_dress.gd")
const DriftPaddock := preload("res://scripts/drift_paddock.gd")
const DriftLine := preload("res://scripts/drift_line.gd")
const Models := preload("res://scripts/models.gd")

## How deep the tyre stacks stand inside the wall (drift_venue.gd `dress`).
const TYRES := 0.81
const BOARD_RED := Color("#d23a35")
const BOARD_WHITE := Color("#f1ede4")
const CONE := Color("#ff8a2a")


## The solid things and the grass of a track.
static func ground(line: RefCounted) -> Body.Ground:
	var g := Body.Ground.new()
	g.fence(DriftVenue.wall_path(line), func(inward: Vector2) -> float: return TYRES if DriftVenue.tyres_at(inward) else 0.0)
	var yaw := DriftVenue._stage_yaw()
	var first := true
	for isl: Array in line.islands:
		var c := Vector2(float(isl[0]), float(isl[1]))
		var half := Vector2(float(isl[2]), float(isl[3]))
		g.grass.append([c, half])
		if not DriftLine.staged(isl):
			continue
		var back := Basis(Vector3.UP, yaw) * Vector3(0, 0, -1.0)
		g.boxes.append([c + Vector2(back.x, back.z), Vector2(4.5, 3.0), yaw])
		for p: Vector3 in DriftVenue.flame_spots_for(isl):
			g.posts.append([Vector2(p.x, p.z), 0.4])
		if first:
			first = false
			g.posts.append([c + Vector2(-half.x * 0.45, half.y * 0.35), 1.6])
	for p: Vector2 in DriftPaddock.arch_feet(line):
		g.posts.append([p, DriftPaddock.ARCH_R])
	g.posts.append_array(DriftDress.posts(line))
	g.boxes.append_array(DriftDress.boxes(line))
	return g


## The boards and cones: two MultiMeshes (one draw call each).
class Props:
	extends Node3D
	const FLY := 1.1
	const TOUCH := 1.15
	var _sets: Array[MultiMeshInstance3D] = []
	## Per thing: [set, index, home transform, age (-1 standing), velocity, turn axis].
	var _things: Array = []
	var _flying: Array[int] = []
	var knocked := 0

	## The boards and cones of this track; those of the last one go.
	func build(line: RefCounted) -> void:
		name = "Props"
		for mi in _sets:
			mi.free()
		_sets.clear()
		_things.clear()
		_flying.clear()
		var boards: Array[Transform3D] = []
		var cones: Array[Transform3D] = []
		for z: Dictionary in line.zones:
			var pts: PackedVector2Array = z["points"]
			if z["kind"] == "zona":
				for i in range(0, pts.size() - 1, 2):
					var a := pts[i]
					var b := pts[mini(i + 2, pts.size() - 1)]
					var mid := (a + b) * 0.5
					boards.append(Transform3D(Basis(Vector3.UP, atan2(-(b - a).x, -(b - a).y)), Vector3(mid.x, 0.0, mid.y)))
			else:
				for i in range(0, pts.size(), 2):
					cones.append(Transform3D(Basis(), Vector3(pts[i].x, 0.0, pts[i].y)))
		_stand(boards, _board(), true)
		_stand(cones, _cone(), false)

	func _stand(at: Array[Transform3D], mesh: ArrayMesh, striped: bool) -> void:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = at.size()
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Models.material()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		for i in at.size():
			mm.set_instance_transform(i, at[i])
			mm.set_instance_color(i, (BOARD_RED if i % 2 == 0 else BOARD_WHITE) if striped else Color.WHITE)
			_things.append([_sets.size(), i, at[i], -1.0, Vector3.ZERO, Vector3.RIGHT])
		mm.custom_aabb = mm.get_aabb().grow(12.0)
		_sets.append(mi)
		add_child(mi)

	static func _board() -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		DriftVenue.lit_box(st, Vector3(0, 0.35, 0), Vector3(0.3, 0.7, 1.96), 0.0, Color.WHITE, 0.9)
		return st.commit()

	static func _cone() -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		DriftVenue.lit_box(st, Vector3(0, 0.04, 0), Vector3(0.6, 0.08, 0.6), 0.0, CONE.darkened(0.25), 0.9)
		DriftVenue.lit_quad(st, [Vector3(-0.3, 0, -0.3), Vector3(0.3, 0, -0.3), Vector3(0.3, 0, 0.3), Vector3(-0.3, 0, 0.3)], Vector3.DOWN, CONE.darkened(0.4), 0.9)
		var rings := [[0.24, 0.08, CONE], [0.17, 0.34, BOARD_WHITE], [0.12, 0.5, CONE], [0.05, 0.75, CONE]]
		for k in 3:
			for i in 6:
				var a := TAU * i / 6.0
				var b := TAU * (i + 1) / 6.0
				var r0: float = rings[k][0]
				var r1: float = rings[k + 1][0]
				DriftVenue.lit_quad(st, [Vector3(cos(a) * r0, rings[k][1], sin(a) * r0), Vector3(cos(b) * r0, rings[k][1], sin(b) * r0),
						Vector3(cos(b) * r1, rings[k + 1][1], sin(b) * r1), Vector3(cos(a) * r1, rings[k + 1][1], sin(a) * r1)],
						Vector3(cos((a + b) * 0.5), 0.3, sin((a + b) * 0.5)).normalized(), rings[k][2], 0.9)
		return st.commit()

	## All standing again.
	func reset() -> void:
		_flying.clear()
		knocked = 0
		for t: Array in _things:
			t[3] = -1.0
			_sets[t[0]].multimesh.set_instance_transform(t[1], t[2])

	## Whatever the car's two circles touch flies off its way. True: something was hit this frame.
	func touch(body: Body) -> bool:
		var any := false
		var nose := body.pos + body.ahead() * Body.PROBE
		var tail := body.pos - body.ahead() * Body.PROBE
		for i in _things.size():
			var t: Array = _things[i]
			if float(t[3]) >= 0.0:
				continue
			var p := Vector2((t[2] as Transform3D).origin.x, (t[2] as Transform3D).origin.z)
			if absf(p.x - body.pos.x) > 4.0 or minf(p.distance_to(nose), p.distance_to(tail)) > TOUCH:
				continue
			any = true
			knocked += 1
			t[3] = 0.0
			# Aside more than ahead, each its own way: at the car's own speed they hung over its roof in a row.
			var r := fposmod(i * 0.618, 1.0)
			var way := body.velocity() * (0.3 + 0.25 * r) + (p - body.pos).normalized() * (5.0 + 3.0 * r)
			t[4] = Vector3(way.x, 1.6 + body.speed() * (0.12 + 0.12 * fposmod(i * 0.38, 1.0)), way.y)
			t[5] = Vector3(way.y, 0.4, -way.x).normalized()
			_flying.append(i)
		return any

	func move(dt: float) -> void:
		for k in range(_flying.size() - 1, -1, -1):
			var t: Array = _things[_flying[k]]
			t[3] = float(t[3]) + dt
			var age := minf(t[3], FLY)
			var home: Transform3D = t[2]
			var vel: Vector3 = t[4]
			var at := home.origin + Vector3(vel.x, 0.0, vel.z) * age * (1.0 - 0.35 * age / FLY)
			at.y = maxf(0.12, vel.y * age - 9.81 * 0.5 * age * age + 0.12)
			var lie := Basis(t[5], minf(age * (6.0 + fposmod(_flying[k] * 2.7, 6.0)), PI * 2.5)) if age < FLY else Basis(t[5], PI * 0.5)
			_sets[t[0]].multimesh.set_instance_transform(t[1], Transform3D(lie * home.basis, at))
			if age >= FLY:
				_flying.remove_at(k)
