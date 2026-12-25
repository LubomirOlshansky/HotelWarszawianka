extends SceneTree
## Films the rally from several cameras in one run: shots.json lists them, each a second of the still reel and a lens.
##   AW_SHOTS=shots.json AW_OUT=folder AW_AT=40 [AW_STILL=1] [AW_ONLY=a,b] godot --path game -s direct.gd -- the reel's own flags
## Writes OUT/NAME_0000.png ... A shot: name, from, secs, fov, pos [x, up, z] and look [x, up, z] in metres over the ground,
## pos2/look2: where they go by its end; "follow": seconds behind the car on its own way (pos then is [0, up, side]); "car": the look is at the car.
var HERO := "show_rajdowka"
var main: Node
var rig: Node3D
var shots: Array = []
var i := 0
var k := 0
var wait := 0
var cam: Camera3D
var stage: Node3D
class Late extends Node:
	var boss: SceneTree
	func _process(_dt: float) -> void: boss.call("late")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	var only := OS.get_environment("AW_ONLY").split(",", false)
	for s: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("AW_SHOTS"))):
		if only.is_empty() or s["name"] in only: shots.append(s)
	var l := Late.new()
	l.boss = self
	l.process_priority = 1000000
	l.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(l)
func _hero(t: float) -> Vector3:
	for f: Array in rig.call("figures", t):
		if f[2] == HERO: return (f[3] as Transform3D).origin
	return Vector3.ZERO
func _over(a: Array) -> Vector3:
	return Vector3(a[0], float(rig.call("_level", Vector2(a[0], a[2]), "top")) + float(a[1]), a[2])
func _second() -> float:
	var s: Dictionary = shots[i]
	return float(s["from"]) + (float(s["secs"]) * 0.5 if OS.has_environment("AW_STILL") else k / 30.0)
func late() -> void:
	cam = main.get("cam")
	if rig == null: rig = root.find_child("StillReel", true, false)
	if cam == null or rig == null or i >= shots.size(): return
	if stage == null:
		var here := OS.get_environment("AW_STAGE")
		stage = (load(here + "/stage.gd") as GDScript).new()
		(main.get("map") as Node).get_parent().add_child(stage)
		stage.call("setup", rig, here)
		_clear(stage.get("spec")["hide"])
		# The lamps' halos, sized for the view from above, are too big from here.
		for g: GeometryInstance3D in main.find_children("*", "GeometryInstance3D", true, false):
			if g is MultiMeshInstance3D and g.get_parent().name.begins_with("LampHalos"): g.multimesh.mesh = load("res://scripts/map_builder.gd").halo_quad(1.7)
		var f := FileAccess.open(OS.get_environment("AW_OUT") + "/tracks.txt", FileAccess.WRITE)
		for id: String in stage.get("tracks"):
			for n in 175:
				var x: Transform3D = stage.call("car", id, n * 0.1)
				f.store_line("%s %.1f %.1f %.1f %.1f %d" % [id, n * 0.1, x.origin.x, x.origin.y, x.origin.z, roundi(rad_to_deg(atan2(-x.basis.z.x, x.basis.z.z)))])
	var s: Dictionary = shots[i]
	HERO = s.get("hero", "show_kwadrat")
	var t := _second()
	var u := smoothstep(0.0, 1.0, (t - float(s["from"])) / float(s["secs"])) if s.has("pos2") or s.has("look2") else 0.0
	var at: Vector3
	var look: Vector3
	if s.has("orbit"):                 # across the barrel from the car, over it
		var b := _over([-399.5, 0.0, -963.6])
		var h := (_hero(t - 0.1) + _hero(t) + _hero(t + 0.1)) / 3.0
		var d := Vector3(h.x - b.x, 0.0, h.z - b.z).normalized()
		at = b - d * float(s["orbit"][0]) + Vector3.UP * float(s["orbit"][1])
		look = h + Vector3.UP * 0.6
	elif s.has("follow"):
		at = _hero(t - float(s["follow"])) + Vector3(0.0, s["pos"][1], 0.0)
		look = _hero(t + 0.12) + Vector3(0.0, 1.0, 0.0)
	else:
		at = _over(s["pos"]).lerp(_over(s.get("pos2", s["pos"])), u)
		if s.get("car", false): look = (_hero(t - 0.1) + _hero(t) + _hero(t + 0.1)) / 3.0 + Vector3(0.0, 0.8, 0.0)
		else: look = _over(s["look"]).lerp(_over(s.get("look2", s["look"])), u)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = float(s["fov"])
	cam.near = 0.3
	cam.far = 900.0
	cam.global_transform = Transform3D(Basis.IDENTITY, at).looking_at(look, Vector3.LEFT if absf((look - at).normalized().y) > 0.98 else Vector3.UP)
	(main.get("sun") as DirectionalLight3D).directional_shadow_max_distance = 140.0
	rig.call("_place", t)
	stage.call("pose", t, at)
	# The drawn road lies up to half a metre nearer than the height the cast stands on: everybody comes that much nearer along the line of sight, and smaller by as much.
	for id: String in rig.get("_pools"):
		var node: Dictionary = (rig.get("_pools") as Dictionary)[id]
		if not node.has("mm") or id in ["flood_pool", "glow_beam"]: continue
		var mm := node["mm"] as MultiMesh
		for n in mm.visible_instance_count:
			var tr := mm.get_instance_transform(n)
			if id.begins_with("show_"): tr.origin -= cam.global_basis.z * 0.45   # still_reel.gd's own step for flat cameras
			var q := 1.0 - minf(1.02 / maxf(at.distance_to(tr.origin), 2.0), 0.2)
			mm.set_instance_transform(n, Transform3D(tr.basis.scaled(Vector3.ONE * q), at + (tr.origin - at) * q))
	(load("res://scripts/models.gd").call("glow_material") as ShaderMaterial).set_shader_parameter("lift", 0.3)
	var map: Object = main.get("map")
	for m: ShaderMaterial in map.get("cut_materials") + map.get("fade_materials"):
		m.set_shader_parameter("occlusion_radius", 0.0)
	(main.get("post_mat") as ShaderMaterial).set_shader_parameter("stars", 0.0)   # Warsaw's sky has few stars (F, 23 Dec)
	for c in main.find_children("*", "CanvasLayer", true, false):
		if c.find_children("*", "SubViewportContainer", true, false).is_empty() and c.find_children("*", "TextureRect", true, false).filter(func(x): return x.texture is ViewportTexture).is_empty(): c.visible = false
## The city's own lamps, bollards, signs and trees that stand where the stage does.
func _clear(rounds: Array) -> void:
	# Posts and kerb pieces drawn into larger meshes: those triangles go.
	for g: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if rig.is_ancestor_of(g) or stage.is_ancestor_of(g) or not g.mesh is ArrayMesh: continue
		var props := g.get_parent().name == "Places"
		var bb := g.global_transform * g.get_aabb()
		var near := rounds.filter(func(r: Array) -> bool: return Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z).grow(1.0).intersects(Rect2(r[0] - r[2], r[1] - r[2], r[2] * 2.0, r[2] * 2.0)))
		if near.is_empty(): continue
		var fresh := ArrayMesh.new(); var cut := 0
		for s in g.mesh.get_surface_count():
			var arr: Array = g.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
			var keep := PackedInt32Array()
			for q in range(0, ix.size(), 3):
				var c := g.global_transform * ((v[ix[q]] + v[ix[q + 1]] + v[ix[q + 2]]) / 3.0)
				var gone := false
				for r: Array in stage.get("spec")["rings"]:   # the stage's own ground lies there
					if range(3).all(func(n: int) -> bool: var w := g.global_transform * v[ix[q + n]]; return Vector2(w.x - r[0], w.z - r[1]).length() < 9.4): gone = true
				for r: Array in near:
					var off := Vector2(c.x - r[0], c.z - r[1]).length()
					if props and off < float(r[2]): gone = true
					elif off < minf(float(r[2]), 11.0):
						var y := stage.call("spot", c.x, c.z).y as float
						if c.y > y + 0.16 and c.y < y + 2.5: gone = true
				if gone: cut += 1
				else: keep.append_array([ix[q], ix[q + 1], ix[q + 2]])
			if keep.is_empty(): continue
			arr[Mesh.ARRAY_INDEX] = keep
			fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, g.mesh.surface_get_format(s) & ~Mesh.ARRAY_FORMAT_INDEX)
			fresh.surface_set_material(fresh.get_surface_count() - 1, g.mesh.surface_get_material(s))
		if cut > 0:
			print("cut %d triangles of %s" % [cut, root.get_path_to(g)])
			if g.get_surface_override_material_count() > 0 and fresh.get_surface_count() == g.mesh.get_surface_count():
				var mats := range(g.get_surface_override_material_count()).map(func(n: int) -> Material: return g.get_surface_override_material(n))
				g.mesh = fresh
				for n in mats.size(): g.set_surface_override_material(n, mats[n])
			else: g.mesh = fresh
	for mmi: MultiMeshInstance3D in root.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := mmi.multimesh
		if mm == null or rig.is_ancestor_of(mmi) or stage.is_ancestor_of(mmi): continue
		var gone := 0
		for n in mm.instance_count:
			var o := mmi.global_transform * mm.get_instance_transform(n).origin
			for r: Array in rounds:
				if Vector2(o.x - r[0], o.z - r[1]).length() < float(r[2]):
					mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -500, 0))); gone += 1; break
		if gone > 0: print("cleared %d of %s" % [gone, root.get_path_to(mmi)])
func _process(_dt: float) -> bool:
	if rig == null or int(main.get("frame")) < int(OS.get_environment("AW_AT")): return false
	var still := OS.has_environment("AW_STILL")
	wait += 1
	if wait < 5: return false          # the picture on screen is still the last shot's
	var s: Dictionary = shots[i]
	root.get_texture().get_image().save_png("%s/%s_%04d.png" % [OS.get_environment("AW_OUT"), s["name"], k])
	k += 1
	if still or k >= roundi(float(s["secs"]) * 30.0):
		print("direct: %s %d pictures, car at %s" % [s["name"], k, _hero(_second())])
		k = 0; i += 1; wait = 0
	return i >= shots.size()
