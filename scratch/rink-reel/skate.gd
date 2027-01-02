extends SceneTree
## Films the winged boar family from many cameras in one run, for the "Warsaw locals" series. No game file is changed.
##   AW_SHOTS=shots.json AW_OUT=folder [AW_STILL=0.5] [AW_ONLY=a,b] [AW_AT=60] [AW_WARM=45] godot --path game -s fly.gd -- game flags
## A shot: name, secs, fov, "way": [[x, up, z], ...] the lead boar's way in metres over the ground at "floor" [x, z] (its first
## point if left out), flown at one speed; "cam": "ride" (pos, pos2, look = [ahead, right, up] of the boar) or "stand" (pos,
## pos2, look, look2 = [x, up, z]; "look": "boar" follows it, "look_off" [x, up, z] more). Moves never ease: they run through the cut.
## "from" and "n": the first picture and how many of them (all). "size" (2.0), "kids": [[back, right, up, size, seconds behind], ...], "bank" degrees, "slide": seconds in, where it lands on the ice.
const Boar := preload("res://scripts/boar_models.gd")
const Old := preload("res://scripts/boar.gd")
const Sleigh := preload("res://scripts/santa_sleigh.gd")
const HZ := 2.2  # calm: F found the first test wings too hard
var main: Node
var shots: Array = []
var i := 0
var k := 0
var wait := 0
var family: Array = []
var cam: Camera3D
var ready := false
var away := {}  # the skaters left out of the shot
var balloon: MeshInstance3D  # the art centre's pink boar (still_reel.gd): "balloon": [x, up, z, yaw in degrees, size]
var bus: Node3D  # the sightseeing bus: "bus": {"way": [[x, z], ...], "v": m/s, "s0": metres on at the start}; "sit": seconds in, where the family lands on its roof
var roof := 3.0
class Late extends Node:
	var boss: SceneTree
	func _process(_dt: float) -> void: boss.call("late")

## Between the game's own frame and the city's: people gather round the shot, not round the car far away.
class Early extends Node:
	var boss: SceneTree
	func _process(_dt: float) -> void:
		var tr: Object = boss.get("main").get("traffic")
		if tr != null and boss.get("crowd") != Vector3.ZERO: tr.set("player_pos", boss.get("crowd"))
## Just before the walkers: a smaller field, so the sixty of them fill the street in the picture.
class Mid extends Node:
	var boss: SceneTree
	func _process(_dt: float) -> void:
		var tr: Object = boss.get("main").get("traffic")
		var c: Vector3 = boss.get("crowd")
		if tr == null or c == Vector3.ZERO: return
		tr.set("view_centre", Vector2(c.x, c.z))
		tr.set("view_half", Vector2(14.0, 40.0))
		tr.set("view_ahead", Vector2(-0.3, -0.954))
		tr.set("view_right", Vector2(0.954, -0.3))
var mid: Mid
var crowd := Vector3.ZERO

## Ice skates: a white boot round each hoof with a blade under it, in the boar's own mesh so they step with its legs.
## AW_SKATES=1 puts them on in every shot, "skates": 1 in one.
const BLADE := 0.085
var skates: ArrayMesh
func _skates() -> ArrayMesh:
	if skates != null: return skates
	var b: Object = Boar.Builder.new()
	Boar._boar(b)
	var down := Basis(Vector3.RIGHT, PI * 0.5)
	for limb in 4:
		b.bone = Boar.LEG + limb
		b.kind = Boar.ALL
		var side := 1.0 if limb < 2 else -1.0
		var at := Vector3(0.19 * side, 0.0, 0.17) if limb % 2 == 1 else Vector3(0.165 * side, 0.0, -0.26)
		b.loft([[0.0, -0.115, 0.115, 0.122, 0.05], [0.13, -0.11, 0.115, 0.116, 0.05], [0.17, -0.115, 0.15, 0.124, 0.05], [0.225, -0.115, 0.16, 0.124, 0.05]],
				[Color("#fbfaf6"), Color("#fbfaf6"), Color("#fbfaf6")], Color.TRANSPARENT, false, at + Vector3(0, 0.225, 0), down)
		b.box(at + Vector3(0, 0.225, 0), Vector3(0.262, 0.035, 0.25), Color("#d8402f"))
		for y: float in [0.1, 0.15]: b.box(at + Vector3(0, y, 0.125), Vector3(0.12, 0.018, 0.05), Color("#d8402f"))
		for z: float in [-0.07, 0.1]: b.box(at + Vector3(0, -0.02, z), Vector3(0.03, 0.05, 0.04), Color("#8f9aa8"))
		b.box(at + Vector3(0, -0.06, 0.03), Vector3(0.022, 0.05, 0.36), Color("#c9d6e4"))
	skates = b.done()
	return skates

func _initialize() -> void:
	RenderingServer.render_loop_enabled = false
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	var only := OS.get_environment("AW_ONLY").split(",", false)
	for s: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("AW_SHOTS"))):
		if only.is_empty() or s["name"] in only: shots.append(s)
	var l := Late.new()
	l.boss = self
	var e := Early.new()
	e.boss = self
	main.add_child(e)
	main.move_child(e, 0)
	l.process_priority = 1000000
	l.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(l)

## One winged boar: the game's own boar in a gallop, with the first reel's feathered wings.
func _one(young: bool) -> Dictionary:
	var n := Node3D.new()
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = Boar.mesh()
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D())
	var body := MultiMeshInstance3D.new()
	body.multimesh = mm
	var own := ShaderMaterial.new()
	own.shader = Shader.new()
	own.shader.code = Boar.material().shader.code.replace("* 1.4 * lights_on;", "* 1.0 * lights_on + tint * 0.16;")
	body.material_override = own
	body.custom_aabb = AABB(Vector3.ONE * -4.0, Vector3.ONE * 8.0)
	n.add_child(body)
	var back := Node3D.new()  # boar.gd looks along +z, the new boar along -z
	back.rotation.y = PI
	back.scale = Vector3.ONE * (0.62 if young else 1.0)
	n.add_child(back)
	var wings: Array = []
	var outer: Array = []
	for s: float in [-1.0, 1.0]:
		var w := Node3D.new()
		w.position = Vector3(0.27 * s, 0.92 if not young else 0.8, 0.12)
		back.add_child(w)
		outer.append(Old._feather_wing(w, s))
		wings.append(w)
	for m: MeshInstance3D in back.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Sleigh._material()
	(main.get("world") if main.get("world") != null else main).add_child(n)
	return {"n": n, "mm": mm, "wings": wings, "outer": outer, "young": young}

func _pose(b: Dictionary, t: float, own: float, fold: float, walk := false, still := false) -> void:
	var hz := HZ * (1.45 if b["young"] else 1.0)
	var beat := TAU * (hz * t + own)
	var ph := fposmod(t * hz * 0.75 + own, 1.0)
	(b["mm"] as MultiMesh).set_instance_custom_data(0, Boar.custom(Boar.PIGLET if b["young"] else Boar.SOW, ph if walk or fold < 1.0 else own, 1.0 if walk else (2.6 if fold < 1.0 and not (still and fold > 0.0) else 0.0), 0.0, true, 0.75))
	for q in 2:
		var s := -1.0 if q == 0 else 1.0
		(b["wings"][q] as Node3D).scale = Vector3.ONE * lerpf(1.0, 0.48, fold)  # small on the ice: folded at full size they read as planks
		(b["wings"][q] as Node3D).rotation = Vector3(0.0, 0.0, s * lerpf(0.16 + 0.5 * sin(beat), -0.85 + 0.06 * sin(beat * 0.5), fold))
		(b["outer"][q] as Node3D).rotation = Vector3(0.0, 0.0, s * lerpf(0.02 + 0.36 * sin(beat - 0.9), -0.35, fold))

## A boar with a way of its own: "solos": [{"j": which, "size", "abs": 1, "keys": [[seconds, x, up, z, yaw, pitch, roll, fold], ...]}, ...].
## Without "abs" the place is metres [ahead, right, up] of the lead's and the yaw counts from its heading. fold 1: wings in, legs still.
func _keys(a: Array, t: float) -> Array:
	var j := 0
	while j < a.size() - 2 and t > float(a[j + 1][0]): j += 1
	if a.size() == 1: return a[0].slice(1)
	var p: Array = a[maxi(j - 1, 0)]
	var b: Array = a[j]
	var c: Array = a[j + 1]
	var d: Array = a[mini(j + 2, a.size() - 1)]
	var L := float(c[0]) - float(b[0])
	var u := clampf((t - float(b[0])) / L, 0.0, 1.0)
	var out: Array = []
	for q in range(1, 8):
		var m0 := (float(c[q]) - float(p[q])) / maxf(float(c[0]) - float(p[0]), 0.01) * L
		var m1 := (float(d[q]) - float(b[q])) / maxf(float(d[0]) - float(b[0]), 0.01) * L
		var u2 := u * u
		var u3 := u2 * u
		out.append((2 * u3 - 3 * u2 + 1) * float(b[q]) + (u3 - 2 * u2 + u) * m0 + (3 * u2 - 2 * u3) * float(c[q]) + (u3 - u2) * m1)
	return out

func _g(x: float, z: float) -> float:
	return float(main.get("map").call("ground_height", x, z))

func _way(s: Dictionary, u: float) -> Array:
	if s.has("slide"):  # down on the ice the way runs out by itself
		var past := u * float(s["secs"]) - float(s["slide"])
		if past > 0.0: u = (float(s["slide"]) + (1.0 - exp(-past * 1.5)) / 1.5) / float(s["secs"])
	var w: Array = s["way"]
	var f: Array = s.get("floor", [w[0][0], w[0][2]])
	var y := _g(f[0], f[1])
	var c := Curve3D.new()
	for j in w.size():
		var a := Vector3(w[maxi(j - 1, 0)][0], w[maxi(j - 1, 0)][1], w[maxi(j - 1, 0)][2])
		var b := Vector3(w[mini(j + 1, w.size() - 1)][0], w[mini(j + 1, w.size() - 1)][1], w[mini(j + 1, w.size() - 1)][2])
		var tan := (b - a) / 6.0
		c.add_point(Vector3(w[j][0], w[j][1], w[j][2]), -tan, tan)
	var L := c.get_baked_length()
	var p := c.sample_baked(clampf(u, 0.0, 1.0) * L, true)
	var q := c.sample_baked(clampf(u + 0.02, 0.0, 1.0) * L, true) - c.sample_baked(clampf(u - 0.02, 0.0, 1.0) * L, true)
	var d := q.normalized()
	if u < 0.0: p += d * u * L
	if u > 1.0: p += d * (u - 1.0) * L
	return [p + Vector3.UP * y, d]

const RINK := Vector2(-806.5, -1745.5)  # city_life.gd RINK_C

func _ice() -> float:
	var y := float((main.get("life") as Object).get("_rink_y"))
	return _g(s_floor.x, s_floor.y) + 0.17 if is_nan(y) or is_inf(y) else y
var s_floor := Vector2(-806.0, -1745.0)

var herd: Array = []  # "herd": [{"r", "a0", "v", "size", "young", "spin": rad a second}, ...] more boars on the ice

func _skate_herd(s: Dictionary, t: float) -> void:
	var list: Array = s.get("herd", [])
	while herd.size() < list.size(): herd.append(_one(bool(list[herd.size()].get("young", false))))
	for j in herd.size():
		var b: Dictionary = herd[j]
		(b["n"] as Node3D).visible = j < list.size()
		if j >= list.size(): continue
		var q: Dictionary = list[j]
		var v := float(q["v"])
		var w := _ring(q["r"], q["a0"], v, t)
		var d := Vector3(w[1].x, 0.0, w[1].y)
		var z := float(q["size"])
		var turn := Basis.looking_at(d, Vector3.UP) * Basis(Vector3.BACK, 0.11 * sin(t * 5.2 + j * 1.7))
		var up := 0.0
		if q.has("spin"):
			turn = Basis(Vector3.UP, t * float(q["spin"]))
			up = maxf(0.0, sin(t * 2.6)) * 1.6
		(b["mm"] as MultiMesh).mesh = _skates()
		(b["n"] as Node3D).global_transform = Transform3D(turn.scaled(Vector3.ONE * z), Vector3(w[0].x, _ice() + up + BLADE * z * (0.62 if b["young"] else 1.0), w[0].y))
		_pose(b, t * 0.8, j * 0.37, 1.0, true)

## Round the ring as the people go: [radius, start angle (deg), m/s] -> [map point, direction].
func _ring(r: float, a0: float, v: float, t: float) -> Array:
	var a := deg_to_rad(a0) + t * v / r
	return [RINK + Vector2(cos(a), sin(a)) * r, Vector2(-sin(a), cos(a)) * (1.0 if v >= 0.0 else -1.0)]  # v < 0: against the flow

## "ring": one [radius, angle, m/s, size] a boar (null: it keeps its solo). Skating: legs going, wings in, leaning to the stroke.
func _skate_round(s: Dictionary, t: float) -> void:
	var list: Array = s.get("ring", [])
	for j in list.size():
		if list[j] == null: continue
		var q: Array = list[j]
		var b: Dictionary = family[j]
		var w := _ring(q[0], q[1], q[2], t)
		var d := Vector3(w[1].x, 0.0, w[1].y)
		var z := float(q[3])
		var turn := Basis.looking_at(d, Vector3.UP) * Basis(Vector3.BACK, 0.11 * sin(t * 5.2 + j * 1.7))
		var at := Vector3(w[0].x, _ice() + BLADE * z * (0.62 if b["young"] else 1.0), w[0].y)
		(b["n"] as Node3D).visible = true
		(b["mm"] as MultiMesh).mesh = _skates()
		(b["n"] as Node3D).global_transform = Transform3D(turn.scaled(Vector3.ONE * z), at)
		_pose(b, t * 0.8, j * 0.31, 1.0, true)

## "spin": {"j", "at": [x, z], "size", "jump": [from, to], "turns", "yaw": degrees it ends facing}: a pirouette on one spot.
func _pirouette(s: Dictionary, t: float) -> void:
	if not s.has("spin"): return
	var q: Dictionary = s["spin"]
	var b: Dictionary = family[int(q["j"])]
	var z := float(q["size"])
	var a: float = q["jump"][0]
	var c: float = q["jump"][1]
	var u := clampf((t - a) / (c - a), 0.0, 1.0)
	var e := u * u * (3.0 - 2.0 * u)
	var yaw := deg_to_rad(float(q["yaw"])) + TAU * float(q["turns"]) * (e - 1.0) + (1.0 - u) * minf(t - a, 0.0) * 5.0
	var at := Vector3(q["at"][0], _ice() + BLADE * z * 0.62 + 4.0 * u * (1.0 - u) * float(q.get("high", 1.4)), q["at"][1])
	var tip := -0.3 * maxf(0.0, sin(PI * clampf((t - c - 0.05) / 0.5, 0.0, 1.0)))  # the bow
	(b["mm"] as MultiMesh).mesh = _skates()
	(b["n"] as Node3D).global_transform = Transform3D((Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tip)).scaled(Vector3.ONE * z), at)
	_pose(b, t, 0.4, 1.0, u > 0.0 and u < 1.0, true)

## The people on the ice after the game placed them: they make way for a boar and the lens, and
## "pins": [[x, z, looks to x, looks to z], ...] stand as a group until "hit" (s) sends them over.
## "tow": [radius, angle, m/s] one skater who leads the piglets round.
func _people(s: Dictionary, t: float, eye: Vector3) -> void:
	var l: Object = main.get("life")
	var mm: MultiMesh = l.get("_scoot_mm")
	var pins: Array = s.get("pins", [])
	var ice := _ice()
	# where the game's skaters are this frame, from its own sum: the MultiMesh itself is mid-glide between two steps
	var figs: Array = l.call("rink_figures", 100.0 + t, 11.0, 0.0, Callable(l, "_ground"))
	var n := mini(mm.visible_instance_count, figs.size())
	var used := pins.size()
	for i in pins.size():
		var q: Array = pins[i]
		var p := Vector2(q[0], q[1])
		var look := Vector2(q[2], q[3]).normalized()
		var yaw := atan2(-look.x, -look.y) + 0.08 * sin(t * 3.0 + i * 2.0)
		var up := 0.0
		var tumble := Basis()
		var dt := t - float(s.get("hit", 1e9)) - float(q[4] if q.size() > 4 else 0.0)
		if dt > 0.0:  # up in the air, head over heels, then flat on the ice
			var d := Vector2(s["push"][0], s["push"][1]).normalized()
			var out := (p - Vector2(s["hit_at"][0], s["hit_at"][1])).normalized()
			var v := d * 3.2 + out * 2.0 + Vector2(0.0, (i - 2.5) * 1.1)
			if s.has("burst"):  # seen from above: half to one side of the boar's path, half to the other, so the gap reads
				v = (p - RINK).normalized() * (1.0 if i % 2 else -1.0) * (1.6 + 0.25 * i) * float(s["burst"]) + d * 0.9
			var v0 := 5.2 + 0.45 * ((i * 5) % 6)
			var air := v0 / 4.5
			var fly := minf(dt, air)
			p += v * fly * float(s.get("boost", 1.0))
			up = maxf(0.0, v0 * fly - 4.5 * fly * fly) * float(s.get("boost", 1.0))
			var axis := Vector3(v.y, 0.0, -v.x).normalized()
			tumble = Basis(axis, dt * (6.0 + i) if dt < air else PI * 0.5)
			yaw += fly * (5.0 if i % 2 else -4.0)
			if dt >= air: up = 0.22
			var rise := clampf((dt - air - float(s.get("down_for", 1e9)) - 0.15 * (i % 4)) / 0.5, 0.0, 1.0)  # and back on their feet
			if rise > 0.0:
				tumble = Basis(axis, PI * 0.5 * (1.0 - rise))
				up = 0.22 * (1.0 - rise)
		mm.set_instance_transform(i, Transform3D((tumble * Basis(Vector3.UP, yaw)).scaled(Vector3.ONE * float(s.get("pin_size", 1.0))), Vector3(p.x, ice + up, p.y)))
	if s.has("tow"):
		var q: Array = s["tow"]
		var w := _ring(q[0], q[1], q[2], t)
		mm.set_instance_transform(used, Transform3D(Basis(Vector3.UP, atan2(-w[1].x, -w[1].y)).scaled(Vector3.ONE * float(q[3])), Vector3(w[0].x, ice, w[0].y)))
		used += 1
	if s.get("partners", false):  # a person beside each boar, same way, same pace (F, 2 Jan: the boars skate with people)
		var j := 0
		for boar: Dictionary in family + herd:
			var node: Node3D = boar["n"]
			j += 1
			if not node.visible or j == 1 or boar["young"] or used >= n: continue  # not the one going the wrong way, not the little ones
			var b3 := node.global_transform.basis
			var side := b3.x.normalized()
			var fwd := -b3.z.normalized()
			var here := Vector2(node.global_position.x, node.global_position.z)
			var at := here + Vector2(side.x, side.z) * (b3.x.length() * 0.35 + 0.55) * (1.0 if j % 2 else -1.0)
			mm.set_instance_transform(used, Transform3D(Basis(Vector3.UP, atan2(-fwd.x, -fwd.z)), Vector3(at.x, ice, at.y)))
			used += 1
	if s.has("chain"):  # a long chain of skaters, hands on the one in front: [radius, head angle, m/s, how many, m apart]
		var q: Array = s["chain"]
		for c in int(q[3]):
			if used >= n: break
			var r := float(q[0]) + 0.35 * sin(t * 3.0 - c * 0.7)
			var w := _ring(r, float(q[1]) - rad_to_deg(c * float(q[4]) / float(q[0])), q[2], t)
			mm.set_instance_transform(used, Transform3D(Basis(Vector3.UP, atan2(-w[1].x, -w[1].y)).scaled(Vector3.ONE * float(s.get("chain_size", 1.2))), Vector3(w[0].x, ice, w[0].y)))
			used += 1
	var keep: Array = []  # [point, radius] nobody skates into
	for boar: Dictionary in family + herd:
		var node: Node3D = boar["n"]
		if not node.visible or node.global_position.y - ice > 2.2: continue
		keep.append([Vector2(node.global_position.x, node.global_position.z), node.global_transform.basis.x.length() * (0.4 if boar["young"] else 0.65) * float(s.get("room", 1.0)) + 0.35])
	if s.get("hide", false):  # a still camera: who would come by the lens or the scene stays off the ice for the whole shot
		if k == 0:
			away.clear()
			var now := float(l.get("t")) + float(l.get("blvd_t0"))
			for m in range(0, int(s["n"]) + 1, 3):
				var later: Array = l.call("rink_figures", now + m / 30.0, 11.0, 0.0, Callable(l, "_ground"))
				for q in later.size():
					var at: Vector2 = later[q][0]
					if at.distance_to(Vector2(eye.x, eye.z)) < float(s.get("lens", 2.6)): away[q] = true
					for c: Array in s.get("clear", []):
						if at.distance_to(Vector2(c[0], c[1])) < float(c[2]): away[q] = true
	else:
		keep.append([Vector2(eye.x, eye.z), float(s.get("lens", 2.6))])
		for c: Array in s.get("clear", []): keep.append([Vector2(c[0], c[1]), c[2]])
	for i in range(used, n):
		var p: Vector2 = figs[i][0]
		for pass_ in 2:
			for k_: Array in keep:
				var d: Vector2 = p - k_[0]
				var need: float = k_[1]
				if d.length() < need:
					var out := (p - RINK).normalized()
					p += out * (need - d.length()) * (1.0 if out.dot(d) >= 0.0 else -1.0)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, figs[i][1]), Vector3(p.x, ice, p.y)))
		if away.has(i):
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -50, 0)))
		if s.has("empty_south_of") and p.y > float(s["empty_south_of"]):  # nobody between the lens and the star (the edge is out of frame)
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -50, 0)))

## The bus on the ground at time t; it dips a little under each boar that lands.
func _bus_at(s: Dictionary, t: float) -> Transform3D:
	var q: Dictionary = s["bus"]
	var c := Curve2D.new()
	for a: Array in q["way"]: c.add_point(Vector2(a[0], a[1]))
	var d := float(q.get("s0", 0.0)) + float(q["v"]) * t
	var p := c.sample_baked(d)
	var f := c.sample_baked(d - 3.0)
	var b := c.sample_baked(d + 3.0)
	var ahead := (b - f).normalized()
	var y := _g(p.x, p.y)
	var slope := (_g(b.x, b.y) - _g(f.x, f.y)) / 6.0
	var dip := 0.0
	if s.has("sit"):
		for j in 4:
			var past := t - float(s["sit"]) - j * 0.18
			if past > 0.0: dip += (0.10 if j == 0 else 0.04) * exp(-past * 5.0) * sin(past * 17.0)
	return Transform3D(Basis.looking_at(Vector3(ahead.x, slope, ahead.y).normalized(), Vector3.UP), Vector3(p.x, y - dip, p.y))

const SEATS := [[0.0, -3.1], [-0.42, -0.9], [0.4, 0.5], [-0.3, 2.0]]  # on the roof: right, back

var guards: MultiMeshInstance3D

func _abs(a: Array, y: float) -> Vector3: return Vector3(a[0], y + float(a[1]), a[2])

## The palace guard of the Karowa reel (still_reels/karowa.json): six in uniform, two abreast.
## "guards": [x, z, to x, to z, metres a second, size]: where the first pair starts, where it walks to.
func _guards(s: Dictionary, t: float) -> void:
	if guards != null: guards.visible = s.has("guards")
	if not s.has("guards"): return
	var kit: GDScript = load("res://scripts/still_reel.gd")
	if guards == null:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = load("res://scripts/people_models.gd").call("walker_mesh")
		mm.instance_count = 6
		mm.custom_aabb = AABB(Vector3(-5000.0, -200.0, -5000.0), Vector3(10000.0, 600.0, 10000.0))
		guards = MultiMeshInstance3D.new()
		guards.multimesh = mm
		guards.material_override = kit.call("_gait")
		guards.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		(main.get("world") if main.get("world") != null else main).add_child(guards)
	var q: Array = s["guards"]
	var dir := Vector3(float(q[2]) - float(q[0]), 0.0, float(q[3]) - float(q[1])).normalized()
	for j in 6:
		var size := float(q[5])
		var at := Vector3(q[0], 0.0, q[1]) + dir * (float(q[4]) * t - (j / 2) * 1.5 * size) + dir.cross(Vector3.UP) * (0.5 if j % 2 else -0.5) * size
		at.y = _g(at.x, at.z) + 0.1
		guards.multimesh.set_instance_transform(j, Transform3D(Basis.looking_at(dir).scaled(Vector3.ONE * size), at))
		guards.multimesh.set_instance_color(j, Color.WHITE)
		var paint := Color("#4c5a48")
		paint.a = kit.call("_looks", "walker", 0.8, 0, 0)
		guards.multimesh.set_instance_custom_data(j, paint)

func late() -> void:
	cam = main.get("cam")
	if cam == null or i >= shots.size() or main.get("map") == null: return
	if family.is_empty():
		family = [_one(false), _one(true), _one(true), _one(true)]
	var s: Dictionary = shots[i]
	var secs := float(s["secs"])
	var t := secs * float(s.get("still", OS.get_environment("AW_STILL"))) if OS.has_environment("AW_STILL") else (k + int(s.get("from", 0))) / 30.0
	var u := t / secs
	var size := float(s.get("size", 2.0))
	var kids: Array = s.get("kids", [[3.2, -1.7, 0.3, 1.0, 0.0], [3.9, 1.6, -0.1, 1.0, 0.0], [5.6, -0.4, 0.5, 1.0, 0.0]])
	var lead: Array = _way(s, u)
	var pos: Vector3 = lead[0]
	var fwd: Vector3 = lead[1]
	var flat := Vector3(fwd.x, 0.0, fwd.z).normalized()
	var right := flat.cross(Vector3.UP)
	var land := float(s.get("slide", 1e9))
	var ride := Transform3D()
	if s.has("bus"):
		if bus == null:
			bus = Node3D.new()
			var kit: Object = load("res://scripts/models.gd")
			var box := AABB()
			var own: Object = load((get_script() as Script).resource_path.get_base_dir() + "/city_bus.gd") if OS.get_environment("AW_BUS") != "ogorek" else null  # the ordinary city bus, or the sightseeing one
			for m: Mesh in ([own.call("build")] if own != null else kit.call("ogorek_meshes")):
				var mi := MeshInstance3D.new()
				mi.mesh = m
				mi.material_override = kit.call("material")
				mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
				bus.add_child(mi)
				box = box.merge(m.get_aabb())
			family[0]["n"].get_parent().add_child(bus)
			roof = 3.06 if own != null else box.end.y
			print("fly: bus ", box)
		ride = _bus_at(s, t)
		bus.global_transform = ride
	if bus != null: bus.visible = s.has("bus")
	if s.has("sit"):
		pos = ride * Vector3(0.0, roof, 0.0)
		fwd = -ride.basis.z
		flat = Vector3(fwd.x, 0.0, fwd.z).normalized()
		right = flat.cross(Vector3.UP)
	var shod: bool = OS.get_environment("AW_SKATES") == "1" or s.get("skates", 0) == 1
	for j in family.size():
		var b: Dictionary = family[j]
		(b["mm"] as MultiMesh).mesh = _skates() if shod else Boar.mesh()
		var n: Node3D = b["n"]
		n.visible = j == 0 or j - 1 < kids.size()
		if not n.visible: continue
		var at := pos
		var dir := fwd
		var z := size
		var tl := t
		if j > 0:
			var q: Array = kids[j - 1]
			tl = t - float(q[4])
			var w: Array = _way(s, tl / secs)
			dir = w[1]
			var df := Vector3(dir.x, 0.0, dir.z).normalized()
			at = (w[0] as Vector3) - df * float(q[0]) + df.cross(Vector3.UP) * float(q[1]) + Vector3.UP * float(q[2])
			z = size * float(q[3])
		var own := j * 0.31
		var walk := bool(s.get("walk", false))
		var fold := 1.0 if walk else clampf((tl - land) * 5.0, 0.0, 1.0)
		if fold <= 0.0: at.y += 0.12 * size * 0.5 * -sin(TAU * (HZ * t + own) + 0.4)
		var turn := Basis.looking_at(dir, Vector3.UP)
		turn = turn * Basis(Vector3.BACK, deg_to_rad(float(s.get("bank", 0.0)) + 4.0 * sin(t * 2.3 + j)))
		if walk: at.y = _g(at.x, at.z)
		if s.has("sit"):
			var down := float(s["sit"]) + j * 0.18  # one after another
			var up := maxf(down - t, 0.0)
			fold = clampf((t - down) * 6.0 + 0.3, 0.0, 1.0) if up <= 0.0 else 0.0
			var sit := ride
			sit.origin += ride.basis * Vector3(SEATS[j][0], roof + float(s.get("roof", 0.0)) + up * 3.4 + up * up * 2.0, SEATS[j][1] + up * 1.2)
			at = sit.origin
			turn = ride.basis * Basis(Vector3.UP, 0.05 * sin(t * 1.9 + j * 2.0) * fold) * Basis(Vector3.BACK, 0.03 * sin(t * 3.1 + j))
		if fold > 0.0 and not walk and not s.has("sit"):  # on the ice: round and round, slower and slower
			if s.has("glide"): turn = turn * Basis(Vector3.UP, (2.6 if j % 2 == 0 else -3.4) * exp(-tl * 3.4))  # "glide": it comes to rest facing its way
			else: turn = turn * Basis(Vector3.UP, (1.0 - exp(-(tl - land) * 1.3)) * TAU * (1.35 if j % 2 == 0 else -1.6)) * Basis(Vector3.RIGHT, -0.12 * fold * exp(-(tl - land)))
		if shod and (fold > 0.0 or walk): at.y += BLADE * z * (0.62 if b["young"] else 1.0)
		var solo: Dictionary = {}
		for q: Dictionary in s.get("solos", []):
			if int(q["j"]) == j: solo = q
		if not solo.is_empty():
			var v := _keys(solo["keys"], t)
			z = size * float(solo.get("size", 1.0))
			var ground := _g(s["floor"][0], s["floor"][1]) if s.has("floor") else _g(s["way"][0][0], s["way"][0][2])
			var abs: bool = solo.get("abs", 0) == 1
			if solo.get("own", 0) == 1: ground = _g(v[0], v[2])  # each on its own ground
			at = Vector3(v[0], ground + v[1], v[2]) if abs else pos + flat * v[0] + right * v[1] + Vector3.UP * v[2]
			fold = clampf(v[6], 0.0, 1.0)
			if fold <= 0.0: at.y += 0.06 * size * -sin(TAU * (HZ * t + own) + 0.4)
			turn = (Basis() if abs else Basis.looking_at(flat, Vector3.UP)) * Basis(Vector3.UP, deg_to_rad(v[3])) * Basis(Vector3.RIGHT, deg_to_rad(v[4])) * Basis(Vector3.BACK, deg_to_rad(v[5]))
			if shod and fold < 0.5: (b["mm"] as MultiMesh).mesh = Boar.mesh()  # the skates come on as it touches the ice
			if shod and fold >= 0.5: at.y += BLADE * z * (0.62 if b["young"] else 1.0)
		n.global_transform = Transform3D(turn.scaled(Vector3.ONE * z), at)
		_pose(b, t, own, fold, walk, s.has("sit") or not solo.is_empty())
	if s.has("queue"):  # they stand and wait: "queue": [[x, z, looks to x, looks to z, size], ...], "folk": people beside them [x, z, to x, to z, coat, trousers]
		for j in family.size():
			var q: Array = s["queue"][j]
			var b: Dictionary = family[j]
			(b["n"] as Node3D).visible = true
			var to := Vector3(q[2], 0.0, q[3]).normalized().rotated(Vector3.UP, 0.10 * sin(t * 1.7 + j * 1.9))
			(b["n"] as Node3D).global_transform = Transform3D(Basis.looking_at(to, Vector3.UP).scaled(Vector3.ONE * float(q[4])),
					Vector3(q[0], _g(q[0], q[1]) + float(s.get("kerb", 0.15)) + (BLADE * float(q[4]) * (0.62 if b["young"] else 1.0) if shod else 0.0), q[1]))
			_pose(b, t, 0.2 * j + t * 0.6, 1.0, false, true)
			pos = Vector3(s["queue"][0][0], _g(q[0], q[1]), s["queue"][0][1])
		var folk: Array = s.get("folk", [])
		for j in folk.size():
			var q: Array = folk[j]
			main.get("walkers").call("set_fixed", j, Vector3(q[0], _g(q[0], q[1]) + float(s.get("kerb", 0.15)) * 0.7, q[1]), atan2(-float(q[2]), -float(q[3])), Color(q[4]), float(q[5]))
	_guards(s, t)
	var f: Array = s.get("floor", [s["way"][0][0], s["way"][0][2]])
	var y := _g(f[0], f[1])
	if s.has("balloon"):
		if balloon == null:
			balloon = MeshInstance3D.new()
			balloon.mesh = load("res://scripts/still_reel.gd").call("_balloon_boar", false)
			balloon.material_override = load("res://scripts/models.gd").call("material")
			family[0]["n"].get_parent().add_child(balloon)
		var q: Array = s["balloon"]
		balloon.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(q[3] + 3.0 * sin(t * 1.7))).scaled(Vector3.ONE * float(q[4])), Vector3(q[0], y + q[1] + 0.4 * sin(t * 2.1), q[2]))
	if balloon != null: balloon.visible = s.has("balloon")
	var eye := Vector3(-806.5, 60.0, -1700.0)
	var look := Vector3.ZERO
	if s.get("cam", "ride") == "game":
		pass
	elif s.get("cam", "ride") == "ride":
		var a: Array = s["pos"]
		var a2: Array = s.get("pos2", a)
		var l: Array = s.get("look", [0, 0, 1])
		var l2: Array = s.get("look2", l)
		var o := Vector3(a[0], a[1], a[2]).lerp(Vector3(a2[0], a2[1], a2[2]), u)
		var h := Vector3(l[0], l[1], l[2]).lerp(Vector3(l2[0], l2[1], l2[2]), u)
		eye = pos + flat * o.x + right * o.y + Vector3.UP * o.z
		look = pos + flat * h.x + right * h.y + Vector3.UP * h.z
	elif s["cam"] == "stand":
		eye = _abs(s["pos"], y).lerp(_abs(s.get("pos2", s["pos"]), y), u)
		if s["look"] is String:
			var off: Array = s.get("look_off", [0, 0, 0])
			look = pos + Vector3(off[0], off[1], off[2])
		else:
			look = _abs(s["look"], y).lerp(_abs(s.get("look2", s["look"]), y), u)
	_skate_round(s, t)
	_skate_herd(s, t)
	_pirouette(s, t)
	if s.get("cam", "ride") == "ring":  # "follow": boar, "ahead": m along the ring, "out": m off the circle, "h", "look": [ahead m, h]
		var q: Array = s["ring"][int(s["follow"])]
		var a := deg_to_rad(q[1]) + t * float(q[2]) / float(q[0])
		var ra: float = float(q[0]) + lerpf(s["out"][0], s["out"][1], u)
		var aa := a + lerpf(s["ahead"][0], s["ahead"][1], u) / float(q[0])
		var la := a + float(s["look"][0]) / float(q[0])
		eye = Vector3(RINK.x + cos(aa) * ra, _ice() + lerpf(s["h"][0], s["h"][1], u), RINK.y + sin(aa) * ra)
		look = Vector3(RINK.x + cos(la) * float(q[0]), _ice() + float(s["look"][1]), RINK.y + sin(la) * float(q[0]))
	var near := Vector2(pos.x, pos.z)  # what the city loads round; "focus" [x, z] where the houses in the picture stand far ahead
	if s.has("focus"): near = Vector2(s["focus"][0], s["focus"][1])
	crowd = Vector3.ZERO if s.get("cam", "ride") == "game" else Vector3(near.x, _g(near.x, near.y), near.y)
	if s.has("crowd"): crowd = Vector3(s["crowd"][0], _g(s["crowd"][0], s["crowd"][1]), s["crowd"][1])
	if mid == null and main.get("walkers") != null:
		var w: Node = main.get("walkers")
		mid = Mid.new()
		mid.boss = self
		w.get_parent().add_child(mid)
		w.get_parent().move_child(mid, w.get_index())
	if k == 0 and wait == 3: main.get("walkers").set("_filled", false)
	if s.get("cam", "ride") != "game": main.set("_free_cam_at", Vector3(near.x, _g(near.x, near.y), near.y))
	if s.has("rink"):  # the skaters: city_life.gd takes the view from the car, which stands far away here
		var l: Object = main.get("life")
		l.set("_rink_on", true)
		l.call("_write_scooters")
		_people(s, t, eye)
	if s.get("cam", "ride") == "game":  # the place's own frame: --cam/--yaw/--pitch/--size, nothing here moves it
		ready = true
		return
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = float(s.get("fov", 55.0))
	cam.near = 0.25
	cam.far = 5000.0
	cam.global_transform = Transform3D(Basis.IDENTITY, eye).looking_at(look, Vector3.UP if absf((look - eye).normalized().y) < 0.99 else flat)
	main.set("cam_focus", Vector3(near.x, _g(near.x, near.y), near.y))
	if k == 0 and wait == 1 and i == 0 and OS.has_environment("AW_PROBE"):
		for q in OS.get_environment("AW_PROBE").split(";"):
			var v := q.split_floats(",")
			print("fly: g ", q, " ", _g(v[0], v[1]))
	(main.get("sun") as DirectionalLight3D).directional_shadow_max_distance = float(s.get("shadow", 420.0))
	var map: Object = main.get("map")
	for m: ShaderMaterial in map.get("cut_materials") + map.get("fade_materials"):
		m.set_shader_parameter("occlusion_radius", 0.0)
	for c in main.find_children("*", "CanvasLayer", true, false):
		if c.find_children("*", "SubViewportContainer", true, false).is_empty() and c.find_children("*", "TextureRect", true, false).filter(func(x: TextureRect) -> bool: return x.texture is ViewportTexture).is_empty(): c.visible = false
	ready = true

func _process(_dt: float) -> bool:
	if not ready or int(main.get("frame")) < int(OS.get_environment("AW_AT") if OS.has_environment("AW_AT") else "60"): return false
	wait += 1
	if OS.has_environment("AW_SS"): (main.get("sv") as SubViewport).scaling_3d_scale = clampf(float(OS.get_environment("AW_SS")), 1.0, 2.0)  # drawn twice as fine for a final, as in still_reel.gd
	var warm := int(OS.get_environment("AW_WARM") if OS.has_environment("AW_WARM") else "45")
	var s: Dictionary = shots[i]
	# no GPU here: don't draw the warm-up frames, only the five before a picture is saved (needs --fixed-fps)
	RenderingServer.render_loop_enabled = k > 0 or wait >= maxi(warm, int(s.get("warm", 0))) - 5
	if k == 0 and wait == 20 and OS.has_environment("AW_DEBUG"):
		var l: Object = main.get("life")
		print("fly: life ", s["name"], " amount ", l.get("amount"), " rink ", l.get("_rink_on"), " hour ", l.get("_hour"), " xmas ", l.call("_xmas"), " mmi ", (l.get("_scoot_mmi") as Node3D).visible, " mode ", l.process_mode, " eye ", main.get("_free_cam_at"))
	if k == 0 and wait < maxi(warm, int(s.get("warm", 0))): return false
	root.get_texture().get_image().save_png("%s/%s_%04d.png" % [OS.get_environment("AW_OUT"), s["name"], k])
	k += 1
	if OS.has_environment("AW_STILL") or k >= int(s.get("n", roundi(float(s["secs"]) * 30.0))):
		print("fly: %s %d, drawn at %.1f" % [s["name"], k, (main.get("sv") as SubViewport).scaling_3d_scale])
		k = 0; i += 1; wait = 0
	return i >= shots.size()
