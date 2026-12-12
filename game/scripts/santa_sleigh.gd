extends RefCounted
## Święty Mikołaj and four of Warsaw's flying dziki, facing local +Z.
## The joined sleigh and team move as one so the traces stay taut. Only the wings and wave get
## separate render instances, keeping the whole Christmas delivery to four surfaces per pass.

const BOAR := preload("res://scripts/boar.gd")
const RED := Color("#d42a37")
const COAT_RED := Color("#ef3940")
const DEEP_RED := Color("#981b36")
const SEAT_RED := Color("#3e2033")
const GOLD := Color("#efb553")
const BRASS := Color("#a96831")
const STUD_GLOW := Color(1.0, 0.66, 0.25, 0.46)
const LEATHER := Color("#392a30")
const BOOT := Color("#29222b")
const FUR := Color("#fff4e3")
const FUR_SHADE := Color("#e0d4d1")
const SKIN := Color("#efa688")
const ROSE := Color("#db746d")
const LEAD_SCALE := 0.76
## The poll's Santas (F 2026-12-12: "different Santas"; Codex Sol critique): coat, sleeve, trim, belt,
## mitten colours and the headwear.
const COSTUMES := {
	"classic": [Color("#ef3940"), Color("#d42a37"), Color("#fff4e3"), Color("#29222b"), Color("#2f7a46")],
	"bishop": [Color("#f3ead8"), Color("#e6d8bd"), Color("#efb553"), Color("#efb553"), Color("#f8f4ec")],
	"tram": [Color("#f2c230"), Color("#d8352f"), Color("#24304f"), Color("#24304f"), Color("#29222b")],
	"turbo": [Color("#7a4f2c"), Color("#6a4426"), Color("#f3e6cc"), Color("#29222b"), Color("#4a3322")],
}
static var _cos: Array = COSTUMES["classic"]
static var _kind := "classic"
## F 2026-12-12 ("no different hats, two different sleighs and two Santas, classic hat"): the Santa's
## build ("jolly" round, "grandpa" tall and thin with a long beard and glasses) and the sleigh
## ("royal" red and gold, "folk" a carved wooden góral sleigh with painted flowers).
static var _santa := "jolly"
static var _sleigh := "royal"
const REIN_HAND := Vector3(-0.44, 1.37, -2.30)
const WAVE_SHOULDER := Vector3(0.33, 1.50, -2.99)
const BOARS: Array[Vector3] = [
	Vector3(-1.43, 0.47, 0.56), Vector3(1.43, 0.47, 0.56),
	Vector3(-1.49, 0.63, 3.54), Vector3(1.49, 0.63, 3.54),
]
const HULL: Array[Vector4] = [
	# z, half-width, underside height, rim height
	Vector4(-4.68, 0.60, 0.62, 1.36), Vector4(-4.46, 0.83, 0.51, 1.38),
	Vector4(-4.11, 0.97, 0.46, 1.24), Vector4(-3.73, 1.00, 0.45, 1.07),
	Vector4(-3.19, 1.00, 0.45, 0.88), Vector4(-2.64, 0.94, 0.46, 0.88),
	Vector4(-2.18, 0.80, 0.51, 1.01), Vector4(-1.80, 0.64, 0.61, 1.15),
	Vector4(-1.51, 0.44, 0.76, 1.23),
]
const RUNNER: Array[Vector2] = [
	Vector2(-4.83, 0.30), Vector2(-4.64, 0.17), Vector2(-4.35, 0.08),
	Vector2(-3.97, 0.065), Vector2(-2.18, 0.065), Vector2(-1.69, 0.10),
	Vector2(-1.35, 0.23), Vector2(-1.13, 0.42), Vector2(-1.04, 0.64),
	Vector2(-1.09, 0.83), Vector2(-1.24, 0.92), Vector2(-1.40, 0.88),
	Vector2(-1.47, 0.76),
]

static var _shared_material: ShaderMaterial


## Builds an unparented rig. Move or orient root for flight and pass the dictionary to pose().
## `pairs`: rows of two boars in tandem in the traces, 1 to 3 (the Santa-hat boar reel, F 2026-12-12:
## "a team of boars, 2, 4, 6, like in the cartoons"); `hats`: Santa hats on the team; `lead`: a
## striped piglet (warchlak, LEAD_SCALE) leading in front of the pairs (F: "2 big, 1 smaller").
## `costume`: a key of COSTUMES; `sizes`: each boar's size (1 = a grown boar, under 0.9 a striped
## piglet), front pair last, missing entries 1.
static func build(pairs := 2, hats := false, lead := false, costume := "classic", sizes: Array = [],
		santa := "jolly", sleigh := "royal") -> Dictionary:
	_kind = costume if COSTUMES.has(costume) else "classic"
	_cos = COSTUMES[_kind]
	_santa = santa
	_sleigh = sleigh
	if _santa == "grandpa" and _kind == "classic":
		_cos = [Color("#b8232f"), Color("#a11f2b"), Color("#fff4e3"), Color("#4a2a1c"), Color("#7a1c26")]
	var team := team_of(pairs)
	var scales: Array[float] = []
	for i in team.size():
		var sc: float = float(sizes[i]) if i < sizes.size() else 1.0
		scales.append(sc)
		team[i].y += (1.0 - sc) * 0.45  # a small boar flies at the traces' height
	var lead_at := team[team.size() - 1] * Vector3(0, 1, 1) + Vector3(0.0, 0.3, 2.85)
	var root := Node3D.new()
	root.name = "SantaSleigh"
	var float_joint := Node3D.new()
	float_joint.name = "FlightBob"
	float_joint.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(float_joint)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_draw_sleigh(st)
	_draw_santa(st)
	_draw_tack(st, team, scales)
	if lead:
		for side in [-1.0, 1.0]:
			var front: Vector3 = team[team.size() - (2 if side < 0.0 else 1)]
			_trace(st, front + Vector3(-side * 0.336, 0.60, 0.29) * scales[team.size() - (2 if side < 0.0 else 1)], lead_at + Vector3(side * 0.2, 0.42, 0.2), 0.07)

	var boar := BOAR.build(BOAR.Wings.FEATHERS, false, hats)
	var template: Node3D = boar["root"]
	BOAR.pose_fly(boar, 0.05)
	var body: Node3D = boar["body"]
	body.transform = Transform3D.IDENTITY
	var head: Node3D = boar["head"]
	head.rotation = Vector3.ZERO
	var legs: Array[Node3D] = boar["legs"]
	for i in legs.size():
		legs[i].rotation.x = 1.19 if i < 2 else -1.15
	var parts: Array[Node3D] = [body, head, boar["tail"]]
	parts.append_array(boar["ears"])
	parts.append_array(legs)
	for j in head.get_children():
		if j.name == "hat":
			parts.append(j)
	var pig := BOAR.build(BOAR.Wings.FEATHERS, true, hats)
	var ptemplate: Node3D = pig["root"]
	var pparts := _pose_parts(pig)
	for i in team.size():
		var sc: float = scales[i]
		var placement := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sc), team[i])
		var small := sc < 0.9
		for part in (pparts if small else parts):
			_append_part(st, part, placement * _template_transform(part, ptemplate if small else template))
	if lead:
		var pplace := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * LEAD_SCALE), lead_at)
		for part in pparts:
			_append_part(st, part, pplace * _template_transform(part, ptemplate))
		team.append(lead_at)
		scales.append(LEAD_SCALE)
	ptemplate.free()
	_add_mesh(float_joint, "SleighAndTeam", st.commit())

	var wings: Array[MultiMesh] = []
	var template_wings: Array[Node3D] = boar["wings"]
	var template_tips: Array[Node3D] = boar["outer"]
	for side in 2:
		var wing := MultiMesh.new()
		wing.transform_format = MultiMesh.TRANSFORM_3D
		wing.mesh = _wing_mesh(template_wings[side], template_tips[side], -1.0 if side == 0 else 1.0)
		wing.instance_count = team.size()
		wing.custom_aabb = AABB(Vector3(-3.2, 0.3, -0.5), Vector3(6.4, 2.8, 2.0 + 3.0 * float(team.size() / 2)))
		var flock := MultiMeshInstance3D.new()
		flock.name = "LeftWings" if side == 0 else "RightWings"
		flock.multimesh = wing
		flock.material_override = _material()
		flock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		float_joint.add_child(flock)
		wings.append(wing)
	template.free()

	var wave := _add_mesh(float_joint, "Wave", _wave_mesh())
	wave.position = WAVE_SHOULDER
	var rig := {"root": root, "float_joint": float_joint, "wings": wings, "wave": wave, "team": team, "lead": lead, "scales": scales}
	pose(rig, 0.0)
	return rig


## A built boar's parts in the flying pose, for baking into the team mesh.
static func _pose_parts(b: Dictionary) -> Array[Node3D]:
	var body: Node3D = b["body"]
	body.transform = Transform3D.IDENTITY
	var head: Node3D = b["head"]
	head.rotation = Vector3.ZERO
	var legs: Array[Node3D] = b["legs"]
	for i in legs.size():
		legs[i].rotation.x = 1.19 if i < 2 else -1.15
	var parts: Array[Node3D] = [body, head, b["tail"]]
	parts.append_array(b["ears"])
	parts.append_array(legs)
	for j in head.get_children():
		if j.name == "hat":
			parts.append(j)
	return parts


## Use absolute time in seconds. Phase offsets distinguish the two rows and keep all four boars
## from hitting the same stroke together. The wave is at the shoulder, clear of the reins.
## The boars' places, a pair per row, each row ROW_STEP further ahead of the sleigh.
static func team_of(pairs: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for k in clampi(pairs, 1, 3):
		# each row a little higher, the team climbing ahead of the sleigh like the cartoons' reindeer
		var row := BOARS[2] - BOARS[0] + Vector3(0.0, 0.3, 0.0)
		out.append(BOARS[0] + row * float(k))
		out.append(BOARS[1] + row * float(k))
	return out


static func pose(rig: Dictionary, t: float) -> void:
	var float_joint: Node3D = rig["float_joint"]
	float_joint.position.y = 0.085 * sin(TAU * 0.85 * t)
	var wings: Array[MultiMesh] = rig["wings"]
	for side in wings.size():
		var s := -1.0 if side == 0 else 1.0
		var team: Array = rig.get("team", BOARS)
		for i in team.size():
			var beat := TAU * 3.0 * t + 0.30 * float(i % 2) + 1.05 * float(i / 2)
			var flap := 0.16 + 0.69 * sin(beat)
			var scs: Array = rig.get("scales", [])
			var k: float = float(scs[i]) if i < scs.size() else 1.0
			var pivot: Vector3 = team[i] + Vector3(0.265 * s, 0.86, 0.15) * k
			var basis := Basis(Vector3.BACK, s * flap).scaled_local(Vector3(0.86, 1.0, 1.0) * k)
			wings[side].set_instance_transform(i, Transform3D(basis, pivot))
	var wave: MeshInstance3D = rig["wave"]
	wave.rotation = Vector3(0.0, 0.16 * sin(TAU * 0.90 * t + 0.65), 0.18 + 0.34 * sin(TAU * 0.90 * t))


## Decode the authored sRGB palette for lighting. Vertex alpha controls emission on opaque faces.
static func _material() -> ShaderMaterial:
	if _shared_material == null:
		_shared_material = ShaderMaterial.new()
		var shader := Shader.new()
		shader.code = """shader_type spatial;
render_mode cull_disabled;
void fragment() {
	vec3 rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)),
		step(vec3(0.04045), COLOR.rgb));
	ALBEDO = rgb;
	EMISSION = rgb * (0.25 + 3.0 * (1.0 - COLOR.a));
	ROUGHNESS = 0.86;
	SPECULAR = 0.28;
}"""
		_shared_material.shader = shader
	return _shared_material


static func _add_mesh(parent: Node3D, label: String, mesh: ArrayMesh) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.material_override = _material()
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance


## The temporary template stays outside the tree. Fold each part's joint chain into its placement.
static func _template_transform(part: Node3D, template: Node3D) -> Transform3D:
	var result := Transform3D.IDENTITY
	var joint := part
	while joint != template:
		result = joint.transform * result
		joint = joint.get_parent() as Node3D
	return result


static func _append_part(st: SurfaceTool, part: Node3D, placement: Transform3D) -> void:
	var instance := part.get_child(0) as MeshInstance3D
	st.append_from(instance.mesh, 0, placement * instance.transform)


## Keep Boar's feather blocks and bake in a slight tip bend. The tiny y offsets separate adjacent
## coverts and primaries where the original boxes overlap on the same plane.
static func _wing_mesh(shoulder: Node3D, tip: Node3D, side: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner := shoulder.get_child(0) as Node3D
	_append_feathers(st, inner, inner.transform, side, false)
	var bend := Transform3D(Basis(Vector3.BACK, side * 0.17), tip.position)
	_append_feathers(st, tip, bend, side, true)
	return st.commit()


static func _append_feathers(st: SurfaceTool, part: Node3D, placement: Transform3D,
		side: float, outer: bool) -> void:
	var instance := part.get_child(0) as MeshInstance3D
	var arrays := instance.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	# Boar emits back, front, bottom, top, left and right quads in that order. Keep solid coverts
	# and spars, and use the double-sided top and exposed end of each thin flight feather.
	for block in floori(float(vertices.size()) / 36.0):
		var layer := Vector3(0, 0.0012 * float(block), 0)
		var blade := block > 0 and (outer or block % 2 == 0)
		var end_face := 0
		if outer and block >= 6:
			end_face = 4 if side < 0.0 else 5
		for face in 6:
			if blade and face != 3 and face != end_face:
				continue
			for corner in 6:
				var i := block * 36 + face * 6 + corner
				st.set_color(colors[i])
				st.set_normal(placement.basis * normals[i])
				st.add_vertex(placement * (vertices[i] + layer))


## A scooped red hull and two continuous, curled runners give the sleigh its side silhouette.
static func _draw_sleigh(st: SurfaceTool) -> void:
	var folk := _sleigh == "folk"
	var hull: Color = Color("#8b5a2b") if folk else DEEP_RED
	var hull_hi: Color = Color("#a8703a") if folk else RED
	var trim: Color = Color("#c8283a") if folk else GOLD
	var seat: Color = Color("#3d5a2c") if folk else SEAT_RED
	var iron: Color = Color("#2b2b2e") if folk else GOLD
	var wall_colors: Array[Color] = [
		hull, hull, hull_hi, trim, hull, seat, hull, trim, hull_hi, hull,
	]
	for i in range(1, HULL.size()):
		_join(st, _hull_ring(HULL[i - 1]), _hull_ring(HULL[i]), wall_colors)
	for index in [0, HULL.size() - 1]:
		var end: Vector4 = HULL[index]
		var center := Vector3(0, (end.z + end.w) * 0.5, end.x)
		_box(st, center, Vector3(end.y * 1.88, end.w - end.z - 0.025, 0.12), hull)
		_box(st, Vector3(0, end.w, end.x), Vector3(end.y * 2.0, 0.075, 0.14), trim)

	for side in [-1.0, 1.0]:
		var rim: Array[Vector3] = []
		for section in HULL:
			rim.append(Vector3((section.y - 0.012) * side, section.w, section.x))
		_rail(st, rim, 0.105, 0.07, trim)
		var runner: Array[Vector3] = []
		for point in RUNNER:
			runner.append(Vector3(side * 0.77, point.y, point.x))
		_rail(st, runner, 0.14, 0.105, iron)
		var post: Color = Color("#5e3a1c") if folk else BRASS
		_bar(st, Vector3(side * 0.77, 0.10, -4.08), Vector3(side * 0.68, 0.55, -3.84), 0.15, 0.16, post)
		_bar(st, Vector3(side * 0.77, 0.10, -2.13), Vector3(side * 0.64, 0.60, -2.39), 0.15, 0.16, post)
		for stud in [Vector2(-4.22, 0.080), Vector2(-2.06, 0.073), Vector2(-1.13, 0.44)]:
			_box(st, Vector3(side * 0.842, stud.y, stud.x), Vector3(0.052, 0.10, 0.11), STUD_GLOW,
				Basis(Vector3.RIGHT, PI * 0.25))

		# A painted diamond and two gold pinheads on the broad side panel.
		var panel := Basis(Vector3.RIGHT, PI * 0.25) * Basis(Vector3.UP, side * PI * 0.5)
		if folk:
			# a painted folk flower (parzenica-like): a yellow heart, red, blue and green petals
			var flat := Basis(Vector3.UP, side * PI * 0.5)
			for z in [-3.75, -3.0]:
				var c := Vector3(side * 1.006, 0.72, z)
				for k in 6:
					var a := TAU * float(k) / 6.0
					var petal: Color = [Color("#d8352f"), Color("#2f6fb8"), Color("#e8b030")][k % 3]
					_mark(st, c + Vector3(0, sin(a) * 0.12, cos(a) * 0.12), Vector2(0.11, 0.11), petal, flat)
				_mark(st, c + Vector3(side * 0.003, 0, 0), Vector2(0.09, 0.09), Color("#fff4e3"), flat)
		else:
			_mark(st, Vector3(side * 1.006, 0.727, -3.45), Vector2(0.23, 0.23), GOLD, panel)
			_mark(st, Vector3(side * 1.008, 0.727, -3.45), Vector2(0.12, 0.12), DEEP_RED, panel)
			for z in [-3.70, -3.20]:
				_mark(st, Vector3(side * 1.006, 0.727, z), Vector2(0.065, 0.065), GOLD, panel)

	_box(st, Vector3(0, 0.81, -2.96), Vector3(1.35, 0.27, 0.48), seat)
	_box(st, Vector3(0, 1.00, -3.24), Vector3(1.32, 0.50, 0.18), hull, Basis(Vector3.RIGHT, 0.16))
	_box(st, Vector3(0, 1.25, -3.28), Vector3(1.33, 0.09, 0.19), trim, Basis(Vector3.RIGHT, 0.16))
	_box(st, Vector3(0, 0.63, -2.16), Vector3(1.20, 0.17, 0.55), hull)
	if folk:
		# a sheepskin over the seat back and a carved prow curling up in front
		_box(st, Vector3(0, 1.30, -3.20), Vector3(1.10, 0.10, 0.40), Color("#efe4cc"), Basis(Vector3.RIGHT, 0.16))
		var wood := Color("#6b4226")
		var prow: Array[Vector3] = [Vector3(0, 1.10, -1.45), Vector3(0, 1.55, -1.25), Vector3(0, 1.95, -1.30),
			Vector3(0, 2.10, -1.52), Vector3(0, 2.00, -1.72), Vector3(0, 1.84, -1.66)]
		for i in range(1, prow.size()):
			_bar(st, prow[i - 1], prow[i], 0.16, 0.16, wood)
		_box(st, Vector3(0, 1.55, -1.25), Vector3(0.20, 0.12, 0.10), Color("#d8352f"))
	_draw_lantern(st)
	_draw_sack(st)


static func _hull_ring(section: Vector4) -> Array[Vector3]:
	var w := section.y
	var b := section.z
	var top := section.w
	var z := section.x
	return [
		Vector3(-w + 0.14, b, z), Vector3(w - 0.14, b, z),
		Vector3(w, b + 0.14, z), Vector3(w, top, z), Vector3(w - 0.10, top, z),
		Vector3(w - 0.12, b + 0.15, z), Vector3(-w + 0.12, b + 0.15, z),
		Vector3(-w + 0.10, top, z), Vector3(-w, top, z), Vector3(-w, b + 0.14, z),
	]


## The raised lantern has a gold roof and opaque amber glass, readable from above and either side.
static func _draw_lantern(st: SurfaceTool) -> void:
	_box(st, Vector3(0, 1.23, -1.54), Vector3(0.36, 0.13, 0.34), BRASS)
	_box(st, Vector3(0, 1.42, -1.52), Vector3(0.25, 0.29, 0.25), Color(1.0, 0.65, 0.28, 0.14))
	for side in [-1.0, 1.0]:
		for end in [-1.0, 1.0]:
			_box(st, Vector3(side * 0.127, 1.42, -1.52 + end * 0.127), Vector3(0.043, 0.33, 0.043), BRASS)
	_taper(st, Vector3(0, 1.60, -1.52), Vector2(0.34, 0.34), Vector2(0.14, 0.14), 0.13, GOLD,
		Basis(Vector3.RIGHT, -PI * 0.5))
	_box(st, Vector3(0, 1.69, -1.52), Vector3(0.09, 0.06, 0.09), BRASS)


## Chamfered burlap and three ribboned boxes break up the back of the sleigh at toy scale.
static func _draw_sack(st: SurfaceTool) -> void:
	var burlap := Color("#a26b46")
	_stack(st, [
		Vector4(0.68, 1.03, 0.73, -3.98), Vector4(0.88, 1.48, 1.02, -4.00),
		Vector4(1.22, 1.38, 0.97, -4.01), Vector4(1.49, 0.95, 0.66, -4.05),
	], burlap, Color("#6b432e"))
	_stack(st, [
		Vector4(1.42, 0.94, 0.64, -4.05), Vector4(1.54, 1.03, 0.73, -4.05),
	], Color("#c18b58"), Color("#65412e"))
	_bar(st, Vector3(-0.49, 1.44, -3.87), Vector3(-0.52, 1.23, -3.70), 0.055, 0.055, GOLD)
	_gift(st, Vector3(-0.25, 1.62, -4.10), Vector3(0.43, 0.48, 0.42), Color("#3b9b76"), FUR, -0.19)
	_gift(st, Vector3(0.22, 1.56, -3.92), Vector3(0.44, 0.37, 0.42), Color("#438fba"), GOLD, 0.24)
	_gift(st, Vector3(0.18, 1.66, -4.33), Vector3(0.30, 0.52, 0.27), Color("#cf4e59"), FUR, -0.16)


static func _gift(st: SurfaceTool, c: Vector3, size: Vector3, paper: Color, ribbon: Color,
		yaw: float) -> void:
	var basis := Basis(Vector3.UP, yaw)
	_box(st, c, size, paper, basis)
	_box(st, c, Vector3(size.x * 0.20, size.y + 0.018, size.z + 0.018), ribbon, basis)
	_box(st, c, Vector3(size.x + 0.021, size.y + 0.026, size.z * 0.18), ribbon, basis)
	for side in [-1.0, 1.0]:
		var offset := Vector3(side * 0.060, size.y * 0.5 + 0.040, 0)
		_box(st, c + basis * offset, Vector3(0.115, 0.055, 0.07), ribbon,
			basis * Basis(Vector3.BACK, side * 0.35))


## Give the seated driver a big chudik head, rosy cheeks and a beard that reads in profile.
static func _draw_santa(st: SurfaceTool) -> void:
	var coat: Color = _cos[0]
	var sleeve: Color = _cos[1]
	var trim: Color = _cos[2]
	var belt: Color = _cos[3]
	var mitt: Color = _cos[4]
	for side in [-1.0, 1.0]:
		var x: float = 0.24 * side
		_bar(st, Vector3(x, 0.99, -2.98), Vector3(x, 0.96, -2.45), 0.32, 0.27, coat)
		_bar(st, Vector3(x, 1.00, -2.45), Vector3(x, 0.76, -2.33), 0.27, 0.25, sleeve)
		_box(st, Vector3(x, 0.80, -2.28), Vector3(0.28, 0.14, 0.24), trim)
		_box(st, Vector3(x, 0.78, -2.15), Vector3(0.30, 0.17, 0.35), BOOT)
		_box(st, Vector3(x, 0.716, -2.15), Vector3(0.316, 0.055, 0.36), LEATHER)
	# a round belly (Codex: 0.74 -> 0.88 wide, deeper), the buckle forward and bigger
	if _santa == "grandpa":
		# Dziadek: a slim long coat to the boots, fur hem, a long beard over the belt (_draw_face)
		_taper(st, Vector3(0, 1.25, -2.96), Vector2(0.70, 0.56), Vector2(0.62, 0.50), 0.60,
			coat, Basis(Vector3.RIGHT, -PI * 0.5))
		_box(st, Vector3(0, 0.86, -2.90), Vector3(0.80, 0.26, 0.66), coat)
		_box(st, Vector3(0, 0.74, -2.89), Vector3(0.84, 0.08, 0.68), trim)
		_box(st, Vector3(0, 1.12, -2.96), Vector3(0.72, 0.10, 0.58), belt)
		_box(st, Vector3(0, 1.25, -2.666), Vector3(0.10, 0.62, 0.05), trim)
		_box(st, Vector3(0, 1.53, -2.96), Vector3(0.58, 0.12, 0.48), trim)
	else:
		_taper(st, Vector3(0, 1.23, -2.96), Vector2(0.88, 0.66), Vector2(0.70, 0.56), 0.56,
			coat, Basis(Vector3.RIGHT, -PI * 0.5))
		_box(st, Vector3(0, 0.99, -2.95), Vector3(0.90, 0.10, 0.68), trim)
		_box(st, Vector3(0, 1.16, -2.96), Vector3(0.89, 0.12, 0.67), belt)
		_box(st, Vector3(0, 1.17, -2.615), Vector3(0.28, 0.19, 0.065), GOLD)
		_box(st, Vector3(0, 1.17, -2.578), Vector3(0.15, 0.08, 0.028), belt.darkened(0.3))
		_box(st, Vector3(0, 1.31, -2.66), Vector3(0.095, 0.16, 0.055), trim)
		_box(st, Vector3(0, 1.51, -2.96), Vector3(0.64, 0.13, 0.52), trim)
	_draw_face(st)
	_draw_headwear(st)

	var elbow := Vector3(-0.46, 1.26, -2.73)
	_bar(st, Vector3(-0.33, 1.46, -2.99), elbow, 0.27, 0.27, coat)
	_bar(st, elbow, Vector3(-0.44, 1.35, -2.43), 0.225, 0.225, sleeve)
	_box(st, Vector3(-0.44, 1.35, -2.43), Vector3(0.27, 0.26, 0.13), trim)
	_box(st, REIN_HAND, Vector3(0.24, 0.22, 0.24), mitt)
	_box(st, REIN_HAND + Vector3(0.112, 0.04, 0.028), Vector3(0.10, 0.12, 0.12), mitt.darkened(0.2))
	if _kind == "bishop":
		# the golden crozier stood in the sleigh at his right, its crook over his head
		var g := GOLD
		_bar(st, Vector3(0.62, 0.70, -2.80), Vector3(0.62, 2.55, -2.80), 0.08, 0.08, g)
		_bar(st, Vector3(0.62, 2.55, -2.80), Vector3(0.70, 2.74, -2.80), 0.08, 0.08, g)
		_bar(st, Vector3(0.70, 2.74, -2.80), Vector3(0.88, 2.78, -2.80), 0.08, 0.08, g)
		_bar(st, Vector3(0.88, 2.78, -2.80), Vector3(0.95, 2.62, -2.80), 0.08, 0.08, g)
		_bar(st, Vector3(0.95, 2.62, -2.80), Vector3(0.86, 2.52, -2.80), 0.08, 0.08, g)
	if _kind == "turbo":
		# a long yellow scarf streaming back over the sack
		var y := Color("#f4c430")
		_box(st, Vector3(0, 1.56, -2.96), Vector3(0.66, 0.12, 0.56), y)
		_bar(st, Vector3(0.18, 1.56, -3.22), Vector3(0.34, 1.72, -3.80), 0.20, 0.05, y)
		_bar(st, Vector3(0.34, 1.72, -3.80), Vector3(0.28, 1.60, -4.45), 0.20, 0.05, y.darkened(0.06))
		_box(st, Vector3(0.28, 1.60, -4.47), Vector3(0.22, 0.05, 0.08), Color("#d8352f"))


static func _draw_face(st: SurfaceTool) -> void:
	_taper(st, Vector3(0, 1.80, -2.96), Vector2(0.51, 0.42), Vector2(0.57, 0.41), 0.47, SKIN)
	_box(st, Vector3(0, 1.76, -3.112), Vector3(0.56, 0.34, 0.20), FUR_SHADE)
	for side in [-1.0, 1.0]:
		_box(st, Vector3(side * 0.258, 1.755, -2.96), Vector3(0.13, 0.23, 0.28), FUR)
		_mark(st, Vector3(side * 0.209, 1.781, -2.719), Vector2(0.12, 0.094), ROSE)
		_mark(st, Vector3(side * 0.122, 1.850, -2.719), Vector2(0.11, 0.11), FUR)
		_mark(st, Vector3(side * 0.114, 1.848, -2.716), Vector2(0.075, 0.085), BOOT)
		_box(st, Vector3(side * 0.133, 1.952, -2.709), Vector3(0.135, 0.050, 0.045), FUR,
			Basis(Vector3.BACK, side * 0.10))

	if _santa == "grandpa":
		# a long beard to the belt, a forked tip, round gold glasses, bushy brows
		_taper(st, Vector3(0, 1.36, -2.735), Vector2(0.20, 0.16), Vector2(0.56, 0.28), 0.72, FUR,
			Basis(Vector3.RIGHT, -PI * 0.5))
		for side in [-1.0, 1.0]:
			_box(st, Vector3(side * 0.05, 0.99, -2.70), Vector3(0.09, 0.12, 0.10), FUR_SHADE,
				Basis(Vector3.BACK, side * 0.25))
			var e := Vector3(side * 0.118, 1.850, -2.700)
			for k in 4:
				var a := k * PI * 0.5
				var o := Vector3(cos(a), sin(a), 0) * 0.075
				_box(st, e + o, Vector3(0.03 if k % 2 == 0 else 0.16, 0.16 if k % 2 == 0 else 0.03, 0.02), GOLD)
			_box(st, Vector3(side * 0.13, 1.975, -2.70), Vector3(0.19, 0.07, 0.06), FUR)
		_box(st, Vector3(0, 1.855, -2.700), Vector3(0.09, 0.025, 0.02), GOLD)
	else:
		_taper(st, Vector3(0, 1.606, -2.750), Vector2(0.31, 0.23), Vector2(0.56, 0.29), 0.40, FUR,
			Basis(Vector3.RIGHT, -PI * 0.5))
		_box(st, Vector3(0.0, 1.47, -2.67), Vector3(0.18, 0.16, 0.12), FUR)
	# a smile: a wide dark mouth with a pink tongue, the corners up
	_box(st, Vector3(0.0, 1.676, -2.593), Vector3(0.17, 0.06, 0.04), LEATHER)
	_box(st, Vector3(0.0, 1.664, -2.588), Vector3(0.10, 0.03, 0.04), ROSE)
	for side in [-1.0, 1.0]:
		_box(st, Vector3(side * 0.095, 1.70, -2.595), Vector3(0.04, 0.05, 0.04), LEATHER)
		_box(st, Vector3(side * 0.12, 1.735, -2.579), Vector3(0.25, 0.095, 0.12), FUR,
			Basis(Vector3.BACK, -side * 0.35))
	_box(st, Vector3(0, 1.787, -2.604), Vector3(0.16, 0.114, 0.18), SKIN)
	_box(st, Vector3(0, 1.797, -2.510), Vector3(0.108, 0.062, 0.025), ROSE)


## The headwear that tells the poll's Santas apart at story size.
static func _draw_headwear(st: SurfaceTool) -> void:
	match _kind:
		"bishop":
			# a tall red mitre with gold bands, a gold cross at the front
			var red := Color("#c8283a")
			_box(st, Vector3(0, 2.03, -2.96), Vector3(0.62, 0.10, 0.54), GOLD)
			_taper(st, Vector3(0, 2.36, -2.96), Vector2(0.58, 0.46), Vector2(0.22, 0.40), 0.56, red,
				Basis(Vector3.RIGHT, -PI * 0.5))
			_box(st, Vector3(0, 2.36, -2.735), Vector3(0.08, 0.52, 0.03), GOLD)
			_box(st, Vector3(0, 2.40, -2.725), Vector3(0.24, 0.07, 0.03), GOLD)
			_box(st, Vector3(0, 2.66, -2.96), Vector3(0.10, 0.10, 0.10), GOLD)
		"tram":
			# a Warsaw tram driver's navy peaked cap with a gold badge
			var navy := Color("#24304f")
			_box(st, Vector3(0, 2.06, -2.96), Vector3(0.60, 0.20, 0.54), navy)
			_box(st, Vector3(0, 2.19, -2.97), Vector3(0.68, 0.07, 0.62), navy.lightened(0.08))
			_box(st, Vector3(0, 1.985, -2.62), Vector3(0.54, 0.04, 0.22), Color("#15161a"),
				Basis(Vector3.RIGHT, 0.18))
			_box(st, Vector3(0, 2.08, -2.685), Vector3(0.62, 0.05, 0.02), GOLD)
			_box(st, Vector3(0, 2.12, -2.675), Vector3(0.12, 0.10, 0.03), Color("#d8352f"))
		"turbo":
			# a leather flying helmet, ear flaps and big goggles pushed up on the forehead
			var brown := Color("#6a4426")
			_box(st, Vector3(0, 2.07, -2.97), Vector3(0.62, 0.26, 0.56), brown)
			for side in [-1.0, 1.0]:
				_box(st, Vector3(side * 0.30, 1.86, -2.96), Vector3(0.08, 0.30, 0.26), brown)
				_box(st, Vector3(side * 0.13, 2.05, -2.69), Vector3(0.22, 0.18, 0.05), GOLD)
				_box(st, Vector3(side * 0.13, 2.05, -2.665), Vector3(0.16, 0.12, 0.03), Color("#8fd0f0"))
			_box(st, Vector3(0, 2.05, -2.70), Vector3(0.62, 0.05, 0.02), Color("#2a1d14"))
		_:
			# Codex: a taller crown, a proper fold down and a bigger pompom
			var hat := Basis(Vector3.BACK, 0.12)
			_box(st, Vector3(-0.025, 2.005, -2.959), Vector3(0.68, 0.13, 0.56), FUR, hat)
			_taper(st, Vector3(-0.07, 2.22, -2.97), Vector2(0.585, 0.48), Vector2(0.30, 0.27), 0.32,
				(_cos[0] if _santa == "grandpa" else COAT_RED), hat * Basis(Vector3.RIGHT, -PI * 0.5))
			_bar(st, Vector3(-0.12, 2.36, -2.97), Vector3(-0.40, 2.30, -2.80), 0.22, 0.24, _cos[0] if _santa == "grandpa" else RED)
			if _santa == "grandpa":
				# the same classic hat, its tip flopping long down to the shoulder
				_bar(st, Vector3(-0.40, 2.30, -2.80), Vector3(-0.50, 1.98, -2.76), 0.17, 0.19, _cos[0])
				_bar(st, Vector3(-0.50, 1.98, -2.76), Vector3(-0.52, 1.78, -2.80), 0.13, 0.15, _cos[0])
				_box(st, Vector3(-0.52, 1.70, -2.80), Vector3(0.26, 0.26, 0.26), FUR)
			else:
				_bar(st, Vector3(-0.40, 2.30, -2.80), Vector3(-0.47, 2.12, -2.74), 0.18, 0.20, RED)
				_box(st, Vector3(-0.48, 2.05, -2.73), Vector3(0.30, 0.30, 0.30), FUR)


static func _wave_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Codex: the mitten higher and further out, a big thumb, a thick cuff
	var elbow := Vector3(0.32, 0.12, -0.04)
	var wrist := Vector3(0.56, 0.58, -0.06)
	_bar(st, Vector3(-0.10, -0.04, 0.0), elbow, 0.27, 0.29, _cos[0])
	_bar(st, elbow, wrist, 0.235, 0.25, _cos[1])
	_bar(st, wrist - Vector3(0.03, 0.06, 0), wrist + Vector3(0.025, 0.07, 0), 0.30, 0.30, _cos[2])
	var palm := Basis(Vector3.BACK, -0.34)
	_box(st, Vector3(0.61, 0.74, -0.060), Vector3(0.27, 0.27, 0.17), _cos[4], palm)
	_box(st, Vector3(0.46, 0.73, -0.047), Vector3(0.14, 0.15, 0.14), _cos[4].darkened(0.15),
		Basis(Vector3.BACK, 0.30))
	return st.commit()


## Closed shoulder straps feed two tandem traces, with the reins gathered in Santa's mitten.
static func _draw_tack(st: SurfaceTool, team: Array[Vector3], scales: Array[float]) -> void:
	for side in 2:
		var s := -1.0 if side == 0 else 1.0
		var rear := team[side]
		var rear_eye := rear + Vector3(-s * 0.336, 0.60, 0.29) * scales[side]
		var hitch := Vector3(s * 0.38, 1.19, -1.52)
		_trace(st, REIN_HAND + Vector3(s * 0.047, 0, 0.07), hitch, 0.065)
		_trace(st, hitch, rear_eye, 0.09)
		for k in range(side + 2, team.size(), 2):
			var back_eye := team[k - 2] + Vector3(-s * 0.336, 0.60, 0.29) * scales[k - 2]
			var lead_eye := team[k] + Vector3(-s * 0.336, 0.60, 0.29) * scales[k]
			_trace(st, back_eye, lead_eye, 0.09)
		_box(st, hitch, Vector3(0.13, 0.14, 0.19), GOLD)
	for i in team.size():
		var origin := team[i]
		var k := scales[i]
		_box(st, origin + Vector3(0, 0.914, 0.29) * k, Vector3(0.625, 0.075, 0.13) * k, LEATHER)
		_box(st, origin + Vector3(0, 0.296, 0.29) * k, Vector3(0.63, 0.075, 0.13) * k, LEATHER)
		for side in [-1.0, 1.0]:
			_box(st, origin + Vector3(side * 0.314, 0.60, 0.29) * k, Vector3(0.070, 0.62, 0.13) * k, LEATHER)
			_box(st, origin + Vector3(side * 0.348, 0.60, 0.29) * k, Vector3(0.045, 0.14, 0.15) * k, GOLD)
			_box(st, origin + Vector3(side * 0.347, 0.76, 0.29) * k, Vector3(0.035, 0.07, 0.075) * k, GOLD)


static func _trace(st: SurfaceTool, start: Vector3, end: Vector3, width: float) -> void:
	var droop := start.lerp(end, 0.5) + Vector3(0, -0.08, 0)
	_rail(st, [start, droop, end], width, width * 0.71, LEATHER)


## A rectangular sweep shares its joints, so the rail silhouette has crisp corners and no seams.
static func _rail(st: SurfaceTool, path: Array[Vector3], width: float, height: float, color: Color) -> void:
	var previous: Array[Vector3] = []
	var colors: Array[Color] = [color.darkened(0.18), color, color.lightened(0.10), color]
	for i in path.size():
		var tangent := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var v := tangent.cross(Vector3.RIGHT).normalized()
		var u := v.cross(tangent)
		var ring := _rectangle(path[i], u * width * 0.5, v * height * 0.5)
		if i == 0:
			_quad(st, ring[3], ring[2], ring[1], ring[0], color)
		else:
			_join(st, previous, ring, colors)
		previous = ring
	_quad(st, previous[0], previous[1], previous[2], previous[3], color)


## A short stack of chamfered rings makes soft forms from large flat faces.
static func _stack(st: SurfaceTool, sections: Array[Vector4], color: Color, cap: Color,
		x := 0.0) -> void:
	var previous: Array[Vector3] = []
	for i in sections.size():
		var section := sections[i]
		var w := section.y * 0.5
		var d := section.z * 0.5
		var z := section.w
		var y := section.x
		var ring: Array[Vector3] = [
			Vector3(x - w * 0.65, y, z + d), Vector3(x + w * 0.65, y, z + d),
			Vector3(x + w, y, z + d * 0.50), Vector3(x + w, y, z - d * 0.50),
			Vector3(x + w * 0.65, y, z - d), Vector3(x - w * 0.65, y, z - d),
			Vector3(x - w, y, z - d * 0.50), Vector3(x - w, y, z + d * 0.50),
		]
		if i == 0:
			for k in range(1, ring.size() - 1):
				_triangle(st, ring[0], ring[k + 1], ring[k], color)
		else:
			_join(st, previous, ring, [color])
		previous = ring
	for k in range(1, previous.size() - 1):
		_triangle(st, previous[0], previous[k], previous[k + 1], cap)


static func _bar(st: SurfaceTool, a: Vector3, b: Vector3, width: float, height: float, color: Color) -> void:
	var delta := b - a
	var basis := Basis.looking_at(delta, Vector3.UP, true)
	_box(st, (a + b) * 0.5, Vector3(width, height, delta.length()), color, basis)


static func _box(st: SurfaceTool, c: Vector3, size: Vector3, color: Color, basis := Basis.IDENTITY) -> void:
	var face := Vector2(size.x, size.y)
	_taper(st, c, face, face, size.z, color, basis)


static func _taper(st: SurfaceTool, c: Vector3, back: Vector2, front: Vector2, length: float,
		color: Color, basis := Basis.IDENTITY) -> void:
	var u := basis.x * 0.5
	var v := basis.y * 0.5
	var d := basis.z * length * 0.5
	var a := _rectangle(c - d, u * back.x, v * back.y)
	var b := _rectangle(c + d, u * front.x, v * front.y)
	_join(st, a, b, [color])
	_quad(st, a[3], a[2], a[1], a[0], color)
	_quad(st, b[0], b[1], b[2], b[3], color)


static func _rectangle(c: Vector3, u: Vector3, v: Vector3) -> Array[Vector3]:
	return [c - u - v, c + u - v, c + u + v, c - u + v]


static func _mark(st: SurfaceTool, c: Vector3, size: Vector2, color: Color,
		basis := Basis.IDENTITY) -> void:
	var ring := _rectangle(c, basis.x * size.x * 0.5, basis.y * size.y * 0.5)
	_quad(st, ring[0], ring[1], ring[2], ring[3], color)


static func _join(st: SurfaceTool, a: Array[Vector3], b: Array[Vector3], colors: Array[Color]) -> void:
	for i in a.size():
		var j := (i + 1) % a.size()
		_quad(st, a[i], a[j], b[j], b[i], colors[i % colors.size()])


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_triangle(st, a, b, c, color)
	_triangle(st, a, c, d, color)


static func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	var normal := (b - a).cross(c - a).normalized()
	var shade := 0.90 + 0.15 * normal.y
	st.set_color(Color(color.r * shade, color.g * shade, color.b * shade, color.a))
	st.set_normal(normal)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
