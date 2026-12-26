extends RefCounted
## Low-poly stage furniture for Karowa. Local ground is y = 0 and the road faces -z.
## Append to a triangle SurfaceTool using the actor material, or to a Models.Shape for the drum.

const Models := preload("res://scripts/models.gd")
const PixelFont := preload("res://scripts/pixel_font.gd")

const FIXED := Models.FIXED
const LIT_SIGN := Models.LIT_SIGN
const WHITE := Color("#f3f0e7")
const BLACK := Color("#202226")
const STEEL := Color("#747b82")
const YELLOW := Color("#e5ad28")
const BLUE := Color("#1d3f8c")
const AMBER := Color("#ffae26")


## The two names sit on the flat faces of a continuous, octagonal inflatable tube.
static func arch(st: SurfaceTool, xf: Transform3D, half: float, clear: float, front: String, back: String) -> void:
	var radius := 0.95
	var crown := clear + radius
	var bend := minf(1.65, minf(half * 0.45, crown * 0.52))
	var lean := minf(0.12, atan2(half * 0.18, crown))
	var shoulder_y := crown - bend + bend * sin(lean)
	var flat_half := half - shoulder_y * tan(lean) - bend * cos(lean)
	var centres := PackedVector3Array()
	var rings: Array[PackedVector3Array] = []
	var heights := PackedFloat32Array([0.0, 0.035, 0.055, 0.27, 0.33, 0.67, 0.73])
	var skirt := BLUE.darkened(0.34)
	for i in heights.size():
		var y := heights[i] * shoulder_y
		var at := Vector3(-half + y * tan(lean), y, 0.0)
		var width := radius
		if i < 2:
			width += 0.14 if i == 0 else 0.09
		var across := Vector3(-cos(lean), sin(lean), 0.0) if i >= 3 else Vector3.LEFT
		centres.append(at)
		rings.append(_ring(at, across, Vector3.BACK, width / cos(PI / 8.0), 8, PI / 8.0))
	for i in 5:
		var angle := lerpf(PI - lean, PI * 0.5, i / 4.0)
		var across := Vector3(cos(angle), sin(angle), 0.0)
		var at := Vector3(-flat_half, crown - bend, 0.0) + across * bend
		centres.append(at)
		rings.append(_ring(at, across, Vector3.BACK, radius / cos(PI / 8.0), 8, PI / 8.0))
	var reflection := Vector3(-1.0, 1.0, 1.0)
	var colours: Array[Color] = [skirt, skirt, BLUE, WHITE, BLUE, WHITE]
	for i in rings.size() - 1:
		var colour := colours[i] if i < colours.size() else BLUE
		_skin(st, xf, rings[i], rings[i + 1], centres[i], centres[i + 1], colour)
		_skin(st, xf, _reflected(rings[i]), _reflected(rings[i + 1]), centres[i] * reflection, centres[i + 1] * reflection, colour)
	_skin(st, xf, rings[-1], _reflected(rings[-1]), centres[-1], centres[-1] * reflection, BLUE)
	_disc(st, xf, rings[0], Vector3.DOWN, skirt)
	_disc(st, xf, _reflected(rings[0]), Vector3.DOWN, skirt)
	for side: float in [-1.0, 1.0]:
		var anchor := Vector3(side * (half + 1.65), 0.07, 1.44)
		var tie := Vector3(side * (half - shoulder_y * 0.74 * tan(lean) + 0.33), shoulder_y * 0.74, 0.40)
		_box(st, xf, anchor - Vector3.UP * 0.035, Vector3(0.23, 0.07, 0.20), BLACK)
		_beam(st, xf, tie, anchor, 0.026, 0.026, STEEL)
	_label(st, xf, front, Vector3(0.0, crown, -radius), -1.0, flat_half * 1.92, 0.1, WHITE)
	_label(st, xf, back, Vector3(0.0, crown, radius), 1.0, flat_half * 1.92, 0.1, WHITE)


## A trailer-mounted LED wall with a hand-built broadcast image.
static func screen(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.49, 0.29), Vector3(1.81, 0.20, 2.18), BLACK)
	_box(st, xf, Vector3(0.0, 0.62, 0.42), Vector3(1.50, 0.16, 1.80), STEEL)
	for side: float in [-1.0, 1.0]:
		_wheel(st, xf, Vector3(side * 0.91, 0.35, 0.57), side, 0.35, 0.24)
		_box(st, xf, Vector3(side * 0.96, 0.70, 0.57), Vector3(0.31, 0.10, 0.83), BLACK)
		_outrigger(st, xf, side, -0.63, 1.70, 0.44)
		_outrigger(st, xf, side, 1.08, 1.48, 0.44)
	_box(st, xf, Vector3(0.0, 0.43, 1.84), Vector3(0.15, 0.13, 1.0), STEEL)
	_box(st, xf, Vector3(0.0, 0.44, 2.33), Vector3(0.23, 0.17, 0.22), BLACK)
	_box(st, xf, Vector3(0.0, 0.97, 0.17), Vector3(0.72, 0.55, 0.62), BLACK)
	_box(st, xf, Vector3(0.0, 1.46, 0.17), Vector3(0.37, 0.86, 0.33), STEEL)
	_box(st, xf, Vector3(0.0, 2.16, 0.17), Vector3(0.23, 0.87, 0.24), Color("#a6adb3"))
	_box(st, xf, Vector3(0.0, 2.54, 0.20), Vector3(1.48, 0.20, 0.18), BLACK)
	_box(st, xf, Vector3(0.0, 3.30, 0.0), Vector3(4.70, 2.80, 0.31), BLACK)
	_screen_picture(st, xf)
	# Its back, which one passes on the way down.
	var behind := xf * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	_panel(st, behind, Vector3(0.0, 3.30, -0.16), Vector2(4.40, 1.30), YELLOW)
	_label(st, behind, "KEBAB FM", Vector3(0.0, 3.30, -0.17), -1.0, 3.8, 0.1, BLACK)


## A compact generator trailer with four down-angled floodlights.
static func mast(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.47, 0.10), Vector3(1.46, 0.17, 1.98), BLACK)
	_box(st, xf, Vector3(0.0, 0.91, 0.07), Vector3(1.30, 0.76, 1.74), YELLOW)
	_box(st, xf, Vector3(0.0, 0.42, 1.56), Vector3(0.14, 0.12, 1.02), STEEL)
	for side: float in [-1.0, 1.0]:
		_wheel(st, xf, Vector3(side * 0.73, 0.31, 0.29), side, 0.31, 0.20)
		_outrigger(st, xf, side, -0.72, 1.28, 0.41)
	for i in 3:
		_panel(st, xf, Vector3(-0.24, 0.80 + 0.09 * i, -0.802), Vector2(0.57, 0.04), BLACK)
	_box(st, xf, Vector3(0.0, 2.27, -0.39), Vector3(0.27, 2.10, 0.26), STEEL)
	_box(st, xf, Vector3(0.0, 4.31, -0.39), Vector3(0.19, 2.08, 0.18), Color("#aab1b7"))
	_box(st, xf, Vector3(0.0, 6.36, -0.39), Vector3(0.12, 2.08, 0.12), STEEL)
	_box(st, xf, Vector3(0.0, 7.16, -0.42), Vector3(1.81, 0.09, 0.11), BLACK)
	for x: float in [-0.68, -0.23, 0.23, 0.68]:
		var head := xf * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-23.0)), Vector3(x, 7.17, -0.59))
		_box(st, head, Vector3.ZERO, Vector3(0.40, 0.32, 0.24), BLACK)
		_panel(st, head, Vector3(0.0, 0.0, -0.121), Vector2(0.34, 0.26), Color("#fff1cf"), LIT_SIGN)


## A 4 by 5.5 m crew gazebo, open towards the road.
static func tent(st: SurfaceTool, xf: Transform3D, colour: Color) -> void:
	var corners := PackedVector3Array([
		Vector3(-2.0, 2.36, -2.75), Vector3(2.0, 2.36, -2.75),
		Vector3(2.0, 2.36, 2.75), Vector3(-2.0, 2.36, 2.75),
	])
	var cap := PackedVector3Array()
	for at: Vector3 in corners:
		cap.append(Vector3(at.x * 0.16, 3.32, at.z * 0.16))
		_box(st, xf, Vector3(at.x * 0.965, 1.18, at.z * 0.975), Vector3(0.075, 2.36, 0.075), STEEL)
	for i in 4:
		var j := (i + 1) % 4
		var out := Vector3(corners[i].x + corners[j].x, 0.0, corners[i].z + corners[j].z)
		var roof := colour.lightened(0.08) if i % 2 == 0 else colour
		_quad(st, xf, corners[i], corners[j], cap[j], cap[i], Vector3.UP, roof)
		_tri(st, xf, cap[i], cap[j], Vector3(0.0, 3.51, 0.0), Vector3.UP, colour.darkened(0.10))
		for side: float in [-1.0, 1.0]:
			_quad(st, xf, corners[i], corners[j], corners[j] - Vector3.UP * 0.27,
					corners[i] - Vector3.UP * 0.27, out * side, colour.darkened(0.13))
	for side: float in [-1.0, 1.0]:
		_quad(st, xf, Vector3(-1.93, 0.07, -2.66), Vector3(-1.93, 0.07, 2.66),
				Vector3(-1.93, 2.32, 2.66), Vector3(-1.93, 2.32, -2.66), Vector3.RIGHT * side, colour.darkened(0.20))
	var chest := Color("#9e332e")
	_box(st, xf, Vector3(1.33, 0.45, 0.79), Vector3(0.72, 0.82, 0.56), chest)
	_box(st, xf, Vector3(1.33, 0.90, 0.79), Vector3(0.78, 0.10, 0.60), BLACK)
	for i in 3:
		var y := 0.31 + 0.19 * i
		_panel(st, xf, Vector3(1.33, y, 0.508), Vector2(0.64, 0.15), chest.lightened(0.08))
		_panel(st, xf, Vector3(1.33, y + 0.035, 0.507), Vector2(0.30, 0.025), STEEL)
	_jack_stand(st, xf, Vector3(0.14, 0.0, -0.64))
	_jack_stand(st, xf, Vector3(0.74, 0.0, -0.38))
	_tyre_stack(st, xf, Vector3(-1.20, 0.0, 1.23))
	_folding_chair(st, xf, Vector3(-1.18, 0.0, -0.59))


## An unbranded 7.2 m recovery truck, with a low steel tilt bed behind the cab.
static func tow_truck(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.68, -0.03), Vector3(1.59, 0.33, 6.68), BLACK)
	_box(st, xf, Vector3(0.0, 0.79, -3.48), Vector3(2.24, 0.27, 0.24), BLACK)
	_box(st, xf, Vector3(0.0, 1.23, -2.58), Vector3(2.20, 0.68, 1.92), YELLOW)
	var low_left := Vector3(-1.10, 1.57, -3.42)
	var low_right := Vector3(1.10, 1.57, -3.42)
	var high_left := Vector3(-1.00, 2.55, -3.11)
	var high_right := Vector3(1.00, 2.55, -3.11)
	var back_left := Vector3(-1.10, 1.57, -1.62)
	var back_right := Vector3(1.10, 1.57, -1.62)
	var roof_left := Vector3(-1.00, 2.55, -1.70)
	var roof_right := Vector3(1.00, 2.55, -1.70)
	var glass := Color("#3a4852")
	_quad(st, xf, low_left, low_right, high_right, high_left, Vector3.FORWARD, YELLOW)
	_pane_in(st, xf, low_left, low_right, high_right, high_left, Vector3.FORWARD, glass)
	_quad(st, xf, back_right, back_left, roof_left, roof_right, Vector3.BACK, YELLOW.darkened(0.10))
	_pane_in(st, xf, back_right, back_left, roof_left, roof_right, Vector3.BACK, glass)
	_quad(st, xf, high_left, high_right, roof_right, roof_left, Vector3.UP, YELLOW.lightened(0.06))
	_quad(st, xf, low_left, back_left, roof_left, high_left, Vector3.LEFT, YELLOW)
	_quad(st, xf, low_right, back_right, roof_right, high_right, Vector3.RIGHT, YELLOW)
	_pane_in(st, xf, low_left, back_left, roof_left, high_left, Vector3.LEFT, glass)
	_pane_in(st, xf, low_right, back_right, roof_right, high_right, Vector3.RIGHT, glass)
	_panel(st, xf, Vector3(0.0, 1.22, -3.542), Vector2(1.19, 0.33), BLACK)
	for y: float in [1.14, 1.24, 1.34]:
		_panel(st, xf, Vector3(0.0, y, -3.545), Vector2(1.06, 0.026), STEEL)
	_box(st, xf, Vector3(0.0, 2.61, -2.48), Vector3(1.52, 0.12, 0.23), BLACK)
	_box(st, xf, Vector3(0.0, 2.70, -2.48), Vector3(1.44, 0.10, 0.21), AMBER, LIT_SIGN)
	_box(st, xf, Vector3(0.0, 1.09, 1.02), Vector3(2.43, 0.20, 5.16), STEEL)
	_box(st, xf, Vector3(0.0, 1.33, -1.40), Vector3(1.04, 0.29, 0.31), BLACK)
	_box(st, xf, Vector3(0.0, 0.87, 3.40), Vector3(2.31, 0.25, 0.23), BLACK)
	for side: float in [-1.0, 1.0]:
		for z: float in [-2.57, 1.89]:
			_wheel(st, xf, Vector3(side * 0.98, 0.46, z), side, 0.46, 0.31)
		_box(st, xf, Vector3(side * 1.17, 1.21, 1.02), Vector3(0.09, 0.08, 5.16), YELLOW)
		_box(st, xf, Vector3(side * 0.79, 1.195, 1.01), Vector3(0.32, 0.012, 4.87), Color("#555b61"))
		_panel(st, xf, Vector3(side * 0.867, 1.20, -3.543), Vector2(0.33, 0.18), WHITE)
		_box(st, xf, Vector3(side * 1.16, 1.79, -3.15), Vector3(0.26, 0.06, 0.065), BLACK)
		_box(st, xf, Vector3(side * 1.29, 1.89, -3.15), Vector3(0.12, 0.27, 0.14), BLACK)
		_box(st, xf, Vector3(side * 0.91, 0.86, 3.525), Vector3(0.31, 0.12, 0.044), Color("#aa382e"))


## A plywood concession stall with a service opening, tea urn and kebab spit.
static func fan_zone(st: SurfaceTool, xf: Transform3D) -> void:
	var timber := Color("#806147")
	var red := Color("#a64436")
	_box(st, xf, Vector3(0.0, 0.51, 0.0), Vector3(2.84, 1.02, 1.81), timber)
	_box(st, xf, Vector3(0.0, 1.04, -0.065), Vector3(2.99, 0.10, 2.04), Color("#b59c77"))
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(side * 1.38, 1.75, -0.79), Vector3(0.09, 1.34, 0.09), timber)
		_quad(st, xf, Vector3(-1.42, 1.08, 0.89), Vector3(1.42, 1.08, 0.89),
				Vector3(1.42, 2.73, 0.89), Vector3(-1.42, 2.73, 0.89), Vector3.BACK * side, timber.darkened(0.13))
		_quad(st, xf, Vector3(1.42, 1.08, 0.04), Vector3(1.42, 1.08, 0.89),
				Vector3(1.42, 2.73, 0.89), Vector3(1.42, 2.55, 0.04), Vector3.RIGHT * side, timber)
	for i in 8:
		var x0 := -1.60 + i * 0.40
		var x1 := x0 + 0.40
		var ink := red if i % 2 == 0 else WHITE
		var a := Vector3(x0, 2.30, -1.43)
		var b := Vector3(x1, 2.30, -1.43)
		var c := Vector3(x1, 2.76, 0.96)
		var d := Vector3(x0, 2.76, 0.96)
		for side: float in [-1.0, 1.0]:
			_quad(st, xf, a, b, c, d, Vector3.UP * side, ink)
		_quad(st, xf, a, b, b - Vector3.UP * 0.16, a - Vector3.UP * 0.16, Vector3.FORWARD, ink)
	_box(st, xf, Vector3(0.0, 2.53, -1.39), Vector3(1.84, 0.42, 0.13), Color("#402d28"))
	_label(st, xf, "KEBAB", Vector3(0.0, 2.53, -1.455), -1.0, 1.59, 0.039, WHITE)
	_box(st, xf, Vector3(-0.86, 1.27, -0.23), Vector3(0.36, 0.36, 0.37), STEEL)
	_panel(st, xf, Vector3(-0.86, 1.20, -0.416), Vector2(0.19, 0.055), BLACK)
	_box(st, xf, Vector3(0.67, 1.13, -0.11), Vector3(0.48, 0.08, 0.42), STEEL)
	var low := Vector3(0.67, 1.17, -0.11)
	var high := Vector3(0.67, 1.73, -0.11)
	var roast := _ring(high, Vector3.RIGHT, Vector3.BACK, 0.18, 6)
	_skin(st, xf, _ring(low, Vector3.RIGHT, Vector3.BACK, 0.092, 6), roast, low, high, Color("#6d422d"))
	_disc(st, xf, roast, Vector3.UP, Color("#835137"))


## A cased smoke machine on a low steel stand.
static func smoke_pot(st: SurfaceTool, xf: Transform3D) -> void:
	_box(st, xf, Vector3(0.0, 0.035, 0.02), Vector3(0.53, 0.07, 0.48), BLACK)
	_box(st, xf, Vector3(0.0, 0.23, 0.02), Vector3(0.14, 0.35, 0.15), STEEL.darkened(0.30))
	_box(st, xf, Vector3(0.0, 0.54, 0.01), Vector3(0.48, 0.29, 0.57), BLACK)
	var rear := Vector3(0.0, 0.55, -0.274)
	var mouth := Vector3(0.0, 0.55, -0.396)
	var outlet := _ring(mouth, Vector3.RIGHT, Vector3.UP, 0.093, 4, PI * 0.25)
	_skin(st, xf, _ring(rear, Vector3.RIGHT, Vector3.UP, 0.13, 4, PI * 0.25), outlet, rear, mouth, STEEL.darkened(0.30))
	_disc(st, xf, outlet, Vector3.FORWARD, Color("#101114"))
	_box(st, xf, Vector3(0.0, 0.715, 0.02), Vector3(0.11, 0.06, 0.29), BLACK)


## A child astride the shoulders of a fan at the same transform.
static func shoulder_child(st: SurfaceTool, xf: Transform3D, coat: Color, hat: Color) -> void:
	for x: float in [-0.19, 0.19]:
		_beam(st, xf, Vector3(x, 1.53, 0.04), Vector3(x, 1.11, -0.275), 0.13, 0.13, Color("#303846"))
	var lean := Transform3D(Basis(Vector3.RIGHT, -0.20), Vector3(0.0, 1.71, 0.16))
	_box(st, xf * lean, Vector3.ZERO, Vector3(0.32, 0.42, 0.32), coat)
	var jaw := Vector3(0.0, 1.892, 0.115)
	var brow := Vector3(0.0, 2.058, 0.106)
	var crown := Vector3(0.0, 2.151, 0.11)
	var jaw_edge := _ring(jaw, Vector3.RIGHT, Vector3.BACK, 0.116, 4, PI * 0.25)
	var brow_edge := _ring(brow, Vector3.RIGHT, Vector3.BACK, 0.159, 4, PI * 0.25)
	var hat_edge := _ring(crown, Vector3.RIGHT, Vector3.BACK, 0.133, 4, PI * 0.25)
	_skin(st, xf, jaw_edge, brow_edge, jaw, brow, Color("#d7a17d"))
	_skin(st, xf, brow_edge, hat_edge, brow, crown, hat)
	_disc(st, xf, hat_edge, Vector3.UP, hat)
	var bobble := crown + Vector3.UP * 0.022
	var edge := _ring(bobble, Vector3.RIGHT, Vector3.BACK, 0.055, 3, PI * 0.5)
	for i in edge.size():
		var j := (i + 1) % edge.size()
		var out := edge[i] + edge[j] - bobble * 2.0
		_tri(st, xf, edge[i], edge[j], crown + Vector3.UP * 0.07, out, hat.lightened(0.20))
		_tri(st, xf, edge[i], edge[j], crown - Vector3.UP * 0.01, out, hat.lightened(0.20))


## An official with a yellow flag and an extinguisher at the ready.
static func marshal(st: SurfaceTool, xf: Transform3D) -> void:
	var uniform := Color("#313b43")
	var skin := Color("#c68f6e")
	for x: float in [-0.125, 0.125]:
		_box(st, xf, Vector3(x, 0.38, 0.01), Vector3(0.205, 0.76, 0.26), uniform)
	_box(st, xf, Vector3(0, 1.065, 0.0), Vector3(0.47, 0.65, 0.32), Color("#dc6428"))
	var band := _ring(Vector3(0.0, 0.91, 0.0), Vector3.RIGHT * 0.236, Vector3.BACK * 0.161, sqrt(2.0), 4, PI * 0.25)
	var band_top := band.duplicate()
	for i in band_top.size():
		band_top[i].y += 0.082
	_skin(st, xf, band, band_top, Vector3(0.0, 0.91, 0.0), Vector3(0.0, 0.992, 0.0), Color("#deded2"))
	_box(st, xf, Vector3(0, 1.525, 0), Vector3(0.245, 0.29, 0.25), skin)
	_box(st, xf, Vector3(0, 1.695, 0.0), Vector3(0.28, 0.13, 0.27), WHITE)
	var brim := [Vector3(-0.12, 1.649, -0.10), Vector3(0.12, 1.649, -0.10),
			Vector3(0.103, 1.624, -0.224), Vector3(-0.103, 1.624, -0.224)]
	for side: float in [-1.0, 1.0]:
		_quad(st, xf, brim[0], brim[1], brim[2], brim[3], Vector3.UP * side, WHITE)
	_beam(st, xf, Vector3(-0.23, 1.31, 0.0), Vector3(-0.29, 0.81, -0.065), 0.13, 0.14, uniform)
	_beam(st, xf, Vector3(0.22, 1.295, -0.015), Vector3(0.64, 1.22, -0.22), 0.135, 0.13, uniform)
	_box(st, xf, Vector3(0.65, 1.22, -0.23), Vector3(0.105, 0.101, 0.09), skin)
	var pole_top := Vector3(0.72, 1.59, -0.23)
	_beam(st, xf, Vector3(0.61, 1.07, -0.23), pole_top, 0.026, 0.026, Color("#826647"))
	var seam_top := Vector3(0.86, 1.51, -0.26)
	var seam_low := Vector3(0.82, 1.15, -0.265)
	for side: float in [-1.0, 1.0]:
		_quad(st, xf, pole_top, seam_top, seam_low, Vector3(0.646, 1.24, -0.23), Vector3.BACK * side, Color("#edc428"))
		_quad(st, xf, seam_top, Vector3(1.04, 1.47, -0.208), Vector3(1.0, 1.13, -0.22), seam_low,
				Vector3.BACK * side, YELLOW)
	var base := Vector3(-0.42, 0.0, -0.03)
	var bottle_top := base + Vector3.UP * 0.32
	var neck := _ring(bottle_top, Vector3.RIGHT, Vector3.BACK, 0.071, 6)
	_skin(st, xf, _ring(base, Vector3.RIGHT, Vector3.BACK, 0.082, 6), neck, base, bottle_top, Color("#a62d2b"))
	_disc(st, xf, neck, Vector3.UP, Color("#a62d2b"))
	_box(st, xf, bottle_top + Vector3(0.018, 0.023, 0.0), Vector3(0.106, 0.047, 0.054), BLACK)


## A spectator filming from the top tread of an aluminium stepladder.
static func ladder_fan(st: SurfaceTool, xf: Transform3D) -> void:
	var aluminium := Color("#8e9699")
	var jacket := Color("#575a3d")
	for side: float in [-1.0, 1.0]:
		_beam(st, xf, Vector3(side * 0.29, 0.0092, -0.38), Vector3(side * 0.227, 0.87, -0.035), 0.06, 0.048, aluminium)
		_beam(st, xf, Vector3(side * 0.24, 0.0071, 0.37), Vector3(side * 0.201, 0.87, 0.075), 0.043, 0.043, aluminium.darkened(0.14))
		_box(st, xf, Vector3(side * 0.11, 1.27, -0.024), Vector3(0.174, 0.72, 0.233), Color("#303b48"))
		_beam(st, xf, Vector3(side * 0.226, 2.023, -0.01), Vector3(side * 0.091, 2.258, -0.43), 0.12, 0.119, jacket)
	_box(st, xf, Vector3(0, 0.875, 0.01), Vector3(0.51, 0.07, 0.25), STEEL.darkened(0.25))
	for i in 2:
		var y := 0.31 + i * 0.28
		var z := -0.255 + i * 0.113
		var w := 0.27 - i * 0.021
		var a := Vector3(-w, y, z - 0.095)
		var b := Vector3(w, y, z - 0.095)
		_quad(st, xf, a, b, Vector3(w, y, z + 0.05), Vector3(-w, y, z + 0.05), Vector3.UP, aluminium)
		_quad(st, xf, a, b, b - Vector3.UP * 0.039, a - Vector3.UP * 0.039, Vector3.FORWARD, STEEL)
	_box(st, xf, Vector3(0, 1.86, -0.019), Vector3(0.47, 0.54, 0.29), jacket)
	_box(st, xf, Vector3(0, 2.275, -0.019), Vector3(0.237, 0.30, 0.238), Color("#bd937a"))
	var hair := Color("#46382f")
	_quad(st, xf, Vector3(-0.119, 2.426, -0.136), Vector3(0.119, 2.426, -0.136),
			Vector3(0.119, 2.426, 0.101), Vector3(-0.119, 2.426, 0.101), Vector3.UP, hair)
	_quad(st, xf, Vector3(-0.119, 2.426, 0.101), Vector3(0.119, 2.426, 0.101),
			Vector3(0.119, 2.276, 0.101), Vector3(-0.119, 2.276, 0.101), Vector3.BACK, hair)
	_box(st, xf, Vector3(0, 2.32, -0.456), Vector3(0.234, 0.117, 0.028), BLACK)
	_panel(st, xf, Vector3(0.086, 2.349, -0.471), Vector2(0.027, 0.024), STEEL)
	_quad(st, xf, Vector3(-0.099, 2.278, -0.441), Vector3(0.099, 2.278, -0.441),
			Vector3(0.099, 2.363, -0.441), Vector3(-0.099, 2.363, -0.441), Vector3.BACK, Color("#809498"))


## A seated spectator with a cool box and a flask beside his chair.
static func picnic_fan(st: SurfaceTool, xf: Transform3D) -> void:
	var trousers := Color("#4d5146")
	var coat := Color("#774d38")
	_folding_chair(st, xf, Vector3.ZERO)
	_box(st, xf, Vector3(0, 0.482, -0.126), Vector3(0.395, 0.188, 0.48), trousers)
	for side: float in [-1.0, 1.0]:
		_beam(st, xf, Vector3(side * 0.104, 0.465, -0.328), Vector3(side * 0.13, 0.039, -0.51), 0.169, 0.193, trousers)
		var shoulder := Vector3(side * 0.195, 0.903, 0.105)
		var wrist := Vector3(side * 0.225, 0.597, -0.268)
		var cuff := _ring(wrist, Vector3.RIGHT, Vector3.BACK, 0.074, 3, PI * 0.5)
		_skin(st, xf, _ring(shoulder, Vector3.RIGHT, Vector3.BACK, 0.108, 3, PI * 0.5), cuff, shoulder, wrist, coat)
		_disc(st, xf, cuff, Vector3.DOWN, Color("#c29b80"))
	var lean := Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0.0, 0.765, 0.024))
	_box(st, xf * lean, Vector3.ZERO, Vector3(0.405, 0.55, 0.25), coat)
	_box(st, xf, Vector3(0, 1.166, 0.096), Vector3(0.235, 0.288, 0.241), Color("#bc9276"))
	_box(st, xf, Vector3(0.55, 0.161, -0.27), Vector3(0.375, 0.322, 0.31), Color("#3b5f73"))
	_panel(st, xf, Vector3(0.55, 0.298, -0.426), Vector2(0.375, 0.047), WHITE)
	_quad(st, xf, Vector3(0.3625, 0.323, -0.425), Vector3(0.7375, 0.323, -0.425),
			Vector3(0.7375, 0.323, -0.115), Vector3(0.3625, 0.323, -0.115), Vector3.UP, WHITE)
	var base := Vector3(0.59, 0.323, -0.265)
	var top := base + Vector3.UP * 0.247
	var lid := _ring(top, Vector3.RIGHT, Vector3.BACK, 0.048, 5)
	_skin(st, xf, _ring(base, Vector3.RIGHT, Vector3.BACK, 0.056, 5), lid, base, top, Color("#5d3034"))
	_disc(st, xf, lid, Vector3.UP, STEEL)


## A cardboard message for the TV camera, held in front of the chest.
static func sign_fan(st: SurfaceTool, xf: Transform3D) -> void:
	var coat := Color("#575a6c")
	var skin := Color("#cfa689")
	for side: float in [-1.0, 1.0]:
		_box(st, xf, Vector3(side * 0.108, 0.38, 0.014), Vector3(0.18, 0.76, 0.24), Color("#33383d"))
		var elbow := Vector3(side * 0.40, 1.60, -0.12)
		var grip := Vector3(side * 0.46, 1.90, -0.20)
		_beam(st, xf, Vector3(side * 0.216, 1.355, 0.0), elbow, 0.13, 0.14, coat)
		_beam(st, xf, elbow, grip, 0.121, 0.112, coat)
		_box(st, xf, grip, Vector3(0.084, 0.11, 0.085), skin)
	_box(st, xf, Vector3(0, 1.065, 0), Vector3(0.445, 0.66, 0.32), coat)
	_box(st, xf, Vector3(0, 1.533, 0), Vector3(0.245, 0.30, 0.247), skin)
	_box(st, xf, Vector3(0, 1.717, 0.0), Vector3(0.272, 0.155, 0.268), Color("#433830"))
	_box(st, xf, Vector3(0.0, 2.22, -0.22), Vector3(1.5, 0.8, 0.03), Color("#d8b98c"))  # over the heads: it is read from a car
	var ink := Color("#2c2320")
	_label(st, xf, "MAMO, JESTEM", Vector3(0.0, 2.40, -0.24), -1.0, 1.36, 0.03, ink)
	_label(st, xf, "W TV", Vector3(0.0, 2.05, -0.24), -1.0, 1.36, 0.034, ink)


## A bedsheet on two poles over the people's heads, painted at home.
static func sheet_fans(st: SurfaceTool, xf: Transform3D) -> void:
	for x: float in [-2.3, 2.3]:
		_box(st, xf, Vector3(x, 1.7, 0.0), Vector3(0.06, 3.4, 0.06), Color("#8a6a48"))
	_box(st, xf, Vector3(0.0, 2.85, 0.0), Vector3(4.6, 1.05, 0.03), WHITE)
	_label(st, xf, "BOKIEM, MISTRZU!", Vector3(0.0, 2.85, -0.02), -1.0, 4.2, 0.075, Color("#b3202a"))


## A twelve-sided steel drum with rolled ribs, recessed lid and a high striped marker.
static func drum(shape: Models.Shape, colour: Color) -> void:
	# Radius and height at each edge of the shell, from the floor to the recess in the lid.
	var profile := PackedVector2Array([
		Vector2(0.426, 0.0), Vector2(0.426, 0.25), Vector2(0.46, 0.272), Vector2(0.46, 0.31),
		Vector2(0.426, 0.333), Vector2(0.426, 0.567), Vector2(0.46, 0.590), Vector2(0.46, 0.628),
		Vector2(0.426, 0.65), Vector2(0.426, 0.87), Vector2(0.46, 0.90), Vector2(0.414, 0.90),
		Vector2(0.414, 0.877),
	])
	var paint := Models.fin(colour)
	var band := Models.fin(WHITE)
	var rim := Models.fin(colour.lightened(0.15))
	var rings: Array[PackedVector3Array] = []
	for edge: Vector2 in profile:
		rings.append(_ring(Vector3.UP * edge.y, Vector3.RIGHT, Vector3.BACK, edge.x, 12))
	for i in rings.size() - 1:
		var finish := paint
		if i >= 3 and i <= 5:
			finish = band
		elif i >= 9:
			finish = rim
		_shape_band(shape, rings[i], rings[i + 1], Vector3.ZERO, finish)
	_shape_disc(shape, rings[0], Vector3.DOWN, paint)
	_shape_disc(shape, rings[-1], Vector3.UP, paint)
	for bung: Vector3 in [Vector3(-0.24, 0.877, 0.12), Vector3(0.20, 0.877, -0.17)]:
		var radius := 0.063 if bung.x < 0.0 else 0.041
		var low := _ring(bung, Vector3.RIGHT, Vector3.BACK, radius, 6)
		var high := _ring(bung + Vector3.UP * 0.022, Vector3.RIGHT, Vector3.BACK, radius, 6)
		var metal := Models.fin(STEEL)
		_shape_band(shape, low, high, bung, metal)
		_shape_disc(shape, high, Vector3.UP, metal)
	shape.box(Vector3(0.0, 1.7385, 0.0), Vector3(0.062, 1.723, 0.062), Models.fin(STEEL))
	var lantern_lo := _ring(Vector3.UP * 2.60, Vector3.RIGHT, Vector3.BACK, 0.156, 8)
	var lantern_a := _ring(Vector3.UP * 2.88, Vector3.RIGHT, Vector3.BACK, 0.188, 8)
	var lantern_b := _ring(Vector3.UP * 3.31, Vector3.RIGHT, Vector3.BACK, 0.188, 8)
	var lantern_hi := _ring(Vector3.UP * 3.60, Vector3.RIGHT, Vector3.BACK, 0.156, 8)
	var lit := Models.fin(colour, LIT_SIGN)
	_shape_band(shape, lantern_lo, lantern_a, Vector3.ZERO, lit)
	_shape_band(shape, lantern_a, lantern_b, Vector3.ZERO, Models.fin(WHITE, LIT_SIGN))
	_shape_band(shape, lantern_b, lantern_hi, Vector3.ZERO, lit)
	_shape_disc(shape, lantern_lo, Vector3.DOWN, paint)
	_shape_disc(shape, lantern_hi, Vector3.UP, paint)


static func _screen_picture(st: SurfaceTool, xf: Transform3D) -> void:
	_panel(st, xf, Vector3(0.0, 3.30, -0.156), Vector2(4.50, 2.60), Color("#454b51"), LIT_SIGN)
	_art(st, xf, PackedVector2Array([Vector2(-2.25, 3.79), Vector2(2.25, 4.28),
			Vector2(2.25, 4.60), Vector2(-2.25, 4.60)]), -0.158, Color("#333d43"))
	_art(st, xf, PackedVector2Array([Vector2(-2.25, 3.79), Vector2(2.25, 4.28),
			Vector2(2.25, 4.22), Vector2(-2.25, 3.73)]), -0.159, Color("#9b9c92"))
	var donut := Vector2(0.73, 3.09)
	for track in 2:
		for i in 8:
			var a := Vector2.from_angle(-2.91 + i * 0.35)
			var b := Vector2.from_angle(-2.91 + (i + 1) * 0.35)
			var radius := 1.12 + track * 0.24
			var scale := Vector2(1.0, 0.59)
			_art(st, xf, PackedVector2Array([donut + a * scale * radius, donut + b * scale * radius,
					donut + b * scale * (radius + 0.047), donut + a * scale * (radius + 0.047)]), -0.160, Color("#292d32"))
	_art(st, xf, PackedVector2Array([Vector2(0.44, 2.94), Vector2(0.92, 2.94), Vector2(1.10, 3.02),
			Vector2(0.95, 3.09), Vector2(0.52, 3.08)]), -0.162, Color("#30353b"))
	_art(st, xf, PackedVector2Array([Vector2(0.53, 3.04), Vector2(0.64, 3.00), Vector2(0.88, 3.00),
			Vector2(0.96, 3.05), Vector2(0.96, 3.40), Vector2(0.53, 3.40)]), -0.163, Color("#ba4b32"))
	_art(st, xf, PackedVector2Array([Vector2(0.53, 3.19), Vector2(0.64, 3.15), Vector2(0.88, 3.15),
			Vector2(0.96, 3.19), Vector2(0.96, 3.29), Vector2(0.53, 3.29)]), -0.164, WHITE)
	_art(st, xf, PackedVector2Array([Vector2(0.53, 3.40), Vector2(0.62, 3.34), Vector2(0.86, 3.34),
			Vector2(0.96, 3.40), Vector2(0.88, 3.46), Vector2(0.62, 3.46)]), -0.165, Color("#d4835d"))

	# The car is pitched across the bend, with its roof and near side visible.
	var car := xf * Transform3D(Basis(Vector3.BACK, deg_to_rad(-14.0)), Vector3(-0.79, 3.19, 0.0))
	_art(st, car, PackedVector2Array([Vector2(-1.03, -0.29), Vector2(0.58, -0.29), Vector2(1.03, -0.14),
			Vector2(0.90, 0.14), Vector2(-0.94, 0.13)]), -0.167, Color("#292d32"))
	_art(st, car, PackedVector2Array([Vector2(-1.02, -0.13), Vector2(-0.76, -0.22), Vector2(0.62, -0.22),
			Vector2(0.99, -0.09), Vector2(1.00, 0.19), Vector2(0.66, 0.33), Vector2(-0.60, 0.34),
			Vector2(-0.99, 0.22)]), -0.169, Color("#d6d6ce"))
	_art(st, car, PackedVector2Array([Vector2(-0.99, 0.19), Vector2(0.58, 0.12), Vector2(1.00, 0.19),
			Vector2(0.66, 0.38), Vector2(-0.67, 0.42)]), -0.171, WHITE)
	_art(st, car, PackedVector2Array([Vector2(-0.75, 0.28), Vector2(0.53, 0.20), Vector2(0.34, 0.46),
			Vector2(0.03, 0.61), Vector2(-0.56, 0.61)]), -0.174, Color("#304751"))
	_art(st, car, PackedVector2Array([Vector2(-0.72, 0.33), Vector2(-0.35, 0.31), Vector2(0.15, 0.46),
			Vector2(0.03, 0.61), Vector2(-0.56, 0.61)]), -0.175, WHITE)
	var livery := Color("#b6372d")
	_art(st, car, PackedVector2Array([Vector2(-0.89, 0.11), Vector2(-0.12, 0.10),
			Vector2(-0.10, -0.10), Vector2(-0.91, -0.03)]), -0.177, livery)
	_art(st, car, PackedVector2Array([Vector2(-0.12, 0.10), Vector2(0.78, -0.02),
			Vector2(0.65, -0.13), Vector2(-0.10, -0.10)]), -0.177, livery)
	_panel(st, car, Vector3(-0.24, 0.015, -0.178), Vector2(0.25, 0.17), WHITE, LIT_SIGN)
	_art(st, car, PackedVector2Array([Vector2(-0.30, 0.07), Vector2(-0.18, 0.07),
			Vector2(-0.18, 0.04), Vector2(-0.30, 0.04)]), -0.179, BLACK)
	_art(st, car, PackedVector2Array([Vector2(-0.22, 0.04), Vector2(-0.18, 0.04),
			Vector2(-0.24, -0.047), Vector2(-0.28, -0.047)]), -0.179, BLACK)
	_art(st, car, PackedVector2Array([Vector2(0.75, 0.07), Vector2(0.97, 0.14), Vector2(0.96, 0.04),
			Vector2(0.75, -0.02)]), -0.178, Color("#fff8e3"))
	for x: float in [-0.62, 0.56]:
		var wheel := Vector3(x, -0.17, -0.180)
		_disc(st, car, _ring(wheel, Vector3.RIGHT, Vector3.UP, 0.176, 8), Vector3.FORWARD, BLACK, LIT_SIGN)
		_disc(st, car, _ring(wheel + Vector3.FORWARD * 0.002, Vector3.RIGHT, Vector3.UP, 0.076, 6), Vector3.FORWARD, STEEL, LIT_SIGN)
	_panel(st, xf, Vector3(-1.53, 4.32, -0.165), Vector2(1.19, 0.34), Color("#a1352b"), LIT_SIGN)
	_label(st, xf, "KEBAB FM", Vector3(-1.53, 4.32, -0.165), -1.0, 1.10, 0.023, WHITE)


static func _art(st: SurfaceTool, xf: Transform3D, points: PackedVector2Array, z: float, colour: Color) -> void:
	var face := PackedVector3Array()
	for p: Vector2 in points:
		face.append(Vector3(p.x, p.y, z))
	_disc(st, xf, face, Vector3.FORWARD, colour, LIT_SIGN)


static func _outrigger(st: SurfaceTool, xf: Transform3D, side: float, z: float, reach: float, y: float) -> void:
	_beam(st, xf, Vector3(side * 0.59, y, z), Vector3(side * reach, y - 0.15, z), 0.13, 0.11, STEEL)
	_box(st, xf, Vector3(side * reach, (y - 0.11) * 0.5, z), Vector3(0.16, y - 0.11, 0.17), BLACK)


static func _wheel(st: SurfaceTool, xf: Transform3D, centre: Vector3, side: float, radius: float, width: float) -> void:
	var out := Vector3.RIGHT * side
	var outer := centre + out * (width * 0.5)
	var inner := centre - out * (width * 0.5)
	# An octagon with a flat on the ground and a smaller recessed steel hub.
	var round_radius := radius / cos(PI / 8.0)
	var a := _ring(inner, Vector3.UP, Vector3.BACK, round_radius, 8, PI / 8.0)
	var b := _ring(outer, Vector3.UP, Vector3.BACK, round_radius, 8, PI / 8.0)
	var hub_at := outer - out * 0.025
	var hub := _ring(hub_at, Vector3.UP, Vector3.BACK, radius * 0.54, 8, PI / 8.0)
	_skin(st, xf, a, b, inner, outer, BLACK)
	_skin(st, xf, b, hub, outer, hub_at, Color("#2f3136"), out)
	_disc(st, xf, a, -out, BLACK)
	_disc(st, xf, hub, out, STEEL)


static func _jack_stand(st: SurfaceTool, xf: Transform3D, at: Vector3) -> void:
	var base := _ring(at + Vector3.UP * 0.026, Vector3.RIGHT, Vector3.BACK, 0.23, 4, PI * 0.25)
	for i in 4:
		var j := (i + 1) % 4
		_tri(st, xf, base[i], base[j], at + Vector3.UP * 0.39, base[i] + base[j] - at * 2.0, Color("#b85831"))
	_box(st, xf, at + Vector3.UP * 0.029, Vector3(0.35, 0.058, 0.35), Color("#8d452d"))
	_box(st, xf, at + Vector3.UP * 0.34, Vector3(0.077, 0.12, 0.075), BLACK)
	_box(st, xf, at + Vector3.UP * 0.405, Vector3(0.18, 0.04, 0.09), BLACK)


static func _tyre_stack(st: SurfaceTool, xf: Transform3D, at: Vector3) -> void:
	for i in 4:
		var low := at + Vector3.UP * (0.21 * i)
		var mid := low + Vector3.UP * 0.105
		var high := low + Vector3.UP * 0.21
		var a := _ring(low, Vector3.RIGHT, Vector3.BACK, 0.327, 8)
		var b := _ring(mid, Vector3.RIGHT, Vector3.BACK, 0.36, 8)
		var c := _ring(high, Vector3.RIGHT, Vector3.BACK, 0.327, 8)
		_skin(st, xf, a, b, low, mid, BLACK)
		_skin(st, xf, b, c, mid, high, Color("#303236"))
	var top := at + Vector3.UP * 0.84
	var outer := _ring(top, Vector3.RIGHT, Vector3.BACK, 0.327, 8)
	var inner := _ring(top, Vector3.RIGHT, Vector3.BACK, 0.204, 8)
	_skin(st, xf, outer, inner, top, top, BLACK, Vector3.UP)
	for i in 8:
		var j := (i + 1) % 8
		_quad(st, xf, inner[i], inner[j], inner[j] - Vector3.UP * 0.19,
				inner[i] - Vector3.UP * 0.19, top - inner[i], Color("#17181a"))
	_disc(st, xf, _ring(top - Vector3.UP * 0.19, Vector3.RIGHT, Vector3.BACK, 0.204, 8), Vector3.UP, BLACK)


static func _folding_chair(st: SurfaceTool, xf: Transform3D, at: Vector3) -> void:
	var frame := STEEL.darkened(0.11)
	var fabric := Color("#42585e")
	for side: float in [-1.0, 1.0]:
		var x := side * 0.245
		_beam(st, xf, at + Vector3(x, 0.026, -0.24), at + Vector3(x, 0.92, 0.27), 0.030, 0.030, frame)
		_beam(st, xf, at + Vector3(x, 0.026, 0.24), at + Vector3(x, 0.46, -0.24), 0.030, 0.030, frame)
	for side: float in [-1.0, 1.0]:
		_quad(st, xf, at + Vector3(-0.25, 0.46, -0.24), at + Vector3(0.25, 0.46, -0.24),
				at + Vector3(0.25, 0.44, 0.0), at + Vector3(-0.25, 0.44, 0.0), Vector3.UP * side, fabric)
		_quad(st, xf, at + Vector3(-0.25, 0.65, 0.12), at + Vector3(0.25, 0.65, 0.12),
				at + Vector3(0.25, 0.91, 0.28), at + Vector3(-0.25, 0.91, 0.28), Vector3.FORWARD * side, fabric)


static func _label(st: SurfaceTool, xf: Transform3D, word: String, centre: Vector3, face: float,
		room: float, max_px: float, colour: Color) -> void:
	var caps := word.to_upper()
	var width := PixelFont.width(caps)
	if width == 0:
		return
	var px := minf(max_px, room / width)
	var right := Vector3.RIGHT * face * signf(xf.basis.determinant())
	var origin := centre - right * (width * px * 0.5) + Vector3.UP * (PixelFont.ROWS * px * 0.5)
	PixelFont.add_quads(st, caps, xf * origin, xf.basis * right, xf.basis * Vector3.DOWN, px, colour, LIT_SIGN)


static func _pane_in(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		out: Vector3, colour: Color) -> void:
	var low_a := a.lerp(d, 0.17)
	var low_b := b.lerp(c, 0.17)
	var high_a := d.lerp(a, 0.15)
	var high_b := c.lerp(b, 0.15)
	var lift := out * 0.006
	_quad(st, xf, low_a.lerp(low_b, 0.09) + lift, low_b.lerp(low_a, 0.09) + lift,
			high_b.lerp(high_a, 0.09) + lift, high_a.lerp(high_b, 0.09) + lift, out, colour)


static func _panel(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector2, colour: Color, part: float = FIXED) -> void:
	var x := Vector3.RIGHT * (size.x * 0.5)
	var y := Vector3.UP * (size.y * 0.5)
	_quad(st, xf, centre - x - y, centre + x - y, centre + x + y, centre - x + y, Vector3.FORWARD, colour, part)


static func _beam(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, width: float, thickness: float, colour: Color) -> void:
	var z := (b - a).normalized()
	var x := Vector3.UP.cross(z).normalized()
	if x.is_zero_approx():
		x = Vector3.RIGHT
	var beam_xf := Transform3D(Basis(x, z.cross(x), z), (a + b) * 0.5)
	_box(st, xf * beam_xf, Vector3.ZERO, Vector3(width, thickness, a.distance_to(b)), colour)


static func _box(st: SurfaceTool, xf: Transform3D, centre: Vector3, size: Vector3, colour: Color, part: float = FIXED) -> void:
	var half := size * 0.5
	var at := xf * centre
	st.set_color(colour)
	st.set_uv(Vector2(part, 0.0))
	for axis in 3:
		var u := xf.basis[(axis + 1) % 3] * half[(axis + 1) % 3]
		var v := xf.basis[(axis + 2) % 3] * half[(axis + 2) % 3]
		var across := xf.basis[axis]
		var n := u.cross(v).normalized()
		if n.dot(across) < 0.0:
			n = -n
		for side: float in [-1.0, 1.0]:
			Models.box_face(st, at + across * half[axis] * side, u, v, n * side)


static func _quad(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		out: Vector3, colour: Color, part: float = FIXED) -> void:
	_tri(st, xf, a, b, c, out, colour, part)
	_tri(st, xf, a, c, d, out, colour, part)


static func _tri(st: SurfaceTool, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3,
		out: Vector3, colour: Color, part: float = FIXED) -> void:
	var pa := xf * a
	var pb := xf * b
	var pc := xf * c
	# The clockwise triangle normal points opposite the geometric cross product.
	var n := -(pb - pa).cross(pc - pa).normalized()
	if n.dot(xf.basis * out) < 0.0:
		var swap := pb
		pb = pc
		pc = swap
		n = -n
	st.set_color(colour)
	st.set_normal(n)
	st.set_uv(Vector2(part, 0.0))
	st.add_vertex(pa)
	st.add_vertex(pb)
	st.add_vertex(pc)


static func _ring(centre: Vector3, u: Vector3, v: Vector3, radius: float, count: int, phase: float = 0.0) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for i in count:
		var angle := TAU * i / count + phase
		ring.append(centre + (u * cos(angle) + v * sin(angle)) * radius)
	return ring


static func _reflected(ring: PackedVector3Array) -> PackedVector3Array:
	var other := PackedVector3Array()
	for p: Vector3 in ring:
		other.append(Vector3(-p.x, p.y, p.z))
	return other


static func _skin(st: SurfaceTool, xf: Transform3D, a: PackedVector3Array, b: PackedVector3Array,
		ca: Vector3, cb: Vector3, colour: Color, facing: Vector3 = Vector3.ZERO) -> void:
	for i in a.size():
		var j := (i + 1) % a.size()
		var out := facing if facing != Vector3.ZERO else (a[i] + a[j] - ca * 2.0) + (b[i] + b[j] - cb * 2.0)
		_quad(st, xf, a[i], a[j], b[j], b[i], out, colour)


static func _disc(st: SurfaceTool, xf: Transform3D, edge: PackedVector3Array, out: Vector3,
		colour: Color, part: float = FIXED) -> void:
	for i in range(1, edge.size() - 1):
		_tri(st, xf, edge[0], edge[i], edge[i + 1], out, colour, part)


static func _shape_band(shape: Models.Shape, a: PackedVector3Array, b: PackedVector3Array, axis: Vector3, finish: Array) -> void:
	var flat := Vector3(1.0, 0.0, 1.0)
	var dy := b[0].y - a[0].y
	var dr := ((a[0] - axis) * flat).length() - ((b[0] - axis) * flat).length()
	for i in a.size():
		var j := (i + 1) % a.size()
		var radial := ((a[i] + a[j] - axis * 2.0) * flat).normalized()
		shape.quad(a[i], a[j], b[j], b[i], finish, radial * dy + Vector3.UP * dr)


static func _shape_disc(shape: Models.Shape, edge: PackedVector3Array, out: Vector3, finish: Array) -> void:
	for i in range(1, edge.size() - 1):
		shape.tri(edge[0], edge[i], edge[i + 1], finish, out)
