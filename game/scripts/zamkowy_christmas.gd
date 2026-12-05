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
const PixelFont := preload("res://scripts/pixel_font.gd")
const Tiers := preload("res://scripts/tiers.gd")

## The crowd: a fan in front of the tree, opening towards the square's middle.
const CROWD := 520
const CROWD_R0 := 9.5
const CROWD_R1 := 42.0
const CROWD_FAN := 1.45        # half the fan's angle, radians
const SPACING := 1.0
## F 2026-12-05 (the 9:16 view: tree, castle wall and column): a second, dense knot of people on the
## tree's left in that view, between the tree and the column's side, facing the stage. Same MultiMesh,
## counted as part of the fan (always drawn). The direction is the world side that view calls left.
const LEFT_CROWD := 300
const LEFT_DIR := Vector2(-0.26, -0.97)
const LEFT_R0 := 8.0
const LEFT_R1 := 26.0
## Everyone else on the square that evening (F 2026-12-05: "more people, scattered everywhere over the
## square, in ones, twos and threes"): this many groups over the whole square, in the same MultiMesh.
const SCATTER_GROUPS := 330
## How many of the scattered people each quality level draws (Tiers.level, read each frame like the drift
## stadium's crowd): the fan of CROWD in front of the tree stays whole on every level (audit, #1387).
const SCATTER_SHOWN := [0, 200, 9999, 9999, 9999]   # LOW, MEDIUM, HIGH, ULTRA, EXPERIMENTAL
## The countdown before the switch-on (F: "3 2 1, fairly fast"): seconds per number, numbers.
const COUNT_STEP := 0.6
const COUNT_FROM := 3
const COUNT_T := COUNT_STEP * COUNT_FROM
## The digits' pixel, metres: 5 x 7 pixels, so a number ~6.3 m tall over the stage.
const COUNT_PIXEL := 0.9
## Santas in a row by the stage, facing the crowd (the reels: a dozen red suits at the tree's foot).
const SANTAS := 11
## The share of the crowd filming: all who can while the lights climb, a few at other times.
const PHONES_SHOW := 0.75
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
## F 2026-12-05 ("the boars with Santa going at the time of the lighting up"): when the show starts the
## sleigh's lap is set so it crosses between the camera side and the tree, over the crowd, SLEIGH_PASS
## seconds into the show (the light-up's middle), and it grows in over SLEIGH_IN s so the jump is not seen.
const SLEIGH_PASS := COUNT_T + 2.2
const SLEIGH_IN := 1.0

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
var _box: Rect2
var _count_mm: Array = []         # one MultiMesh per digit, 1..COUNT_FROM
var _count_mi: Array = []
var _count_at := Vector3.ZERO
var _fan := 0                    # crowd indices below this are the fan, the rest the scatter
var _placed := 0
var _level := -1
var _taken := {}                # Vector2i 0.7 m cells with someone standing in them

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
var _fly_a := 0.0                # the sleigh's angle round the tree
var _fly_in := 1.0              # 0..1, the grow-in after a re-sync
var _centre := Vector3.ZERO


## `open` answers whether a point is open paving (plac_zamkowy_life.gd `_open(p, clear)`); `box`
## is the square's extent.
func setup(m: Node3D, high: float, open: Callable, box: Rect2) -> void:
	map = m
	_high = high
	_open = open
	_box = box
	_rng.seed = 2512
	var c := Landmarks.ZAMKOWY_TREE
	_centre = Vector3(c.x, map.ground_height(c.x, c.y), c.y)
	_build_crowd()
	_build_santas()
	_build_sleigh()
	_build_count()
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
	var total := CROWD + LEFT_CROWD + SCATTER_GROUPS * 3
	var reach := maxf(CROWD_R1, _box.size.length()) + 4.0
	_crowd_mm = _mm(Models.person_mesh(), total, reach)
	_phone_mm = _mm(_phone_arm_mesh(), total, reach)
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
				_take(p)
				if spots.size() >= CROWD:
					break
		r += SPACING * 0.92
	_left_knot(spots)
	var fan := spots.size()
	var faces: Array[Vector2] = []
	for p in spots:
		faces.append(tree - p + Vector2(_rng.randf_range(-3.0, 3.0), _rng.randf_range(-3.0, 3.0)))
	_scatter(spots, faces)
	for i in total:
		var xf := Transform3D(Basis.from_scale(Vector3.ZERO), _centre)
		if i < spots.size():
			var p := spots[i]
			var face := faces[i]
			var yaw := atan2(face.x, face.y)
			var s := _rng.randf_range(0.9, 1.06)
			xf = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), _floor(p))
			_filmers.append(i)
		_base.append(xf)
		_crowd_mm.set_instance_transform(i, xf)
		# Mostly the dark half of the coats (the drone shots: a dark sea with a bright jacket here and there).
		var coat := Color(COATS[_rng.randi() % 8 if _rng.randf() < 0.8 else _rng.randi() % COATS.size()])
		var cd := Color(coat.r, coat.g, coat.b, 2.0 + _rng.randf() * 0.99)
		_crowd_mm.set_instance_custom_data(i, cd)
		_phone_mm.set_instance_custom_data(i, cd)
		_phone_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), _centre))
	_fan = fan
	_placed = spots.size()
	print("zamkowy christmas: %d in the crowd (of %d), %d more about the square" % [fan, CROWD, spots.size() - fan])
	# Keenness: a shuffle, so the phones that stay up later are scattered through the crowd.
	for i in range(_filmers.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := _filmers[i]
		_filmers[i] = _filmers[j]
		_filmers[j] = tmp
	_set_phones(PHONES_IDLE)


## The dense knot to the tree's left: rings round a point LEFT_DIR from the tree, thinner outwards.
func _left_knot(spots: Array[Vector2]) -> void:
	var tree := Landmarks.ZAMKOWY_TREE
	var c := tree + LEFT_DIR.normalized() * (LEFT_R0 + LEFT_R1) * 0.5
	var added := 0
	var tries := 0
	while added < LEFT_CROWD and tries < LEFT_CROWD * 40:
		tries += 1
		var p := c + Vector2.from_angle(_rng.randf() * TAU) * (LEFT_R1 - LEFT_R0) * 0.5 * sqrt(_rng.randf())
		if p.distance_to(tree) < CROWD_R0 or not _room(p) or not _free(p):
			continue
		spots.append(p)
		_take(p)
		added += 1


## Ones, twos and threes all over the square: a loner looks at the tree, a pair or three face each
## other a little turned towards it. Appends to `spots` and `faces`.
func _scatter(spots: Array[Vector2], faces: Array[Vector2]) -> void:
	var tree := Landmarks.ZAMKOWY_TREE
	var groups := 0
	var tries := 0
	while groups < SCATTER_GROUPS and tries < SCATTER_GROUPS * 12:
		tries += 1
		var g := _box.position + Vector2(_rng.randf() * _box.size.x, _rng.randf() * _box.size.y)
		if g.distance_to(tree) < CROWD_R0 or not _open.call(g, 1.2) or not _room(g):
			continue
		var n := 1 + int(_rng.randf() * _rng.randf() * 3.0)   # mostly ones and twos
		var b0 := _rng.randf() * TAU
		var added := 0
		for k in n:
			var p := g if n == 1 else g + Vector2.from_angle(b0 + TAU * k / n) * 0.45
			if not _room(p) or not _free(p):
				continue
			spots.append(p)
			_take(p)
			var to_tree := (tree - p).normalized()
			faces.append(to_tree if n == 1 else ((g - p).normalized() + to_tree * 0.7))
			added += 1
		if added > 0:
			groups += 1


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / 0.7), floori(p.y / 0.7))


func _take(p: Vector2) -> void:
	_taken[_cell(p)] = true


## Nobody stands already within about 0.7 m of p.
func _room(p: Vector2) -> bool:
	var c := _cell(p)
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			if _taken.has(c + Vector2i(dx, dz)):
				return false
	return true


## The countdown numbers over the stage: big gold pixel digits (pixel_font.gd's 5x7 glyphs, one glowing
## box per pixel), turned to face the camera, one shown at a time and only for the COUNT_T seconds before
## the switch-on (3 MultiMeshes of one instance, hidden otherwise: 0 draws when idle).
func _build_count() -> void:
	var out := _fan_dir() * 5.0
	_count_at = _centre + Vector3(out.x, 12.0, out.y)
	for d in COUNT_FROM:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var px := COUNT_PIXEL
		for q: Vector2i in PixelFont.pixels(str(d + 1)):
			var c := Vector3((float(q.x) - 2.0) * px, (float(PixelFont.BODY + 3 - q.y)) * px, 0.0)
			Models.box(st, c, Vector3(px * 0.92, px * 0.92, px * 0.5), Color("#ffd75e"), Models.LIT_SIGN)
			Models.box(st, c + Vector3(0.0, 0.0, -px * 0.3), Vector3(px * 1.1, px * 1.1, px * 0.1), Color("#3a2200"))
		var mm := _mm(st.commit(), 1, 8.0)
		mm.set_instance_custom_data(0, Color(1, 1, 1, 2.0))
		mm.set_instance_transform(0, Transform3D(Basis(), _count_at))
		var mi := get_child(get_child_count() - 1) as MultiMeshInstance3D
		mm.custom_aabb = AABB(_count_at - Vector3(5.0, 5.0, 5.0), Vector3(10.0, 10.0, 10.0))
		mi.visible = false
		_count_mm.append(mm)
		_count_mi.append(mi)


## Draws the fan whole and as much of the scatter as the level allows (visible_instance_count, so the
## hidden ones cost nothing on the GPU).
func _apply_level(level: int) -> void:
	_level = level
	var n := shown_at(level)
	_crowd_mm.visible_instance_count = n
	_phone_mm.visible_instance_count = n


## Draws this many people at `level` (the check reads it).
func shown_at(level: int) -> int:
	return mini(_placed, _fan + int(SCATTER_SHOWN[clampi(level, 0, SCATTER_SHOWN.size() - 1)]))


## Shows digit n (0: none), facing the camera.
func _show_count(n: int) -> void:
	for d in _count_mi.size():
		var on := d + 1 == n
		if _count_mi[d].visible != on:
			_count_mi[d].visible = on
	if n <= 0:
		return
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp != null else null
	var yaw := 0.0
	if cam != null:
		var to := cam.global_position - _count_at
		yaw = atan2(to.x, to.z)
	(_count_mm[n - 1] as MultiMesh).set_instance_transform(0, Transform3D(Basis(Vector3.UP, yaw), _count_at))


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
	# Its torch on top, the white dot every drone shot of the night shows over the crowd.
	Models.box(st, Vector3(0.2, 2.08, 0.37), Vector3(0.08, 0.05, 0.06), Color("#ffffff"), Models.LIT_SIGN)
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
	_fly_a += w * dt
	_fly_in = minf(_fly_in + dt / SLEIGH_IN, 1.0)
	var a := _fly_a
	var c := Landmarks.ZAMKOWY_TREE
	var p := Vector3(c.x + cos(a) * FLY_R, _fly_y + sin(_t * 0.5) * 2.5, c.y + sin(a) * FLY_R)
	var ahead := Vector3(-sin(a), 0.0, cos(a))
	var root: Node3D = _sleigh.root
	var b := Basis.looking_at(-ahead, Vector3.UP)   # the rig faces local +z
	root.transform = Transform3D((b * Basis(Vector3.BACK, -0.14)).scaled(Vector3.ONE * SLEIGH_SCALE * maxf(_fly_in, 0.001)), p)
	SantaSleighModel.pose(_sleigh, _t)


# --- the frame ------------------------------------------------------------------------------

## Called by plac_zamkowy_life.gd each frame it is awake. `lit`: after dusk; `show_t`: seconds since
## the switch-on show began (COUNT_T of countdown, then the tree's ramp), -1 when it is not running.
func tick(dt: float, lit: bool, show_t: float) -> void:
	if visible != lit:
		visible = lit
	if not lit:
		return
	_t += dt
	_fly(dt)
	if Tiers.level != _level:
		_apply_level(Tiers.level)
	var ramping := show_t >= 0.0
	if ramping and not _was_ramping:
		# The show begins: set the lap so the sleigh passes on the camera side at the light-up's middle.
		var fd := _fan_dir()
		_fly_a = atan2(fd.y, fd.x) - FLY_SPEED / FLY_R * SLEIGH_PASS
		_fly_in = 0.0
	var n := COUNT_FROM - floori(show_t / COUNT_STEP) if ramping and show_t < COUNT_T else 0
	_show_count(n)
	if ramping:
		# The phones go up one by one through the countdown and the first lights.
		_set_phones(lerpf(PHONES_IDLE, PHONES_SHOW, clampf(show_t / (COUNT_T + 2.5), 0.0, 1.0)))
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
