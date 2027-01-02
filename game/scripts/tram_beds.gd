extends RefCounted
## One right-running track per run. These profiles append to MapBuilder's ground surface, using
## the planner's cross-sections and the ground shader's existing material layers.

const GRAVEL_TOP := 0.12
const GREEN_TOP := 0.085
const IN := 1.95
const OUT := 1.30
const PAVING_LIFT := 0.012  ## Just above the crossing asphalt, below the paint.
const PAVING_LAYER := 19.0  ## map_builder.gd L_TRAMBED: concrete with a joint every 3 m, slush in winter.
const PAVING := Color("#a7a196")
## Rust and grease beside a rail in the paving, faded out over RUST_W by the vertex colours: the ground
## shader has no layer of its own for a track, because every ground pixel in the city would pay for it.
const RUST := Color("#7a6c5b")
const RUST_W := 0.35
const GAUGE_HALF := 0.72
const HEAD_HALF := 0.07
const RAIL_H := 0.04
const GREEN_RAIL_H := 0.022
const STEEL := Color("#cdd0d2")  ## Worn bright steel and its dark edges as one tone: both are under a pixel a few metres off.
const STEEL_SIDE := Color("#4c4742")
const CONCRETE := Color("#c4bfb5")
const L_STEEL := 8.0  ## map_builder.gd L_RAIL, the sides' layer too: a head faces up.
const BIAS := 0.35  ## The former sleeper band's bias. All faces move together.
const SPAN := 11.5
const MIN_STEP := 0.01
const PLAN_TOL := 0.025  ## Near-collinear map points need no extra cross section.
const CORE := 1.10
const MAX_PAIR := 6.0  ## Wider separations belong to the mapped median.
const REACH := MAX_PAIR * 0.5 + 0.15
const SEAM_OVERLAP := 0.15  ## Covers the different sampling of the two curved track edges.
const GRAVEL_BANDS := [0, 1, 2, 5, 6, 7]
const GREEN_BANDS := [0, 1, 6, 7, 8]  ## The grass runs on under both rails.


## Ground track centre lines for opposing-track seam widths. The planner supplies the
## same whole-map list on the runtime and prebuilt paths.
static func track_lines(map: Node3D, data: Dictionary) -> Array[Vector4]:
	var out: Array[Vector4] = []
	for track: Dictionary in data.get("trams", []):
		if int(track.get("dk", -1)) >= 0:
			continue
		var line: PackedVector2Array = map._pts(track["p"])
		for i in line.size() - 1:
			out.append(Vector4(line[i].x, line[i].y, line[i + 1].x, line[i + 1].y))
	return out


static func opposing_gap(p: Vector2, left: Vector2, nearby: Array[Vector4]) -> float:
	var forward := Vector2(-left.y, left.x)
	var gap := MAX_PAIR
	for line in nearby:
		var a := Vector2(line.x, line.y)
		var d := Vector2(line.z, line.w) - a
		var back := -d.dot(forward)
		if back <= maxf(MIN_STEP, d.length() * 0.8):
			continue
		var t := (a - p).dot(forward) / back
		if t < -MIN_STEP / back or t > 1.0 + MIN_STEP / back:
			continue
		var across := (a + d * clampf(t, 0.0, 1.0) - p).dot(left)
		if across >= 2.0:
			gap = minf(gap, across)
	return gap


static func nearby_lines(line: PackedVector2Array, tracks: Array[Vector4]) -> Array[Vector4]:
	var bounds := Rect2(line[0], Vector2.ZERO)
	for p in line:
		bounds = bounds.expand(p)
	bounds = bounds.grow(MAX_PAIR)
	var nearby: Array[Vector4] = []
	for seg in tracks:
		if bounds.intersects(Rect2(Vector2(seg.x, seg.y), Vector2.ZERO).expand(Vector2(seg.z, seg.w)).grow(MIN_STEP)):
			nearby.append(seg)
	return nearby


## Store the footprint and rise at each shared station. The kerb, rail feet and
## the surfaces under the tyres all reference these same vertices.
static func layout(run: RefCounted, sides: PackedVector2Array, tracks: Array[Vector4], planted: bool) -> void:
	var nearby := nearby_lines(run.line, tracks)
	var offsets := PackedFloat32Array([0.0, -CORE,
			-GAUGE_HALF - HEAD_HALF, -GAUGE_HALF + HEAD_HALF,
			GAUGE_HALF - HEAD_HALF, GAUGE_HALF + HEAD_HALF, 0.98])
	if planted:
		offsets.append(1.22)
	offsets.append(OUT)
	for i in run.line.size():
		var p: Vector2 = run.line[i]
		var side := sides[i]
		var gap := opposing_gap(p, -side.normalized(), nearby)
		var half := IN if gap == MAX_PAIR else gap * 0.5 / side.length()
		offsets[0] = -maxf(CORE + 0.04, half + SEAM_OVERLAP / side.length())
		var row := PackedVector3Array()
		for j in offsets.size():
			var q := p + side * offsets[j]
			var lift: float = run.lift[i] if j > 0 and j < offsets.size() - 1 else 0.0
			row.append(Vector3(q.x, lift, q.y))
		run.profile.append(row)
		run.inside.append(Vector2(row[0].x, row[0].z))
		run.outside.append(Vector2(row[-1].x, row[-1].z))


static func surface_row(map: Node3D, row: PackedVector3Array) -> PackedVector3Array:
	var world := PackedVector3Array()
	for p in row:
		world.append(Vector3(p.x, map.terrain_height(p.x, p.z) + map.Y_ROAD + PAVING_LIFT + p.y, p.z))
	# The track panel underneath both rails is continuous. Set the rail feet between its edges
	# on its transverse section, even where the ground falls across it.
	var from := 1 if row.size() == 9 else 2
	var to := 6 if row.size() == 9 else 5
	var width := Vector2(row[from].x, row[from].z).distance_to(Vector2(row[to].x, row[to].z))
	for j in range(from + 1, to):
		world[j].y = lerpf(world[from].y, world[to].y, Vector2(row[from].x, row[from].z).distance_to(Vector2(row[j].x, row[j].z)) / width)
	return world


static func track(map: Node3D, st, run: RefCounted, planted: bool) -> void:
	var rail_h := GREEN_RAIL_H if planted else RAIL_H
	var top := GREEN_TOP if planted else GRAVEL_TOP
	var surface: float = map.L_GREEN if planted else map.L_BALLAST
	var shoulder_layer: float = map.L_GREEN if planted else map.L_GRAVEL
	var fill: Color = map.TRACK_GRASS if planted else map.TRAM_GRAVEL.darkened(0.09)
	var shoulder: Color = map.TRACK_GRASS if planted else map.TRAM_GRAVEL
	var bands := GREEN_BANDS if planted else GRAVEL_BANDS
	var previous := surface_row(map, run.profile[0])
	for i in range(1, run.profile.size()):
		var row := surface_row(map, run.profile[i])
		var s0: float = run.metres[i - 1]
		var s1: float = run.metres[i]
		for k in bands.size() - 1:
			var j: int = bands[k]
			var next: int = bands[k + 1]
			var layer := surface
			var colour := fill
			if j == 0 or j >= 6:
				layer = map.L_ISLAND if planted and j >= 6 else shoulder_layer
				colour = CONCRETE if planted and j >= 6 else shoulder
			if not run.bed:
				_paving(map, st, run.line[i - 1], run.line[i], [previous[j], row[j], row[next], previous[next]], s0, s1)
				continue
			var u := Vector2(row[j].x, row[j].z).distance_to(run.line[i])
			var v := Vector2(row[next].x, row[next].z).distance_to(run.line[i])
			_quad(map, st, previous[j], row[j], row[next], previous[next], layer, colour,
					Vector4(s0, s1, -u if j <= 2 else u, -v if next <= 2 else v),
					BIAS, Color.TRANSPARENT, next == row.size() - 1)
		var flush: float = map.Y_MARK + 0.005 - map.Y_ROAD - PAVING_LIFT
		var h0 := lerpf(flush, rail_h, run.lift[i - 1] / top)
		var h1 := lerpf(flush, rail_h, run.lift[i] / top)
		for j: int in [2, 4]:
			_rail(map, st, previous[j], previous[j + 1], row[j], row[j + 1], h0, h1, s0, s1, j == 2, not planted)
		previous = row


## One band of a crossing's paving, cut where the rust beside a rail has faded. The cuts lie on the band's own
## edges, so the surface the car drives on is the same.
static func _paving(map, st, from: Vector2, to: Vector2, q: Array, s0: float, s1: float) -> void:
	var u := _across(q[1], q[2], to)
	var was := _across(q[0], q[3], from)
	var stops := PackedFloat32Array([0.0, 1.0])
	for rail: float in [-GAUGE_HALF, GAUGE_HALF]:
		for edge: float in [-HEAD_HALF - RUST_W, HEAD_HALF + RUST_W]:
			var t := (rail + edge - u.x) / (u.y - u.x)
			if t > 0.02 and t < 0.98:
				stops.append(t)
	stops.sort()
	for k in stops.size() - 1:
		var t0 := stops[k]
		var t1 := stops[k + 1]
		_quad(map, st, q[0].lerp(q[3], t0), q[1].lerp(q[2], t0), q[1].lerp(q[2], t1), q[0].lerp(q[3], t1),
				PAVING_LAYER, _rusted(lerpf(u.x, u.y, t0)), Vector4(s0, s1, lerpf(was.x, was.y, t0), lerpf(was.x, was.y, t1)),
				0.356, _rusted(lerpf(u.x, u.y, t1)))


## Metres from the track's middle to each end of a cross-section's piece, the inner side negative.
static func _across(a: Vector3, b: Vector3, middle: Vector2) -> Vector2:
	var p := Vector2(a.x, a.z) - middle
	var q := Vector2(b.x, b.z) - middle
	var dir := (q - p).normalized()
	return Vector2(p.dot(dir), q.dot(dir))


static func _rusted(u: float) -> Color:
	return RUST.lerp(PAVING, clampf((absf(absf(u) - GAUGE_HALF) - HEAD_HALF) / RUST_W, 0.0, 1.0))


static func _rail(map, st, a: Vector3, b: Vector3, c: Vector3, d: Vector3, h0: float,
		h1: float, s0: float, s1: float, inner: bool, sides: bool) -> void:
	var a_top := a + Vector3.UP * h0
	var b_top := b + Vector3.UP * h0
	var c_top := c + Vector3.UP * h1
	var d_top := d + Vector3.UP * h1
	var half := HEAD_HALF if inner else -HEAD_HALF
	_quad(map, st, a_top, c_top, d_top, b_top, L_STEEL, STEEL, Vector4(s0, s1, half, -half))
	if sides:
		_quad(map, st, a, c, c_top, a_top, map.L_RAIL, STEEL_SIDE, Vector4.ZERO, BIAS, Color.TRANSPARENT, true)
		_quad(map, st, b_top, d_top, d, b, map.L_RAIL, STEEL_SIDE, Vector4.ZERO, BIAS, Color.TRANSPARENT, true)


## `far` colours the second edge (c, d). A top faces straight up like the rest of the ground, so that the quads along a track
## and beside each other share their corners (chunked_surface.gd index_arrays); only a `steep` face, a kerb's or a rail's side, has its own.
static func _quad(map, st, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		layer: float, colour: Color, uv: Vector4, bias := BIAS, far := Color.TRANSPARENT, steep := false) -> void:
	var u0 := Vector2(uv.x, uv.z)
	var u1 := Vector2(uv.y, uv.z)
	var u2 := Vector2(uv.y, uv.w)
	var u3 := Vector2(uv.x, uv.w)
	if far.a == 0.0:
		far = colour
	_triangle(map, st, a, b, c, layer, [colour, colour, far], u0, u1, u2, bias, steep)
	_triangle(map, st, a, c, d, layer, [colour, far, far], u0, u2, u3, bias, steep)


static func _triangle(map, st, a: Vector3, b: Vector3, c: Vector3,
		layer: float, colours: Array[Color], u0: Vector2, u1: Vector2, u2: Vector2, bias: float, steep: bool) -> void:
	var cross := (c - a).cross(b - a)  # Godot's front winding is clockwise.
	if cross.length_squared() < 1e-12 or (map._in_sector and not map._touches(a, b, c)):
		return
	var normal := cross.normalized() if steep else Vector3.UP
	for vertex in [[a, u0, colours[0]], [b, u1, colours[1]], [c, u2, colours[2]]]:
		st.set_normal(normal)
		st.set_color(vertex[2])
		st.set_uv(Vector2(bias, layer))
		st.set_uv2(vertex[1])
		st.add_vertex(vertex[0])
