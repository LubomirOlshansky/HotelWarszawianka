extends RefCounted
## Trees and bushes for the 3D padel venues: leaf clusters on cut-out cards, all in one draw call.
##   var f := Foliage.new(rng); f.poplar(at, 17.0); f.crown(centre, size, 60, colour)
##   add_child(f.done()); trunks and branches go into a MeshKit (trunk()).

const MeshKit := preload("res://scripts/padel3d/mesh_kit.gd")
const SHADER := preload("res://shaders/padel3d_leaves.gdshader")
const CLUSTER := preload("res://art/padel3d/leaves.dds")

var _r: RandomNumberGenerator
var _st := PackedVector3Array()
var _n := PackedVector3Array()
var _uv := PackedVector2Array()
var _c := PackedColorArray()


func _init(rng: RandomNumberGenerator) -> void:
	_r = rng


func triangles() -> int:
	return _st.size() / 3


## One card of leaves at `at`, `out` pointing away from the crown's middle.
func card(at: Vector3, out: Vector3, size: float, col: Color, edge: float) -> void:
	var face := (out + Vector3(_r.randf_range(-0.7, 0.7), _r.randf_range(-0.4, 0.7), _r.randf_range(-0.7, 0.7))).normalized()
	var side := face.cross(Vector3.UP if absf(face.y) < 0.9 else Vector3.RIGHT).normalized().rotated(face, _r.randf() * TAU)
	var up := face.cross(side)
	var s := size * 0.5
	var shade := _r.randf_range(0.82, 1.15)
	var paint := Color(col.r * shade, col.g * shade, col.b * shade * 0.95, edge)
	var p: Array[Vector3] = [at - side * s + up * s, at + side * s + up * s, at + side * s - up * s, at - side * s - up * s]
	var t: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k: int in [0, 1, 2, 0, 2, 3] as Array[int]:
		_st.append(p[k])
		_uv.append(t[k])
		_n.append(out)
		_c.append(paint)


## A round or stretched mass of leaves: `size` is its half extents, `cards` how many clusters.
func crown(centre: Vector3, size: Vector3, cards: int, col: Color, card_size := 0.0) -> void:
	var cs := card_size if card_size > 0.0 else clampf((size.x + size.y + size.z) * 0.3, 0.3, 2.4)
	for i in cards:
		var d := Vector3(_r.randfn(), _r.randfn(), _r.randfn()).normalized()
		var deep := pow(_r.randf(), 0.4)
		card(centre + d * size * deep, (d / size).normalized(), cs * _r.randf_range(0.75, 1.2), col, deep)


## Lombardy poplar: a tall flame of leaves from near the ground.
func poplar(at: Vector3, height: float, col := Color("#55642c"), cards := 190, card_scale := 1.0) -> void:
	for i in cards:
		var h := (float(i) + _r.randf()) / cards
		var wide := height * 0.075 * (0.35 + sin(PI * pow(h, 0.75)) * 0.95)
		var a := _r.randf() * TAU
		var deep := pow(_r.randf(), 0.5)
		var out := Vector3(cos(a), 0.2, sin(a)).normalized()
		card(at + Vector3(cos(a) * wide * deep, height * (0.1 + 0.88 * h), sin(a) * wide * deep), out, height * 0.1 * card_scale * _r.randf_range(0.8, 1.25) * (1.15 - 0.5 * h), col, deep)


## The trunk of a tree into `kit`.
static func trunk(kit: MeshKit, at: Vector3, height: float, radius: float, col := Color("#5a4838")) -> void:
	kit.tube(at - Vector3(0.0, 0.1, 0.0), at + Vector3(0.0, height, 0.0), radius, radius * 0.4, 7, col, false)


func done(shadows := true, label := "") -> MeshInstance3D:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _st
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_TEX_UV] = _uv
	a[Mesh.ARRAY_COLOR] = _c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var n := MeshInstance3D.new()
	if not label.is_empty():
		n.name = label
	n.mesh = m
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("cluster", CLUSTER)
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
