extends "res://scripts/river/river_model_parts.gd"
## A pontoon at each foot and one continuous inflatable tube. The low point
## of the banner is the headroom shared with the race gate.

const RADIUS := 0.68
const SIDES := 10
const FOOT := 1.4
const BANNER_HEIGHT := 1.3
const LETTER_PIXEL := 0.9 / 7.0
const CREAM := Color("#fff2ce")
static var _canvas: StandardMaterial3D


static func build(widths: Vector2, words: String, ink: Color, clearance: float) -> MeshInstance3D:
	var shape := new()
	shape._arch(widths, words, ink, clearance)
	if _canvas == null:
		_canvas = StandardMaterial3D.new()
		_canvas.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_canvas.vertex_color_use_as_albedo = true
		_canvas.vertex_color_is_srgb = true
	var arch := shape.node("CourseArch")
	arch.mesh.surface_set_material(0, _canvas)
	return arch


func _arch(widths: Vector2, words: String, ink: Color, clearance: float) -> void:
	var left := -widths.y - FOOT
	var right := widths.x + FOOT
	var top := clearance + 2.25
	var label_y := clearance + BANNER_HEIGHT * 0.5
	var middle := (left + right) * 0.5
	var banner_width := Letters.width(words) * LETTER_PIXEL + 0.85
	var points := PackedVector3Array([
		Vector3(left, 0.30, 0), Vector3(left, 1.15, 0), Vector3(left, 4.30, 0),
		Vector3(left + 0.35, 6.05, 0), Vector3(left + 1.65, top - 0.38, 0),
		Vector3(left + 3.25, top, 0), Vector3(right - 3.25, top, 0),
		Vector3(right - 1.65, top - 0.38, 0), Vector3(right - 0.35, 6.05, 0),
		Vector3(right, 4.30, 0), Vector3(right, 1.15, 0), Vector3(right, 0.30, 0),
	])
	var rings: Array[PackedVector3Array] = []
	for i in points.size():
		var tangent := points[maxi(i - 1, 0)].direction_to(points[mini(i + 1, points.size() - 1)])
		var frame := Basis(Z.cross(tangent), Z, tangent)
		var section := PackedVector3Array()
		for j in SIDES:
			section.append(points[i] + radial(frame, j, SIDES) * RADIUS)
		rings.append(section)
	for i in points.size() - 1:
		for j in SIDES:
			var k := (j + 1) % SIDES
			var col := CREAM if i in [1, 3, 7, 9] else ink
			q(rings[i][j], rings[i][k], rings[i + 1][k], rings[i + 1][j], col,
					rings[i][j] + rings[i][k] - 2.0 * points[i])
	for x: float in [left, right]:
		stack(Vector3(x, 0, 0), [[-0.31, 0.73, 1.52, 0], [0.04, 1.04, 1.86, 0],
			[0.34, 0.89, 1.70, 0]], [ink.darkened(0.20), CREAM])
	for side: float in [-1.0, 1.0]:
		var x := middle + side * (banner_width * 0.5 - 0.24)
		beam(Vector3(x, clearance + BANNER_HEIGHT, 0), Vector3(x, top, 0), 0.055, ROPE)
	b(Vector3(middle, label_y, 0), Vector3(banner_width, BANNER_HEIGHT, 0.11), CREAM)
	for face: float in [-1.0, 1.0]:
		lettering(words, Vector3(middle, label_y, face * 0.057), X * face, Y, LETTER_PIXEL, INK)
