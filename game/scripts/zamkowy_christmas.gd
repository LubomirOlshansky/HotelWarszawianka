extends Node3D
## Christmas evening on Plac Zamkowy (F, 2026-12-05, after the 2026 tree-lighting reels): the crowd
## that packs the square in front of the tree, a row of Santas by the stage, phones held up while the
## lights climb to the star and a cheer when it lights, and Santa's sleigh pulled by our flying boars
## (santa_sleigh.gd) circling over the castle. Owned and ticked by plac_zamkowy_life.gd, so it sleeps
## with the square (beyond its ACTIVE_R) and draws nothing by day.
##
## Cost while awake after dusk: the crowd (1 MultiMesh), the raised phones with their arms (1), the
## Santas (1), the sleigh (santa_sleigh.gd, at most 4) = 7 draws; per frame only the sleigh's pose and,
## for the few seconds of the light-up and the cheer, the crowd's transforms.
##
## Beehave / Dialogue Manager: not used, because nobody decides anything (a timed show keyed to the
## tree's light-up ramp) and no lines are spoken.

const Models := preload("res://scripts/models.gd")
const InstanceBuffers := preload("res://scripts/instance_buffers.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const SantaSleighModel := preload("res://scripts/santa_sleigh.gd")

## The crowd: a fan in front of the tree, opening towards the square's middle.
const CROWD := 520
const CROWD_R0 := 9.5
const CROWD_R1 := 42.0
const CROWD_FAN := 1.45        # half the fan's angle, radians
const SPACING := 1.0
## Santas in a row by the stage, facing the crowd (the reels: a dozen red suits at the tree's foot).
const SANTAS := 11
## The share of the crowd filming: all who can while the lights climb, a few at other times.
const PHONES_SHOW := 0.6
const PHONES_IDLE := 0.18
## The cheer when the star lights: a few seconds of hops.
const CHEER_T := 4.5
## Santa's flight: a circle round the tree, high over the roofs.
const FLY_R := 62.0
const FLY_SPEED := 10.0
const FLY_CLEAR := 9.0         # metres over the highest roof under the circle
## The sleigh drawn larger than life (9.5 m becomes ~16 m), so Santa and the boars read from the
## driving camera, 40 to 80 m of view.
const SLEIGH_SCALE := 1.7

## Winter coats: mostly dark, some bright jackets and white parkas (the reels).
const COATS := ["#1f2430", "#2a2d33", "#3a3f4a", "#4a4036", "#6b5a45", "#24384f", "#3b2a30", "#2f4a3a",
		"#c9b48f", "#e8e4dc", "#e0b23a", "#c0392b", "#2f6fb5", "#7a2f3a", "#d8d2c4", "#1a1a1d"]

## The crowd cheers (main.gd plays the sound there).
signal cheered(at: Vector3)

var map: Node3D
var _rng := RandomNumberGenerator.new()
var _t := 0.0
var _high := 0.0
var _open: Callable

var _crowd_mm: MultiMesh
var _phone_mm: MultiMesh
var _santa_mm: MultiMesh
var _base := []                 # Transform3D of each crowd member at rest
var _filmers := PackedInt32Array()   # crowd indices that may lift a phone, in order of keenness
var _phones_up := 0
var _cheer := -1.0
var _was_ramping := false

var _sleigh: Dictionary = {}
var _fly_y := 0.0
var _centre := Vector3.ZERO


## `open` answers whether a point is open paving (plac_zamkowy_life.gd `_open(p, clear)`).
func setup(m: Node3D, high: float, open: Callable) -> void:
	map = m
	_high = high
	_open = open
	_rng.seed = 2512
	var c := Landmarks.ZAMKOWY_TREE
	_centre = Vector3(c.x, map.ground_height(c.x, c.y), c.y)
	_build_crowd()
	_build_santas()
	_build_sleigh()
	visible = false


func _floor(p: Vector2) -> Vector3:
	return Vector3(p.x, Landmarks.zamkowy_floor(map, p, _high), p.y)


func _mm(mesh: Mesh, count: int, extent: float) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	InstanceBuffers.prepare(mm)
	mm.mesh = mesh
	mm.instance_count = count
	InstanceBuffers.whiten(mm)
	mm.custom_aabb = AABB(_centre - Vector3(extent, 4.0, extent), Vector3(extent * 2.0, 12.0, extent * 2.0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Models.material()
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mm


# --- the crowd -----------------------------------------------------------------------------

## Which way the fan opens: from the tree towards the square's middle.
func _fan_dir() -> Vector2:
	return (Vector2(-713.0, -1484.0) - Landmarks.ZAMKOWY_TREE).normalized()


func _build_crowd() -> void:
	_crowd_mm = _mm(Models.person_mesh(), CROWD, CROWD_R1 + 4.0)
	_phone_mm = _mm(_phone_arm_mesh(), CROWD, CROWD_R1 + 4.0)
	var tree := Landmarks.ZAMKOWY_TREE
	var out := _fan_dir()
	var spots: Array[Vector2] = []
	# Rings outwards from the stage, each spot jittered; the front rows fill first and densest, as at
	# the real lighting, where the crowd presses to the barrier.
	var r := CROWD_R0
	while r < CROWD_R1 and spots.size() < CROWD:
		var n := int(2.0 * CROWD_FAN * r / SPACING)
		for k in n:
			var a := -CROWD_FAN + (float(k) + 0.5) * 2.0 * CROWD_FAN / n
			var p := tree + out.rotated(a + _rng.randf_range(-0.04, 0.04)) * (r + _rng.randf_range(-0.2, 0.2))
			# Thinner towards the back, so the crowd fades out across the square instead of ending in a wall.
			if _rng.randf() > 1.0 - 0.6 * (r - CROWD_R0) / (CROWD_R1 - CROWD_R0):
				continue
			if _free(p):
				spots.append(p)
				if spots.size() >= CROWD:
					break
		r += SPACING * 0.92
	for i in CROWD:
		var xf := Transform3D(Basis.from_scale(Vector3.ZERO), _centre)
		if i < spots.size():
			var p := spots[i]
			var face := tree - p + Vector2(_rng.randf_range(-3.0, 3.0), _rng.randf_range(-3.0, 3.0))
			var yaw := atan2(face.x, face.y)
			var s := _rng.randf_range(0.9, 1.06)
			xf = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), _floor(p))
			_filmers.append(i)
		_base.append(xf)
		_crowd_mm.set_instance_transform(i, xf)
		var coat := Color(COATS[_rng.randi() % COATS.size()])
		var cd := Color(coat.r, coat.g, coat.b, 2.0 + _rng.randf() * 0.99)
		_crowd_mm.set_instance_custom_data(i, cd)
		_phone_mm.set_instance_custom_data(i, cd)
		_phone_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), _centre))
	print("zamkowy christmas: %d in the crowd (of %d)" % [spots.size(), CROWD])
	# Keenness: a shuffle, so the phones that stay up later are scattered through the crowd.
	for i in range(_filmers.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := _filmers[i]
		_filmers[i] = _filmers[j]
		_filmers[j] = tmp
	_set_phones(PHONES_IDLE)


## One raised arm holding a phone up to film (the person's own arms hang by the sides): the sleeve
## in the coat's colour, a bare hand, the phone's dark back towards the tree and its lit screen
## towards the holder, so a camera behind the crowd sees the glowing screens, as in every reel of
## the night.
static func _phone_arm_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Sleeve from the right shoulder, up and forward (three boxes stepping up).
	Models.box(st, Vector3(0.27, 1.43, 0.06), Vector3(0.13, 0.16, 0.16), Color.WHITE, Models.PAINT)
	Models.box(st, Vector3(0.25, 1.6, 0.16), Vector3(0.12, 0.2, 0.14), Color.WHITE, Models.PAINT)
	Models.box(st, Vector3(0.22, 1.78, 0.26), Vector3(0.11, 0.2, 0.12), Color.WHITE, Models.PAINT)
	Models.box(st, Vector3(0.2, 1.9, 0.31), Vector3(0.09, 0.08, 0.08), Color("#e2b48c"))
	# The phone, upright, its screen towards the holder (-z), glowing once the city's lights are on.
	Models.box(st, Vector3(0.2, 1.98, 0.36), Vector3(0.09, 0.17, 0.02), Color("#15161a"))
	Models.box(st, Vector3(0.2, 1.98, 0.348), Vector3(0.075, 0.15, 0.006), Color("#cfe2ff"), Models.LIT_SIGN)
	return st.commit()


## Shows the phones of the first `share` of the filmers.
func _set_phones(share: float) -> void:
	var want := int(round(share * _filmers.size()))
	if want == _phones_up:
		return
	for k in _filmers.size():
		var i := _filmers[k]
		var xf: Transform3D = _base[i] if k < want else Transform3D(Basis.from_scale(Vector3.ZERO), _centre)
		_phone_mm.set_instance_transform(i, xf)
	_phones_up = want


## Room to stand: the square's own test, or (the crowd packs closer than the tourists do) any spot
## where nothing stands taller than a kerb or a step within 0.4 m, off the stage and the column.
func _free(p: Vector2) -> bool:
	if _open.call(p, 0.4):
		return true
	if p.distance_to(Landmarks.ZAMKOWY_TREE) < Landmarks.ZAMKOWY_STAGE_R + 0.6 or p.distance_to(Landmarks.ZYGMUNT) < 5.5:
		return false
	return map.top_height(p.x, p.y, 0.4) <= _floor(p).y + 0.9


# --- the Santas by the stage -------------------------------------------------------------------

## A crowd member in a Santa suit: red coat and trousers, white trim and beard, a red cap with a
## white bobble (all its own colours, so the row reads at a glance among the dark coats).
static func _santa_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var red := Color("#c8202a")
	var white := Color("#f4f1ea")
	for side in [-1.0, 1.0]:
		Models.box(st, Vector3(0.11 * side, 0.43, 0), Vector3(0.17, 0.86, 0.22), red, Models.FIXED, side)
		Models.box(st, Vector3(0.11 * side, 0.06, 0.02), Vector3(0.19, 0.12, 0.27), Color("#18181a"))
	Models.box(st, Vector3(0, 1.15, 0), Vector3(0.48, 0.64, 0.3), red)
	Models.box(st, Vector3(0, 0.88, 0), Vector3(0.5, 0.08, 0.32), white)
	Models.box(st, Vector3(0, 1.0, 0), Vector3(0.5, 0.07, 0.32), Color("#15151a"))
	Models.box(st, Vector3(0, 1.0, 0.16), Vector3(0.1, 0.08, 0.02), Color("#e8c24a"))
	for side in [-1.0, 1.0]:
		Models.box(st, Vector3(0.3 * side, 1.12, 0), Vector3(0.13, 0.56, 0.17), red)
		Models.box(st, Vector3(0.3 * side, 0.86, 0), Vector3(0.14, 0.06, 0.18), white)
	Models.box(st, Vector3(0, 1.58, 0), Vector3(0.26, 0.26, 0.26), Color("#e8b898"))
	Models.box(st, Vector3(0, 1.46, 0.06), Vector3(0.3, 0.26, 0.2), white)   # the beard
	Models.box(st, Vector3(0, 1.73, 0), Vector3(0.3, 0.08, 0.3), white)      # the cap's trim
	Models.box(st, Vector3(0, 1.84, -0.02), Vector3(0.22, 0.16, 0.22), red)
	Models.box(st, Vector3(0, 1.95, -0.08), Vector3(0.12, 0.1, 0.12), red)
	Models.box(st, Vector3(0, 2.0, -0.15), Vector3(0.1, 0.1, 0.1), white, Models.LIT_SIGN)
	return st.commit()


func _build_santas() -> void:
	_santa_mm = _mm(_santa_mesh(), SANTAS, 12.0)
	var tree := Landmarks.ZAMKOWY_TREE
	var out := _fan_dir()
	var r := Landmarks.ZAMKOWY_STAGE_R + 1.1
	for i in SANTAS:
		var a := -0.9 + 1.8 * float(i) / float(SANTAS - 1)
		var p := tree + out.rotated(a) * r
		var face := p - tree
		var xf := Transform3D(Basis(Vector3.UP, atan2(face.x, face.y)), _floor(p))
		if not _open.call(p, 0.2):
			xf = Transform3D(Basis.from_scale(Vector3.ZERO), _centre)
		_santa_mm.set_instance_transform(i, xf)
		_santa_mm.set_instance_custom_data(i, Color(1, 1, 1, 2.0))


# --- Santa's sleigh -------------------------------------------------------------------------

func _build_sleigh() -> void:
	_sleigh = SantaSleighModel.build()
	add_child(_sleigh.root as Node3D)
	# High enough over every roof under the circle (the clock tower stands inside it).
	var top := _centre.y
	for k in 48:
		var p := Landmarks.ZAMKOWY_TREE + Vector2.from_angle(TAU * k / 48.0) * FLY_R
		top = maxf(top, map.top_height(p.x, p.y, 8.0))
	_fly_y = maxf(top + FLY_CLEAR, _centre.y + 38.0)
	_fly(0.0)


## Round the tree, anticlockwise seen from above, banking into the turn, rising and dipping a little.
func _fly(dt: float) -> void:
	var w := FLY_SPEED / FLY_R
	var a := _t * w
	var c := Landmarks.ZAMKOWY_TREE
	var p := Vector3(c.x + cos(a) * FLY_R, _fly_y + sin(_t * 0.5) * 2.5, c.y + sin(a) * FLY_R)
	var ahead := Vector3(-sin(a), 0.0, cos(a))
	var root: Node3D = _sleigh.root
	var b := Basis.looking_at(-ahead, Vector3.UP)   # the rig faces local +z
	root.transform = Transform3D((b * Basis(Vector3.BACK, -0.14)).scaled(Vector3.ONE * SLEIGH_SCALE), p)
	SantaSleighModel.pose(_sleigh, _t)


# --- the frame ------------------------------------------------------------------------------

## Called by plac_zamkowy_life.gd each frame it is awake. `lit`: after dusk; `ramp`: the tree's
## light-up progress 0..1 while it runs, -1 when it is not running.
func tick(dt: float, lit: bool, ramp: float) -> void:
	if visible != lit:
		visible = lit
	if not lit:
		return
	_t += dt
	_fly(dt)
	var ramping := ramp >= 0.0
	if ramping:
		# The phones go up in the first second and a half, as the countdown ends.
		_set_phones(lerpf(PHONES_IDLE, PHONES_SHOW, clampf(ramp * 6.0, 0.0, 1.0)))
	elif _was_ramping:
		_cheer = 0.0
		cheered.emit(_centre + Vector3(_fan_dir().x, 0.0, _fan_dir().y) * 16.0)
	_was_ramping = ramping
	if _cheer >= 0.0:
		_cheer += dt
		_hop(_cheer)
		if _cheer > CHEER_T:
			_cheer = -1.0
			_hop(-1.0)
			_set_phones(PHONES_IDLE)


## The cheer: everyone hops, each to their own beat, dying away; t < 0 puts everyone back down.
func _hop(t: float) -> void:
	var fade := clampf(1.0 - t / CHEER_T, 0.0, 1.0) if t >= 0.0 else 0.0
	for i in _filmers.size():
		var k := _filmers[i]
		var xf: Transform3D = _base[k]
		var up := 0.0
		if fade > 0.0:
			up = maxf(0.0, sin(t * 9.0 + float(k) * 1.3)) * 0.22 * fade
		xf.origin.y += up
		_crowd_mm.set_instance_transform(k, xf)
		if i < _phones_up:
			_phone_mm.set_instance_transform(k, xf)
