extends RefCounted
## Real-looking low-poly cars of every class for the reels, which could drive in the game too (F, 2026-12-23:
## low-poly, real car colours, tuned with taste, never like a toy). One flat mesh each in the game's own
## material, from one data file, game/data/show_cars/ID.json:
##
##   body    stations nose to tail: [z, half width, sill y, crease y, wing-top y, middle y (, dip between the wings)]
##   cabin   stations: [z, half foot, foot y, half roof, roof y]
##   wheels  per axle [front, rear]: axle z, r, wide, flare (how far the arch stands out); rim, lip_ink, flare_ink;
##           holes (the alloy's dark windows) and hole (their half width); sides, rim_r (rim to tyre), gap (tyre
##           to arch), lip (the arch's), sill (where the arch ends), steps
##   marks   colour laid on the shell, seen from `on` (side, left, right, top, front, back): a convex polygon in metres
##           ((z, y), (x, z) or (x, y)), "mx" for both halves, "lamp": "head" or "tail", "up": which layer
##   add     solid extras: box (at, size, turn), disc (at, out, r, deep, ring, inner)
##   inks    names for colours: "paint" always, "roof" if it differs
## Street cars use the same stations and marks. Their finish names are shared by the fleet, marks
## can carry "signal" (1 front, 3 rear, with +1 for the right) or "sky" (height of the sky band's
## lower edge). "fascia" marks stay on the upright nose, below the bonnet. "plate_y" gives the
## centre of the inset at the rear, "front_gap" the tyre clearance along the front arch, and "bed" the pickup bed's
## [front z, rear z, half width, rim y, floor y].
##
## One factory colour, a low stance, rims that fill the arches, dark glass and a little chrome. It has to read
## when the car is 40 pixels long, so the outline comes first.

const Models := preload("res://scripts/models.gd")
const DIR := "res://data/show_cars/"
## Over a car's shell, per layer of marks.
const LIFT := 0.005

static var _meshes := {}
## Their arrays, kept for `put`: read back from the mesh they make the phone wait for every frame it is still drawing.
static var _arrays := {}


static func ids() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".json"):
			out.append(f.get_basename())
	return out


## The car's mesh, nose at -z, standing on y = 0, for Models.material(). Built once.
## `paint`: another coat than its own (an HTML colour).
static func mesh(id: String, paint := "") -> ArrayMesh:
	var key := id + paint
	if not _meshes.has(key):
		var spec: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + id + ".json"))
		if not spec is Dictionary:
			push_error("show_cars: no car %s" % id)
			return null
		if paint != "":
			spec["inks"]["paint"] = paint
		_meshes[key] = _build(spec)
	return _meshes[key]


## Car `id` in `paint` into the caller's mesh, stood at `xf`. (Not SurfaceTool.append_from: it turns the tool to an indexed mesh,
## and what was in it without indices is lost.)
static func put(st: SurfaceTool, id: String, paint: String, xf: Transform3D) -> void:
	var key := id + paint
	if not _arrays.has(key):
		_arrays[key] = mesh(id, paint).surface_get_arrays(0)
	var arrays: Array = _arrays[key]
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var order: Variant = arrays[Mesh.ARRAY_INDEX]
	for i: int in (order if order != null else range(at.size())):
		st.set_color(colours[i])
		st.set_normal(xf.basis * normals[i])
		st.set_uv(uvs[i])
		st.add_vertex(xf * at[i])


static func _build(spec: Dictionary) -> ArrayMesh:
	return _shape(spec).mesh(true)


## Street geometry shares the show-car shell, clipped marks, wheels and extras.
static func _shape(spec: Dictionary, street := false) -> Models.Shape:
	var s := Models.Shape.new()
	var inks: Dictionary = spec.get("inks", {})
	var body: Array = spec["body"]
	var rings := _body_rings(body)
	var paint := _fin(inks, "paint", "", street)
	_shell(s, rings, paint, street, [], spec.get("bed", []))
	if street:
		_street_plate(s, rings[-1], float(spec["plate_y"]), paint)
	_shell(s, _cabin_rings(spec["cabin"]), _fin(inks, "roof" if inks.has("roof") else "paint", "", street),
			false, _fin(inks, "roof", "", true) if street else [])
	var shell := s.pos.size()
	var panels := _street_panels(s, shell) if street else {}
	for m: Dictionary in spec.get("marks", []):
		var side_signal := float(m.get("signal", 0))
		var sky := float(m.get("sky", INF))
		for flip: float in ([1.0, -1.0] if m.get("mx", false) else [1.0]):
			var poly := PackedVector2Array()
			for p: Array in m["p"]:
				poly.append(Vector2(p[0] * flip, p[1]))
			var f := _fin(inks, str(m["ink"]), str(m.get("lamp", "")), street)
			if side_signal > 0.0:
				f = Models.fin(Models.HAZARD, Models.TRAFFIC_SIGNAL, side_signal + (1.0 if flip > 0.0 else 0.0))
			var on := str(m["on"])
			var lift := LIFT * int(m.get("up", 1))
			var rear_lens: bool = m.get("lamp", "") == "tail"
			if street:
				if on == "fascia":
					_fascia_mark(s, rings[0], poly, f, lift)
				elif on == "side":
					_street_mark(s, panels["left"], "left", poly, f, lift, sky, rear_lens)
					_street_mark(s, panels["right"], "right", poly, f, lift, sky, rear_lens)
				else:
					_street_mark(s, panels[on], on, poly, f, lift, sky, rear_lens)
			else:
				_mark(s, shell, on, poly, f, lift)
	_wheels(s, spec["wheels"], body, inks, street, panels)
	for d: Dictionary in spec.get("add", []):
		for flip: float in ([1.0, -1.0] if d.get("mx", false) else [1.0]):
			_add(s, d, flip, inks, street)
	if street:
		_street_dress(s, spec)
	return s


const STREET_INKS := {
	"glass": Color("#202c37"), "seam": Color("#353b42"), "plastic": Color("#282c31"),
	"plate": Models.PLATE, "blue": Color("#2757a0"), "reflector": Color("#781c24"),
	"clear": Color("#c6cdd0"), "bed": Color("#34383d"),
}
const SKY := Color("#536579")


static func _fin(inks: Dictionary, ink: String, lamp := "", street := false) -> Array:
	if street:
		match lamp:
			"head": return Models.fin(Models.HEADLIGHT, Models.HEAD_LAMP, Models.ROAD_LAMP_FACE)
			"tail": return Models.fin(Models.TAIL, Models.TAIL_LAMP, Models.ROAD_LAMP_FACE)
		match ink:
			"paint": return Models._car_finish(Color.WHITE, Models.PAINT, 0)
			"roof": return Models._car_finish(Color.WHITE, Models.PAINT, 0, 1)
			"trim": return Models._car_finish(Color.WHITE, Models.FIXED, 0, 2)
			"hub": return Models._car_finish(Color.WHITE, Models.FIXED, 0, 3)
		return Models.fin(STREET_INKS[ink])
	var c := Color(str(inks.get(ink, ink)))
	return Models.fin(c, Models.HEAD_LAMP if lamp == "head" else Models.TAIL_LAMP if lamp == "tail" else Models.FIXED)


# ---- the shell ----

## Each ring from the right sill over the top to the left one.
static func _body_rings(body: Array) -> Array[PackedVector3Array]:
	var rings: Array[PackedVector3Array] = []
	for b: Array in body:
		var z: float = b[0]
		var w: float = b[1]
		var half := [Vector2(w * 0.93, b[2]), Vector2(w, b[3]), Vector2(w * 0.90, b[4]), Vector2(w * 0.58, float(b[4]) - (float(b[6]) if b.size() > 6 else 0.0)), Vector2(0.0, b[5])]
		rings.append(_whole(half, z))
	return rings


static func _cabin_rings(cabin: Array) -> Array[PackedVector3Array]:
	var rings: Array[PackedVector3Array] = []
	for c: Array in cabin:
		var rise: float = maxf(float(c[4]) - float(c[2]), 0.0)
		var edge := minf(0.07, rise * 0.4)
		var half := [Vector2(c[1], c[2]), Vector2(lerpf(c[1], c[3], 0.93 if rise > 0.0 else 0.0), float(c[2]) + rise - edge), Vector2(float(c[3]) - edge * 0.9, c[4]), Vector2(0.0, float(c[4]) + edge * 0.3)]
		if rise == 0.0:
			half = [Vector2(c[1], c[2]), Vector2(c[1], c[2]), Vector2(float(c[1]) * 0.9, float(c[2]) + 0.004), Vector2(0.0, float(c[2]) + 0.012)]
		rings.append(_whole(half, c[0]))
	return rings


static func _whole(half: Array, z: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for p: Vector2 in half:
		ring.append(Vector3(p.x, p.y, z))
	for i in range(half.size() - 2, -1, -1):
		ring.append(Vector3(-half[i].x, half[i].y, z))
	return ring


static func _shell(s: Models.Shape, rings: Array[PackedVector3Array], f: Array,
		open_rear := false, roof := [], bed := []) -> void:
	for i in rings.size() - 1:
		var a := rings[i]
		var b := rings[i + 1]
		var core := Vector3(0.0, a[0].y, (a[0].z + b[0].z) * 0.5)
		for k in a.size() - 1:
			var mid := (a[k] + a[k + 1] + b[k] + b[k + 1]) * 0.25
			# The outward side of a face: away from the car's axis, and ahead or behind where it slopes.
			var n := (b[k] - a[k + 1]).cross(b[k + 1] - a[k])
			if n.dot(mid - core) < 0.0:
				n = -n
			if n.length_squared() > 1e-10:
				var cap := roof if not roof.is_empty() and i > 0 and i < rings.size() - 2 and k in [2, 3] else f
				if not bed.is_empty() and is_equal_approx(a[0].z, bed[0]) and is_equal_approx(b[0].z, bed[1]) and k in [3, 4]:
					_bed(s, a, b, k, bed, f)
				else:
					s.quad_flat(a[k], a[k + 1], b[k + 1], b[k], cap, n)
	for end in ([0] if open_rear else [0, rings.size() - 1]):
		var r := rings[end]
		for k in range(1, r.size() - 1):
			s.tri(r[0], r[k], r[k + 1], f, Vector3(0, 0, -1 if end == 0 else 1))


## Each half of the load bed joins the existing shoulder at the bed's rim.
static func _bed(s: Models.Shape, a: PackedVector3Array, b: PackedVector3Array, k: int, bed: Array, paint: Array) -> void:
	var sign_x := 1.0 if k == 3 else -1.0
	var rim_x := sign_x * float(bed[2])
	var rim_y: float = bed[3]
	var floor_y: float = bed[4]
	var front := Vector3(rim_x, rim_y, a[0].z + 0.025)
	var rear := Vector3(rim_x, rim_y, b[0].z - 0.025)
	var inner_f := Vector3(0, rim_y, front.z)
	var inner_r := Vector3(0, rim_y, rear.z)
	var step := Vector3(0, floor_y - rim_y, 0)
	var edge := 3 if k == 3 else 5
	s.quad(a[edge], b[edge], rear, front, paint, Vector3.UP)
	s.quad(a[edge], front, inner_f, a[4], paint, Vector3.UP)
	s.quad(b[edge], b[4], inner_r, rear, paint, Vector3.UP)
	var liner := Models.fin(STREET_INKS["bed"])
	s.quad(front, rear, rear + step, front + step, liner, Vector3(-sign_x, 0, 0))
	s.quad(front, front + step, inner_f + step, inner_f, liner, Vector3.BACK)
	s.quad(rear, inner_r, inner_r + step, rear + step, liner, Vector3.FORWARD)
	s.quad(front + step, rear + step, inner_r + step, inner_f + step, liner, Vector3.UP)


## A four-sided recess cut into the rear cap, with the plate and blue strip on its backing.
static func _street_plate(s: Models.Shape, ring: PackedVector3Array, y: float, paint: Array) -> void:
	var face := PackedVector2Array()
	for p in ring:
		face.append(Vector2(p.x, p.y))
	var z := ring[0].z
	var rim := Rect2(-0.31, y - 0.083, 0.62, 0.166)
	for panel: Rect2 in [Rect2(-2, 0, 4, rim.position.y), Rect2(-2, rim.end.y, 4, 2),
			Rect2(-2, rim.position.y, rim.position.x + 2, rim.size.y), Rect2(rim.end.x, rim.position.y, 2, rim.size.y)]:
		for piece in Geometry2D.intersect_polygons(face, _rect_points(panel)):
			var order := Geometry2D.triangulate_polygon(piece)
			for i in range(0, order.size(), 3):
				s.tri(_at_z(piece[order[i]], z), _at_z(piece[order[i + 1]], z), _at_z(piece[order[i + 2]], z), paint, Vector3.BACK)
	var mouth := _rect_points(rim)
	var inset := _rect_points(rim.grow(-0.028))
	var trim := Models.fin(STREET_INKS["plastic"])
	for i in 4:
		var j := (i + 1) % 4
		var out := (rim.get_center() - (mouth[i] + mouth[j]) * 0.5).normalized()
		s.quad(_at_z(mouth[i], z), _at_z(mouth[j], z), _at_z(inset[j], z - 0.048),
				_at_z(inset[i], z - 0.048), trim, Vector3(out.x, out.y, 0.5))
	_flat_rect(s, rim.grow(-0.028), z - 0.048, trim)
	_flat_rect(s, Rect2(-0.252, y - 0.045, 0.504, 0.09), z - 0.046, Models.fin(Models.PLATE))
	_flat_rect(s, Rect2(-0.252, y - 0.045, 0.038, 0.09), z - 0.045, Models.fin(STREET_INKS["blue"]))


static func _rect_points(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


static func _at_z(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)


static func _flat_rect(s: Models.Shape, rect: Rect2, z: float, f: Array) -> void:
	var p := _rect_points(rect)
	s.quad(_at_z(p[0], z), _at_z(p[1], z), _at_z(p[2], z), _at_z(p[3], z), f, Vector3.BACK)


static func _street_dress(s: Models.Shape, spec: Dictionary) -> void:
	var body: Array = spec["body"]
	var cabin: Array = spec["cabin"]
	var nose: Array = body[0]
	var cowl: Array = body[2]
	var mirror: Array = spec["add"][0]["at"]
	Models._dress(s, {"L": float(body[-1][0]) - float(nose[0]), "W": float(mirror[0]) - 0.035,
			"roof_y": (float(cabin[1][4]) + float(cabin[-2][4])) * 0.5 + 0.018,
			"roof_z0": cabin[1][0], "roof_z1": cabin[-2][0], "road_pilot": true,
			"cowl_z": float(mirror[2]) - 0.11, "cowl_y": float(mirror[1]) - 0.075},
			Vector2(nose[0], nose[5]), Vector2(cowl[0], cowl[5]))


# ---- colour on the shell ----

const LOOKS := {"left": Vector3.LEFT, "right": Vector3.RIGHT, "top": Vector3.UP, "front": Vector3.FORWARD, "back": Vector3.BACK}
## The front sheet's 25-degree quarter view, elevated 24 degrees. The cap and back-facing
## portion of the corner can carry red. Leave the forward-visible wing body coloured.
const FRONT_QUARTER := Vector3(0.3861, 0.4067, -0.8280)


## One clipped polygon on the front cap. Lamps here cannot spill onto the bonnet.
static func _fascia_mark(s: Models.Shape, ring: PackedVector3Array, poly: PackedVector2Array, f: Array, lift: float) -> void:
	var face := PackedVector2Array()
	for k in [0, 1, 2, 6, 7, 8]:
		face.append(Vector2(ring[k].x, ring[k].y))
	var z := ring[0].z - lift
	for piece in Geometry2D.intersect_polygons(face, poly):
		var order := Geometry2D.triangulate_polygon(piece)
		for i in range(0, order.size(), 3):
			s.tri(_at_z(piece[order[i]], z), _at_z(piece[order[i + 1]], z), _at_z(piece[order[i + 2]], z), f, Vector3.FORWARD)


## Reuse the projections across a street car's marks. Most are small details on only one panel.
static func _street_panels(s: Models.Shape, shell: int) -> Dictionary:
	var by_side := {"left": [], "right": [], "top": [], "front": [], "back": []}
	for i in range(0, shell, 3):
		if s.solid[i / 3] == 0:
			continue
		var n := (s.pos[i + 1] - s.pos[i]).cross(s.pos[i + 2] - s.pos[i]).normalized()
		n = -n if n.dot(s.nrm[i]) < 0.0 else n
		for side: String in LOOKS:
			if n.dot(LOOKS[side]) < 0.35:
				continue
			var tri := PackedVector2Array([_flat(s.pos[i], side), _flat(s.pos[i + 1], side), _flat(s.pos[i + 2], side)])
			if Geometry2D.is_polygon_clockwise(tri):
				tri.reverse()
			by_side[side].append([i, n, tri, _bounds_2d(tri)])
	return by_side


static func _bounds_2d(poly: PackedVector2Array) -> Rect2:
	var bounds := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		bounds = bounds.expand(p)
	return bounds


static func _street_mark(s: Models.Shape, panels: Array, on: String, poly: PackedVector2Array,
		f: Array, lift: float, sky: float, rear_lens := false) -> void:
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	var bounds := _bounds_2d(poly)
	var offset: Vector3 = LOOKS[on] * lift
	for panel: Array in panels:
		var area: Rect2 = panel[3]
		if area.intersects(bounds):
			if rear_lens and on != "back":
				var n: Vector3 = s.nrm[panel[0]]
				n.x = absf(n.x)
				if n.dot(FRONT_QUARTER) > 0.0:
					continue
			_lay_mark(s, panel[0], on, poly, panel[2], panel[1], offset, f, sky)


## The polygon laid on every face of the shell that looks its way: cut to each triangle, so it folds with the car.
static func _mark(s: Models.Shape, shell: int, on: String, poly: PackedVector2Array, f: Array, lift: float) -> void:
	if on == "side":
		_mark(s, shell, "left", poly, f, lift)
		_mark(s, shell, "right", poly, f, lift)
		return
	var look: Vector3 = LOOKS[on]
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	for i in range(0, shell, 3):
		# The triangle's own plane: its shading normal is shared with the other half of a slightly bent panel.
		var n := (s.pos[i + 1] - s.pos[i]).cross(s.pos[i + 2] - s.pos[i]).normalized()
		n = -n if n.dot(s.nrm[i]) < 0.0 else n
		if n.dot(look) < 0.35:
			continue
		var tri := PackedVector2Array()
		for k in 3:
			tri.append(_flat(s.pos[i + k], on))
		if Geometry2D.is_polygon_clockwise(tri):
			tri.reverse()
		_lay_mark(s, i, on, poly, tri, n, look * lift, f)


static func _lay_mark(s: Models.Shape, i: int, on: String, poly: PackedVector2Array,
		tri: PackedVector2Array, n: Vector3, offset: Vector3, f: Array, sky := INF) -> void:
	for piece in Geometry2D.intersect_polygons(tri, poly):
		if piece.size() < 3 or _area(piece) < 1e-5:
			continue
		var at := PackedVector3Array()
		for q in piece:
			at.append(_back(q, on, s.pos[i], n) + offset)  # one direction so folds keep their seams closed
		s._flat = s.nrm[i]
		for k in range(1, at.size() - 1):
			var first := s.pos.size()
			s.tri(at[0], at[k], at[k + 1], f, n)
			if sky < INF:
				for v in range(first, first + 3):
					if s.pos[v].y > sky + 0.003:
						s.col[v] = SKY
		s._flat = Vector3.ZERO


static func _area(p: PackedVector2Array) -> float:
	var sum := 0.0
	for i in p.size():
		sum += p[i].cross(p[(i + 1) % p.size()])
	return absf(sum) * 0.5


static func _flat(p: Vector3, on: String) -> Vector2:
	if on in ["left", "right"]:
		return Vector2(p.z, p.y)
	return Vector2(p.x, p.z) if on == "top" else Vector2(p.x, p.y)


## The point of the face's plane that shows at q.
static func _back(q: Vector2, on: String, p: Vector3, n: Vector3) -> Vector3:
	if on in ["left", "right"]:
		return Vector3(p.x - (n.y * (q.y - p.y) + n.z * (q.x - p.z)) / n.x, q.y, q.x)
	if on == "top":
		return Vector3(q.x, p.y - (n.x * (q.x - p.x) + n.z * (q.y - p.z)) / n.y, q.y)
	return Vector3(q.x, q.y, p.z - (n.x * (q.x - p.x) + n.y * (q.y - p.y)) / n.z)


# ---- wheels and arches ----

static func _width_at(body: Array, z: float) -> float:
	for i in body.size() - 1:
		if z <= float(body[i + 1][0]):
			return lerpf(body[i][1], body[i + 1][1], clampf(inverse_lerp(body[i][0], body[i + 1][0], z), 0.0, 1.0))
	return body[-1][1]


static func _wheels(s: Models.Shape, w: Dictionary, body: Array, inks: Dictionary, street := false, panels := {}) -> void:
	# Rounder, bigger rims in tight arches make a car look tuned and not like a toy.
	var sides := int(w.get("sides", 10))
	var tyre := Models.fin(Models.TYRE)
	var well := Models.fin(Models.WELL)
	var rim := _fin(inks, str(w.get("rim", "#d5d8dc")), "", street)
	var flare := _fin(inks, str(w.get("flare_ink", "paint")), "", street)
	for i in 2:
		var z: float = w["axle"][i]
		var r: float = w["r"][i]
		var wide: float = w["wide"][i]
		var skin := _width_at(body, z)
		var reach: float = float(w["flare"][i])
		var out := skin + reach
		for side: float in [-1.0, 1.0]:
			var ring: Array[Vector2] = []
			for k in sides:
				var a := TAU * (k + 0.5) / sides - PI * 0.5
				ring.append(Vector2(cos(a), sin(a)))
			var hub := r * cos(PI / sides)
			var at := func(x: float, k: int, scale: float) -> Vector3:
				return Vector3(x * side, hub + ring[k % sides].y * scale, z + ring[k % sides].x * scale)
			var face := Vector3(side, 0, 0)
			var rr := r * float(w.get("rim_r", 0.70))
			for k in sides:
				var mid := (ring[k] + ring[(k + 1) % sides]) * 0.5
				if street or mid.y < 0.6:  # the top of the show car's tread is up in the arch
					s.quad(at.call(out - wide, k, r), at.call(out, k, r), at.call(out, k + 1, r), at.call(out - wide, k + 1, r), tyre, Vector3(0, mid.y, mid.x))
				s.quad(at.call(out, k, r), at.call(out, k + 1, r), at.call(out - 0.004, k + 1, rr), at.call(out - 0.004, k, rr), tyre, face)
			# A polished lip round a dished alloy with dark windows.
			var lip_ink := _fin(inks, str(w.get("lip_ink", "chrome")), "", street)
			for k in sides:
				s.quad(at.call(out + 0.004, k, rr), at.call(out + 0.004, k + 1, rr), at.call(out - 0.012, k + 1, rr * 0.86), at.call(out - 0.012, k, rr * 0.86), lip_ink, face)
			for k in range(1, sides - 1):
				s.tri(at.call(out - 0.012, 0, rr * 0.86), at.call(out - 0.012, k, rr * 0.86), at.call(out - 0.012, k + 1, rr * 0.86), rim, face)
				if street:
					s.tri(at.call(out - wide, 0, r), at.call(out - wide, k, r), at.call(out - wide, k + 1, r), tyre, -face)
			var c := Vector3((out - 0.005) * side, hub, z)
			for k in int(w["holes"]):
				var a := TAU * k / int(w["holes"]) + PI * 0.5
				var dir := Vector3(0, sin(a), cos(a)) * rr
				var across := Vector3(0, cos(a), -sin(a)) * rr * float(w.get("hole", 0.17))
				s.quad(c + dir * 0.36 - across * 0.35, c + dir * 0.36 + across * 0.35, c + dir * 0.76 + across, c + dir * 0.76 - across, well, face)
			if i == 0 and street and w.has("front_gap"):
				_front_well(s, panels, side, z, hub, r, float(w["front_gap"]), ring, well)
				continue
			# The dark opening, and the arch standing out over it.
			var ar := r + float(w.get("gap", 0.055))
			var sill: float = w.get("sill", 0.225)
			var a0 := asin(clampf((sill - hub) / ar, -1.0, 1.0))
			var steps := int(w.get("steps", 5))
			var arc: Array[Vector2] = []
			for k in steps + 1:
				var a := lerpf(a0, PI - a0, float(k) / steps)
				arc.append(Vector2(cos(a), sin(a)))
			var p := func(x: float, k: int, rad: float) -> Vector3:
				return Vector3(x * side, hub + arc[k].y * rad, z + arc[k].x * rad)
			for k in range(1, steps):
				s.tri(p.call(skin + 0.004, 0, ar), p.call(skin + 0.004, k, ar), p.call(skin + 0.004, k + 1, ar), well, face)
			if reach > 0.03:
				var lip := ar + float(w.get("lip", 0.075))
				# Leave the outside of the street tyre visible under the arch from the high lens.
				var arch_x := skin + reach - (0.022 if street else 0.0)
				for k in steps:
					var up := Vector3(0, arc[k].y + arc[k + 1].y, arc[k].x + arc[k + 1].x)
					s.quad(p.call(arch_x, k, ar), p.call(arch_x, k + 1, ar), p.call(arch_x, k + 1, lip), p.call(arch_x, k, lip), flare, face)
					s.quad(p.call(arch_x, k, lip), p.call(arch_x, k + 1, lip), p.call(skin - 0.03, k + 1, lip + reach * 0.9), p.call(skin - 0.03, k, lip + reach * 0.9), flare, up + face)


## Project an expanded copy of the tyre polygon onto the wing. The opening follows the same facets
## as the tread and follows the shell across the crease, including where the wing tapers at the nose.
static func _front_well(s: Models.Shape, panels: Dictionary, side: float, z: float, hub: float,
		r: float, gap: float, ring: Array[Vector2], well: Array) -> void:
	var on := "left" if side < 0.0 else "right"
	var poly := PackedVector2Array()
	for p in ring:
		poly.append(Vector2(z, hub) + p * (r + gap))
	_street_mark(s, panels[on], on, poly, well, LIFT, INF)


# ---- extras ----

static func _add(s: Models.Shape, d: Dictionary, flip: float, inks: Dictionary, street := false) -> void:
	var f := _fin(inks, str(d["ink"]), str(d.get("lamp", "")), street)
	match str(d["k"]):
		"box":
			var turn: Array = d.get("turn", [0, 0, 0])
			s.xform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(turn[0]), deg_to_rad(turn[1]) * flip, deg_to_rad(turn[2]) * flip)), Vector3(d["at"][0] * flip, d["at"][1], d["at"][2]))
			s.box(Vector3.ZERO, Vector3(d["size"][0], d["size"][1], d["size"][2]), f, d.get("bottom", false))
			s.xform = Transform3D.IDENTITY
		"disc":
			var out := Vector3(d["out"][0] * flip, d["out"][1], d["out"][2]).normalized()
			_disc(s, Vector3(d["at"][0] * flip, d["at"][1], d["at"][2]), out, d["r"], float(d.get("deep", 0.05)), _fin(inks, str(d.get("ring", d["ink"])), "", street), f, float(d.get("inner", 0.8)))
		_:
			push_error("show_cars: no such extra: %s" % d["k"])


## A short drum of eight sides standing on the shell: a round lamp, a spare tyre, a roof light.
static func _disc(s: Models.Shape, at: Vector3, out: Vector3, r: float, deep: float, ring: Array, face: Array, inner: float) -> void:
	var u := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := out.cross(u)
	for k in 8:
		var a := u * cos(TAU * (k + 0.5) / 8.0) + v * sin(TAU * (k + 0.5) / 8.0)
		var b := u * cos(TAU * (k + 1.5) / 8.0) + v * sin(TAU * (k + 1.5) / 8.0)
		s.quad(at + a * r, at + b * r, at + b * r - out * deep, at + a * r - out * deep, ring, a + b)
		if inner < 1.0:
			s.quad(at + a * r, at + b * r, at + b * r * inner, at + a * r * inner, ring, out)
		s.tri(at, at + a * r * inner, at + b * r * inner, face, out)
