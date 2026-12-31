extends SceneTree
## Check the fitted meshes at the seat and in wheel space, where the same rim bounds every steering angle.

const Cabin := preload("res://scripts/cabin.gd")
const Models := preload("res://scripts/models.gd")
const Boar := preload("res://scripts/boar_models.gd")
const EyeView := preload("res://scripts/eye_view.gd")

const FINISH_GLOW_LIMIT := 0.10
const FINISH_LUMA_LIMIT := 0.080
const FINISH_CHANNEL_LIMIT := 0.090
const PALE_DIAL_LIMIT := 0.145
const MIRROR_LIMIT := 0.05
const GLOW_TOLERANCE := 0.001  ## Packed mesh colours round to 8 bits.
const PILLAR_LIMIT := 5.5
const ASPECT := 21.0 / 9.0
const REACH := 1.70

var _failures := 0
var _case := ""


func _initialize() -> void:
	var cabin := Cabin.new()
	for id: String in Models.PLAYER_BODIES:
		for rich: bool in [false, true]:
			_case = "%s %s" % [id, "rich" if rich else "low"]
			# White paint/stripe exercise the luminance cap. Each model also uses its own trim palette.
			cabin.fit(id, Color.WHITE, Color.WHITE, true, rich)
			var triangles := 0
			_expect(cabin.get_child_count() == 4, "four mesh instances with the toy fitted")
			for part: MeshInstance3D in cabin.get_children():
				_expect(part.material_override == Models.material() and part.mesh.get_surface_count() == 1 and
						part.mesh.surface_get_material(0) == null, "one surface on each part with the shared material")
				triangles += part.mesh.get_faces().size() / 3
				_lighting(cabin, part, id)
			var shell := _visible_faces(cabin._shell.mesh.get_faces(), cabin.eye)
			_roof(shell, cabin.eye, id)
			_door(shell, cabin.eye)
			_wheel(cabin._wheel.mesh)
			if id in ["tt", "mruczelago"]:
				_pillar(shell, cabin.eye)
				_expect(not _hits(shell, cabin.eye, Vector3(-1.25, -0.37, -1.0)),
						"left sill clears the near side of the crossing")
			print("cabin %s: %d triangles" % [_case, triangles])
	cabin.free()
	if _failures == 0:
		print("check_cabin: OK")
	_indoors()
	quit(0 if _failures == 0 else 1)


## The glow is only half of a night cabin: until 31 December the street lamps lit it like the road outside, twice
## over the glow, and halving the glow alone changed next to nothing in the picture.
func _indoors() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/actor.gdshader")
	var share := code.get_slice("const float INDOOR_LAMPS = ", 1).to_float()
	_expect(share > 0.0 and share <= 0.2 and code.contains("lamp_light(world_pos.xz) * (siren.z < -0.5 ? INDOOR_LAMPS : 1.4)"),
			"the lamps outside leave only a trace of light in the cabin")


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		print("check_cabin: FAIL · %s · %s" % [_case, message])


## Allow only the instrument faces and toy details to exceed the body finish budget.
## Match their colour and location so a bright fascia or spoke cannot pass as a light.
func _glow_limit(cabin: Cabin, part: MeshInstance3D, id: String, at: Vector3, rgb: String) -> float:
	if part == cabin._needle:
		return 1.5
	if part == cabin._head:
		if rgb == Boar.COAT_LIGHT.to_html(false):
			return 0.34
		if rgb == Boar.IVORY.to_html(false):
			return 0.32
		if rgb == Boar.NOSE.to_html(false):
			return 0.475
		if rgb == "ffffff":
			return 0.8
	if part != cabin._shell:
		return FINISH_GLOW_LIMIT
	if rgb == "8298ab":
		return MIRROR_LIMIT
	if rgb == Boar.COAT.to_html(false) and at.distance_to(Cabin.TOY) < 0.05:
		return 0.25
	var style: Array = Cabin.PROFILES[id]
	var dial: Color = style[Cabin.LIGHT]
	var trim: Color = style[Cabin.TRIM]
	var gauge := absf(at.x) < 0.225 and at.y > -0.216 and at.y < -0.065 and at.z > -0.700 and at.z < -0.645
	var radio := at.x > 0.21 and at.x < 0.34 and at.y > -0.316 and at.y < -0.230 and at.z > -0.625 and at.z < -0.55
	if gauge:
		if rgb == dial.to_html(false):
			return PALE_DIAL_LIMIT if id in ["hatch", "gr86"] else 1.1
		if rgb == Cabin.RED.to_html(false) or (rgb == Cabin.INK.to_html(false) and id in ["hatch", "gr86"]):
			return 1.0
		if rgb == trim.to_html(false) and (id == "bolonez" or (id == "gr86" and absf(at.z + 0.675) < 0.001)):
			return 0.84 if id == "gr86" else 0.7
	if radio:
		if id in ["bolonez", "bawarka"] and rgb == dial.to_html(false):
			return 0.85
		if (id == "hatch" and rgb == "66df85") or (id == "mjata" and rgb == Cabin.RED.to_html(false)):
			return 0.9 if id == "hatch" else 0.62
	return FINISH_GLOW_LIMIT


## Read every indexed triangle's vertices as the HERO shader reads them at full night.
## Use the full upward gain to bound every normal or interpolated fragment on a face.
func _lighting(cabin: Cabin, part: MeshInstance3D, id: String) -> void:
	var arrays := part.mesh.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var bad := 0
	var first := ""
	var outdoors := 0
	for i in range(0, indices.size(), 3):
		var at := (positions[indices[i]] + positions[indices[i + 1]] + positions[indices[i + 2]]) / 3.0
		if part == cabin._shell:
			at -= cabin.eye
		for j in range(i, i + 3):
			var idx := indices[j]
			var uv := uvs[idx]
			var colour := colours[idx]
			var limit := _glow_limit(cabin, part, id, at, colour.to_html(false))
			var gain := uv.y if uv.x == Cabin.INDOOR else 0.0
			if uv.x != Cabin.INDOOR:
				outdoors += 1
			var linear := colour.srgb_to_linear()
			var tint := Vector3(linear.r, linear.g + 0.028, linear.b + 0.008)
			var luma := tint.dot(Vector3(0.2126, 0.7152, 0.0722)) * gain
			var peak := maxf(tint.x, maxf(tint.y, tint.z)) * gain
			var body_finish := limit <= FINISH_GLOW_LIMIT
			var glare := body_finish and (luma > FINISH_LUMA_LIMIT + GLOW_TOLERANCE or peak > FINISH_CHANNEL_LIMIT + GLOW_TOLERANCE)
			if gain > limit + GLOW_TOLERANCE or glare:
				bad += 1
				if first.is_empty():
					first = "#%s at %s, glow %.3f / %.3f, luma %.3f, channel %.3f" % [
							colour.to_html(false), at, gain, limit, luma, peak]
	_expect(outdoors == 0, "part %d has %d vertices the street lamps light as if they stood in the road" % [part.get_index(), outdoors])
	_expect(bad == 0, "part %d has %d vertices over their night limit (%s)" % [part.get_index(), bad, first])


## Actor faces cull their backs. A ray must hit a triangle that actually draws toward the eye.
func _visible_faces(faces: PackedVector3Array, eye: Vector3) -> PackedVector3Array:
	var visible := PackedVector3Array()
	for i in range(0, faces.size(), 3):
		var a := faces[i]
		var b := faces[i + 1]
		var c := faces[i + 2]
		if (b - a).cross(c - a).dot(a - eye) > 0.0:
			visible.append(a)
			visible.append(b)
			visible.append(c)
	return visible


func _hits(faces: PackedVector3Array, from: Vector3, direction: Vector3) -> bool:
	for i in range(0, faces.size(), 3):
		if Geometry3D.ray_intersects_triangle(from, direction, faces[i], faces[i + 1], faces[i + 2]) != null:
			return true
	return false


func _ray(x: float, y: float, fov: float) -> Vector3:
	var half := tan(deg_to_rad(fov * 0.5))
	return Vector3(x * half * ASPECT, y * half, -1.0).rotated(Vector3.RIGHT, deg_to_rad(-EyeView.CABIN_DOWN))


## The closed headliner covers the upper corners at speed and reaches beyond the picture.
## The roadster keeps its open roof above the joined windscreen frame.
func _roof(faces: PackedVector3Array, eye: Vector3, id: String) -> void:
	if id == "mjata":
		_expect(not _hits(faces, eye, Vector3.UP), "roadster roof opening")
		return
	for side: float in [-1.0, 1.0]:
		_expect(_hits(faces, eye, Vector3(side * REACH, 0.51, -1.0)), "header reaches %.2f m/m on side %d" % [REACH, side])
	var misses := 0
	for i in 41:
		for y: float in [0.88, 0.94, 1.0]:
			if not _hits(faces, eye, _ray(lerpf(-0.999, 0.999, i / 40.0), y, EyeView.CABIN_FOV.y)):
				misses += 1
	_expect(misses == 0, "%d rays through the top of the 64° 21:9 picture miss the roof" % misses)


## Trace below the mesh's actual left sill, including its slope toward the seat.
## Use the inside edge of the 68 mm beam, with the driver's offset from the windscreen foot.
func _door(faces: PackedVector3Array, eye: Vector3) -> void:
	var inside_x := eye.x / 0.42 + 0.034
	var front := Vector3(0, -INF, 0)
	var rear := front
	for point: Vector3 in faces:
		if absf(point.x - inside_x) < 0.0002:
			if point.z < eye.z - 0.9 and point.y > front.y:
				front = point
			elif point.z > eye.z and point.y > rear.y:
				rear = point
	_expect(is_finite(front.y) and is_finite(rear.y), "left door has an inner sill edge")
	if not is_finite(front.y) or not is_finite(rear.y):
		return
	var tested := 0
	var misses := 0
	for fov: float in [EyeView.CABIN_FOV.x, EyeView.CABIN_FOV.y]:
		for col in 49:
			for row in 30:
				var x := lerpf(-0.999, -0.26, col / 48.0)
				var y := lerpf(-0.999, -0.20, row / 29.0)
				var ray := _ray(x, y, fov)
				var at := eye + ray * ((inside_x - eye.x) / ray.x)
				var along := inverse_lerp(front.z, rear.z, at.z)
				if along > 0.015 and along < 0.985 and at.y < lerpf(front.y, rear.y, along) - 0.004:
					tested += 1
					if not _hits(faces, eye, ray):
						misses += 1
	_expect(tested > 100 and misses == 0, "%d/%d lower-left rays below the door sill miss the shell" % [misses, tested])


## Measure the apparent width in azimuth at the eye's level, clear of the door and header.
func _pillar(faces: PackedVector3Array, eye: Vector3) -> void:
	var first := INF
	var last := -INF
	for i in range(-800, -249):
		var slope := i * 0.001
		if _hits(faces, eye, Vector3(slope, 0, -1)):
			first = minf(first, slope)
			last = slope
	var angle := rad_to_deg(atan(last + 0.001) - atan(first - 0.001))
	_expect(first < last and angle < PILLAR_LIMIT, "left pillar spans %.2f°, limit %.1f°" % [angle, PILLAR_LIMIT])


## The two folded rim slopes meet in front of z=0. Their inner/outer feet at z=0
## give the actual outer outline, including clipped sides, without redoing the rim formula.
func _wheel(mesh: Mesh) -> void:
	var vertices: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var feet := PackedVector2Array()
	for p: Vector3 in vertices:
		if is_zero_approx(p.z):
			feet.append(Vector2(p.x, p.y))
	var outline := Geometry2D.convex_hull(feet)
	_expect(outline.size() >= 7 and outline[0] == outline[-1], "steering rim has a closed outline")
	if outline.size() < 7:
		return
	var outside := 0
	for p: Vector3 in vertices:
		var at := Vector2(p.x, p.y)
		if Geometry2D.is_point_in_polygon(at, outline):
			continue
		var near := INF
		for i in outline.size() - 1:
			var border := Geometry2D.get_closest_point_to_segment(at, outline[i], outline[i + 1])
			near = minf(near, at.distance_to(border))
		if near > 0.0001:
			outside += 1
	_expect(outside == 0, "%d wheel vertices outside the rim in wheel space" % outside)
