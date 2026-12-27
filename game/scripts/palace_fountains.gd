extends "res://scripts/place.gd"
## The fountains round the Palace of Culture (F, 2026-12-26; docs/areas/plac_defilad.md): at its four corners the black
## cast-iron ones of 1955 with four dolphins, and in Park Świętokrzyski the wide basin with eight stone frogs. Stone and
## iron are poured; every jet, spout and curtain is one mesh in the fountain kit's shader. The level water and the
## colliders are map_builder.gd's (`_basin_water`, `_build_shore`), the numbers are palace_basins.gd's, the paving round
## them is tools/pkin_ground.py's. Spouts are thicker and frogs a third larger than life: the city is seen from above.

const Basins := preload("res://scripts/palace_basins.gd")
const Jets := preload("res://scripts/fountain_jets.gd")
const Kit := preload("res://scripts/place_kit.gd")
const Props := preload("res://scripts/props.gd")

const GRANITE := Color("#b7b8b7")
const STONE := Color("#c4c0b6")
const JOINT := Color("#8b867d")
const FROG := Color("#9c9081")
const IRON := Color("#2b2f33")
const IRON_LIGHT := Color("#47505a")
const BOWL_WATER := Color("#4f7472")
const FROG_SIZE := 1.35
const IRON_SIDES := Basins.IRON_SIDES
const PARK_SIDES := Basins.PARK_SIDES
const FALLS := 26   ## strands of the fringe round each iron bowl
const FROG_ANGLES := [-75.9, -56.4, 13.7, 32.7, 104.7, 123.5, 194.7, 214.0]


func build() -> void:
	var water := Kit.tool()
	for basin in Basins.ALL:
		var centre: Vector2 = basin["c"]
		var o := Vector3(centre.x, Basins.base_y(map, basin), centre.y)
		var rim := Basins.rim_y(map, basin) - o.y
		var level := Basins.water_y(map, basin)
		var st := Kit.tool()
		if basin["key"] == "park":
			_park(st, water, o, basin, rim, level)
		else:
			_iron(st, water, o, basin, rim, level)
		pour(st, true, "PalaceFountain_" + str(basin["key"]), centre)
		count += 1
	var bounds := water.get_aabb()
	part(Jets.instance(water, "PalaceFountainJets", bounds.position, bounds.end, 0.75))
	tris = total_triangles()


func _radial(angle: float) -> Vector3:
	return Vector3(cos(angle), 0.0, sin(angle))


func _buried(o: Vector3, radii: Array[float], sides: int) -> float:
	var bottom := o.y
	for radius in radii:
		for i in sides:
			var p := o + _radial(TAU * i / sides) * radius
			bottom = minf(bottom, map.terrain_height(p.x, p.z))
	return bottom - o.y - 0.4


## Walk the profile from the outside foot up and over to the inside. Odd vertices can carry relief.
func _ring(st: SurfaceTool, o: Vector3, profile: Array, sides: int, colour: Color, relief: Array = []) -> void:
	for i in sides:
		var d0 := _radial(TAU * i / sides)
		var d1 := _radial(TAU * ((i + 1) % sides) / sides)
		var tone := IRON_LIGHT if colour == IRON and i % 4 < 2 else colour
		_span(st, o, profile, d0, d1, tone, relief, i % 2)


func _span(st: SurfaceTool, o: Vector3, profile: Array, d0: Vector3, d1: Vector3, colour: Color,
		relief: Array = [], odd := 0) -> void:
	for j in profile.size() - 1:
		var a: Array = profile[j]
		var b: Array = profile[j + 1]
		var ra := float(relief[j]) if not relief.is_empty() else 0.0
		var rb := float(relief[j + 1]) if not relief.is_empty() else 0.0
		var p := o + Vector3.UP * float(a[1])
		var q := o + Vector3.UP * float(b[1])
		var v0 := p + d0 * (float(a[0]) + ra * odd)
		var v1 := p + d1 * (float(a[0]) + ra * (1 - odd))
		var v2 := q + d1 * (float(b[0]) + rb * (1 - odd))
		var v3 := q + d0 * (float(b[0]) + rb * odd)
		var normal := (v2 - v0).cross(v1 - v0)
		if normal.is_zero_approx():
			normal = (v3 - v0).cross(v2 - v0)
		Kit.face(st, [v0, v1, v2, v3], normal.normalized(), colour)


## A faceted tube. Zero radii close the ends. The lateral axis also sets the direction of any flattening.
## Flow entries carry the shader's pivot height and phase, one pair per cross-section.
func _tube(st: SurfaceTool, points: Array[Vector3], radii: Array[float], lateral: Vector3, sides: int,
		colour: Color, stretch := 1.0, flow := PackedVector2Array()) -> void:
	var sections: Array[PackedVector3Array] = []
	for j in points.size():
		var axis := (points[mini(j + 1, points.size() - 1)] - points[maxi(j - 1, 0)]).normalized()
		var u := lateral.slide(axis).normalized()
		var v := axis.cross(u) * stretch
		var section := PackedVector3Array()
		for i in sides:
			var angle := TAU * i / sides
			section.append(points[j] + (u * cos(angle) + v * sin(angle)) * radii[j])
		sections.append(section)
	for j in points.size() - 1:
		for i in sides:
			var next := (i + 1) % sides
			var a := sections[j][i]
			var b := sections[j][next]
			var c := sections[j + 1][next]
			var d := sections[j + 1][i]
			var tone := IRON_LIGHT if colour == IRON and i % 2 == 0 else colour
			if radii[j] > 0.0:
				_tube_face(st, [a, c, b], [j, j + 1, j], tone, flow, float(i) / sides)
			if radii[j + 1] > 0.0:
				_tube_face(st, [a, d, c], [j, j + 1, j + 1], tone, flow, float(i) / sides)


func _tube_face(st: SurfaceTool, p: Array[Vector3], rows: Array[int], colour: Color,
		flow: PackedVector2Array, u: float) -> void:
	var n := (p[2] - p[0]).cross(p[1] - p[0]).normalized()
	if flow.is_empty():
		Props.tri(st, p[0], p[1], p[2], n, colour)
		return
	st.set_normal(n)
	st.set_color(colour)
	for i in 3:
		var foot := flow[rows[i]]
		st.set_uv(Vector2(u, p[i].y - foot.x))
		st.set_uv2(foot)
		st.add_vertex(p[i])


func _iron(st: SurfaceTool, water: SurfaceTool, o: Vector3, basin: Dictionary, rim: float, level: float) -> void:
	var r: float = basin["r"]
	var inner: float = basin["r_in"]
	var bottom := _buried(o, [5.4, inner, float(basin["core"])], IRON_SIDES)
	# The apron meets the foot mould along a shared edge.
	_ring(st, o, [[5.4, bottom], [5.4, 0.085], [5.35, 0.12], [4.5, 0.12]], IRON_SIDES, GRANITE.darkened(0.08))
	_ring(st, o, [[4.5, 0.12], [r - 0.20, 0.20], [r - 0.20, rim - 0.26],
		[r, rim - 0.16], [r - 0.04, rim - 0.05], [r - 0.15, rim],
		[inner + 0.18, rim], [inner + 0.06, rim - 0.06], [inner, rim - 0.17], [inner, bottom]], IRON_SIDES, GRANITE)
	_ring(st, o, [[0.95, bottom], [0.95, 0.60], [0.87, 0.75], [0.75, 0.80], [0.75, 1.15],
		[0.67, 1.35], [0.0, 1.35]], IRON_SIDES, GRANITE)
	_ring(st, o, [[0.42, 1.32], [0.42, 1.47], [0.20, 1.60], [0.20, 2.70], [0.32, 2.91]], IRON_SIDES, IRON)
	for i in 4:
		var out := _radial(PI * 0.5 * i)
		var mouth := _dolphin(st, o, out)
		var landing := o + out * (inner - 0.43)
		landing.y = level
		_arc(water, mouth, landing, o.y + 2.12, 0.055, i * 1.8, 8)
		_foam(water, landing, 0.32, 10)
	_bowl(st, water, o, level)


func _dolphin(st: SurfaceTool, o: Vector3, out: Vector3) -> Vector3:
	var side := Vector3.UP.cross(out)
	var frame := Transform3D(Basis(out, Vector3.UP, -side), o)
	var mouth := frame * Vector3(0.99, 1.50, 0.0)
	_tube(st, [mouth, frame * Vector3(0.82, 1.53, 0), frame * Vector3(0.67, 1.63, 0),
		frame * Vector3(0.46, 1.88, 0), frame * Vector3(0.39, 2.12, 0), frame * Vector3(0.46, 2.36, 0),
		frame * Vector3(0.60, 2.62, 0), frame * Vector3(0.65, 2.78, 0), frame * Vector3(0.67, 2.84, 0)],
		[0.070, 0.11, 0.215, 0.223, 0.178, 0.139, 0.101, 0.067, 0.0], side, 6, IRON, 0.92)
	for s: float in [-1.0, 1.0]:
		_tube(st, [frame * Vector3(0.72, 1.65, s * 0.16), frame * Vector3(0.70, 1.69, s * 0.177),
			frame * Vector3(0.65, 1.70, s * 0.19)], [0.0, 0.065, 0.0], side, 5, IRON_LIGHT, 0.75)
		_tube(st, [frame * Vector3(0.61, 2.67, 0), frame * Vector3(0.72, 2.82, s * 0.12),
			frame * Vector3(0.85, 3.045, s * 0.24)], [0.07, 0.11, 0.0], side, 4, IRON, 0.55)
		_tube(st, [frame * Vector3(0.59, 1.78, s * 0.13), frame * Vector3(0.45, 1.65, s * 0.27),
			frame * Vector3(0.35, 1.48, s * 0.34)], [0.09, 0.072, 0.0], side, 4, IRON, 0.62)
	return mouth


func _bowl(st: SurfaceTool, water: SurfaceTool, o: Vector3, level: float) -> void:
	_ring(st, o, [[0.27, 2.84], [0.60, 2.93], [1.00, 3.02], [1.37, 3.13], [1.48, 3.19],
		[1.50, 3.26], [1.44, 3.33], [1.36, 3.35], [1.25, 3.28]], IRON_SIDES, IRON,
		[0.0, -0.045, -0.068, -0.055, 0.0, -0.032, -0.027, 0.0, 0.0])
	_ring(st, o, [[1.25, 3.28], [0.0, 3.28]], IRON_SIDES, BOWL_WATER)
	_ring(st, o, [[0.30, 3.19], [0.30, 3.43], [0.15, 3.52], [0.10, 3.71], [0.17, 3.99],
		[0.20, 4.22], [0.10, 4.45], [0.14, 4.53], [0.08, 4.60], [0.0, 4.95]], IRON_SIDES, IRON)
	# Raised leaves on the vase fan out below the central spear.
	for i in 5:
		var out := _radial(TAU * i / 5.0)
		var side := Vector3.UP.cross(out)
		_tube(st, [o + out * 0.05 + Vector3.UP * 4.41, o + out * 0.15 + Vector3.UP * 4.66,
			o + out * 0.26 + Vector3.UP * 4.74, o + out * 0.33 + Vector3.UP * 4.63],
			[0.05, 0.08, 0.06, 0.0], side, 4, IRON, 0.48)
	for i in 8:
		_jet(water, o + _radial(TAU * i / 8.0) * 0.85 + Vector3.UP * 3.27, 0.6, 0.055, i * 1.6)
	for i in FALLS:
		var out := _radial(TAU * (i + 0.35) / FALLS)
		var lip := o + out * 1.42 + Vector3.UP * 3.325
		var landing := o + out * (1.67 + 0.055 * sin(i * 2.4))
		landing.y = level
		_fall(water, lip, landing, Vector3.UP.cross(out), i * 1.9)


func _park(st: SurfaceTool, water: SurfaceTool, o: Vector3, basin: Dictionary, rim: float, level: float) -> void:
	var r: float = basin["r"]
	var inner: float = basin["r_in"]
	var bottom := _buried(o, [r, inner, float(basin["core"])], PARK_SIDES)
	var profile := [[r, bottom], [r, rim - 0.18], [r - 0.035, rim - 0.095], [r - 0.12, rim - 0.025],
		[r - 0.25, rim], [inner + 0.18, rim - 0.085], [inner + 0.055, rim - 0.12],
		[inner, rim - 0.205], [inner, bottom]]
	for i in PARK_SIDES:
		var a := _radial(TAU * i / PARK_SIDES)
		var b := _radial(TAU * ((i + 1) % PARK_SIDES) / PARK_SIDES)
		var edge := a.lerp(b, 0.022)
		_span(st, o, profile, a, edge, JOINT)
		_span(st, o, profile, edge, b, STONE.lightened(0.026 * (i % 3)))
	for i in FROG_ANGLES.size():
		var out := _radial(deg_to_rad(FROG_ANGLES[i]))
		var mouth := _frog(st, o + out * 11.65 + Vector3.UP * (rim - 0.065), -out)
		var landing := mouth - out * 5.0
		landing.y = level
		_arc(water, mouth, landing, level + 2.2, 0.1, i * 1.6, 10)
		_foam(water, landing, 0.42, 10)
	var centre := Vector3(o.x, level, o.z)
	var nozzle := [[0.23, bottom + o.y - level], [0.23, 0.035], [0.16, 0.12], [0.0, 0.12]]
	_ring(st, centre, nozzle, 12, STONE)
	_jet(water, centre + Vector3.UP * 0.12, 5.5, 0.17, 0.0)
	_foam(water, centre, 1.0, 12)
	for i in 4:
		var foot := centre + _radial(PI * 0.5 * i + PI * 0.25) * 1.3
		_jet(water, foot, 2.5, 0.11, i * 1.6 + 0.7)
		_foam(water, foot, 0.3, 8)


func _frog(st: SurfaceTool, o: Vector3, forward: Vector3) -> Vector3:
	var side := Vector3.UP.cross(forward)
	var frame := Transform3D(Basis(forward, Vector3.UP, -side).scaled(Vector3.ONE * FROG_SIZE), o)
	_lump(st, frame * Vector3(-0.10, 0.205, 0), forward, Vector3(0.38, 0.205, 0.34), FROG)
	_lump(st, frame * Vector3(0.205, 0.33, 0), forward, Vector3(0.243, 0.165, 0.255), FROG.lightened(0.06))
	for s: float in [-1.0, 1.0]:
		_lump(st, frame * Vector3(0.265, 0.435, s * 0.135), forward, Vector3(0.078, 0.085, 0.072), FROG.lightened(0.16))
		_lump(st, frame * Vector3(-0.23, 0.155, s * 0.245), forward, Vector3(0.215, 0.174, 0.14), FROG.darkened(0.07))
		_tube(st, [frame * Vector3(-0.31, 0.16, s * 0.30), frame * Vector3(-0.34, 0.07, s * 0.32),
			frame * Vector3(-0.04, 0.056, s * 0.35)], [0.116, 0.1, 0.0], side, 5, FROG)
		_tube(st, [frame * Vector3(0.15, 0.27, s * 0.15), frame * Vector3(0.135, 0.09, s * 0.26),
			frame * Vector3(0.34, 0.065, s * 0.28), frame * Vector3(0.40, 0.052, s * 0.28)],
			[0.113, 0.107, 0.076, 0.0], side, 5, FROG.lightened(0.04))
	return frame * Vector3(0.425, 0.302, 0)


func _lump(st: SurfaceTool, centre: Vector3, forward: Vector3, size: Vector3, colour: Color) -> void:
	var points: Array[Vector3] = []
	for h: float in [-1.0, -0.55, 0.05, 0.66, 1.0]:
		points.append(centre + Vector3.UP * (h * size.y * FROG_SIZE))
	_tube(st, points, [0.0, size.x * 0.82 * FROG_SIZE, size.x * FROG_SIZE, size.x * 0.76 * FROG_SIZE, 0.0],
		forward, 8, colour, size.z / size.x)


func _jet(st: SurfaceTool, foot: Vector3, height: float, width: float, phase: float) -> void:
	var flow := PackedVector2Array([Vector2(foot.y, phase), Vector2(foot.y, phase), Vector2(foot.y, phase)])
	_tube(st, [foot, foot + Vector3.UP * height * 0.18, foot + Vector3.UP * height],
		[width * 1.7, width, width * 0.40], Vector3.RIGHT, 5, Color(Jets.RING / 4.0, 0, 0, height / 16.0), 1.0, flow)


func _arc(st: SurfaceTool, mouth: Vector3, landing: Vector3, peak: float, width: float,
		phase: float, segments: int) -> void:
	var end := landing - Vector3.UP * 0.06
	var points: Array[Vector3] = []
	var widths: Array[float] = []
	var flow := PackedVector2Array()
	for i in segments + 1:
		var t := float(i) / segments
		var p := mouth.lerp(end, t)
		p.y = peak - pow(lerpf(-sqrt(peak - mouth.y), sqrt(peak - end.y), t), 2.0)
		points.append(p)
		widths.append(width * lerpf(1.0, 0.64, t))
		# Keep both ends joined while the middle of each arc bobs.
		flow.append(Vector2(lerpf(mouth.y, end.y, smoothstep(0.55, 1.0, t)), phase))
	var data := Color(Jets.LINE / 4.0, 0, 0, (peak - end.y) / 16.0)
	_tube(st, points, widths, Vector3.UP.cross(end - mouth).normalized(), 4, data, 1.0, flow)


func _fall(st: SurfaceTool, lip: Vector3, landing: Vector3, side: Vector3, phase: float) -> void:
	var drop := lip.y - landing.y
	var shoulder := lip.lerp(landing, 0.17)
	var vertical := Vector3(landing.x, lip.y - drop * 0.48, landing.z)
	# The shader scales down from the lip. Extend the strand to the water at the lowest scale.
	var end := Vector3(landing.x, lip.y - (drop + 0.035) / 0.68, landing.z)
	var foot := Vector2(lip.y, phase)
	var w := 0.031 + 0.007 * sin(phase)
	_tube(st, [lip, shoulder, vertical, end], [w, w, w * 0.82, w * 0.63], side, 3,
		Color(Jets.CHANNEL / 4.0, 0, 0, drop / 16.0), 1.0, PackedVector2Array([foot, foot, foot, foot]))


func _foam(st: SurfaceTool, at: Vector3, radius: float, sides: int) -> void:
	at.y += 0.03
	st.set_color(Color(Jets.RING / 4.0, 0, 0, 0))
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2.ZERO)
	st.set_uv2(Vector2(at.y, 0))
	for i in sides:
		if i % 3 == 2:
			continue   # a broken ring reads as a splash, a whole one as a mark on the water
		var a := _radial(TAU * i / sides) * radius
		var b := _radial(TAU * ((i + 1) % sides) / sides) * radius
		for p: Vector3 in [a, b, b * 0.35, a, b * 0.35, a * 0.35]:
			st.add_vertex(at + p)
