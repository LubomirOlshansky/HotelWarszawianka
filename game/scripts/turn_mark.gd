extends MeshInstance3D
## Paints one manoeuvre on the road for a street-level lens. Geometry belongs to the junction
## and its exit, so the painted line stays put as the car trims the route on its way through.

const Beacon := preload("res://scripts/beacon.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
const UiKit := preload("res://scripts/ui_kit.gd")

const BEFORE := 22.0
const AFTER := 16.0
const STEP := 1.5
const WIDTH := 1.3
const HEAD_LENGTH := 5.0
const HEAD_WIDTH := 3.8
const ROAD_LIFT := 0.25
const SOFT_START := 10.0
## Quiet: it helps, it does not command (the road and its own markings show through).
const ALPHA := 0.42
const FADE_IN := 0.25
const FADE_OUT := 0.20
## A bell-shaped average rounds a right angle to about an 8 m radius. Sample symmetrically
## in route metres, so the result does not depend on how the graph split the centreline.
const SMOOTH_SIGMA := 8.5
const SMOOTH_STEPS := 16

var _junction := Vector2.INF
var _outgoing: Vector3 = Vector3.INF
var _hold_at := Vector2.INF
var _hold_way := Vector2.ZERO
var _alpha := 0.0
var _want := 0.0
var _start_alpha := PackedFloat32Array()
var _attributes := PackedByteArray()
var _stride := 0
var _colour_at := 0


func _init() -> void:
	name = "turn_mark"
	top_level = true
	material_override = Beacon.Circle.shared_material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()


## Reuse the paint through a route refresh. If two nearby turns overlap in time, let the first
## fade before introducing the next, so the road carries just one mark.
func show_turn(track: RouteTrack, turn: Dictionary, level: float) -> void:
	var outgoing := _exit_key(track, turn)
	var junction := _junction_key(track, turn, outgoing)
	if junction != _junction or outgoing != _outgoing:
		if visible:
			fade_out()
			return
		_junction = junction
		_outgoing = outgoing
		mesh = _build(track, turn, level)
		var end := float(turn["end"]) + RouteTrack.TURN_PAST
		_hold_at = track.point_along(end)
		_hold_way = (_hold_at - track.point_along(end - 1.0)).normalized()
	if mesh != null and _want == 0.0:
		show()
		_want = 1.0
		set_process(true)


## The paint stays through the turn even if the heading test briefly drops the hint. A route
## refreshed from just beyond the junction may have lost the bend, so use the cached exit too.
func holds(track: RouteTrack, turn: Dictionary) -> bool:
	if _want == 0.0:
		return false
	if not turn.is_empty():
		var outgoing := _exit_key(track, turn)
		if outgoing == _outgoing and _junction_key(track, turn, outgoing) == _junction:
			return track.along >= float(turn["at"])
	var left := _hold_at - track.point_along(track.along)
	return left.length_squared() <= RouteTrack.TURN_PAST ** 2 and left.dot(_hold_way) > 0.0 and track.way().dot(_hold_way) > 0.5


## A turn detected from a new start can nominate a different sample within the same bend.
## The exit's graph node stays put. A roundabout instead keeps its original entry.
static func _junction_key(track: RouteTrack, turn: Dictionary, outgoing: Vector3) -> Vector2:
	if outgoing.y >= 0.0 and int(turn["exit"]) == 0:
		return track.graph.node_pos[track.graph.e_a[int(outgoing.y)]]
	return turn["junction"]


## The directed exit edge distinguishes streets and stacked roads at the same junction.
## Owners without edge IDs still have a stable point just down the outgoing road.
static func _exit_key(track: RouteTrack, turn: Dictionary) -> Vector3:
	if not turn.has("mark_exit"):
		var edge := int(turn.get("exit_edge", -1))
		if edge < 0 and not track.ids.is_empty():
			for i in range(int(turn["i"]) + 1, track.ids.size()):
				if track.ids[i] >= 0 and track.cum[i] > float(turn["end"]) + 0.01:
					edge = track.ids[i]
					break
		var p := track.point_along(float(turn["end"]) + HEAD_LENGTH)
		turn["mark_exit"] = Vector3(0.0, edge, 0.0) if edge >= 0 else Vector3(p.x, -1.0, p.y)
	return turn["mark_exit"]


## A camera, route or settings change can take the mark out of view immediately.
func hide_now(forget := false) -> void:
	if visible:
		hide()
		set_process(false)
		if _alpha != 0.0:
			_alpha = 0.0
			_write_alpha()
		_want = 0.0
	if forget:
		_junction = Vector2.INF


## Finishing the manoeuvre lets the paint fade where it was.
func fade_out() -> void:
	if visible and _want != 0.0:
		_want = 0.0
		set_process(true)


func _ready() -> void:
	set_process(visible and _alpha != _want)


func _process(dt: float) -> void:
	_alpha = move_toward(_alpha, _want, dt / (FADE_IN if _want > 0.0 else FADE_OUT))
	_write_alpha()
	if _alpha == 0.0:
		hide_now()
	elif _alpha == _want:
		set_process(false)


## Keep positions and indices in the same surface. RGBA8 and zero UVs feed the circle shader.
func _write_alpha() -> void:
	for i in _start_alpha.size():
		_attributes[i * _stride + _colour_at + 3] = roundi(255.0 * _alpha * _start_alpha[i])
	(mesh as ArrayMesh).surface_update_attribute_region(0, 0, _attributes)


## Smooth the centreline, pinning both ends to the route. The taper preserves the tangent near
## the arrow tip and keeps even a mark clipped by the route's start or end on its own roads.
static func _rounded(track: RouteTrack, at: float, start: float, stop: float) -> Vector2:
	var p := track.point_along(at)
	var blend := smoothstep(0.0, SOFT_START, minf(at - start, stop - at))
	if blend == 0.0:
		return p
	var sum := Vector2.ZERO
	var weight := 0.0
	for j in range(-SMOOTH_STEPS, SMOOTH_STEPS + 1):
		var d := j * STEP
		var w := exp(-0.5 * (d / SMOOTH_SIGMA) ** 2)
		sum += (track.point_along(clampf(at + d, 0.0, track.total())) - p) * w
		weight += w
	return p + sum * (blend / weight)


## Build an indexed strip and one head. Re-space the rounded line in metres, so even at an
## inside corner the rows remain about STEP apart. Keep the original route metres for height.
func _build(track: RouteTrack, turn: Dictionary, level: float) -> ArrayMesh:
	var start := maxf(0.0, float(turn["at"]) - BEFORE)
	var stop := minf(track.total(), float(turn["end"]) + AFTER)
	if stop - start < 1.0:
		return null
	var rounded := PackedVector2Array()
	var arc := PackedFloat32Array([0.0])
	var samples := ceili((stop - start) / STEP)
	for i in range(samples + 1):
		var p := _rounded(track, lerpf(start, stop, float(i) / samples), start, stop)
		if i > 0:
			arc.append(arc[-1] + rounded[-1].distance_to(p))
		rounded.append(p)
	var length := arc[-1]
	if length < 1.0:
		return null
	var base := length - minf(HEAD_LENGTH, length * 0.5)
	var rows := ceili(base / STEP)
	var centres := PackedVector3Array()
	for i in range(rows + 2):
		var d := base * i / rows if i <= rows else length
		var k := clampi(arc.bsearch(d), 1, samples)
		var f := inverse_lerp(arc[k - 1], arc[k], d) if arc[k] > arc[k - 1] else 0.0
		var p := rounded[k - 1].lerp(rounded[k], f)
		var along := lerpf(start, stop, (k - 1 + f) / samples)
		var h := _height(track, along, p, level)
		if not is_finite(h):
			return null
		centres.append(Vector3(p.x, h + ROAD_LIFT, p.y))
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	_start_alpha = PackedFloat32Array()
	for i in range(rows + 1):
		var way := centres[i + 1] - centres[i] if i == rows else centres[i + 1] - centres[maxi(0, i - 1)]
		var side := Vector3(-way.z, 0.0, way.x).normalized()
		vertices.append(centres[i] - side * WIDTH * 0.5)
		vertices.append(centres[i] + side * WIDTH * 0.5)
		var a := ALPHA * clampf(base * i / rows / SOFT_START, 0.0, 1.0)
		_start_alpha.append(a)
		_start_alpha.append(a)
		var j := i * 2
		if i < rows:
			indices.append_array([j, j + 2, j + 1, j + 1, j + 2, j + 3])
	var side := (vertices[-1] - vertices[-2]).normalized()
	var head := vertices.size()
	vertices.append(centres[rows] - side * HEAD_WIDTH * 0.5)
	vertices.append(centres[rows] + side * HEAD_WIDTH * 0.5)
	vertices.append(centres[-1])
	_start_alpha.append(_start_alpha[-1])
	_start_alpha.append(_start_alpha[-1])
	_start_alpha.append(ALPHA * minf(1.0, length / SOFT_START))
	indices.append_array([head, head + 2, head + 1])
	for i in range(0, indices.size(), 3):
		var a := vertices[indices[i]]
		if (vertices[indices[i + 1]] - a).cross(vertices[indices[i + 2]] - a).y >= 0.0:
			return null  # An exceptionally tight or doubled-back line has no clean strip.

	var colours := PackedColorArray()
	var uv := PackedVector2Array()
	var amber := UiKit.NAV_AMBER  # The HUD turn cue uses this colour directly in all hint modes.
	colours.resize(vertices.size())
	colours.fill(Color(amber, 0.0))
	uv.resize(vertices.size())
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var paint := ArrayMesh.new()
	paint.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var format := paint.surface_get_format(0)
	_stride = RenderingServer.mesh_surface_get_format_attribute_stride(format, vertices.size())
	_colour_at = RenderingServer.mesh_surface_get_format_offset(format, vertices.size(), Mesh.ARRAY_COLOR)
	_attributes = PackedByteArray()
	_attributes.resize(vertices.size() * _stride)
	for i in vertices.size():
		var byte := i * _stride + _colour_at
		_attributes[byte] = roundi(255.0 * amber.r)
		_attributes[byte + 1] = roundi(255.0 * amber.g)
		_attributes[byte + 2] = roundi(255.0 * amber.b)
	return paint


## Read the route's own deck or tunnel by edge ID. Interpolate a connector between known
## heights; a route with no IDs at all can still be snapped on the car's level.
static func _height(track: RouteTrack, along: float, p: Vector2, level: float) -> float:
	var k := clampi(track.cum.bsearch(along), 1, track.pts.size() - 1)
	var graph := track.graph
	if not track.ids.is_empty():
		var left := k - 1
		var right := k
		while left >= 0 and track.ids[left] < 0:
			left -= 1
		while right < track.ids.size() and track.ids[right] < 0:
			right += 1
		if left >= 0 and right < track.ids.size():
			var a := track.ids[left]
			var b := track.ids[right]
			if left == k - 1 and right == k:
				var sb := graph.project(b, p)
				if a == b:
					return graph.height(b, sb)
				var sa := graph.project(a, p)
				return graph.height(a, sa) if p.distance_squared_to(graph.point_at(a, sa)) < p.distance_squared_to(graph.point_at(b, sb)) else graph.height(b, sb)
			var ya := graph.height(a, graph.project(a, track.pts[left]))
			var yb := graph.height(b, graph.project(b, track.pts[right]))
			var t := inverse_lerp(track.cum[left], track.cum[right], along)
			return lerpf(ya, yb, t)
		if left >= 0 or right < track.ids.size():
			var i := left if left >= 0 else right
			var e := track.ids[i]
			return graph.height(e, graph.project(e, p))
	var hit := graph.snap(p, 16.0, (track.pts[k] - track.pts[k - 1]).normalized(),
			false, false, false, false, level)
	return graph.height(int(hit[0]), float(hit[2])) if not hit.is_empty() else NAN
