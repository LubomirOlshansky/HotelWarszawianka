extends SceneTree
## Makes game/art/rave/party.res: every mesh the rave under Most Śląsko-Dąbrowski needs (rave_scene.gd, speakers.gd),
## out of the reel's rig (rave_show.gd: its dancers, police, boat and stage), so the game shows the reel's rave without
## shipping or parsing the rig, and nothing is built while somebody plays. The bridge, the bank and the lit centre
## behind it are made here too: the scene stands off the map with a set of its own, which costs the same on every phone.
## Run after a change of the rig's figures or of the set below:
##   godot --headless --path game --script res://tools/bake_rave_party.gd

const OUT := "res://art/rave/party.res"
const Models := preload("res://scripts/models.gd")

## The rig makes 52 pictures of four beats; every second one of the first two beats is kept (13 a second), and the
## moves come round every two.
const EVERY := 2
const FIGURES := {
	"": ["GROOVE", "MARCH", "STOMP", "PUMP", "STILL", "DJ"],
	"GRANNY": ["STOMP", "STILL"],
	"UNCLE": ["SWING", "STILL"],
	"FLAMINGO": ["MARCH", "STILL"],
	"MATI": ["GROOVE", "PUMP", "STILL"],
}
const STEEL := Color("#39414a")
const STONE := Color("#6a655d")
const RIVER := -1.7

var rig: GDScript
var rng := RandomNumberGenerator.new()


## A flat bank for the rig's builders: they ask the map for the ground's height.
class Bank:
	extends Node

	func terrain_height(_x: float, _z: float) -> float:
		return 0.0


func _init() -> void:
	rig = load(OS.get_environment("AW_RIG") if OS.has_environment("AW_RIG") else "res://scripts/rave_show.gd")
	var art := RavePartyArt.new()
	for who: String in FIGURES:
		var kit: int = 0 if who == "" else (rig.get("Kit") as Dictionary)["BOY" if who == "MATI" else who]
		for move: String in FIGURES[who]:
			art.figures["%s_%s" % [who if who != "" else "CROWD", move]] = _pictures(move, kit, who == "MATI")
	for i in 2:
		art.figures["COP%d" % i] = _officer(i)
	_stage(art)
	art.things["ground"] = _ground().mesh(true)
	art.things["water"] = _water().mesh(true)
	art.things["bridge"] = _bridge().mesh(true)
	art.things["city"] = _city().mesh(true)
	art.things["boat"] = (rig.call("_police_boat") as Models.Shape).mesh(true)
	art.things["grip"] = _grip().mesh(true)
	art.things["stack"] = _stack().mesh(true)
	for id: String in art.things:
		art.things[id] = _packed(art.things[id])
		print("%-8s %6d triangles" % [id, Models.arrays_triangles((art.things[id] as ArrayMesh).surface_get_arrays(0))])
	var pictures := 0
	for id: String in art.figures:
		var row: Array = art.figures[id]
		pictures += row.size()
		print("%-18s %2d x %5d triangles, %d vertices" % [id, row.size(), Models.arrays_triangles((row[0] as ArrayMesh).surface_get_arrays(0)), (row[0] as ArrayMesh).surface_get_array_len(0)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	var e := ResourceSaver.save(art, OUT, ResourceSaver.FLAG_COMPRESS)
	print("rave party: %d pictures, %.2f MB, %s" % [pictures, FileAccess.get_file_as_bytes(OUT).size() / 1048576.0, error_string(e)])
	quit(0 if e == OK else 1)


# --- the figures --------------------------------------------------------------------------------

func _pictures(move: String, kit: int, mati := false) -> Array[ArrayMesh]:
	var out: Array[ArrayMesh] = []
	var at: int = (rig.get("Move") as Dictionary)[move]
	var steps: int = rig.get("STEPS")
	var ks: Array = range(0, 1 if move == "STILL" else steps / 2, EVERY)
	for k: int in ks:
		var shape: Models.Shape = rig.call("dancer", at, k, kit)
		if mati:
			_mati(shape, rig.call("_stance", at, k))
		out.append(_packed(shape.mesh(true)))
	return out


## Mati by his portrait (art/portraits/mati.png): a black cap, dark curls under it, a silver chain, a green glow stick.
func _mati(s: Models.Shape, p: Dictionary) -> void:
	var turn: Vector3 = p["turn"]
	var lean: float = p["lean"]
	var chest := Transform3D(Basis.from_euler(turn) * Basis(Vector3.RIGHT, deg_to_rad(lean)), p["hips"])
	var head := Transform3D(Basis.from_euler(turn * 0.3) * Basis(Vector3.RIGHT, deg_to_rad(lean * 0.3 + float(p["nod"]))), chest * Vector3(0, 0.52, 0))
	var black := Models.fin(Color("#101014"))
	s.xform = head
	s.box(Vector3(0, 0.262, 0.0), Vector3(0.19, 0.1, 0.225), black, true)
	s.box(Vector3(0, 0.226, -0.15), Vector3(0.16, 0.02, 0.12), black, true)
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * 0.092, 0.165, 0.03), Vector3(0.035, 0.1, 0.13), Models.fin(Color("#2a1b14")), true)
	s.box(Vector3(0, 0.16, 0.105), Vector3(0.16, 0.12, 0.04), Models.fin(Color("#2a1b14")), true)
	s.xform = chest
	s.box(Vector3(0, 0.42, -0.142), Vector3(0.12, 0.018, 0.012), Models.fin(Color("#c9ced6")), true)
	s.xform = Transform3D(Basis(Vector3.BACK, 0.35), p["hands"][0])
	s.box(Vector3(0, 0.12, 0), Vector3(0.036, 0.34, 0.036), Models.fin(Color("#7dff5a"), Models.LIT_SIGN), true)
	s.xform = Transform3D.IDENTITY


## An officer from the moment the music stops, in one unbroken take (F, 2026-12-26: "it should be one video", said of the
## reel): each move grows out of the one before. He looks the wrong way, the head snaps round, he stares; the first
## starts to nod to nothing, his colleague looks at him and nods too; the first one's finger goes up and comes down on
## the beat the bass is back with; then the knees, and last the arms. The end goes round (RavePartyArt.COP_LOOP).
## Beats count from the silence. A picture that shows nothing new is the same mesh again.
func _officer(i: int) -> Array[ArrayMesh]:
	var out: Array[ArrayMesh] = []
	var known := {}
	var kit: int = (rig.get("Kit") as Dictionary)["POLICE"]
	var move: Dictionary = rig.get("Move")
	var drop := RavePartyArt.SILENCE_BEATS
	var late := 0.3 * i
	var skin := Models.fin(Color("#b98a6c"))
	for n in RavePartyArt.COP_PICTURES:
		var b := RavePartyArt.COP_FROM + n / RavePartyArt.PER_BEAT
		var k := posmod(roundi((b - drop) * 13.0) + 13 * i, 26)
		var pose: Dictionary = rig.call("_stance", move["COP_LOOK"], k)
		for layer: Array in [["COP_NOD", 6.4 + 7.0 * late, 7.2 + 7.0 * late], ["COP_DANCE", drop - 0.1 + late, drop + 1.1 + late], ["PUMP", drop + 2.4 + 2.0 * late, drop + 3.6 + 2.0 * late]]:
			var w := smoothstep(float(layer[1]), float(layer[2]), b)
			if w <= 0.0:
				continue
			var next: Dictionary = rig.call("_stance", move[layer[0]], k)
			for part: String in ["hips", "turn", "lean", "nod"]:
				pose[part] = lerp(pose[part], next[part], w)
			for part: String in ["feet", "pitch", "hands", "pole"]:
				for side in 2:
					pose[part][side] = lerp(pose[part][side], next[part][side], w)
		var look := lerpf(1.15 - 0.25 * i, 0.0, smoothstep(4.2 + 0.1 * i, 4.5 + 0.1 * i, b))
		if i == 1:
			look = lerpf(look, 1.2, smoothstep(7.4, 7.7, b) * (1.0 - smoothstep(8.4, 8.7, b)))
		pose["look"] = look
		var up := smoothstep(9.3, 10.0, b) * (1.0 - smoothstep(drop - 0.45, drop, b)) if i == 0 else 0.0
		pose["hands"][0] = lerp(pose["hands"][0], Vector3(0.3, 1.9, -0.2), up)
		pose["pole"][0] = lerp(pose["pole"][0], Vector3(1.0, -0.2, -0.2), up)
		var id := var_to_str(pose)
		if not known.has(id):
			var shape: Models.Shape = rig.call("dancer", move["COP_DANCE"], 0, kit, pose)
			if up > 0.05:
				var hand: Vector3 = pose["hands"][0]
				shape.box(hand + Vector3(0, 0.13, 0), Vector3(0.036, 0.15, 0.036), skin, true)
			known[id] = _packed(shape.mesh(true))
		out.append(known[id])
	return out


## The rail at an officer's left hand.
func _grip() -> Models.Shape:
	var s := Models.Shape.new()
	var bar := Models.fin(Color("#c3c8cd"))
	for z: float in [-0.42, 0.12]:
		s.box(Vector3(-0.42, 0.485, z), Vector3(0.04, 0.97, 0.04), bar)
	s.box(Vector3(-0.42, 0.97, -0.15), Vector3(0.048, 0.048, 0.62), bar, true)
	return s


## Half the memory: positions and colours in fewer bits.
func _packed(m: ArrayMesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0), [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return out


# --- the stage, from the rig --------------------------------------------------------------------

func _stage(art: RavePartyArt) -> void:
	var show: Node3D = rig.new()
	var bank := Bank.new()
	show.set("spec", {"at": [0, 0]})
	show.set("_map", bank)
	show.call("_build_stage")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in show.get_children():
		var mi := n as MeshInstance3D
		if mi == null:
			continue
		if mi.material_override == Models.material():
			if mi != show.get("_fence") and mi != show.get("_pier"):
				_standing(st, mi.mesh.surface_get_arrays(0))
		elif mi.material_override is StandardMaterial3D and (mi.material_override as StandardMaterial3D).albedo_texture != null:
			art.things["cloth"] = mi.mesh
			var img: Image = rig.call("_spray", rig.get("NAME"))
			img.clear_mipmaps()
			img.resize(660, 170, Image.INTERPOLATE_LANCZOS)
			img.generate_mipmaps()
			art.cloth = ImageTexture.create_from_image(img)
	st.index()
	art.things["stage"] = st.commit()
	show.free()
	bank.free()


## Adds the triangles of `a` that belong to the stage, without the rig's meadow and the rubbish trodden into its floor:
## the set has its own.
func _standing(st: SurfaceTool, a: Array) -> void:
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	for i in range(0, p.size(), 3):
		var top := maxf(p[i].y, maxf(p[i + 1].y, p[i + 2].y))
		if absf(p[i].x) > 18.0 or p[i].z < -2.5 or p[i].z > 16.0 or (p[i].z > 3.0 and top < 0.36):
			continue
		for k in range(i, i + 3):
			st.set_color(c[k])
			st.set_normal(n[k])
			st.set_uv(uv[k])
			st.add_vertex(p[k])


# --- what Mati brings ---------------------------------------------------------------------------

## His loudspeakers on a pallet: a row of subs, a row of tops, straps round them, a rug on top to dance on, and four
## slings up to the ring the rope hooks (speakers.gd TIE). Life size, standing on y 0, facing +z.
func _stack() -> Models.Shape:
	var b: Object = (rig.get("Body") as GDScript).new()
	var x_of := [-1.12, 0.0, 1.12]
	var cab := Models.fin(Color("#3b3b46"))
	var cone := Models.fin(Color("#4a4a54"))
	var id := Transform3D.IDENTITY
	for x: float in [-1.45, -0.72, 0.0, 0.72, 1.45]:
		b.call("block", id, Vector3(x, 0.14, 0), Vector3(0.5, 0.05, 1.3), Models.fin(Color("#a8814f")))
	for z: float in [-0.5, 0.0, 0.5]:
		b.call("block", id, Vector3(0, 0.06, z), Vector3(3.4, 0.12, 0.14), Models.fin(Color("#80613a")))
	for i in 3:
		for row in 2:
			var at := Vector3(x_of[i], 0.7 + row * 1.06, 0)
			b.call("block", id, at, Vector3(1.08, 1.02, 1.1), cab)
			for side: float in [-1.0, 1.0]:
				var face := Transform3D(Basis(Vector3.RIGHT, side * PI * 0.5), at + Vector3(0, 0, side * 0.56))
				for c: Vector3 in ([Vector3(0, 0, 0.42)] if row == 0 else [Vector3(-0.25, 0.2, 0.2), Vector3(0.25, 0.2, 0.2)]):
					b.call("turned", face * Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y * side)), [[0.0, c.z, c.z], [0.05, c.z * 0.94, c.z * 0.94], [-0.06, c.z * 0.4, c.z * 0.4], [0.0, 0.0, 0.0]], 10, cone)
				if row == 1:
					b.call("block", id, at + Vector3(0, -0.27, side * 0.56), Vector3(0.8, 0.26, 0.04), Models.fin(Color("#6f7480")))
			# Party lights along every cabinet: at night the stack is seen from up in the helicopter by them.
			var lit := Models.fin(Color("#7dff5a") if (i + row) % 2 == 0 else Color("#ff4fb0"), Models.LIT_SIGN)
			for side: float in [-1.0, 1.0]:
				b.call("block", id, at + Vector3(0, 0.47, side * 0.57), Vector3(1.0, 0.07, 0.05), lit)
				b.call("turned", Transform3D(Basis(Vector3.RIGHT, side * PI * 0.5), at + Vector3(0, 0, side * 0.6)), [[0.0, 0.15, 0.15], [0.03, 0.12, 0.12], [0.03, 0.0, 0.0]], 8, lit)
	# Orange straps, and his grandmother's rug to dance on.
	var strap := Models.fin(Color("#ff7a2a"))
	for x: float in [-0.95, 0.95]:
		b.call("block", id, Vector3(x, 1.24, 0), Vector3(0.12, 2.26, 1.24), strap)
	b.call("block", id, Vector3(0, 2.31, 0), Vector3(2.5, 0.03, 1.0), Models.fin(Color("#9c2f36")))
	b.call("block", id, Vector3(0, 2.32, 0), Vector3(2.2, 0.03, 0.74), Models.fin(Color("#d9b36a")))
	b.call("block", id, Vector3(0, 2.33, 0), Vector3(1.9, 0.03, 0.5), Models.fin(Color("#7a2230")))
	for x: float in [-1.6, 1.6]:
		for z: float in [-0.52, 0.52]:
			b.call("tube", Vector3(x, 2.25, z), Vector3(0, 5.0, 0), 0.05, strap)
			b.call("block", id, Vector3(x, 1.2, z), Vector3(0.1, 2.2, 0.1), strap)
	b.call("block", id, Vector3(0, 5.05, 0), Vector3(0.3, 0.26, 0.12), Models.fin(Color("#c3c9cf")))
	return b.get("s")


# --- the set ------------------------------------------------------------------------------------

## Trodden sand from the pier down to the water, no two patches the same grey-brown, cans and cups in it.
func _ground() -> Models.Shape:
	var s := Models.Shape.new()
	rng.seed = 12
	var step := 1.1
	var p := func(i: int, j: int) -> Vector3:
		var x := i * step + 0.35 * sin(j * 2.1 + i)
		var z := j * step + 0.35 * cos(i * 1.7 - j)
		var shore := 40.5 + 1.2 * sin(x * 0.21) + 0.5 * sin(x * 0.63)
		return Vector3(x, 0.05 * sin(x * 1.3) * sin(z * 1.1) - maxf(z - shore, 0.0) * 0.75, z)
	for i in range(-52, 60):
		for j in range(-14, 41):
			var a: Vector3 = p.call(i, j)
			if a.y < RIVER - 1.0:
				continue
			var far := smoothstep(15.0, 26.0, absf(a.x))
			var tone := rng.randf()
			var f := Models.fin(Color("#393430").lerp(Color("#57504a"), tone).lerp(Color("#26331f").lerp(Color("#33421f"), tone), far))
			var q: Array[Vector3] = [a, p.call(i + 1, j), p.call(i + 1, j + 1), p.call(i, j + 1)]
			s.tri(q[0], q[1], q[2], f, Vector3.UP)
			s.tri(q[0], q[2], q[3], f, Vector3.UP)
	for i in 170:
		var at := Vector3(rng.randf_range(-13.0, 13.0), 0.07, rng.randf_range(3.0, 39.0))
		s.xform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU), at)
		s.box(Vector3.ZERO, Vector3(0.18, 0.08, 0.08), Models.fin([Color("#b9bcc4"), Color("#a3262a"), Color("#c79a2b"), Color("#cfcac0"), Color("#3f5f33")][i % 5]), true)
	s.xform = Transform3D.IDENTITY
	# Bushes along both sides of the floor and at the water's edge.
	for i in 46:
		var side := -1.0 if i % 2 else 1.0
		var at := Vector3(side * rng.randf_range(19.0, 40.0), 0.0, rng.randf_range(-6.0, 38.0))
		_bush(s, at, rng.randf_range(1.0, 2.6))
	return s


func _bush(s: Models.Shape, at: Vector3, r: float) -> void:
	var c := Color("#1d3a22").lerp(Color("#2f5a2c"), rng.randf())
	for k in 3:
		s.xform = Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf())), at + Vector3(rng.randf_range(-0.6, 0.6), 0.55 + 0.25 * k, rng.randf_range(-0.6, 0.6)) * r)
		s.box(Vector3.ZERO, Vector3(1.3, 1.1, 1.3) * r * (1.0 - 0.2 * k), Models.fin(c.lightened(0.05 * k)), true)
	s.xform = Transform3D.IDENTITY


## The river: dark, with the far bank's lamps drawn out on it.
func _water() -> Models.Shape:
	var s := Models.Shape.new()
	rng.seed = 5
	var dark := Models.fin(Color("#0d1626"))
	s.quad(Vector3(-400, RIVER, 30), Vector3(400, RIVER, 30), Vector3(400, RIVER, 420), Vector3(-400, RIVER, 420), dark, Vector3.UP)
	for i in 70:
		var x := rng.randf_range(-150.0, 150.0)
		var z := rng.randf_range(66.0, 150.0)
		var w := rng.randf_range(0.5, 2.4)
		var c := [Color("#8a6330"), Color("#6b5a48"), Color("#374a78")][i % 3] as Color
		s.quad(Vector3(x - w, RIVER + 0.02, z), Vector3(x + w, RIVER + 0.02, z), Vector3(x + w, RIVER + 0.02, z + 0.35), Vector3(x - w, RIVER + 0.02, z + 0.35), Models.fin(c, Models.LIT_SIGN), Vector3.UP)
	return s


## Most Śląsko-Dąbrowski from below and beside: a stone pier behind the stage and one in the river, steel girders with
## their cross beams, the deck, its railing, the tram's masts and lamps.
func _bridge() -> Models.Shape:
	var s := Models.Shape.new()
	rng.seed = 9
	for pier: Array in [[-5.6, 0.0], [66.0, RIVER - 0.5]]:
		var foot: float = pier[1]
		var course := 0
		var y := foot
		while y < 8.0:
			var x := -13.0 - 0.5 * (course % 2)
			while x < 13.0:
				var w := rng.randf_range(1.5, 2.6)
				var tone := rng.randf_range(-0.05, 0.05)
				s.box(Vector3(minf(x + w * 0.5, 13.0), y + 0.45, pier[0]), Vector3(w - 0.05, 0.86, 4.4 + 0.05 * (course % 2)), Models.fin(STONE.lightened(maxf(tone, 0.0)).darkened(maxf(-tone, 0.0))), true)
				x += w
			y += 0.9
			course += 1
		s.box(Vector3(0, 8.3, pier[0]), Vector3(28.0, 0.7, 5.2), Models.fin(STONE.lightened(0.08)), true)
	var steel := Models.fin(STEEL)
	var under := Models.fin(STEEL.darkened(0.25))
	for i in 9:
		var x := -11.2 + 2.8 * i
		s.box(Vector3(x, 9.35, 40.0), Vector3(0.14, 1.5, 260.0), steel, true)
		s.box(Vector3(x, 8.64, 40.0), Vector3(0.6, 0.1, 260.0), Models.fin(STEEL.lightened(0.06)), true)
	for i in 44:
		s.box(Vector3(0, 9.3, -86.0 + 6.0 * i), Vector3(22.4, 0.55, 0.16), under, true)
	s.box(Vector3(0, 10.3, 40.0), Vector3(26.0, 0.4, 260.0), Models.fin(Color("#23272d")), true)
	for side: float in [-1.0, 1.0]:
		s.box(Vector3(side * 13.0, 10.25, 40.0), Vector3(0.3, 0.9, 260.0), Models.fin(STEEL.lightened(0.12)), true)
		s.box(Vector3(side * 13.0, 11.75, 40.0), Vector3(0.12, 0.12, 260.0), Models.fin(Color("#707a86")), true)
		s.box(Vector3(side * 13.0, 11.2, 40.0), Vector3(0.06, 0.06, 260.0), Models.fin(Color("#707a86")), true)
		for i in 87:
			s.box(Vector3(side * 13.0, 11.2, -89.0 + 3.0 * i), Vector3(0.1, 1.1, 0.1), Models.fin(Color("#5b646f")), true)
		for i in 9:
			var z := -76.0 + 28.0 * i
			s.box(Vector3(side * 12.0, 14.4, z), Vector3(0.16, 8.0, 0.16), Models.fin(Color("#2c3138")), true)
			s.box(Vector3(side * 10.9, 18.4, z), Vector3(2.4, 0.12, 0.12), Models.fin(Color("#2c3138")), true)
			s.box(Vector3(side * 9.9, 18.25, z), Vector3(0.9, 0.16, 0.34), Models.fin(Color("#ffdfa0"), Models.LIT_SIGN), true)
	return s


## What stands behind the bridge: the centre at night (the Palace in its floodlight, the towers with their lit rooms),
## its low glow on the clouds, and the other way the dark far bank with its lamps.
func _city() -> Models.Shape:
	var s := Models.Shape.new()
	rng.seed = 2026
	# The sky's glow, a solid sheet in bands (post.gdshader paints stars wherever nothing stands).
	var bands: Array[Color] = [Color("#2a2230"), Color("#211d2e"), Color("#191829"), Color("#121322"), Color("#0c0e1a"), Color("#090b15")]
	for ring in 2:
		var z := -1250.0 if ring == 0 else 640.0
		for i in bands.size():
			var y0 := -30.0 + 75.0 * i
			var y1 := y0 + (75.0 if i < bands.size() - 1 else 900.0)
			s.quad(Vector3(-2600, y0, z), Vector3(2600, y0, z), Vector3(2600, y1, z), Vector3(-2600, y1, z), Models.fin(bands[i].darkened(0.35 * ring), Models.LIT_SIGN), Vector3(0, 0, 1 if ring == 0 else -1))
	for i in 150:  # the roofs before the centre
		var x := rng.randf_range(-900.0, 460.0)
		_tower(s, Vector3(x, 0, rng.randf_range(-640.0, -260.0)), Vector3(rng.randf_range(18.0, 46.0), rng.randf_range(9.0, 24.0), rng.randf_range(12.0, 22.0)), 0.16)
	for t: Array in [[-392.0, 150.0, 30.0], [-330.0, 128.0, 26.0], [-118.0, 116.0, 30.0], [-64.0, 172.0, 25.0], [-20.0, 104.0, 34.0], [36.0, 138.0, 28.0], [82.0, 92.0, 32.0], [-448.0, 106.0, 34.0], [150.0, 84.0, 40.0]]:
		_tower(s, Vector3(t[0], 0, -760.0), Vector3(t[2], t[1], t[2]), 0.42)
	# Varso's mast, and the Palace.
	s.box(Vector3(-64.0, 196.0, -760.0), Vector3(2.4, 50.0, 2.4), Models.fin(Color("#c9d4ff"), Models.LIT_SIGN), true)
	_palace(s, Vector3(-226.0, 0, -720.0))
	for i in 80:
		_bush(s, Vector3(rng.randf_range(-260.0, 220.0), RIVER, rng.randf_range(-190.0, -90.0)), rng.randf_range(3.0, 7.0))
	# The far bank.
	s.box(Vector3(0, RIVER + 1.0, 200.0), Vector3(700.0, 3.6, 30.0), Models.fin(Color("#141a1a")), true)
	for i in 70:
		_bush(s, Vector3(rng.randf_range(-210.0, 210.0), 0.5, rng.randf_range(186.0, 204.0)), rng.randf_range(3.0, 6.0))
	for i in 26:
		var x := -200.0 + 16.0 * i
		s.box(Vector3(x, 8.5, 184.0), Vector3(0.7, 0.7, 0.7), Models.fin(Color("#ffd79a"), Models.LIT_SIGN), true)
	for i in 16:
		_tower(s, Vector3(rng.randf_range(-240.0, 240.0), 0, 250.0), Vector3(rng.randf_range(20.0, 44.0), rng.randf_range(16.0, 34.0), 16.0), 0.3, -1.0)
	return s


## A dark house with `lit` of its windows on, on the side that looks at the river (`way` +1: towards +z).
func _tower(s: Models.Shape, at: Vector3, size: Vector3, lit: float, way := 1.0) -> void:
	s.box(at + Vector3(0, size.y * 0.5, 0), size, Models.fin(Color("#161a26").lightened(rng.randf() * 0.05)), true)
	var z := at.z + way * (size.z * 0.5 + 0.2)
	var cols := maxi(2, int(size.x / 5.0))
	var rows := maxi(2, int(size.y / 6.0))
	for i in cols:
		for j in rows:
			if rng.randf() > lit:
				continue
			var x := at.x + ((i + 0.5) / cols - 0.5) * size.x
			var y := at.y + (j + 0.55) / rows * size.y
			var c := [Color("#ffd58c"), Color("#ffe9bd"), Color("#bcd3ff"), Color("#ffbf6b")][rng.randi() % 4] as Color
			c = c.darkened(rng.randf_range(0.15, 0.6))
			var w := size.x / cols * 0.32
			s.quad(Vector3(x - w, y - 1.3, z), Vector3(x + w, y - 1.3, z), Vector3(x + w, y + 1.3, z), Vector3(x - w, y + 1.3, z), Models.fin(c, Models.LIT_SIGN), Vector3(0, 0, way))


## The Palace of Culture: its wings, the shaft in steps, the lantern, the clock and the spire, lit from below.
func _palace(s: Models.Shape, at: Vector3) -> void:
	var warm := Color("#e8c07a")
	for q: Array in [[92.0, 26.0, 0.0, 0.5], [58.0, 42.0, 0.0, 0.42], [34.0, 112.0, 0.0, 0.12], [27.0, 134.0, 0.0, 0.0], [19.0, 152.0, 0.0, 0.0], [12.0, 168.0, 0.0, 0.1], [6.0, 182.0, 0.0, 0.0], [2.4, 226.0, 0.0, 0.0]]:
		var c := warm.darkened(float(q[3]))
		s.box(at + Vector3(0, float(q[1]) * 0.5, 0), Vector3(q[0], q[1], q[0]), Models.fin(c.darkened(0.25), Models.LIT_SIGN), true)
	for x: float in [-11.0, -5.5, 0.0, 5.5, 11.0]:  # the shaft's ribs
		s.box(at + Vector3(x, 74.0, 17.4), Vector3(1.6, 66.0, 0.8), Models.fin(warm.lightened(0.15), Models.LIT_SIGN), true)
	for x: float in [-15.0, 15.0]:
		s.box(at + Vector3(x, 118.0, 15.0), Vector3(3.0, 14.0, 3.0), Models.fin(warm, Models.LIT_SIGN), true)
	s.box(at + Vector3(0, 143.0, 10.0), Vector3(11.0, 11.0, 1.0), Models.fin(Color("#fff2cf"), Models.LIT_SIGN), true)
	for x: float in [-38.0, 38.0]:
		s.box(at + Vector3(x, 22.0, 20.0), Vector3(16.0, 44.0, 16.0), Models.fin(warm.darkened(0.45), Models.LIT_SIGN), true)
