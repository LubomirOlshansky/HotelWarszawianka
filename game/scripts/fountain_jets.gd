extends RefCounted
## The fountain-jet kit (2026-12-04, Park Fontann; the Warsaw Spire's jets moved onto it): every
## jet of one fountain in ONE mesh, opaque, drawn by fountain_jets.gdshader, which moves each jet in
## the vertex shader (no per-jet script, no buffer upload). A jet is a slim six-sided cone of water
## with a wider splash ring at its foot.
##
## Per vertex: UV.y the height over the jet's foot, UV2 (foot y in the world, phase) for the bob,
## COLOR (kind / 4, place along its line 0..1, how much it answers the car and the show 0..1, its
## built height / 16). A fountain that only bobs (the Spire) leaves the material's uniforms alone;
## one that answers the car (park_fontann.gd) writes `visitor`, `trail`, `burst` and the show's.
##
## The mesh's AABB is set by hand to the tallest the shader may make the jets (`grow` times the
## built height), or a jet grown in the shader would be culled as soon as its foot left the screen.

## The kinds a fountain may tell the shader (its patterns pick by them, branch-free).
const CROWN := 0.0
const RING := 1.0
const LINE := 2.0
const CHANNEL := 3.0


## Adds one jet at `foot` (world), `h` m tall and `r` m round, to `st`.
static func add(st: SurfaceTool, foot: Vector3, h: float, r: float, phase: float, kind := CROWN, along := 0.0,
		react := 0.0) -> void:
	var data := Color(kind / 4.0, along, react, clampf(h / 16.0, 0.0, 1.0))
	_cone(st, foot, h, r * 1.6, r * 0.45, phase, data)
	_cone(st, foot, h * 0.18, r * 4.0, r * 2.2, phase + 0.6, data)


static func _cone(st: SurfaceTool, foot: Vector3, h: float, r0: float, r1: float, phase: float, data: Color) -> void:
	var sides := 6
	var y0 := foot.y
	var y1 := foot.y + h
	for i in sides:
		var d0 := Vector2.from_angle(TAU * i / sides)
		var d1 := Vector2.from_angle(TAU * (i + 1) / sides)
		var q := [Vector3(foot.x + d0.x * r0, y0, foot.z + d0.y * r0), Vector3(foot.x + d1.x * r0, y0, foot.z + d1.y * r0),
				Vector3(foot.x + d1.x * r1, y1, foot.z + d1.y * r1), Vector3(foot.x + d0.x * r1, y1, foot.z + d0.y * r1)]
		var mid := (d0 + d1).normalized()
		var nrm := Vector3(mid.x, 0.35, mid.y).normalized()
		for v in [0, 2, 1, 0, 3, 2]:
			st.set_normal(nrm)
			st.set_color(data)
			st.set_uv(Vector2(float(i) / sides, (q[v] as Vector3).y - y0))
			st.set_uv2(Vector2(y0, phase))
			st.add_vertex(q[v])


## The fountain's jets as one MeshInstance3D named `label` in its own fountain_jets material, no
## shadow; `lo`, `hi` are the feet's bounds and `tallest` the most metres the shader may raise a
## jet to (its built height times the bob, or the show's and the horn's extra metres).
static func instance(st: SurfaceTool, label: String, lo: Vector3, hi: Vector3, tallest: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = label
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(lo - Vector3(2.0, 0.5, 2.0), hi - lo + Vector3(4.0, tallest + 1.0, 4.0))
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fountain_jets.gdshader")
	mi.material_override = mat
	return mi
