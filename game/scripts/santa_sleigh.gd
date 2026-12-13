extends RefCounted
## Święty Mikołaj and four of Warsaw's flying dziki, facing local +Z.
## The joined sleigh and team move as one so the traces stay taut. Only the wings and wave get
## separate render instances, keeping the whole Christmas delivery to four surfaces per pass.

const BOAR := preload("res://scripts/boar.gd")
const RED := Color("#c41f32")
const COAT_RED := Color("#ef353c")
const DEEP_RED := Color("#8f162c")
const WINE_RED := Color("#651021")
const SEAT_RED := Color("#471b34")
const GOLD := Color("#f2b949")
const GOLD_DARK := Color("#c6862a")
const BRASS := Color("#a86a2f")
const STUD_GLOW := Color(1.0, 0.72, 0.30, 0.42)
const LEATHER := Color("#35272d")
const BOOT := Color("#231d26")
const FUR := Color("#fff6e8")
const FUR_SHADE := Color("#e3d6ce")
const SKIN := Color("#f2ab8a")
const SKIN_SHADE := Color("#df8f72")
const ROSE := Color("#e36e6b")
const EYE_DARK := Color("#18131b")
const FOLK_WOOD := Color("#9d6836")
const FOLK_WOOD_HI := Color("#bb844b")
const FOLK_WOOD_DARK := Color("#693f1e")
const FOLK_IRON := Color("#2b2e35")
const FOLK_RED := Color("#d62b34")
const FOLK_BLUE := Color("#2667b8")
const FOLK_GREEN := Color("#2c884b")
const FOLK_YELLOW := Color("#f0bc38")
const SHEEP := Color("#f4ebda")
const SHEEP_SHADE := Color("#dcd0ba")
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
const WAVE_SHOULDER := Vector3(0.32, 1.54, -2.96)
const BOARS: Array[Vector3] = [
	Vector3(-1.43, 0.47, 0.56), Vector3(1.43, 0.47, 0.56),
	Vector3(-1.49, 0.63, 3.54), Vector3(1.49, 0.63, 3.54),
]
## Royal storybook hull: z, half-width at waist, bottom height, flared top rim height.
const HULL: Array[Vector4] = [
	Vector4(-4.88, 0.70, 0.92, 1.72), Vector4(-4.72, 0.84, 0.68, 1.66),
	Vector4(-4.48, 0.96, 0.52, 1.54), Vector4(-4.12, 1.03, 0.45, 1.36),
	Vector4(-3.68, 1.04, 0.43, 1.14), Vector4(-3.18, 1.01, 0.43, 0.92),
	Vector4(-2.65, 0.95, 0.44, 0.91), Vector4(-2.18, 0.85, 0.50, 1.05),
	Vector4(-1.80, 0.71, 0.63, 1.24), Vector4(-1.52, 0.56, 0.82, 1.43),
	Vector4(-1.33, 0.45, 1.06, 1.53),
]
## Folk góral wooden sleigh hull: slightly straighter plank walls, higher rear gable, same hitch.
const FOLK_HULL: Array[Vector4] = [
	Vector4(-4.82, 0.74, 0.78, 1.62), Vector4(-4.62, 0.86, 0.58, 1.56),
	Vector4(-4.36, 0.95, 0.48, 1.45), Vector4(-3.98, 1.00, 0.45, 1.29),
	Vector4(-3.54, 1.01, 0.44, 1.11), Vector4(-3.06, 0.99, 0.44, 0.95),
	Vector4(-2.58, 0.94, 0.45, 0.95), Vector4(-2.14, 0.85, 0.50, 1.06),
	Vector4(-1.78, 0.72, 0.62, 1.20), Vector4(-1.52, 0.58, 0.78, 1.34),
	Vector4(-1.36, 0.48, 0.96, 1.42),
]
## Iconic storybook royal runner: upturned rear tail, long glide, grand spiral front loop.
const RUNNER: Array[Vector2] = [
	Vector2(-5.02, 0.40), Vector2(-4.86, 0.24), Vector2(-4.62, 0.12),
	Vector2(-4.32, 0.08), Vector2(-2.15, 0.08), Vector2(-1.72, 0.12),
	Vector2(-1.34, 0.24), Vector2(-1.04, 0.44), Vector2(-0.88, 0.68),
	Vector2(-0.88, 0.92), Vector2(-1.02, 1.10), Vector2(-1.24, 1.14),
	Vector2(-1.42, 1.02), Vector2(-1.46, 0.84), Vector2(-1.34, 0.72),
	Vector2(-1.19, 0.74),
]
## Forged iron highland runner: sturdy sled shoe with tighter blacksmith curl at front.
const FOLK_RUNNER: Array[Vector2] = [
	Vector2(-4.92, 0.30), Vector2(-4.72, 0.14), Vector2(-4.42, 0.08),
	Vector2(-2.10, 0.08), Vector2(-1.68, 0.13), Vector2(-1.34, 0.26),
	Vector2(-1.08, 0.46), Vector2(-0.96, 0.70), Vector2(-1.00, 0.92),
	Vector2(-1.16, 1.02), Vector2(-1.34, 0.96), Vector2(-1.38, 0.80),
	Vector2(-1.26, 0.72),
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


## Wing beat (Hz) and swing (rad); the reel slows them (F 13 Dec: calmer, organic flight).
static var beat_hz := 3.0
static var beat_amp := 0.69


static func pose(rig: Dictionary, t: float) -> void:
	var float_joint: Node3D = rig["float_joint"]
	float_joint.position.y = 0.085 * sin(TAU * 0.85 * t)
	var wings: Array[MultiMesh] = rig["wings"]
	for side in wings.size():
		var s := -1.0 if side == 0 else 1.0
		var team: Array = rig.get("team", BOARS)
		for i in team.size():
			var beat := TAU * beat_hz * t + 0.30 * float(i % 2) + 1.05 * float(i / 2)
			var flap := 0.16 + beat_amp * sin(beat)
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


## Swan-curved storybook royal sleigh or carved wooden Polish góral folk sleigh.
static func _draw_sleigh(st: SurfaceTool) -> void:
	var folk := _sleigh == "folk"
	var sections: Array[Vector4] = FOLK_HULL if folk else HULL
	var hull: Color = FOLK_WOOD if folk else DEEP_RED
	var hull_hi: Color = FOLK_WOOD_HI if folk else RED
	var hull_lo: Color = FOLK_WOOD_DARK if folk else WINE_RED
	var trim: Color = FOLK_WOOD_DARK if folk else GOLD
	var seat: Color = Color("#4d321c") if folk else SEAT_RED
	var runner_col: Color = FOLK_IRON if folk else GOLD

	# 14-point flared hull cross-section colors (outer bottom -> outer right -> rim -> inner -> outer left).
	var wall_colors: Array[Color] = [
		hull_lo, hull_lo, hull, hull_hi, trim, hull, seat, seat, seat, hull, trim, hull_hi, hull, hull_lo,
	]
	for i in range(1, sections.size()):
		_join(st, _hull_ring(sections[i - 1]), _hull_ring(sections[i]), wall_colors)

	# Closed shaped end bulkheads (rear transom & front dashboard) matching the curved ring.
	_hull_cap(st, sections[0], hull, hull_hi, true)
	_hull_cap(st, sections[sections.size() - 1], hull, hull_hi, false)

	# Hitch crossbar at the exact _draw_tack anchor z=-1.52, y=1.19 so traces mount solidly.
	_tube(st, [Vector3(-0.56, 1.19, -1.52), Vector3(0.0, 1.19, -1.50), Vector3(0.56, 1.19, -1.52)],
		[0.055, 0.055, 0.055], FOLK_IRON if folk else BRASS, 6)

	if folk:
		_draw_folk_details(st, sections, runner_col)
	else:
		_draw_royal_details(st, sections, runner_col)

	# Footwell floorboard (tucked cleanly inside the curved hull bowl) & padded bench seat.
	_box(st, Vector3(0, 0.62, -2.38), Vector3(1.04, 0.10, 0.74), hull_lo)
	_bevel_box(st, Vector3(0, 0.82, -2.96), Vector3(1.28, 0.24, 0.56), 0.06, seat)
	# Rolled front bolster on the bench seat.
	_tube(st, [Vector3(-0.62, 0.88, -2.68), Vector3(0.0, 0.89, -2.67), Vector3(0.62, 0.88, -2.68)],
		[0.092, 0.098, 0.092], seat.lightened(0.10), 6)
	# Padded curved backrest behind Santa.
	var back_tilt := Basis(Vector3.RIGHT, 0.16)
	_bevel_box(st, Vector3(0, 1.08, -3.28), Vector3(1.24, 0.54, 0.18), 0.05, seat, back_tilt)
	_bevel_box(st, Vector3(0, 1.35, -3.33), Vector3(1.28, 0.10, 0.20), 0.03,
		FOLK_WOOD_DARK if folk else GOLD, back_tilt)

	if folk:
		_draw_sheepskin(st)

	_draw_lantern(st)
	_draw_sack(st)


## Flared royal scrolls, gold rim, embossed gold stars, curved S-scroll struts, and looped runners.
static func _draw_royal_details(st: SurfaceTool, sections: Array[Vector4], runner_col: Color) -> void:
	var flare := 1.07
	# Front swan-neck scroll curling backward over the prow, seamlessly meeting top rim.
	var front_scroll: Array[Vector2] = [
		Vector2(-1.33, 1.53), Vector2(-1.18, 1.60), Vector2(-1.12, 1.70),
		Vector2(-1.22, 1.80), Vector2(-1.40, 1.80), Vector2(-1.50, 1.68),
		Vector2(-1.42, 1.58),
	]
	_scroll_hood(st, front_scroll, 0.48, DEEP_RED, GOLD)

	# High scalloped rear crown crest curling gently back behind the toy sack.
	var rear_scroll: Array[Vector2] = [
		Vector2(-4.88, 1.72), Vector2(-5.00, 1.82), Vector2(-5.06, 1.92),
		Vector2(-4.95, 2.00), Vector2(-4.81, 1.96), Vector2(-4.77, 1.85),
	]
	_scroll_hood(st, rear_scroll, 0.75, DEEP_RED, GOLD)

	# Under-carriage crossbars tying left and right runners together.
	for z in [-4.05, -2.35]:
		_tube(st, [Vector3(-0.78, 0.26, z), Vector3(0.0, 0.30, z), Vector3(0.78, 0.26, z)],
			[0.055, 0.06, 0.055], GOLD_DARK, 6)

	for side in [-1.0, 1.0]:
		# Continuous bold gold top rim rail following the entire S-curve.
		var rim: Array[Vector3] = []
		var rim_r: Array[float] = []
		for sec in sections:
			rim.append(Vector3(side * sec.y * flare, sec.w + 0.02, sec.x))
			rim_r.append(0.068)
		_tube(st, rim, rim_r, GOLD, 6)

		# Lower gold accent molding along the side belly.
		var mold: Array[Vector3] = []
		var mold_r: Array[float] = []
		for i in range(1, sections.size() - 1):
			var sec: Vector4 = sections[i]
			var h := sec.w - sec.z
			mold.append(Vector3(side * sec.y * 0.95, sec.z + h * 0.24, sec.x))
			mold_r.append(0.036)
		_tube(st, mold, mold_r, GOLD_DARK, 6)

		# Gold side scroll bosses at front prow and rear crest.
		_ellipsoid(st, Vector3(side * 0.50, 1.67, -1.34), Vector3(0.06, 0.13, 0.13), GOLD, 6, 4)
		_ellipsoid(st, Vector3(side * 0.54, 1.67, -1.34), Vector3(0.03, 0.06, 0.06), GOLD_DARK, 5, 3)
		_ellipsoid(st, Vector3(side * 0.77, 1.88, -4.91), Vector3(0.06, 0.13, 0.13), GOLD, 6, 4)

		# Bold gold 8-point Christmas star + flanking swooshes on the broad flank panel.
		var sx: float = side * 1.07
		var sc := Vector3(sx, 0.80, -3.52)
		var star_b := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.14)
		_star_emblem(st, sc, 0.24, 0.09, GOLD, DEEP_RED, star_b)
		for dz in [-0.46, 0.44]:
			_ellipsoid(st, sc + Vector3(-side * 0.02, -0.02, dz), Vector3(0.035, 0.065, 0.14), GOLD, 5, 3)

		# Grand looped gold runner.
		var runner_pts: Array[Vector3] = []
		var runner_rad: Array[float] = []
		for idx in RUNNER.size():
			var pt: Vector2 = RUNNER[idx]
			runner_pts.append(Vector3(side * 0.80, pt.y, pt.x))
			var taper_tip := 0.055 if idx >= RUNNER.size() - 2 else (0.062 if idx == 0 else 0.075)
			runner_rad.append(taper_tip)
		_tube(st, runner_pts, runner_rad, runner_col, 6)
		# Polished gold finial rosette at the eye of the front runner loop.
		_ellipsoid(st, Vector3(side * 0.80, 0.76, -1.20), Vector3(0.078, 0.078, 0.078), GOLD, 6, 4)

		# Ornate curved S-scroll struts connecting runner to hull (3 per side for storybook richness).
		_tube(st, [
			Vector3(side * 0.80, 0.12, -4.22), Vector3(side * 0.78, 0.34, -4.08),
			Vector3(side * 0.73, 0.56, -3.96),
		], [0.062, 0.056, 0.065], BRASS, 6)
		_tube(st, [
			Vector3(side * 0.80, 0.12, -3.12), Vector3(side * 0.78, 0.32, -3.12),
			Vector3(side * 0.74, 0.50, -3.12),
		], [0.058, 0.052, 0.060], BRASS, 6)
		_tube(st, [
			Vector3(side * 0.80, 0.12, -2.06), Vector3(side * 0.78, 0.36, -2.22),
			Vector3(side * 0.70, 0.62, -2.34),
		], [0.064, 0.056, 0.066], BRASS, 6)
		# Forward curved diagonal scroll brace from runner arch into the front hull nose.
		_tube(st, [
			Vector3(side * 0.80, 0.46, -1.06), Vector3(side * 0.72, 0.68, -1.32),
			Vector3(side * 0.60, 0.86, -1.60),
		], [0.048, 0.046, 0.054], GOLD_DARK, 6)


## Polish góral (Tatra highland) carved wooden sleigh details, parzenica ornaments, and iron runners.
static func _draw_folk_details(st: SurfaceTool, sections: Array[Vector4], runner_col: Color) -> void:
	var flare := 1.05
	# Carved highland arched gable crest at the rear backrest.
	_bevel_box(st, Vector3(0, 1.72, -4.82), Vector3(1.16, 0.24, 0.14), 0.04, FOLK_WOOD_DARK)
	_bevel_box(st, Vector3(0, 1.88, -4.82), Vector3(0.68, 0.18, 0.14), 0.04, FOLK_WOOD)
	_ellipsoid(st, Vector3(0, 1.98, -4.82), Vector3(0.18, 0.12, 0.09), FOLK_RED, 6, 4)
	_ellipsoid(st, Vector3(0, 1.80, -4.89), Vector3(0.15, 0.15, 0.04), FOLK_YELLOW, 6, 3)

	# Bold hand-carved wooden prow curling up and backward from the front dashboard!
	var prow_pts: Array[Vector3] = [
		Vector3(0, 1.12, -1.46), Vector3(0, 1.36, -1.28), Vector3(0, 1.60, -1.16),
		Vector3(0, 1.82, -1.16), Vector3(0, 1.98, -1.28), Vector3(0, 2.04, -1.46),
		Vector3(0, 1.98, -1.62), Vector3(0, 1.84, -1.66), Vector3(0, 1.74, -1.56),
		Vector3(0, 1.76, -1.44),
	]
	var prow_rad: Array[float] = [0.15, 0.142, 0.134, 0.124, 0.114, 0.102, 0.092, 0.082, 0.074, 0.068]
	_tube(st, prow_pts, prow_rad, FOLK_WOOD_DARK, 6)
	# Painted folk red & yellow collar bands on the carved prow + carved eye boss.
	_tube(st, [Vector3(0, 1.44, -1.23), Vector3(0, 1.58, -1.17)], [0.145, 0.14], FOLK_RED, 6)
	_tube(st, [Vector3(0, 1.58, -1.17), Vector3(0, 1.67, -1.16)], [0.142, 0.138], FOLK_YELLOW, 6)
	for side in [-1.0, 1.0]:
		_ellipsoid(st, Vector3(side * 0.09, 1.84, -1.48), Vector3(0.05, 0.10, 0.10), FOLK_RED, 5, 3)
		_ellipsoid(st, Vector3(side * 0.12, 1.84, -1.48), Vector3(0.025, 0.05, 0.05), FOLK_YELLOW, 5, 3)

	# Timber crossbars tying iron runners together.
	for z in [-4.02, -2.28]:
		_bevel_box(st, Vector3(0, 0.28, z), Vector3(1.56, 0.11, 0.12), 0.025, FOLK_WOOD_DARK)

	for side in [-1.0, 1.0]:
		# Carved dark walnut timber top rail.
		var rim: Array[Vector3] = []
		var rim_r: Array[float] = []
		for sec in sections:
			rim.append(Vector3(side * sec.y * flare, sec.w + 0.02, sec.x))
			rim_r.append(0.068)
		_tube(st, rim, rim_r, FOLK_WOOD_DARK, 6)

		# Folk painted colorful dash border hugging the actual curved upper hull wall cleanly!
		var dash_cols: Array[Color] = [FOLK_RED, FOLK_GREEN, FOLK_BLUE, FOLK_YELLOW]
		for i in range(1, sections.size() - 1):
			var a: Vector4 = sections[i - 1]
			var b: Vector4 = sections[i]
			var p0 := Vector3(side * a.y * 1.02, a.w - 0.10, a.x)
			var p1 := Vector3(side * b.y * 1.02, b.w - 0.10, b.x)
			var d0 := p0.lerp(p1, 0.16)
			var d1 := p0.lerp(p1, 0.84)
			_bar(st, d0, d1, 0.045, 0.072, dash_cols[i % dash_cols.size()])

		# Vertical dark timber framing ribs (authentic wooden plank sleigh look).
		for rib_idx in [2, 4, 6, 8]:
			var s: Vector4 = sections[rib_idx]
			_tube(st, [
				Vector3(side * s.y * 0.88, s.z + 0.12, s.x),
				Vector3(side * s.y * 1.05, s.w - 0.02, s.x),
			], [0.042, 0.046], FOLK_WOOD_DARK, 6)

		# Painted Podhale parzenica / highland floral ornaments tilted flush against the flared plank wall!
		var flat := Basis(Vector3.UP, side * PI * 0.5) * Basis(Vector3.RIGHT, -0.18)
		_draw_parzenica(st, Vector3(side * 1.02, 0.82, -3.72), side, flat)
		_draw_parzenica(st, Vector3(side * 0.99, 0.72, -2.85), side, flat)

		# Forged iron runner.
		var runner_pts: Array[Vector3] = []
		var runner_rad: Array[float] = []
		for idx in FOLK_RUNNER.size():
			var pt: Vector2 = FOLK_RUNNER[idx]
			runner_pts.append(Vector3(side * 0.79, pt.y, pt.x))
			runner_rad.append(0.052 if idx >= FOLK_RUNNER.size() - 2 else 0.068)
		_tube(st, runner_pts, runner_rad, runner_col, 6)

		# Chunky mortised timber stanchions with iron straps.
		for st_cfg in [
			[Vector3(side * 0.79, 0.12, -4.16), Vector3(side * 0.74, 0.54, -4.00)],
			[Vector3(side * 0.79, 0.12, -3.14), Vector3(side * 0.74, 0.48, -3.14)],
			[Vector3(side * 0.79, 0.12, -2.14), Vector3(side * 0.72, 0.56, -2.30)],
		]:
			_bar(st, st_cfg[0], st_cfg[1], 0.14, 0.14, FOLK_WOOD_DARK)
			var mid: Vector3 = (st_cfg[0] + st_cfg[1]) * 0.5
			_box(st, mid, Vector3(0.16, 0.07, 0.16), FOLK_IRON)
		# Iron blacksmith nose brace.
		_tube(st, [
			Vector3(side * 0.79, 0.50, -1.06), Vector3(side * 0.68, 0.72, -1.36),
			Vector3(side * 0.58, 0.84, -1.62),
		], [0.044, 0.044, 0.048], FOLK_IRON, 6)


## Bold Polish highland parzenica / floral folk motif in red, green, blue and yellow.
static func _draw_parzenica(st: SurfaceTool, c: Vector3, side: float, flat: Basis) -> void:
	var out := Vector3(side * 0.015, 0, 0)
	# Green flanking folk leaves.
	for dir in [-1.0, 1.0]:
		var leaf_b := flat * Basis(Vector3.BACK, dir * 0.55)
		_box(st, c + Vector3(0, -0.04, dir * 0.20), Vector3(0.16, 0.075, 0.03), FOLK_GREEN, leaf_b)
		_box(st, c + Vector3(0, 0.08, dir * 0.18), Vector3(0.12, 0.06, 0.03), FOLK_GREEN,
			flat * Basis(Vector3.BACK, -dir * 0.45))
	# Blue diamond / heart frame.
	_box(st, c, Vector3(0.24, 0.24, 0.03), FOLK_BLUE, flat * Basis(Vector3.BACK, PI * 0.25))
	# Red radiating flower petals (crisp faceted diamonds).
	for k in 6:
		var a := TAU * float(k) / 6.0
		var p := c + out + Vector3(0, sin(a) * 0.11, cos(a) * 0.11)
		_ellipsoid(st, p, Vector3(0.026, 0.064, 0.064), FOLK_RED, 4, 3)
	# Bright yellow rosette heart center.
	_ellipsoid(st, c + out * 1.6, Vector3(0.034, 0.076, 0.076), FOLK_YELLOW, 5, 3)


## Thick fluffy woolly sheepskin (kożuch) draped organically over the folk sleigh's seat and backrest.
static func _draw_sheepskin(st: SurfaceTool) -> void:
	# Soft continuous wool blanket base over the seat and backrest.
	var back_tilt := Basis(Vector3.RIGHT, 0.16)
	_bevel_box(st, Vector3(0, 0.94, -2.93), Vector3(1.24, 0.11, 0.54), 0.045, SHEEP)
	_bevel_box(st, Vector3(0, 1.24, -3.32), Vector3(1.22, 0.36, 0.14), 0.05, SHEEP, back_tilt)
	# Organic irregular woolly tufts cascading over the backrest crest and seat edges.
	var tufts: Array[Array] = [
		[Vector3(-0.56, 1.38, -3.32), Vector3(0.17, 0.12, 0.19), SHEEP],
		[Vector3(-0.34, 1.41, -3.33), Vector3(0.20, 0.13, 0.21), SHEEP_SHADE],
		[Vector3(-0.08, 1.40, -3.32), Vector3(0.22, 0.13, 0.20), SHEEP],
		[Vector3(0.18, 1.42, -3.34), Vector3(0.19, 0.13, 0.21), SHEEP],
		[Vector3(0.42, 1.39, -3.32), Vector3(0.20, 0.12, 0.20), SHEEP_SHADE],
		[Vector3(0.60, 1.36, -3.30), Vector3(0.15, 0.12, 0.18), SHEEP],
		[Vector3(-0.46, 1.24, -3.44), Vector3(0.18, 0.14, 0.11), SHEEP_SHADE],
		[Vector3(-0.14, 1.25, -3.45), Vector3(0.21, 0.15, 0.11), SHEEP],
		[Vector3(0.20, 1.24, -3.45), Vector3(0.20, 0.14, 0.11), SHEEP_SHADE],
		[Vector3(0.48, 1.22, -3.43), Vector3(0.16, 0.14, 0.11), SHEEP],
	]
	for t in tufts:
		_ellipsoid(st, t[0], t[1], t[2], 5, 3)
	# Draped fleece flaps spilling naturally over the left and right seat sides.
	for side in [-1.0, 1.0]:
		_ellipsoid(st, Vector3(side * 0.65, 1.18, -3.26), Vector3(0.12, 0.22, 0.18), SHEEP, 5, 4)
		_ellipsoid(st, Vector3(side * 0.64, 0.92, -2.76), Vector3(0.12, 0.12, 0.18), SHEEP_SHADE, 5, 3)


## Sweeps a curved scroll hood (front swan prow or rear royal crest) across width `hw*2` with gold edge pipes.
static func _scroll_hood(st: SurfaceTool, curve: Array[Vector2], hw: float, body_col: Color, trim_col: Color) -> void:
	var thick := 0.055
	var prev_ring: Array[Vector3] = []
	for i in curve.size():
		var pt := curve[i]
		var prev_p := curve[maxi(i - 1, 0)]
		var next_p := curve[mini(i + 1, curve.size() - 1)]
		var t2 := (next_p - prev_p).normalized()
		var n2 := Vector2(-t2.y, t2.x) * thick
		var o := pt + n2
		var inn := pt - n2
		var w := hw * (1.0 - 0.04 * float(i))
		var ring: Array[Vector3] = [
			Vector3(-w, o.y, o.x), Vector3(w, o.y, o.x),
			Vector3(w, inn.y, inn.x), Vector3(-w, inn.y, inn.x),
		]
		if i > 0:
			_join(st, prev_ring, ring, [body_col, trim_col, body_col.darkened(0.14), trim_col])
		else:
			_quad(st, ring[3], ring[2], ring[1], ring[0], body_col)
		prev_ring = ring
	_quad(st, prev_ring[0], prev_ring[1], prev_ring[2], prev_ring[3], trim_col)
	# Gold edge beads curling along left and right edges of the scroll.
	for side in [-1.0, 1.0]:
		var edge: Array[Vector3] = []
		var rads: Array[float] = []
		for i in curve.size():
			var w := hw * (1.0 - 0.04 * float(i))
			edge.append(Vector3(side * w, curve[i].y, curve[i].x))
			rads.append(0.056)
		_tube(st, edge, rads, trim_col, 6)


## 14-vertex flared curved bowl ring for the sleigh hull cross-section.
static func _hull_ring(section: Vector4) -> Array[Vector3]:
	var w := section.y
	var b := section.z
	var top := section.w
	var h := maxf(top - b, 0.20)
	var z := section.x
	var flare := 1.05 if _sleigh == "folk" else 1.07
	return [
		Vector3(-w * 0.56, b, z),
		Vector3(w * 0.56, b, z),
		Vector3(w * 0.84, b + h * 0.17, z),
		Vector3(w * 0.99, b + h * 0.55, z),
		Vector3(w * flare, top, z),
		Vector3(w * (flare - 0.13), top, z),
		Vector3(w * 0.86, b + h * 0.55, z),
		Vector3(w * 0.66, b + 0.14, z),
		Vector3(-w * 0.66, b + 0.14, z),
		Vector3(-w * 0.86, b + h * 0.55, z),
		Vector3(-w * (flare - 0.13), top, z),
		Vector3(-w * flare, top, z),
		Vector3(-w * 0.99, b + h * 0.55, z),
		Vector3(-w * 0.84, b + h * 0.17, z),
	]


## Closes the curved front or rear end of the hull ring cleanly (no boxy slab caps).
static func _hull_cap(st: SurfaceTool, sec: Vector4, col: Color, hi_col: Color, is_back: bool) -> void:
	var r := _hull_ring(sec)
	var outer: Array[Vector3] = [r[0], r[1], r[2], r[3], r[4], r[11], r[12], r[13]]
	var center := Vector3(0, (sec.z + sec.w) * 0.52, sec.x)
	for i in outer.size():
		var j := (i + 1) % outer.size()
		var c := hi_col if (i >= 3 and i <= 5) else col
		if is_back:
			_triangle(st, center, outer[j], outer[i], c)
		else:
			_triangle(st, center, outer[i], outer[j], c)


## Faceted warm glowing lantern mounted on a curved nose bracket at the very front of the sleigh.
static func _draw_lantern(st: SurfaceTool) -> void:
	var folk := _sleigh == "folk"
	var frame := FOLK_IRON if folk else BRASS
	var roof := FOLK_IRON.lightened(0.08) if folk else GOLD
	var lx := 0.0
	var ly := 1.38 if folk else 1.54
	var lz := -1.04 if folk else -1.14

	# Curved gooseneck bracket projecting cleanly from the front dashboard/prow.
	_tube(st, [
		Vector3(0, ly - 0.24, -1.44),
		Vector3(0, ly - 0.26, -1.24),
		Vector3(0, ly - 0.18, lz),
	], [0.048, 0.042, 0.046], frame, 6)

	# Octagonal flared lantern base.
	_lathe(st, Vector3(lx, ly - 0.22, lz), [
		Vector2(0.11, 0.0), Vector2(0.18, 0.05), Vector2(0.15, 0.09),
	], frame, 8)
	# Warm glowing beveled amber glass core (alpha 0.14 triggers strong shader glow).
	_lathe(st, Vector3(lx, ly - 0.13, lz), [
		Vector2(0.11, 0.0), Vector2(0.15, 0.06), Vector2(0.15, 0.24), Vector2(0.12, 0.30),
	], Color(1.0, 0.68, 0.26, 0.14), 8)
	# 4 slender corner mullions framing the glass.
	for k in 4:
		var a := PI * 0.25 + float(k) * PI * 0.5
		var p0 := Vector3(lx + cos(a) * 0.145, ly - 0.13, lz + sin(a) * 0.145)
		var p1 := Vector3(lx + cos(a) * 0.165, ly + 0.18, lz + sin(a) * 0.165)
		_tube(st, [p0, p1], [0.022, 0.022], frame, 5)
	# Pagoda-curved gold/iron roof dome + top finial ring.
	_lathe(st, Vector3(lx, ly + 0.17, lz), [
		Vector2(0.22, 0.0), Vector2(0.16, 0.06), Vector2(0.08, 0.14), Vector2(0.03, 0.19),
	], roof, 8)
	_ellipsoid(st, Vector3(lx, ly + 0.38, lz), Vector3(0.055, 0.055, 0.055), roof, 6, 4)


## Plump bulging toy sack with braided tie rope, ruffled collar, candy cane, and brightly wrapped gifts.
static func _draw_sack(st: SurfaceTool) -> void:
	var folk := _sleigh == "folk"
	var burlap := Color("#b2936c") if folk else Color("#a46a3f")
	var burlap_rim := Color("#c8aa80") if folk else Color("#c28a56")
	var sack_c := Vector3(0.0, 0.64, -4.08)
	# Plump organic bulging burlap body with slight cozy backward lean.
	var lean := Basis(Vector3.RIGHT, -0.08)
	_lathe(st, sack_c, [
		Vector2(0.56, 0.0), Vector2(0.76, 0.22), Vector2(0.78, 0.48),
		Vector2(0.68, 0.72), Vector2(0.49, 0.88),
	], burlap, 10, lean, 0.82)
	# Ruffled flared open collar around the sack mouth.
	_lathe(st, sack_c + lean * Vector3(0, 0.84, 0), [
		Vector2(0.48, 0.0), Vector2(0.57, 0.13), Vector2(0.52, 0.16),
	], burlap_rim, 10, lean, 0.82, false, false)
	# Dark shadow interior inside the open sack mouth.
	_ellipsoid(st, sack_c + lean * Vector3(0, 0.88, 0), Vector3(0.44, 0.08, 0.36),
		Color("#4d3020"), 8, 4, lean)

	# Cinched rope ring around the sack neck + dangling knot tails.
	var rope_col := FOLK_RED if folk else GOLD
	var rope_pts: Array[Vector3] = []
	var rope_r: Array[float] = []
	for k in 11:
		var a := TAU * float(k) / 10.0
		var local := Vector3(cos(a) * 0.51, 0.85, -sin(a) * 0.51 * 0.82)
		rope_pts.append(sack_c + lean * local)
		rope_r.append(0.044)
	_tube(st, rope_pts, rope_r, rope_col, 6, false, false)
	_tube(st, [
		sack_c + lean * Vector3(-0.48, 0.85, 0.16),
		sack_c + lean * Vector3(-0.56, 0.68, 0.28),
		sack_c + lean * Vector3(-0.58, 0.52, 0.24),
	], [0.042, 0.036, 0.030], rope_col, 5)

	# Generous assortment of brightly wrapped gifts spilling out of the sack (exposed & readable!).
	_gift(st, Vector3(-0.27, 1.66, -4.16), Vector3(0.44, 0.46, 0.42), Color("#2a9a68"), GOLD, -0.24, 0.12, true)
	_gift(st, Vector3(0.24, 1.60, -3.96), Vector3(0.45, 0.38, 0.43), Color("#2d7ec2"), FUR, 0.26, -0.10, false)
	_gift(st, Vector3(0.16, 1.72, -4.38), Vector3(0.32, 0.54, 0.30), Color("#d8435b"), GOLD, -0.14, 0.15, false)
	_gift(st, Vector3(-0.08, 1.54, -3.72), Vector3(0.30, 0.28, 0.28), Color("#edb534"), Color("#c82638"), 0.38, -0.16, false)

	# Striped Christmas candy cane peeking jauntily out of the sack!
	var cane_pts: Array[Vector3] = [
		Vector3(-0.38, 1.46, -4.14), Vector3(-0.46, 1.74, -4.16),
		Vector3(-0.53, 1.98, -4.14), Vector3(-0.63, 2.08, -4.10),
		Vector3(-0.73, 2.02, -4.08), Vector3(-0.73, 1.90, -4.08),
	]
	for i in range(1, cane_pts.size()):
		_tube(st, [cane_pts[i - 1], cane_pts[i]], [0.042, 0.042],
			FUR if i % 2 == 0 else COAT_RED, 6)


static func _gift(st: SurfaceTool, c: Vector3, size: Vector3, paper: Color, ribbon: Color,
		yaw: float, tilt := 0.0, big_bow := false) -> void:
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt)
	_bevel_box(st, c, size, 0.03, paper, basis)
	_box(st, c, Vector3(size.x * 0.20, size.y + 0.022, size.z + 0.022), ribbon, basis)
	_box(st, c, Vector3(size.x + 0.024, size.y + 0.026, size.z * 0.20), ribbon, basis)
	# Sculpted bow loops & knot on top (extra oversized on hero gift!).
	var s := 1.45 if big_bow else 1.0
	var top_c := c + basis * Vector3(0, size.y * 0.5 + 0.02, 0)
	_ellipsoid(st, top_c, Vector3(0.05, 0.04, 0.05) * s, ribbon, 5, 3, basis)
	for side in [-1.0, 1.0]:
		var lp := top_c + basis * Vector3(side * 0.085 * s, 0.045 * s, 0)
		_ellipsoid(st, lp, Vector3(0.085, 0.055, 0.05) * s, ribbon, 5, 3,
			basis * Basis(Vector3.BACK, side * 0.42))
		if big_bow:
			var lp2 := top_c + basis * Vector3(0, 0.045 * s, side * 0.085 * s)
			_ellipsoid(st, lp2, Vector3(0.05, 0.055, 0.085) * s, ribbon, 5, 3,
				basis * Basis(Vector3.RIGHT, -side * 0.42))


## Two unmistakably distinct Santas: "jolly" (round classic Santa) and "grandpa" (tall slim Dziadek).
static func _draw_santa(st: SurfaceTool) -> void:
	var grandpa := _santa == "grandpa"
	var coat: Color = Color("#a81c2c") if grandpa else COAT_RED
	var coat_hi: Color = Color("#bd2436") if grandpa else Color("#f54646")
	var sleeve: Color = Color("#8f1626") if grandpa else RED
	var trim: Color = FUR
	var belt: Color = Color("#4a2818") if grandpa else BOOT
	var mitt: Color = Color("#6e1828") if grandpa else Color("#267844")

	# Seated legs & rounded boots resting in the footwell.
	for side in [-1.0, 1.0]:
		var x: float = (0.20 if grandpa else 0.25) * side
		var thigh_r := 0.13 if grandpa else 0.165
		var shin_r := 0.115 if grandpa else 0.14
		# Thigh -> knee -> shin as smooth round tubes.
		_tube(st, [
			Vector3(x, 0.98, -2.98), Vector3(x, 0.99, -2.56), Vector3(x, 0.96, -2.42),
		], [thigh_r, thigh_r * 0.96, thigh_r * 0.90], coat, 8)
		_tube(st, [
			Vector3(x, 0.96, -2.42), Vector3(x, 0.78, -2.30),
		], [shin_r, shin_r * 0.95], sleeve, 8)
		# Fluffy white fur cuff above the boot.
		_ellipsoid(st, Vector3(x, 0.82, -2.28), Vector3(shin_r * 1.25, 0.085, shin_r * 1.25), trim, 8, 5)
		# Chunky rounded black leather boot with bulbous toe and sole.
		_bevel_box(st, Vector3(x, 0.75, -2.18), Vector3(0.24, 0.17, 0.30), 0.05, BOOT)
		_ellipsoid(st, Vector3(x, 0.74, -2.01), Vector3(0.12, 0.095, 0.13), BOOT, 8, 5)
		_bevel_box(st, Vector3(x, 0.67, -2.13), Vector3(0.26, 0.05, 0.38), 0.02, LEATHER)

	if grandpa:
		# Tall, slim Dziadek: long flaring winter coat reaching to boots, narrow chest, tall posture.
		_lathe(st, Vector3(0, 0.78, -2.96), [
			Vector2(0.45, 0.0), Vector2(0.43, 0.18), Vector2(0.36, 0.38),
			Vector2(0.34, 0.62), Vector2(0.36, 0.84), Vector2(0.30, 0.98),
		], coat, 10, Basis.IDENTITY, 0.86)
		# Long draped coat skirt covering upper thighs down toward the boots.
		_bevel_box(st, Vector3(0, 0.92, -2.66), Vector3(0.68, 0.24, 0.50), 0.06, coat)
		# Wide white fur coat hem ringing the long skirt.
		_lathe(st, Vector3(0, 0.75, -2.96), [
			Vector2(0.47, 0.0), Vector2(0.48, 0.06), Vector2(0.46, 0.11),
		], trim, 10, Basis.IDENTITY, 0.86)
		_bevel_box(st, Vector3(0, 0.82, -2.44), Vector3(0.70, 0.10, 0.12), 0.03, trim)
		# Vertical white fur placket down the long front of the coat.
		_bevel_box(st, Vector3(0, 1.24, -2.67), Vector3(0.11, 0.82, 0.08), 0.025, trim)
		# Slender dark brown leather belt + sleek ornate gold buckle (sits under long beard tip).
		_lathe(st, Vector3(0, 1.15, -2.96), [
			Vector2(0.365, 0.0), Vector2(0.365, 0.09),
		], belt, 10, Basis.IDENTITY, 0.88)
		_bevel_box(st, Vector3(0, 1.195, -2.64), Vector3(0.18, 0.13, 0.05), 0.02, GOLD)
		# Tall cozy white fur shawl collar wrapping the shoulders.
		_lathe(st, Vector3(0, 1.69, -2.96), [
			Vector2(0.34, 0.0), Vector2(0.37, 0.07), Vector2(0.30, 0.14),
		], trim, 10, Basis.IDENTITY, 0.88)
	else:
		# Classic Jolly Santa: round plump pear-shaped belly, bright scarlet coat, bold buckle!
		_lathe(st, Vector3(0, 0.94, -2.95), [
			Vector2(0.44, 0.0), Vector2(0.50, 0.18), Vector2(0.48, 0.34),
			Vector2(0.42, 0.50), Vector2(0.35, 0.62),
		], coat, 10, Basis.IDENTITY, 0.88)
		# Extra plump belly bulge in front so the silhouette is unmistakably round!
		_ellipsoid(st, Vector3(0, 1.16, -2.74), Vector3(0.40, 0.25, 0.26), coat_hi, 10, 6)
		# Thick fluffy white fur hem around the base of the jacket.
		_lathe(st, Vector3(0, 0.92, -2.95), [
			Vector2(0.48, 0.0), Vector2(0.51, 0.06), Vector2(0.48, 0.11),
		], trim, 10, Basis.IDENTITY, 0.88)
		# Chunky black leather belt curving cleanly around the big round belly.
		_lathe(st, Vector3(0, 1.10, -2.93), [
			Vector2(0.51, 0.0), Vector2(0.515, 0.065), Vector2(0.505, 0.13),
		], belt, 10, Basis.IDENTITY, 0.92)
		# Oversized gleaming beveled gold buckle on the front of the belly.
		_bevel_box(st, Vector3(0, 1.165, -2.47), Vector3(0.28, 0.20, 0.07), 0.025, GOLD)
		_box(st, Vector3(0, 1.165, -2.435), Vector3(0.15, 0.10, 0.025), belt)
		_box(st, Vector3(-0.04, 1.165, -2.425), Vector3(0.08, 0.028, 0.028), GOLD)
		# White fur center chest strip + plush fur collar.
		_bevel_box(st, Vector3(0, 1.36, -2.56), Vector3(0.11, 0.28, 0.07), 0.025, trim)
		_lathe(st, Vector3(0, 1.50, -2.95), [
			Vector2(0.36, 0.0), Vector2(0.39, 0.07), Vector2(0.32, 0.13),
		], trim, 10, Basis.IDENTITY, 0.88)

	_draw_face(st)
	_draw_headwear(st)

	# Right arm holding the reins smoothly to REIN_HAND.
	var sh_y := 1.66 if grandpa else 1.48
	var sh_x := -0.32 if grandpa else -0.38
	var arm_r := 0.115 if grandpa else 0.138
	var elbow := Vector3(sh_x - 0.14, sh_y - 0.22, -2.72)
	var wrist := REIN_HAND + Vector3(0.0, -0.01, -0.14)
	_tube(st, [
		Vector3(sh_x + 0.04, sh_y, -2.96),
		Vector3(sh_x - 0.06, sh_y - 0.05, -2.88),
		elbow,
		wrist,
	], [arm_r * 1.08, arm_r, arm_r * 0.92, arm_r * 0.88], sleeve, 8)
	# Fluffy white fur cuff at the rein wrist.
	_ellipsoid(st, wrist + Vector3(0, 0, 0.03), Vector3(0.14, 0.14, 0.095), trim, 8, 5)
	# Rounded chunky mitten gripping right at REIN_HAND, with a distinct thumb.
	_ellipsoid(st, REIN_HAND, Vector3(0.13, 0.115, 0.145), mitt, 8, 5)
	_ellipsoid(st, REIN_HAND + Vector3(0.11, 0.045, 0.02), Vector3(0.06, 0.065, 0.065),
		mitt.darkened(0.14), 6, 4)


## Expressive rounded low-poly face with bright eyes + catchlights, rosy cheeks, and sculpted curly/flowing beard.
static func _draw_face(st: SurfaceTool) -> void:
	var grandpa := _santa == "grandpa"
	var hy := 2.04 if grandpa else 1.83
	var hz := -2.94
	var hr := Vector3(0.27, 0.30, 0.26) if grandpa else Vector3(0.31, 0.30, 0.29)

	# Rounded head (ellipsoid instead of a square block!).
	_ellipsoid(st, Vector3(0, hy, hz), hr, SKIN, 10, 7)

	# Fluffy white hair wrapping the back and sides of the head under the hat.
	_ellipsoid(st, Vector3(0, hy - 0.02, hz - 0.12), Vector3(hr.x * 1.04, hr.y * 0.88, 0.20), FUR_SHADE, 8, 5)
	for side in [-1.0, 1.0]:
		# Fluffy sideburn tufts & ears peeking neatly.
		_ellipsoid(st, Vector3(side * (hr.x + 0.01), hy - 0.04, hz - 0.02), Vector3(0.075, 0.13, 0.14), FUR, 6, 5)
		_ellipsoid(st, Vector3(side * (hr.x + 0.02), hy - 0.01, hz - 0.06), Vector3(0.055, 0.075, 0.06), SKIN_SHADE, 6, 4)

		# Plump 3D rosy cheeks!
		var cheek_z := hz + hr.z * 0.86
		_ellipsoid(st, Vector3(side * 0.165, hy - 0.035, cheek_z),
			Vector3(0.088, 0.066, 0.055), ROSE, 8, 5)

		# Expressive bright eyes with white sclera, large dark pupil, and cheerful white catchlight!
		var eye_x: float = side * (0.102 if grandpa else 0.112)
		var eye_y := hy + 0.052
		var eye_z := hz + hr.z * 0.90
		_ellipsoid(st, Vector3(eye_x, eye_y, eye_z), Vector3(0.062, 0.064, 0.030), FUR, 8, 5)
		_ellipsoid(st, Vector3(eye_x - side * 0.005, eye_y, eye_z + 0.018),
			Vector3(0.042, 0.048, 0.024), EYE_DARK, 8, 5)
		# Crisp white specular catchlight dot in upper-left of each pupil (makes face come alive!).
		_ellipsoid(st, Vector3(eye_x - 0.014, eye_y + 0.018, eye_z + 0.036),
			Vector3(0.015, 0.015, 0.010), Color("#ffffff"), 5, 3)

		# Happy arched white eyebrows clearly visible below the hat fur band!
		var brow_r := 0.032 if grandpa else 0.026
		var brow_y := hy + (0.132 if grandpa else 0.126)
		var bz := hz + hr.z * 0.94
		_tube(st, [
			Vector3(side * 0.045, brow_y - 0.008, bz),
			Vector3(side * 0.112, brow_y + 0.022, bz + 0.012),
			Vector3(side * 0.180, brow_y - 0.004, bz - 0.018),
		], [brow_r * 0.85, brow_r, brow_r * 0.78], FUR, 6)

	# Big joyful round rosy nose!
	var nose_z := hz + hr.z + 0.035
	_ellipsoid(st, Vector3(0, hy - 0.010, nose_z - 0.015), Vector3(0.088, 0.072, 0.095), SKIN, 8, 5)
	_ellipsoid(st, Vector3(0, hy - 0.004, nose_z + 0.036), Vector3(0.074, 0.062, 0.062), ROSE, 8, 5)

	# Warm smiling mouth + rosy tongue clearly visible right below the moustache!
	var mouth_y := hy - 0.126
	var mouth_z := hz + hr.z + (0.082 if grandpa else 0.094)
	_ellipsoid(st, Vector3(0, mouth_y, mouth_z), Vector3(0.092, 0.048, 0.042), Color("#461d24"), 8, 4)
	_ellipsoid(st, Vector3(0, mouth_y - 0.018, mouth_z + 0.018), Vector3(0.064, 0.028, 0.032), ROSE, 6, 4)

	if grandpa:
		# Small round gold spectacles (true 8-sided circular wire rims + bridge + temple arms)!
		var gz := hz + hr.z + 0.045
		var gy := hy + 0.046
		for side in [-1.0, 1.0]:
			var gc := Vector3(side * 0.102, gy, gz)
			var rim_pts: Array[Vector3] = []
			var rim_r: Array[float] = []
			for k in 9:
				var a := TAU * float(k) / 8.0
				rim_pts.append(gc + Vector3(cos(a) * 0.072, sin(a) * 0.072, 0.0))
				rim_r.append(0.016)
			_tube(st, rim_pts, rim_r, GOLD, 5, false, false)
			# Delicate side temple arm back toward the ear.
			_tube(st, [gc + Vector3(side * 0.070, 0.01, -0.005), Vector3(side * (hr.x + 0.005), gy + 0.01, hz - 0.04)],
				[0.011, 0.011], GOLD_DARK, 4)
		# Curved gold bridge resting over the nose.
		_tube(st, [Vector3(-0.032, gy + 0.008, gz), Vector3(0.0, gy + 0.026, gz + 0.012), Vector3(0.032, gy + 0.008, gz)],
			[0.015, 0.015, 0.015], GOLD, 4)

		# Long sweeping wise moustache arching cleanly over the smile and flowing into the beard.
		for side in [-1.0, 1.0]:
			_tube(st, [
				Vector3(side * 0.02, hy - 0.064, hz + hr.z + 0.062),
				Vector3(side * 0.12, hy - 0.078, hz + hr.z + 0.065),
				Vector3(side * 0.21, hy - 0.135, hz + hr.z + 0.028),
				Vector3(side * 0.24, hy - 0.215, hz + hr.z - 0.020),
			], [0.054, 0.060, 0.048, 0.026], FUR, 6)

		# Magnificent LONG flowing Dziadek beard (wide & gracefully flat front-to-back, reaching the belt!).
		var beard_prof: Array[Array] = [
			[Vector3(0.0, hy - 0.15, hz + hr.z + 0.01), Vector2(0.24, 0.11)],
			[Vector3(0.0, hy - 0.34, hz + hr.z + 0.04), Vector2(0.23, 0.105)],
			[Vector3(0.0, hy - 0.56, hz + hr.z + 0.045), Vector2(0.18, 0.09)],
			[Vector3(0.0, hy - 0.78, hz + hr.z + 0.02), Vector2(0.115, 0.068)],
			[Vector3(0.0, hy - 0.96, hz + hr.z - 0.01), Vector2(0.045, 0.038)],
		]
		_elliptic_loft(st, beard_prof, FUR, 10)
		# Soft lower-lip beard tuft framing the smile cleanly.
		_ellipsoid(st, Vector3(0.0, hy - 0.18, hz + hr.z + 0.065), Vector3(0.11, 0.045, 0.06), FUR, 8, 4)
		# Flanking flowing beard locks framing the central cascade.
		for side in [-1.0, 1.0]:
			_tube(st, [
				Vector3(side * 0.16, hy - 0.11, hz + hr.z - 0.02),
				Vector3(side * 0.19, hy - 0.30, hz + hr.z + 0.00),
				Vector3(side * 0.15, hy - 0.54, hz + hr.z + 0.01),
				Vector3(side * 0.08, hy - 0.74, hz + hr.z - 0.01),
			], [0.11, 0.105, 0.080, 0.038], FUR_SHADE, 7)
			# Soft cheek-to-jaw beard curls.
			_ellipsoid(st, Vector3(side * 0.22, hy - 0.12, hz + 0.10), Vector3(0.105, 0.135, 0.11), FUR, 6, 5)
	else:
		# Classic Jolly Santa: full, lush, curly cloud-like beard & cheerful curled moustache!
		# Handlebar-curved plump moustache arching above the warm smile!
		for side in [-1.0, 1.0]:
			_tube(st, [
				Vector3(side * 0.02, hy - 0.062, hz + hr.z + 0.062),
				Vector3(side * 0.13, hy - 0.076, hz + hr.z + 0.068),
				Vector3(side * 0.23, hy - 0.086, hz + hr.z + 0.032),
				Vector3(side * 0.29, hy - 0.060, hz + hr.z - 0.015),
			], [0.056, 0.066, 0.052, 0.030], FUR, 7)

		# Sculpted full curly beard built from overlapping organic rounded puffs framing the smile!
		var bz := hz + hr.z - 0.02
		_ellipsoid(st, Vector3(0, hy - 0.28, bz - 0.02), Vector3(0.29, 0.20, 0.17), FUR_SHADE, 8, 6)
		_ellipsoid(st, Vector3(0, hy - 0.25, bz + 0.06), Vector3(0.22, 0.15, 0.14), FUR, 8, 6)
		_ellipsoid(st, Vector3(0, hy - 0.37, bz + 0.07), Vector3(0.16, 0.13, 0.12), FUR, 8, 5)
		for side in [-1.0, 1.0]:
			_ellipsoid(st, Vector3(side * 0.18, hy - 0.24, bz + 0.02), Vector3(0.15, 0.145, 0.135), FUR, 7, 5)
			_ellipsoid(st, Vector3(side * 0.25, hy - 0.13, hz + 0.11), Vector3(0.13, 0.15, 0.14), FUR, 7, 5)
			_ellipsoid(st, Vector3(side * 0.11, hy - 0.34, bz + 0.04), Vector3(0.115, 0.11, 0.105), FUR_SHADE, 6, 4)


## Classic red Santa hat ONLY (owner's firm rule): soft curved cone with plush continuous fur brim and pompom.
static func _draw_headwear(st: SurfaceTool) -> void:
	var grandpa := _santa == "grandpa"
	var hat_col: Color = Color("#a81c2c") if grandpa else COAT_RED
	var hy := 2.04 if grandpa else 1.83
	var hz := -2.94
	var brim_y := hy + 0.22
	var brim_rx := 0.315 if grandpa else 0.345
	var brim_rz := 0.305 if grandpa else 0.325

	# Plush continuous fluffy white fur hatband (closed sculpted ring, slightly organic thickness!).
	var tilt := Basis(Vector3.BACK, 0.11) * Basis(Vector3.RIGHT, -0.06)
	var brim_pts: Array[Vector3] = []
	var brim_r: Array[float] = []
	for k in 17:
		var a := TAU * float(k) / 16.0
		var p := Vector3(0, brim_y, hz) + tilt * Vector3(cos(a) * brim_rx, 0.0, sin(a) * brim_rz)
		brim_pts.append(p)
		brim_r.append(0.096 + 0.012 * cos(a * 4.0))
	_tube(st, brim_pts, brim_r, FUR, 8, false, false)

	if grandpa:
		# Classic Santa hat with taller smooth arching crown and a LONG graceful floppy tail past his shoulder!
		var tip_pts: Array[Vector3] = [
			Vector3(0.00, brim_y + 0.01, hz),
			Vector3(-0.02, brim_y + 0.18, hz - 0.02),
			Vector3(-0.08, brim_y + 0.34, hz - 0.03),
			Vector3(-0.20, brim_y + 0.44, hz - 0.02),
			Vector3(-0.34, brim_y + 0.44, hz + 0.01),
			Vector3(-0.46, brim_y + 0.32, hz + 0.05),
			Vector3(-0.54, brim_y + 0.12, hz + 0.08),
			Vector3(-0.58, brim_y - 0.12, hz + 0.10),
			Vector3(-0.58, brim_y - 0.34, hz + 0.11),
		]
		var tip_r: Array[float] = [0.295, 0.26, 0.21, 0.165, 0.135, 0.110, 0.088, 0.068, 0.048]
		_tube(st, tip_pts, tip_r, hat_col, 10)
		# Crisp fluffy white pompom hanging at the end of the long floppy tip.
		var pom := Vector3(-0.57, brim_y - 0.43, hz + 0.11)
		_ellipsoid(st, pom, Vector3(0.135, 0.135, 0.135), FUR, 8, 6)
		_ellipsoid(st, pom + Vector3(0.04, 0.03, 0.04), Vector3(0.08, 0.08, 0.08), FUR, 6, 4)
	else:
		# Classic Jolly Santa hat: full soft cone arching smoothly high and bending jauntily over!
		var tip_pts: Array[Vector3] = [
			Vector3(0.00, brim_y + 0.01, hz),
			Vector3(-0.03, brim_y + 0.18, hz - 0.02),
			Vector3(-0.11, brim_y + 0.33, hz - 0.02),
			Vector3(-0.23, brim_y + 0.41, hz + 0.00),
			Vector3(-0.37, brim_y + 0.38, hz + 0.04),
			Vector3(-0.47, brim_y + 0.26, hz + 0.09),
			Vector3(-0.52, brim_y + 0.12, hz + 0.13),
		]
		var tip_r: Array[float] = [0.32, 0.28, 0.22, 0.17, 0.13, 0.095, 0.064]
		_tube(st, tip_pts, tip_r, hat_col, 10)
		# Big plump snowy pompom bobbing at the tip.
		var pom := Vector3(-0.54, brim_y + 0.02, hz + 0.14)
		_ellipsoid(st, pom, Vector3(0.155, 0.155, 0.155), FUR, 8, 6)
		_ellipsoid(st, pom + Vector3(-0.04, 0.04, 0.05), Vector3(0.09, 0.09, 0.09), FUR, 6, 4)


## Separate waving left arm pivoted at WAVE_SHOULDER: unmistakable cheerful wave high & clear of the gifts.
static func _wave_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grandpa := _santa == "grandpa"
	var coat: Color = Color("#a81c2c") if grandpa else COAT_RED
	var trim: Color = FUR
	var mitt: Color = Color("#6e1828") if grandpa else Color("#267844")

	var dy := 0.12 if grandpa else -0.04
	var arm_r := 0.115 if grandpa else 0.138
	var sh := Vector3(-0.14, dy, 0.0)
	var elbow := Vector3(0.32, dy + 0.14, -0.02)
	var wrist := Vector3(0.56, dy + 0.64, -0.04)

	# Smooth curved sleeve tucked deep into the torso shoulder so there is zero gap from any angle.
	_tube(st, [
		sh,
		Vector3(0.08, dy + 0.01, -0.01),
		Vector3(0.24, dy + 0.06, -0.02),
		elbow,
		Vector3(0.45, dy + 0.38, -0.03),
		wrist,
	], [arm_r * 1.15, arm_r * 1.05, arm_r * 0.98, arm_r * 0.96, arm_r * 0.92, arm_r * 0.88], coat, 8)
	# Thick fluffy white fur wrist cuff.
	_ellipsoid(st, wrist + Vector3(0.02, 0.03, 0.0), Vector3(0.155, 0.105, 0.155), trim, 8, 5,
		Basis(Vector3.BACK, -0.32))
	# Raised chunky mitten with a big clear thumb waving happily!
	var palm_b := Basis(Vector3.BACK, -0.32)
	var palm_c := wrist + Vector3(0.08, 0.21, 0.0)
	_ellipsoid(st, palm_c, Vector3(0.14, 0.165, 0.095), mitt, 8, 5, palm_b)
	_ellipsoid(st, palm_c + Vector3(-0.135, -0.01, 0.015), Vector3(0.072, 0.088, 0.068),
		mitt.darkened(0.12), 6, 4, Basis(Vector3.BACK, 0.42))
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
	var cross := (b - a).cross(c - a)
	var len_sq := cross.length_squared()
	if len_sq < 1e-10:
		return
	var normal := cross / sqrt(len_sq)
	var shade := 0.90 + 0.15 * normal.y
	st.set_color(Color(color.r * shade, color.g * shade, color.b * shade, color.a))
	st.set_normal(normal)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


## Low-poly faceted ellipsoid for rounded bellies, heads, cheeks, noses, pompoms, and curly beards.
static func _ellipsoid(st: SurfaceTool, center: Vector3, radii: Vector3, color: Color,
		segs := 8, rings := 5, basis := Basis.IDENTITY) -> void:
	var pole_s := center + basis * Vector3(0.0, -radii.y, 0.0)
	var pole_n := center + basis * Vector3(0.0, radii.y, 0.0)
	var prev: Array[Vector3] = []
	for r in range(1, rings):
		var phi := -PI * 0.5 + PI * float(r) / float(rings)
		var cp := cos(phi)
		var sp := sin(phi)
		var ring: Array[Vector3] = []
		for s in segs:
			var th := TAU * float(s) / float(segs)
			var local := Vector3(radii.x * cp * cos(th), radii.y * sp, -radii.z * cp * sin(th))
			ring.append(center + basis * local)
		if r == 1:
			for s in segs:
				var sn := (s + 1) % segs
				_triangle(st, pole_s, ring[sn], ring[s], color)
		else:
			_join(st, prev, ring, [color])
		prev = ring
	for s in segs:
		var sn := (s + 1) % segs
		_triangle(st, pole_n, prev[s], prev[sn], color)


## Revolved low-poly lathe with optional Z oval scaling for torsos, toy sacks, and lanterns.
static func _lathe(st: SurfaceTool, center: Vector3, profile: Array[Vector2], color: Color,
		segs := 8, basis := Basis.IDENTITY, z_scale := 1.0,
		cap_bottom := true, cap_top := true) -> void:
	var prev: Array[Vector3] = []
	for i in profile.size():
		var rad := profile[i].x
		var py := profile[i].y
		var ring: Array[Vector3] = []
		for s in segs:
			var th := TAU * float(s) / float(segs)
			var local := Vector3(rad * cos(th), py, -rad * z_scale * sin(th))
			ring.append(center + basis * local)
		if i == 0:
			if cap_bottom and rad > 0.001:
				var bot := center + basis * Vector3(0.0, py, 0.0)
				for s in segs:
					var sn := (s + 1) % segs
					_triangle(st, bot, ring[sn], ring[s], color)
		else:
			_join(st, prev, ring, [color])
		prev = ring
	if cap_top and profile[profile.size() - 1].x > 0.001:
		var top := center + basis * Vector3(0.0, profile[profile.size() - 1].y, 0.0)
		for s in segs:
			var sn := (s + 1) % segs
			_triangle(st, top, prev[s], prev[sn], color)


## Rotation-minimizing parallel-transport tube sweep for curled runners, hats, limbs, and scrolls.
static func _tube(st: SurfaceTool, points: Array[Vector3], radii: Array[float], color: Color,
		segs := 6, cap_start := true, cap_end := true) -> void:
	if points.size() < 2:
		return
	var n := points.size()
	var tangents: Array[Vector3] = []
	for i in n:
		var prev_p := points[maxi(i - 1, 0)]
		var next_p := points[mini(i + 1, n - 1)]
		var t := next_p - prev_p
		if t.length_squared() < 1e-8:
			t = Vector3.UP
		tangents.append(t.normalized())

	# Build rotation-minimizing (parallel transport) frame so loops never twist or pinch.
	var t0 := tangents[0]
	var ref := Vector3.RIGHT if absf(t0.dot(Vector3.RIGHT)) < 0.85 else Vector3.UP
	var u := t0.cross(ref).normalized()
	var v := t0.cross(u).normalized()
	# Ensure right-handed frame U x V == T.
	if u.cross(v).dot(t0) < 0.0:
		v = -v

	var prev_ring: Array[Vector3] = []
	for i in n:
		var ti := tangents[i]
		if i > 0:
			var prev_t := tangents[i - 1]
			var axis := prev_t.cross(ti)
			var axis_len := axis.length()
			if axis_len > 1e-5:
				var angle := atan2(axis_len, clampf(prev_t.dot(ti), -1.0, 1.0))
				var rot := Basis(axis / axis_len, angle)
				u = (rot * u).normalized()
				v = ti.cross(u).normalized()
		var rad := radii[mini(i, radii.size() - 1)]
		var ring: Array[Vector3] = []
		for s in segs:
			var th := TAU * float(s) / float(segs)
			ring.append(points[i] + u * (rad * cos(th)) + v * (rad * sin(th)))
		if i == 0:
			if cap_start:
				for s in range(1, segs - 1):
					_triangle(st, ring[0], ring[s + 1], ring[s], color)
		else:
			_join(st, prev_ring, ring, [color])
		prev_ring = ring
	if cap_end:
		for s in range(1, segs - 1):
			_triangle(st, prev_ring[0], prev_ring[s], prev_ring[s + 1], color)


## Chunky bevelled/chamfered box for gifts, cushions, boots, belt buckles, and timber framing.
static func _bevel_box(st: SurfaceTool, c: Vector3, size: Vector3, bevel: float,
		color: Color, basis := Basis.IDENTITY) -> void:
	var b := minf(bevel, minf(size.x, minf(size.y, size.z)) * 0.35)
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var ix := hx - b
	var iy := hy - b
	var iz := hz - b
	# 3-slice chamfered loft along local Z: back cap -> back bevel -> front bevel -> front cap.
	var zs: Array[float] = [-hz, -iz, iz, hz]
	var xs: Array[float] = [ix, hx, hx, ix]
	var ys: Array[float] = [iy, hy, hy, iy]
	var prev: Array[Vector3] = []
	for k in 4:
		var w := xs[k]
		var h := ys[k]
		var wb := maxf(w - (b if (k == 1 or k == 2) else 0.0), 0.001)
		var hb := maxf(h - (b if (k == 1 or k == 2) else 0.0), 0.001)
		var z := zs[k]
		var ring: Array[Vector3] = [
			c + basis * Vector3(-wb, -h, z), c + basis * Vector3(wb, -h, z),
			c + basis * Vector3(w, -hb, z), c + basis * Vector3(w, hb, z),
			c + basis * Vector3(wb, h, z), c + basis * Vector3(-wb, h, z),
			c + basis * Vector3(-w, hb, z), c + basis * Vector3(-w, -hb, z),
		]
		if k == 0:
			for s in range(1, ring.size() - 1):
				_triangle(st, ring[0], ring[s + 1], ring[s], color)
		else:
			_join(st, prev, ring, [color])
		prev = ring
	for s in range(1, prev.size() - 1):
		_triangle(st, prev[0], prev[s], prev[s + 1], color)


## Bold 8-pointed embossed Christmas star emblem for the royal sleigh's side panels.
static func _star_emblem(st: SurfaceTool, c: Vector3, outer_r: float, inner_r: float,
		color: Color, center_col: Color, basis := Basis.IDENTITY) -> void:
	var pts := 8
	var tip_z := basis.z * 0.045
	var ring: Array[Vector3] = []
	for i in pts * 2:
		var a := TAU * float(i) / float(pts * 2)
		var r := outer_r if i % 2 == 0 else inner_r
		ring.append(c + basis * Vector3(cos(a) * r, sin(a) * r, 0.0))
	var apex := c + tip_z
	for i in ring.size():
		var j := (i + 1) % ring.size()
		_triangle(st, apex, ring[i], ring[j], color)
	_ellipsoid(st, c + tip_z * 0.8, Vector3(inner_r * 0.72, inner_r * 0.72, 0.03), center_col, 6, 4, basis)


## Elliptical vertical loft (each entry is [center: Vector3, radii: Vector2(rx, rz)]) for flowing beards.
static func _elliptic_loft(st: SurfaceTool, stations: Array[Array], color: Color, segs := 10) -> void:
	var prev: Array[Vector3] = []
	for i in stations.size():
		var c: Vector3 = stations[i][0]
		var rad: Vector2 = stations[i][1]
		var ring: Array[Vector3] = []
		for s in segs:
			var th := TAU * float(s) / float(segs)
			# Note: stations go top-down (-Y), so +sin(th) in Z gives outward normals with _join.
			ring.append(c + Vector3(rad.x * cos(th), 0.0, rad.y * sin(th)))
		if i == 0:
			for s in range(1, segs - 1):
				_triangle(st, ring[0], ring[s + 1], ring[s], color)
		else:
			_join(st, prev, ring, [color])
		prev = ring
	for s in range(1, segs - 1):
		_triangle(st, prev[0], prev[s], prev[s + 1], color)
