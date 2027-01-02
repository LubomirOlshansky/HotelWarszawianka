extends SceneTree
## Check the fitted meshes at the seat and in wheel space, where the same rim bounds every steering angle.

const Cabin := preload("res://scripts/cabin.gd")
const Models := preload("res://scripts/models.gd")
const Boar := preload("res://scripts/boar_models.gd")
const EyeView := preload("res://scripts/eye_view.gd")

const FINISH_GLOW_LIMIT := 0.10
const FINISH_LUMA_LIMIT := 0.080
const FINISH_CHANNEL_LIMIT := 0.090
const GLOW_TOLERANCE := 0.001  ## Packed mesh colours round to 8 bits.
## All lamps of a cabin together: their brightness times their size in the picture. The brightest old night cabins
## after the glare was fixed stood at 0.0096.
const LAMPS_LIMIT := 0.012
const LAMPS_TOP := -0.06  ## No lamp stands higher than the dials: over them is the road.
const PILLAR_LIMIT := 6.0
const ASPECT := 21.0 / 9.0
const REACH := 1.70
## The road from the seat, per metre ahead: left, bottom, right, top. Nothing of the car may stand in it.
const ROAD := [-0.36, -0.05, 0.60, 0.24]
## Two cabins count as one if less of their dashes than this differs in shape (by 2.5 cm of depth).
const OWN := 0.45

var _failures := 0
var _case := ""
var _dashes := {}


## `-- --car=ID[,ID]` judges only these cars.
func _initialize() -> void:
	var only: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--car="):
			only = Array(a.trim_prefix("--car=").split(","))
	var cabin := Cabin.new()
	for id: String in Models.PLAYER_BODIES:
		if not only.is_empty() and id not in only:
			continue
		if not Cabin.has(id):
			_case = id
			_expect(false, "no interior in scripts/cabins")
			continue
		for rich: bool in [false, true]:
			_case = "%s %s" % [id, "rich" if rich else "low"]
			# White paint/stripe exercise the luminance cap. Each model also uses its own trim palette.
			cabin.fit(id, Color.WHITE, Color.WHITE, true, rich)
			var triangles := 0
			var lamps := 0.0
			_expect(cabin.get_child_count() == 5, "five mesh instances with the toy and the charm")
			for part: MeshInstance3D in cabin.get_children():
				if not part.visible:
					continue
				_expect(part.material_override == Models.material() and part.mesh.get_surface_count() == 1 and
						part.mesh.surface_get_material(0) == null, "one surface on each part with the shared material")
				triangles += part.mesh.get_faces().size() / 3
				lamps += _lighting(cabin, part)
			_expect(lamps <= LAMPS_LIMIT, "its lamps add up to %.4f of light at night, limit %.4f" % [lamps, LAMPS_LIMIT])
			var shell := _visible_faces(cabin._shell.mesh.get_faces(), cabin.eye)
			_roof(shell, cabin.eye, cabin.look.get("open", false))
			_door(shell, cabin)
			_wheel(cabin._wheel.mesh)
			_pillar(shell, cabin.eye)
			_road(shell, cabin)
			_closed(shell, cabin.eye)
			_expect(not _hits(shell, cabin.eye, Vector3(-1.25, -0.37, -1.0)) or id == "kadilak",
					"left sill clears the near side of the crossing")
			print("cabin %s: %d triangles, lamps %.4f" % [_case, triangles, lamps])
			if rich:
				_dashes[id] = _dash(cabin)
	cabin.free()
	_own()
	_indoors()
	if _failures == 0:
		print("check_cabin: OK")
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


## The boar's own small lights, by colour; everything else on the head is a finish.
func _head_limit(rgb: String) -> float:
	match rgb:
		_ when rgb == Boar.COAT_LIGHT.to_html(false):
			return 0.34
		_ when rgb == Boar.IVORY.to_html(false):
			return 0.32
		_ when rgb == Boar.NOSE.to_html(false):
			return 0.475
		"ffffff":
			return 0.8
	return FINISH_GLOW_LIMIT


## Read every indexed triangle's vertices as the HERO shader reads them at full night. What is brighter than a finish
## may be is a lamp: only the shell has them (Cabin.lamp), low on the dash. Returns their light as the driver sees it.
func _lighting(cabin: Cabin, part: MeshInstance3D) -> float:
	var arrays := part.mesh.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var bad := 0
	var first := ""
	var outdoors := 0
	var light := 0.0
	for i in range(0, indices.size(), 3):
		var seen := PackedVector2Array()
		for j in range(i, i + 3):
			var at := positions[indices[j]] - cabin.eye
			seen.append(Vector2(at.x, at.y) / maxf(-at.z, 0.05))
		var idx := indices[i]
		var uv := uvs[idx]
		var colour := colours[idx]
		if uv.x != Cabin.INDOOR:
			outdoors += 1
		var linear := colour.srgb_to_linear()
		var tint := Vector3(linear.r, linear.g + 0.028, linear.b + 0.008)
		var luma := tint.dot(Vector3(0.2126, 0.7152, 0.0722)) * uv.y
		var peak := maxf(tint.x, maxf(tint.y, tint.z)) * uv.y
		if uv.y <= FINISH_GLOW_LIMIT + GLOW_TOLERANCE and luma <= FINISH_LUMA_LIMIT + GLOW_TOLERANCE \
				and peak <= FINISH_CHANNEL_LIMIT + GLOW_TOLERANCE:
			continue
		var fine := part == cabin._needle and uv.y <= 1.5
		if part == cabin._head:
			fine = uv.y <= _head_limit(colour.to_html(false)) + GLOW_TOLERANCE
		elif part == cabin._shell:
			var toy := (positions[idx] - cabin.eye).distance_to(Cabin.TOY) < 0.07
			fine = uv.y <= 1.1 + GLOW_TOLERANCE and (toy or maxf(seen[0].y, maxf(seen[1].y, seen[2].y)) < LAMPS_TOP)
			if not toy:
				light += luma * absf((seen[1] - seen[0]).cross(seen[2] - seen[0])) * 0.5
		if not fine:
			bad += 1
			if first.is_empty():
				first = "#%s at %s, glow %.3f, luma %.3f, channel %.3f" % [
						colour.to_html(false), positions[idx] - cabin.eye, uv.y, luma, peak]
	_expect(outdoors == 0, "part %d has %d triangles the street lamps light as if they stood in the road" % [part.get_index(), outdoors])
	_expect(bad == 0, "part %d has %d triangles over their night limit (%s)" % [part.get_index(), bad, first])
	return light


## Nothing of the car stands in the road ahead: no dial, mirror, pillar or joke, also with the charm at full swing.
func _road(shell: PackedVector3Array, cabin: Cabin) -> void:
	var misses := 0
	for i in 33:
		for j in 11:
			if _hits(shell, cabin.eye, Vector3(lerpf(ROAD[0], ROAD[2], i / 32.0), lerpf(ROAD[1], ROAD[3], j / 10.0), -1.0)):
				misses += 1
	_expect(misses == 0, "%d of 363 points of the road ahead are covered" % misses)
	# The kerb on the right 9 m ahead and the lane 15 m ahead, also measured by check_camera.gd.
	for point: Vector3 in [Vector3(1.4, 0, -9), Vector3(cabin.eye.x, 0, -15)]:
		_expect(not _hits(shell, cabin.eye, point - cabin.eye), "the car covers the road or kerb at %s" % point)
	if not cabin._charm.visible:
		return
	for i in 8:
		var way := Vector2.from_angle(TAU * i / 8.0) * deg_to_rad(Cabin.SWING)
		var turn := Basis.from_euler(Vector3(way.x, 0, way.y))
		for p: Vector3 in cabin._charm.mesh.get_faces():
			var at := cabin._charm.position + turn * p - cabin.eye
			_expect(at.x / -at.z > ROAD[2] or at.y / -at.z > ROAD[3], "the charm swings into the road ahead")
			if _failures > 20:
				return


## No road shows through under the dash or beside it, at the widest lens.
func _closed(shell: PackedVector3Array, eye: Vector3) -> void:
	var misses := 0
	for i in 61:
		for j in 12:
			var ray := Vector3(lerpf(-0.45, 1.5, i / 60.0), lerpf(-0.275, -0.69, j / 11.0), -1.0)
			if not _hits(shell, eye, ray):
				misses += 1
	_expect(misses == 0, "%d of 732 rays fall through the dash" % misses)


## What the driver sees under the windscreen: the depth at 31 x 13 points.
func _dash(cabin: Cabin) -> Array:
	var mesh := cabin._shell.mesh
	var arrays := mesh.surface_get_arrays(0)
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var found := []
	for i in 31:
		for j in 13:
			var ray := Vector3(lerpf(-0.6, 1.1, i / 30.0), lerpf(-0.12, -0.58, j / 12.0), -1.0)
			var near := INF
			for k in range(0, indices.size(), 3):
				var hit: Variant = Geometry3D.ray_intersects_triangle(cabin.eye, ray, at[indices[k]], at[indices[k + 1]], at[indices[k + 2]])
				if hit is Vector3 and cabin.eye.z - hit.z < near:
					near = cabin.eye.z - hit.z
			found.append(near)
	return found


## Every car has its own dash. All ten had one layout in other colours until 1 January 2027.
func _own() -> void:
	var ids := _dashes.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			_case = "%s and %s" % [ids[i], ids[j]]
			var other := 0
			var total := 0
			for k in _dashes[ids[i]].size():
				var a: float = _dashes[ids[i]][k]
				var b: float = _dashes[ids[j]][k]
				if is_inf(a) and is_inf(b):
					continue
				total += 1
				if absf(a - b) > 0.025:
					other += 1
			_expect(float(other) / total >= OWN, "one dash in two cars: only %d %% of it has another shape" % (100 * other / total))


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
func _roof(faces: PackedVector3Array, eye: Vector3, open: bool) -> void:
	if open:
		_expect(not _hits(faces, eye, Vector3.UP), "roadster roof opening")
		return
	# One level roof edge (F, 1 January 2027: a bent or coloured one reads as something strange over the road).
	var lowest := INF
	var highest := -INF
	for i in 21:
		var x := lerpf(-0.45, 0.30, i / 20.0)
		var y := 0.26
		while y < 0.6 and not _hits(faces, eye, Vector3(x, y, -1.0)):
			y += 0.005
		lowest = minf(lowest, y)
		highest = maxf(highest, y)
	_expect(highest - lowest < 0.011 and lowest > 0.33 and highest < 0.55,
			"the roof's edge is level, high and there: %.3f to %.3f m/m" % [lowest, highest])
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
func _door(faces: PackedVector3Array, cabin: Cabin) -> void:
	var eye := cabin.eye
	var inside_x := cabin.sills[0][0].x + 0.001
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
