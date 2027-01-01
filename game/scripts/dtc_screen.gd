extends "res://scripts/place.gd"
## The LED wall wraps Wars's southwest corner above the shop floor. Its blue
## Vistula print uses the existing two quads, one material and one draw call on
## both city paths. The stores and the shops underneath are built by centre.gd.

## The screen's line on the curtain wall (Wars in centrum.json): the end of its stretch on the
## Marszałkowska face (16.5 m up the street from the corner), the corner (the two faces' lines
## crossed), and the Widok face's far end, 0.6 m short of the store's south-east corner. Walked so
## the screen's right is the viewer's right from the south-west.
const WALL := [Vector2(-856.53, 336.70), Vector2(-850.87, 352.20), Vector2(-824.16, 342.50)]
## How far the screen stands off the curtain wall's line (the printed banners are at 0.2 m).
const OFF := 0.3
## Metres above the ground: from just over the cantilever's fascia (centre.gd DTC_BASE 5.5 +
## DTC_FASCIA 0.8) to just under the roof cornice (DTC_BODY 17.5 - DTC_CORNICE 0.9).
const BOTTOM := 6.6
const HEIGHT := 9.6
const SHADER := "res://shaders/dtc_screen.gdshader"
## The screen's three points pushed OFF out from the wall (the corner where the offset lines meet)
## and each face's outward normal.
static func outline() -> Array:
	var a: Vector2 = WALL[0]
	var c: Vector2 = WALL[1]
	var b: Vector2 = WALL[2]
	var d0 := (c - a).normalized()
	var d1 := (b - c).normalized()
	var n0 := Vector2(-d0.y, d0.x)
	var n1 := Vector2(-d1.y, d1.x)
	var q: Variant = Geometry2D.line_intersects_line(c + n0 * OFF, d0, c + n1 * OFF, d1)
	var cq: Vector2 = q if q != null else c + (n0 + n1).normalized() * OFF
	return [[a + n0 * OFF, cq, b + n1 * OFF], [n0, n1]]


func build() -> void:
	var o := outline()
	var pts: Array = o[0]
	var norms: Array = o[1]
	var at: Vector2 = pts[1]
	var ground: float = map.ground_height(at.x, at.y) if map != null else 0.0
	var y0 := ground + BOTTOM
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s := 0.0
	var corner := 0.0
	for i in 2:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var s1 := s + p0.distance_to(p1)
		var n: Vector2 = norms[i]
		var v := [
			[Vector3(p0.x, y0, p0.y), Vector2(s, 0.0)],
			[Vector3(p1.x, y0, p1.y), Vector2(s1, 0.0)],
			[Vector3(p1.x, y0 + HEIGHT, p1.y), Vector2(s1, HEIGHT)],
			[Vector3(p0.x, y0 + HEIGHT, p0.y), Vector2(s, HEIGHT)]]
		for k in [0, 2, 1, 0, 3, 2]:
			st.set_normal(Vector3(n.x, 0, n.y))
			st.set_uv(v[k][1])
			st.add_vertex(v[k][0])
		if i == 0:
			corner = s1
		s = s1
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "DtcScreen"
	mesh_instance.mesh = st.commit()
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lo := Vector2(INF, INF)
	var hi := -lo
	for q: Vector2 in pts:
		lo = lo.min(q)
		hi = hi.max(q)
	mesh_instance.custom_aabb = AABB(Vector3(lo.x - 1.0, y0, lo.y - 1.0), Vector3(hi.x - lo.x + 2.0, HEIGHT, hi.y - lo.y + 2.0))
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER)
	mat.set_shader_parameter("size", Vector2(s, HEIGHT))
	mesh_instance.material_override = mat
	part(mesh_instance)
	print("dtc_screen: %.1f m x %.1f m (corner at %.1f m) at y %.1f, corner (%.1f, %.1f)" % [s, HEIGHT, corner, y0, at.x, at.y])
