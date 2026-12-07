extends Node3D
## The Pałac Saski reel's rebuild timelapse (F 2026-12-05: "2026, then the planned rebuild as a
## timelapse to 2030"), videos only: built by promo_reel.gd under --reel=saski,...,build. Keyed on
## the reel clock like the rest of the rig, so the 2026 take and the 2030 take match frame for frame
## and the cut can cross from one to the other.
## - 2026 take (today's square and the dig): the site fence goes up and the tower cranes rise.
## - 2030 take (the rebuilt palace, Brühl and the Królewska houses): a concrete slab, then the
##   buildings rise floor by floor in raw grey with scaffolding and green net just above the walls,
##   the colour comes as the scaffolding drops, and the cranes and the fence go.
## The buildings are not rebuilt per frame: their own materials get a reel-only copy whose fragment
## discards above a keyed height inside the site's boxes and greys the walls (`_clip_material`).
## Nothing here exists without the flag; the light and the sky never change (F), and in 2030 the
## trees standing where the rebuilt walls go are cleared.

const Models := preload("res://scripts/models.gd")

## The palace frame (promo_reel.gd's O, E, N).
var O := Vector2.ZERO
var E := Vector2.RIGHT
var N := Vector2.UP
var era := 2026
var map: Node
var world: Node3D

## The groups that rise one after another: [site keys, start s, end s, height m].
const GROUPS := [
	[["palac_saski"], 4.3, 7.6, 30.0],
	[["palac_bruhla"], 4.9, 8.2, 30.0],
	[["krolewska_1930"], 5.5, 8.7, 28.0],
]
## Concrete grey until FINISH[0], full colour by FINISH[1] (each group a little after the last).
const FINISH := [8.4, 9.7]
const FINISH_STEP := 0.25
## The Tomb's three arches stand through it all: a box in the palace frame (u0, v0, u1, v1, height).
const KEEP := [-5.5, -7.5, 5.5, 7.5, 9.5]
## The cranes (palace frame u, v; mast height m; jib yaw deg). F 2026-12-05: they fade in and out
## smoothly (no climbing), come after the 2027 caption and start to go before the rebuild ends.
const CRANES := [
	[16.0, 44.0, 52.0, 200.0],
	[16.0, -44.0, 48.0, 340.0],
	[-30.0, 112.0, 50.0, 150.0],
	[55.0, -92.0, 44.0, 30.0],
]
## The site's things fade in over FADE s from IN (+ STAGGER per item) and out from OUT.
const FADE := 0.8
const STAGGER := 0.18
const CRANE_IN := 3.3
const CRANE_OUT := 8.4
const MACHINE_IN := 3.0
const MACHINE_OUT := 8.8
## Machinery on the site (F 2026-12-05: "some technic nearby during the rebuild"), drawn 1.3x
## life size like the people: [kind, u, v, yaw deg, then for a truck the v it drives to].
const MACHINES := [
	["excavator", 34.0, -58.0, 30.0],
	["excavator", 36.0, 72.0, 200.0],
	["excavator", 32.0, 128.0, 120.0],
	["mixer", 38.0, 18.0, 90.0],
	["mixer", 40.0, -28.0, 270.0],
	["truck", 44.0, -70.0, 0.0, 124.0],
	["truck", 46.0, 120.0, 0.0, -64.0],
	["pump", 30.0, 52.0, 90.0],
]
const MACHINE_SCALE := 1.3
## The site fence round the palace and Brühl (palace frame box) and how tall.
const FENCE_BOX := [-14.0, -78.0, 48.0, 140.0]
const FENCE_H := 2.4
const FENCE_IN := 2.9
const FENCE_OUT := 10.2
const SLAB_OFF := 10.0

## The square's life (F 2026-12-05: "people walking by on the plac, some rowerzyści going
## through"), the same in both takes: walkers crossing the open square and cyclists riding through,
## each on a straight line (palace frame u, v from -> to), a pure function of the reel clock so the
## two takes match in the crossfade. Shown a little larger than life (PEOPLE_SCALE) to read at the
## reel's wide view, like the coffee run's bike.
const WALKERS := 44
const WALK_AREA := [58.0, -64.0, 150.0, 70.0]  # u0, v0, u1, v1: the open square east of the site
const WALK_SPEED := 1.4
const PEOPLE_SCALE := 1.35
const RIDES := [
	[[150.0, -60.0], [55.0, 75.0], 5.5, 0.0],
	[[60.0, -70.0], [150.0, 40.0], 5.0, 3.5],
	[[140.0, 80.0], [62.0, -66.0], 6.0, 1.5],
	[[52.0, 90.0], [150.0, 90.0], 5.0, 6.0],
	[[150.0, -20.0], [56.0, -20.0], 4.5, 8.5],
]
const SHIRTS := ["#c8302a", "#2f4f7f", "#e8e2d4", "#3d6b4a", "#d9a441", "#1f2226", "#7a3f6e", "#5b8fb9", "#b5651d"]

const CRANE_YELLOW := Color("#e7b21f")
const CRANE_DARK := Color("#3a3d42")
const CONCRETE := Color("#a7a7a2")
const FENCE := Color("#d8dcdf")

var _boxes: Array = []  # [centre Vector2, axis Vector2, half u, half v, ground y, group]
var _variants := {}  # original material -> clip copy
var _shaders := {}  # original shader -> clip copy
var _clipped: Array[ShaderMaterial] = []
var _scan_at := -1.0
var _scaffold: Array[Node3D] = []  # per group
var _slab: Node3D
var _fence: Node3D
var _cranes: Array[Node3D] = []
var _jibs: Array[Node3D] = []
var _fades: Array = []  # [node, materials, in s, out s]
var _machines: Array = []  # [node, spec, moving part]
var _small: Array = []
var _walk_mm: MultiMesh
var _walks: Array = []  # [from Vector2, to Vector2, phase s]
var _bikes: Array[Node3D] = []  # [MeshInstance3D, base y, group]: things with their own materials


func _w(u: float, v: float) -> Vector2:
	return O + E * u + N * v


func _ground(p: Vector2) -> float:
	return float(map.call("ground_height", p.x, p.y))


func setup() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if era == 2030:
		_find_boxes()
		_build_slab()
		_build_scaffold()
		_build_fence()
		_build_cranes()
		_build_machines()
	_build_life()
	frame(0.0)


## The site boxes: each zone ring of the rising sites as an oriented box (a four-corner ring by its
## own sides, any other by the palace frame), with its ground.
func _find_boxes() -> void:
	var marks = map.get("_marks")
	if marks == null:
		return
	for s: Dictionary in marks.sites:
		for gi in GROUPS.size():
			if not (GROUPS[gi][0] as Array).has(s["key"]):
				continue
			for ring: PackedVector2Array in s["zone"]:
				var axis := E
				if ring.size() == 4:
					axis = (ring[1] - ring[0]).normalized()
				var perp := Vector2(-axis.y, axis.x)
				var lo := Vector2.INF
				var hi := -Vector2.INF
				for p in ring:
					var q := Vector2(p.dot(axis), p.dot(perp))
					lo = lo.min(q)
					hi = hi.max(q)
				var mid := (lo + hi) * 0.5
				var c := axis * mid.x + perp * mid.y
				var half := (hi - lo) * 0.5 + Vector2(1.5, 1.5)
				_boxes.append([c, axis, half.x, half.y, _ground(c), gi, ring])


## Height above the ground the group has reached at `tl` (0 before its start).
func _top(gi: int, tl: float) -> float:
	var g: Array = GROUPS[gi]
	var k := clampf((tl - float(g[1])) / (float(g[2]) - float(g[1])), 0.0, 1.0)
	return float(g[3]) * k


## How raw (1 concrete, 0 finished) the group's walls are at `tl`.
func _raw(gi: int, tl: float) -> float:
	var a: float = FINISH[0] + FINISH_STEP * gi
	var b: float = FINISH[1] + FINISH_STEP * gi
	return 1.0 - smoothstep(a, b, tl)


## `life_t` drives the people and bikes (the reel's own clock, so they keep walking while the
## opening holds the build still); below 0 it follows `tl`.
func frame(tl: float, life_t := -1.0) -> void:
	if era == 2030:
		if tl >= _scan_at:
			_scan_at = tl + 0.5
			_scan(self.get_parent())
		_update_clip(tl)
		for gi in _scaffold.size():
			var top := _top(gi, tl)
			var h := minf(top + 1.5, float(GROUPS[gi][3]) - 6.0)
			var drop := smoothstep(float(FINISH[0]) + FINISH_STEP * gi - 0.2, float(FINISH[1]) + FINISH_STEP * gi, tl)
			h *= 1.0 - drop
			_scaffold[gi].visible = h > 0.3
			_scaffold[gi].scale = Vector3(1.0, maxf(h, 0.01), 1.0)
		if _slab != null:
			_slab.visible = tl < SLAB_OFF
		for e: Array in _small:
			var mi: MeshInstance3D = e[0]
			if is_instance_valid(mi):
				mi.visible = float(e[1]) - _ground_of(int(e[2])) < _top(int(e[2]), tl) + 0.2
	for f: Array in _fades:
		_fade(f, tl)
	for i in _cranes.size():
		_crane_pose(i, tl)
	_machines_frame(tl)
	_life_frame(tl if life_t < 0.0 else life_t)


## How far a faded thing is in (0..1) at `tl`.
func _shown(t_in: float, t_out: float, tl: float) -> float:
	return smoothstep(t_in, t_in + FADE, tl) * (1.0 - smoothstep(t_out, t_out + FADE, tl))


## One faded group: opaque when fully in, alpha-blended (after the post pass, like the reel's
## smoke) while fading, hidden when out.
func _fade(f: Array, tl: float) -> void:
	var a := _shown(float(f[2]), float(f[3]), tl)
	var node: Node3D = f[0]
	node.visible = a > 0.002
	for m: StandardMaterial3D in f[1]:
		var solid := a >= 0.998
		m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED if solid else BaseMaterial3D.TRANSPARENCY_ALPHA
		m.render_priority = 0 if solid else 1
		m.albedo_color.a = a


## A group's own copies of the shared colours, so each fades on its own.
func _group_mats(colours: Array) -> Array:
	var out := []
	for c: Color in colours:
		out.append(_mat(c))
	return out


## One crane at reel time `tl`: the jib slews while the walls go up and swings home before it goes.
func _crane_pose(i: int, tl: float) -> void:
	var c: Array = CRANES[i]
	var t_in := CRANE_IN + STAGGER * i
	var t_out := CRANE_OUT + STAGGER * i
	var work := smoothstep(t_in + FADE, t_in + FADE + 0.6, tl) * (1.0 - smoothstep(t_out - 0.8, t_out, tl))
	_jibs[i].rotation.y = deg_to_rad(float(c[3]) + 55.0 * work * sin((tl - t_in) * 0.9 + i * 1.7))


## The machinery: excavators (the upper body slews, the arm dips), concrete mixers (the drum
## turns), a concrete pump and two tipper trucks driving up and down inside the fence.
func _build_machines() -> void:
	for mi_ in MACHINES.size():
		var spec: Array = MACHINES[mi_]
		var kind: String = spec[0]
		var mats := _group_mats([CRANE_YELLOW, CRANE_DARK, Color("#e9e6df"), Color("#7d8086"), Color("#e07a2a")])
		var yellow: StandardMaterial3D = mats[0]
		var dark: StandardMaterial3D = mats[1]
		var white: StandardMaterial3D = mats[2]
		var grey: StandardMaterial3D = mats[3]
		var orange: StandardMaterial3D = mats[4]
		var root := Node3D.new()
		root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		root.scale = Vector3.ONE * MACHINE_SCALE
		add_child(root)
		var part: Node3D = null
		match kind:
			"excavator":
				_box(root, Vector3(3.0, 0.9, 4.4), Vector3(0, 0.45, 0), dark)  # tracks
				part = Node3D.new()
				part.position = Vector3(0, 0.9, 0)
				root.add_child(part)
				_box(part, Vector3(2.8, 1.3, 3.2), Vector3(0, 0.75, 0.5), yellow)  # body
				_box(part, Vector3(1.2, 1.5, 1.4), Vector3(-0.7, 2.1, -0.4), yellow)  # cab
				var arm := Node3D.new()
				arm.name = "Arm"
				arm.position = Vector3(0.5, 1.4, -1.0)
				part.add_child(arm)
				_box(arm, Vector3(0.6, 0.6, 5.0), Vector3(0, 1.2, -2.3), yellow)  # boom
				_box(arm, Vector3(0.5, 3.0, 0.5), Vector3(0, 0.4, -4.8), yellow)  # stick
				_box(arm, Vector3(1.1, 0.8, 0.9), Vector3(0, -1.2, -4.9), dark)  # bucket
				arm.rotation.x = deg_to_rad(18.0)
			"mixer", "truck", "pump":
				_box(root, Vector3(2.4, 0.6, 7.5), Vector3(0, 0.6, 0), dark)  # chassis
				_box(root, Vector3(2.4, 2.4, 1.9), Vector3(0, 1.9, -2.8), white)  # cab
				if kind == "mixer":
					part = Node3D.new()
					part.position = Vector3(0, 2.4, 1.0)
					part.rotation.x = deg_to_rad(-12.0)
					root.add_child(part)
					var drum := MeshInstance3D.new()
					var cm := CylinderMesh.new()
					cm.top_radius = 0.7
					cm.bottom_radius = 1.25
					cm.height = 4.6
					cm.radial_segments = 10
					drum.mesh = cm
					drum.rotation.x = deg_to_rad(90.0)
					drum.material_override = orange
					part.add_child(drum)
				elif kind == "truck":
					_box(root, Vector3(2.5, 1.5, 4.8), Vector3(0, 1.75, 1.2), grey)  # tipper body
				else:
					part = Node3D.new()
					part.position = Vector3(0, 2.0, 1.5)
					root.add_child(part)
					_box(part, Vector3(0.5, 0.5, 14.0), Vector3(0, 0.0, -7.0), orange)  # the pump's boom
					part.rotation.x = deg_to_rad(35.0)
		var p := _w(spec[1], spec[2])
		root.position = Vector3(p.x, _ground(p), p.y)
		root.rotation.y = deg_to_rad(float(spec[3]))
		_machines.append([root, spec, part])
		var t_in := MACHINE_IN + STAGGER * mi_ * 0.5
		_fades.append([root, mats, t_in, MACHINE_OUT + STAGGER * mi_ * 0.5])


## The machines at work, a pure function of `tl`.
func _machines_frame(tl: float) -> void:
	for i in _machines.size():
		var e: Array = _machines[i]
		var root: Node3D = e[0]
		var spec: Array = e[1]
		var part: Node3D = e[2]
		match String(spec[0]):
			"excavator":
				part.rotation.y = 1.1 * sin(tl * 1.3 + i)
				var arm := part.get_node("Arm") as Node3D
				arm.rotation.x = deg_to_rad(18.0 + 14.0 * sin(tl * 2.1 + i * 0.7))
			"mixer":
				part.rotation.z = tl * 3.0
			"pump":
				part.rotation.y = 0.5 * sin(tl * 0.6 + i)
			"truck":
				# Up and down its line inside the fence, turning at each end.
				var a := _w(spec[1], spec[2])
				var b := _w(spec[1], spec[4])
				var ln := a.distance_to(b)
				var d := fposmod((tl + i * 2.0) * 9.0, 2.0 * ln)
				var back := d > ln
				var p := a.lerp(b, (2.0 * ln - d) / ln if back else d / ln)
				var dir := (a - b) if back else (b - a)
				root.position = Vector3(p.x, _ground(p), p.y)
				root.rotation.y = atan2(-dir.x, -dir.y)


## The walkers' MultiMesh (the pedestrians' mesh and material, so the legs swing) and the bikes.
func _build_life() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1930
	_walk_mm = MultiMesh.new()
	_walk_mm.transform_format = MultiMesh.TRANSFORM_3D
	_walk_mm.use_custom_data = true
	_walk_mm.mesh = Models.person_mesh()
	_walk_mm.instance_count = WALKERS
	var a := _w(WALK_AREA[0], WALK_AREA[1])
	_walk_mm.custom_aabb = AABB(Vector3(a.x - 300.0, -50.0, a.y - 300.0), Vector3(600.0, 200.0, 600.0))
	for i in WALKERS:
		var u0 := rng.randf_range(WALK_AREA[0], WALK_AREA[2])
		var v0 := rng.randf_range(WALK_AREA[1], WALK_AREA[3])
		var ang := rng.randf() * TAU
		var ln := rng.randf_range(25.0, 60.0)
		var u1 := clampf(u0 + cos(ang) * ln, WALK_AREA[0], WALK_AREA[2])
		var v1 := clampf(v0 + sin(ang) * ln, WALK_AREA[1], WALK_AREA[3])
		_walks.append([_w(u0, v0), _w(u1, v1), rng.randf() * 40.0])
		var shirt := Color(SHIRTS[rng.randi() % SHIRTS.size()])
		_walk_mm.set_instance_custom_data(i, Color(shirt.r, shirt.g, shirt.b, rng.randf_range(0.0, 1.0)))
	var mat := Models.material().duplicate() as ShaderMaterial
	mat.set_shader_parameter("walk", 0.16)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _walk_mm
	mmi.material_override = mat
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	for r: Array in RIDES:
		var shirt := Color(SHIRTS[rng.randi() % SHIRTS.size()])
		var meshes: Array[ArrayMesh] = Models.player_bike_meshes(Models.fin(shirt, Models.HERO, 1.0),
				Models.fin(Color("#f2efe6"), Models.HERO, 0.3))
		var bike := MeshInstance3D.new()
		bike.mesh = meshes[0]
		bike.material_override = Models.material()
		bike.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(bike)
		_bikes.append(bike)


## Walkers pace their line there and back (a pure function of `tl`); bikes ride theirs and wrap.
func _life_frame(tl: float) -> void:
	for i in _walks.size():
		var w: Array = _walks[i]
		var p0: Vector2 = w[0]
		var p1: Vector2 = w[1]
		var ln := maxf(p0.distance_to(p1), 1.0)
		var d := fposmod((tl + float(w[2])) * WALK_SPEED, 2.0 * ln)
		var back := d > ln
		var k := (2.0 * ln - d) / ln if back else d / ln
		var p := p0.lerp(p1, k)
		var dir := (p0 - p1) if back else (p1 - p0)
		var yaw := atan2(-dir.x, -dir.y)
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * PEOPLE_SCALE)
		_walk_mm.set_instance_transform(i, Transform3D(basis, Vector3(p.x, _ground(p), p.y)))
	for i in _bikes.size():
		var r: Array = RIDES[i]
		var p0 := _w(r[0][0], r[0][1])
		var p1 := _w(r[1][0], r[1][1])
		var ln := p0.distance_to(p1)
		var d := fposmod((tl + float(r[3])) * float(r[2]), ln + 40.0) - 20.0  # off the ends between rides
		var p := p0.lerp(p1, clampf(d / ln, 0.0, 1.0))
		_bikes[i].visible = d > 0.0 and d < ln
		var dir := p1 - p0
		_bikes[i].transform = Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.y)), Vector3(p.x, _ground(p), p.y))


func _ground_of(gi: int) -> float:
	for b: Array in _boxes:
		if int(b[5]) == gi:
			return float(b[4])
	return 0.0


# --- the clip -----------------------------------------------------------------------------------

## Gives every mesh that reaches the site the reel's clip copy of its materials (sectors stream in,
## so this runs again every half second); small things with other materials rise with their group.
func _scan(root: Node) -> void:
	if _boxes.is_empty():
		return
	var zone := AABB()
	var first := true
	for b: Array in _boxes:
		var c: Vector2 = b[0]
		var r := maxf(float(b[2]), float(b[3]))
		var box := AABB(Vector3(c.x - r, -100.0, c.y - r), Vector3(2.0 * r, 400.0, 2.0 * r))
		zone = box if first else zone.merge(box)
		first = false
	_scan_node(root, zone)


func _scan_node(n: Node, zone: AABB) -> void:
	if n == self:
		return
	if n is MeshInstance3D and not n.has_meta("reel_clip"):
		var mi := n as MeshInstance3D
		n.set_meta("reel_clip", true)
		if mi.mesh != null:
			var box := mi.global_transform * mi.get_aabb()
			if box.intersects(zone):
				_clip_mesh(mi, box)
	elif n is MultiMeshInstance3D and not n.has_meta("reel_clip"):
		n.set_meta("reel_clip", true)
		var mmi := n as MultiMeshInstance3D
		if mmi.multimesh != null and (mmi.global_transform * mmi.multimesh.get_aabb()).intersects(zone):
			_clear_instances(mmi)
	for c in n.get_children():
		_scan_node(c, zone)


func _clip_mesh(mi: MeshInstance3D, box: AABB) -> void:
	var other := false
	if mi.material_override != null:
		var vo := _clip_material(mi.material_override)
		if vo != null:
			mi.material_override = vo
			return
		other = true
	for i in mi.mesh.get_surface_count():
		var mat := mi.get_active_material(i)
		var v := _clip_material(mat)
		if v != null:
			mi.set_surface_override_material(i, v)
		else:
			other = true
	if other and box.size.x < 60.0 and box.size.z < 60.0:
		var c := Vector2(box.get_center().x, box.get_center().z)
		var gi := _group_at(c)
		if gi >= 0:
			_small.append([mi, box.position.y, gi])


## Today's trees, benches and the like standing where the rebuilt walls go (F 2026-12-05: a park
## tree poked up between the palace wings): their instances shrink to nothing for the 2030 take.
func _clear_instances(mmi: MultiMeshInstance3D) -> void:
	var mm := mmi.multimesh
	var zero := Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO)
	for i in mm.instance_count:
		var o := mmi.global_transform * mm.get_instance_transform(i).origin
		var p := Vector2(o.x, o.z)
		if _group_at(p) >= 0 or _kept(p, 8.0):  # the Tomb keeps its arches (MeshInstances), not the trees in its gap
			mm.set_instance_transform(i, Transform3D(zero.basis, mm.get_instance_transform(i).origin))


## Inside the Tomb's kept box (KEEP), grown by `grow` m.
func _kept(p: Vector2, grow := 0.0) -> bool:
	var d := p - O
	var u := d.dot(E)
	var v := d.dot(N)
	return u > KEEP[0] - grow and v > KEEP[1] - grow and u < KEEP[2] + grow and v < KEEP[3] + grow


func _group_at(p: Vector2) -> int:
	for b: Array in _boxes:
		var d: Vector2 = p - (b[0] as Vector2)
		var ax: Vector2 = b[1]
		if absf(d.dot(ax)) < float(b[2]) and absf(d.dot(Vector2(-ax.y, ax.x))) < float(b[3]):
			return int(b[5])
	return -1


## A reel copy of `mat` whose fragment discards above the keyed height inside the site boxes and
## greys the walls while they are raw; null for a material the clip can't take (no world_pos).
func _clip_material(mat: Material) -> ShaderMaterial:
	if not mat is ShaderMaterial:
		return null
	if _variants.has(mat):
		return _variants[mat]
	var sm := mat as ShaderMaterial
	var sh := sm.shader
	if sh == null:
		return null
	if not _shaders.has(sh):
		_shaders[sh] = _clip_shader(sh)
	var csh: Shader = _shaders[sh]
	if csh == null:
		_variants[mat] = null
		return null
	var v := ShaderMaterial.new()
	v.shader = csh
	for u: Dictionary in sh.get_shader_uniform_list(true):
		var nm: String = u["name"]
		v.set_shader_parameter(nm, sm.get_shader_parameter(nm))
	# main.gd drives the see-through hole and the occlusion ghost on the shared materials each
	# frame; a copy would keep the values of the frame it was made in (a frozen dithered disc
	# on the palace roof, F's "green blamba"), so the reel copies have both off.
	for nm: String in ["fade_radius", "occlusion_radius"]:
		v.set_shader_parameter(nm, 0.0)
	v.render_priority = sm.render_priority
	v.next_pass = sm.next_pass
	_variants[mat] = v
	_clipped.append(v)
	return v


func _clip_shader(sh: Shader) -> Shader:
	var code := sh.code
	if not code.contains("varying vec3 world_pos;") or not code.contains("void fragment() {"):
		return null
	var head := """
uniform vec4 reel_a[24];
uniform vec4 reel_b[24];
uniform int reel_n = 0;
uniform vec4 reel_keep = vec4(0.0);
uniform vec4 reel_keep_ax = vec4(1.0, 0.0, 0.0, 0.0);
"""
	var check := """void fragment() {
	float reel_raw = 0.0;
	{
		vec2 kd = world_pos.xz - reel_keep.xy;
		bool kept = abs(dot(kd, reel_keep_ax.xy)) < reel_keep.z && abs(dot(kd, vec2(-reel_keep_ax.y, reel_keep_ax.x))) < reel_keep.w && world_pos.y < reel_keep_ax.z;
		for (int i = 0; i < reel_n; i++) {
			vec2 d = world_pos.xz - reel_a[i].xy;
			vec2 ax = reel_a[i].zw;
			if (abs(dot(d, ax)) < reel_b[i].x && abs(dot(d, vec2(-ax.y, ax.x))) < reel_b[i].y) {
				if (!kept && world_pos.y > reel_b[i].z) {
					discard;
				}
				reel_raw = kept ? 0.0 : reel_b[i].w;
			}
		}
	}
"""
	var at := code.find("varying vec3 world_pos;")
	code = code.substr(0, at) + head + code.substr(at)
	code = code.replace("void fragment() {\n", check)
	# The walls' base colour goes concrete grey while raw (building.gdshader's first line).
	code = code.replace("vec3 col = srgb_to_linear(COLOR.rgb);",
			"vec3 col = mix(srgb_to_linear(COLOR.rgb), vec3(0.36, 0.36, 0.34), reel_raw);")
	var out := Shader.new()
	out.code = code
	return out


func _update_clip(tl: float) -> void:
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	for x: Array in _boxes:
		if a.size() >= 24:
			break
		var c: Vector2 = x[0]
		var ax: Vector2 = x[1]
		var gi := int(x[5])
		a.append(Vector4(c.x, c.y, ax.x, ax.y))
		b.append(Vector4(float(x[2]), float(x[3]), float(x[4]) + _top(gi, tl), _raw(gi, tl)))
	var kc := _w((KEEP[0] + KEEP[2]) * 0.5, (KEEP[1] + KEEP[3]) * 0.5)
	var keep := Vector4(kc.x, kc.y, (KEEP[2] - KEEP[0]) * 0.5, (KEEP[3] - KEEP[1]) * 0.5)
	var keep_ax := Vector4(E.x, E.y, _ground(O) + float(KEEP[4]), 0.0)
	while a.size() < 24:
		a.append(Vector4.ZERO)
		b.append(Vector4.ZERO)
	for m in _clipped:
		m.set_shader_parameter("reel_a", a)
		m.set_shader_parameter("reel_b", b)
		m.set_shader_parameter("reel_n", mini(_boxes.size(), 24))
		m.set_shader_parameter("reel_keep", keep)
		m.set_shader_parameter("reel_keep_ax", keep_ax)


# --- the site --------------------------------------------------------------------------------

func _mat(c: Color, alpha := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Walls along a ring (outward by `out` m), from y 0 to 1: scaled per frame.
func _ring_walls(st: SurfaceTool, ring: PackedVector2Array, out: float, y0: float) -> void:
	var r := ring
	var grown := Geometry2D.offset_polygon(ring, out, Geometry2D.JOIN_MITER)
	if not grown.is_empty():
		r = grown[0]
	for i in r.size():
		var a := r[i]
		var b := r[(i + 1) % r.size()]
		var run := a.distance_to(b)
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(Vector3(a.x, y0, a.y))
		st.set_uv(Vector2(run, 0.0)); st.add_vertex(Vector3(b.x, y0, b.y))
		st.set_uv(Vector2(run, 1.0)); st.add_vertex(Vector3(b.x, y0 + 1.0, b.y))
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(Vector3(a.x, y0, a.y))
		st.set_uv(Vector2(run, 1.0)); st.add_vertex(Vector3(b.x, y0 + 1.0, b.y))
		st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(Vector3(a.x, y0 + 1.0, a.y))


## Scaffold: grey tubes over a green net, in world-scaled texture (triplanar, so the height scale
## never stretches it).
func _scaffold_material() -> StandardMaterial3D:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.27, 0.42, 0.32, 0.78))
	for i in 32:
		for k in 2:
			img.set_pixel(i, k, Color(0.72, 0.72, 0.7, 1.0))
			img.set_pixel(k, i, Color(0.72, 0.72, 0.7, 1.0))
	var m := _mat(Color.WHITE, true)
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.5, 0.5, 0.5)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return m


func _build_scaffold() -> void:
	var mat := _scaffold_material()
	for gi in GROUPS.size():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var g := 0.0
		for b: Array in _boxes:
			if int(b[5]) == gi:
				_ring_walls(st, b[6], 1.4, 0.0)
				g = float(b[4])
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-4000, -50, -4000), Vector3(8000, 200, 8000))
		var holder := Node3D.new()
		holder.position.y = g
		holder.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		holder.add_child(mi)
		add_child(holder)
		_scaffold.append(holder)


## The foundation slab over each footprint (the dig filled), 0.35 m proud of the ground.
func _build_slab() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: Array in _boxes:
		var ring: PackedVector2Array = b[6]
		var y := float(b[4]) + 0.35
		var tris := Geometry2D.triangulate_polygon(ring)
		for i in tris:
			st.add_vertex(Vector3(ring[i].x, y, ring[i].y))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := _mat(CONCRETE)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)
	_slab = mi


func _build_fence() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f: Array = FENCE_BOX
	var ring := PackedVector2Array([_w(f[0], f[1]), _w(f[2], f[1]), _w(f[2], f[3]), _w(f[0], f[3])])
	for i in 4:
		var a := ring[i]
		var b := ring[(i + 1) % 4]
		var n := int(a.distance_to(b) / 3.0)
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			var gp := _ground(p)
			var gq := _ground(q)
			st.add_vertex(Vector3(p.x, gp, p.y)); st.add_vertex(Vector3(q.x, gq, q.y)); st.add_vertex(Vector3(q.x, gq + FENCE_H, q.y))
			st.add_vertex(Vector3(p.x, gp, p.y)); st.add_vertex(Vector3(q.x, gq + FENCE_H, q.y)); st.add_vertex(Vector3(p.x, gp + FENCE_H, p.y))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := _mat(FENCE)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)
	_fence = mi
	_fades.append([mi, [m], FENCE_IN, FENCE_OUT])


func _box(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = at
	mi.material_override = mat
	parent.add_child(mi)


## A tower crane: lattice mast (a slim box), cab, jib, counter-jib with its weight, hook line, in
## its own copies of the colours (it fades on its own); the jib turns.
func _build_cranes() -> void:
	for ci in CRANES.size():
		var c: Array = CRANES[ci]
		var mats := _group_mats([CRANE_YELLOW, CRANE_DARK])
		var yellow: StandardMaterial3D = mats[0]
		var dark: StandardMaterial3D = mats[1]
		var p := _w(c[0], c[1])
		var h := float(c[2])
		var foot := Node3D.new()
		foot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		foot.position = Vector3(p.x, _ground(p), p.y)
		add_child(foot)
		_box(foot, Vector3(4.0, 1.2, 4.0), Vector3(0, 0.6, 0), dark)
		_box(foot, Vector3(1.7, h, 1.7), Vector3(0, h * 0.5, 0), yellow)  # mast
		var jib := Node3D.new()
		jib.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		jib.position = Vector3(0, h, 0)
		foot.add_child(jib)
		_box(jib, Vector3(2.4, 2.4, 2.4), Vector3(0, 1.2, 0), dark)  # cab and slewing ring
		_box(jib, Vector3(0.9, 6.0, 0.9), Vector3(0, 5.6, 0), yellow)  # apex
		var boom := jib
		_box(boom, Vector3(1.3, 1.5, 46.0), Vector3(0, 2.6, -23.0), yellow)  # jib
		_box(boom, Vector3(1.6, 1.2, 15.0), Vector3(0, 2.4, 7.5), yellow)  # counter-jib
		_box(boom, Vector3(2.6, 2.4, 4.0), Vector3(0, 1.8, 13.0), dark)  # counterweight
		_box(boom, Vector3(0.12, 22.0, 0.12), Vector3(0, -9.0, -30.0), dark)  # hook line
		_box(boom, Vector3(1.0, 1.0, 1.0), Vector3(0, -20.0, -30.0), dark)  # hook block
		_cranes.append(foot)
		_jibs.append(jib)
		_fades.append([foot, mats, CRANE_IN + STAGGER * ci, CRANE_OUT + STAGGER * ci])
