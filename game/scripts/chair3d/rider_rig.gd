extends RefCounted
## Poses one Circle Back rider every frame: the seat's swivel and bob, five casters that swivel to the
## travel and roll, the torso and head, blinks and brows, the tie, badge and hair on springs, two-bone
## legs that kick and plant in a drift, arms on the phone or bracing, and the suit's sleeves and trouser
## legs as one swept cloth mesh that follows the bones. A native port of the behaviour of the reference's
## rider `update` (src/rider.js, ref 41370c6), driven by the sim's Rider fields; the joints come by name
## from the owner's rider art (tools/chair3d/export_art.mjs names them).

## Per employee: [suit, hair, skin, shoe, glint, width, height, pitch] (only the last three are posed here).
const TAILORING := [
	[.92, .99, .13], [.95, 1.02, .26], [1.08, 1.04, .04], [1.18, 1.02, -.04], [.94, .98, .11],
	[1.04, 1.07, .2], [.9, .98, .19], [1.0, 1.0, .08], [1.08, 1.046, .09], [.996, 1.123, .067],
]
## The swept cloth: rings along a limb (R) of N points; legs 0, 1 (left, right) then sleeves 2, 3.
const R := 22
const SHOULDER_CAP := [-2.8, -1.04, -.61, -.2]
const UPPER_R := [5, 37, 57, 65, 66, 61, 57, 53, 55, 50, 53, 51, 50, 47, 51, 47, 48, 44, 42, 43, 43, 30]
const LOWER_R := [8, 50, 77, 85, 87, 86, 80, 74, 72, 66, 67, 65, 64, 61, 65, 61, 62, 56, 54, 57, 57, 37]
const AT_RING := [-.164, -.14, -.095, -.032, .068, .25, .49, .62, .7, .76, 0, .25, .5, .75, 1, .29, .34, .51, .69, .76, .8, .801]
## The rider's own joints under the seat; everything else under the seat is the chair.
const OCCUPANT := ["torso", "bag", "briefcase", "fabric", "thighL", "shinL", "footL", "armL", "elbowL", "handL",
	"thighR", "shinR", "footR", "armR", "elbowR", "handR"]
const SharedArt := preload("res://scripts/chair3d/shared_art.gd")

## Beyond this many metres (with a little hysteresis) the one-batch stand-in is drawn instead.
const NEAR := 17.0
## The cloth is re-swept only for riders this close; farther ones keep the last sweep.
const CLOTH_NEAR := 9.0

var detail_m := CLOTH_NEAR
var proxy_m := NEAR

## The `off:cloth` dev flag (floor.gd `off`): the sleeves keep their first shape and never update.
static var cloth_off := false
var id := 0
var mail := false
var width := 1.0
var pitch := 0.0
var n := 15

var body: Node3D
var proxy: Node3D
var seat: Node3D
var torso: Node3D
var head: Node3D
var eyes: Node3D
var pupils: Node3D
var brows: Node3D
var mouth: Node3D
var tail: Node3D
var locks: Node3D
var briefcase: Node3D
var screen_lid: Node3D
var badge: Node3D
var necktie: Node3D
var silk: Node3D
var belly: Node3D
var bag: Node3D
var fabric: MeshInstance3D
var pivots: Array[Node3D] = []
var spins: Array[Node3D] = []
## [thigh, shin, foot, side] and [arm, elbow, hand, side].
var legs: Array = []
var arms: Array = []

var _base := {}
var _phone := 1.0
var _lift := 0.0
var _peek := 0.0
var _rolling := 0.0
var _last_v := 0.0
var _weight := 0.0
var _tidy := 0.0
var _last_pose := -1.0
var _springs: Array[Vector2] = []
var _mid := Vector3.ZERO
var _phone_pose := Quaternion.from_euler(Vector3(PI / 2.0, 0.0, -PI / 2.0))

var _mesh: ArrayMesh
var _material: Material
var _pos := PackedVector3Array()
var _nor := PackedVector3Array()
var _col := PackedColorArray()
var _idx := PackedInt32Array()
var _lines := PackedFloat32Array()
var _cs := PackedFloat32Array()
var _sn := PackedFloat32Array()
var _cloth_on := false
## The sleeves' GPU buffer is made once (dynamic) and then rewritten in place: positions every swept
## frame, normals every NORMAL_EVERY-th (staggered per rider), so no buffer is made per frame (audit, PR 1671).
const NORMAL_EVERY := 3
var _gpu_ready := false
var _nor_at := 0
var _nb := PackedByteArray()
var _frame := 0


## Employee `rider_id` seated on chair `chair`: the owner's art has each employee on the stock chair
## (rider_N, stored without the chair by pack_chair3d_art.gd) and each chair empty (chair_M); the employee's
## joints move onto the chair's seat, so ten employees and six chairs need sixteen small files, not sixty.
static func compose(rider_id: int, chair: int, visit: Dictionary = {}) -> Node3D:
	var person := SharedArt.scene("rider_%d" % rider_id)
	if person == null:
		return Node3D.new()
	var node: Node3D = person.instantiate()
	SharedArt.textures(node, visit)
	var seat_scene := SharedArt.scene("chair_%d" % chair)
	if seat_scene == null:
		return node
	var host: Node3D = seat_scene.instantiate()
	SharedArt.textures(host, visit)
	var to := host.find_child("seat", true, false)
	var from := node.find_child("seat", true, false)
	var proxy_to := host.find_child("proxy", true, false)
	if to == null or from == null:
		host.free()
		return node
	for what: String in OCCUPANT:
		var n := from.find_child(what, false, false)
		if n != null:
			_unown(n)
			from.remove_child(n)
			to.add_child(n)
	# The chair's stand-in has Denis on it; the employee's own stands in at a distance.
	var proxy := node.find_child("proxy", true, false)
	var host_body := host.find_child("body", true, false)
	if proxy != null and (proxy_to != null or host_body != null):
		var parent := proxy_to.get_parent() if proxy_to != null else host_body.get_parent()
		if proxy_to != null:
			parent.remove_child(proxy_to)
			proxy_to.free()
		_unown(proxy)
		proxy.get_parent().remove_child(proxy)
		parent.add_child(proxy)
	node.free()
	return host


static func _unown(n: Node) -> void:
	n.owner = null
	for c in n.find_children("*", "", true, false):
		c.owner = null


## Finds the joints of rider `root` (employee `rider_id` on chair `chair`); `low` sweeps fewer points per ring.
func setup(root: Node3D, rider_id: int, chair: int, low := false) -> void:
	id = rider_id
	mail = chair % 3 == 2
	var t: Array = TAILORING[clampi(id, 0, 9)]
	width = t[0]
	pitch = t[2]
	n = 9 if low else 15
	body = _find(root, "body")
	proxy = _find(root, "proxy")
	seat = _find(root, "seat")
	torso = _find(root, "torso")
	head = _find(root, "head")
	eyes = _find(root, "eyes")
	pupils = _find(root, "pupils")
	brows = _find(root, "brows")
	mouth = _find(root, "mouth")
	tail = _find(root, "tail")
	locks = _find(root, "locks")
	briefcase = _find(root, "briefcase")
	screen_lid = _find(root, "screenLid")
	badge = _find(root, "badge")
	necktie = _find(root, "necktie")
	silk = _find(root, "silk")
	belly = _find(root, "belly")
	bag = _find(root, "bag")
	fabric = root.find_child("fabric", true, false) as MeshInstance3D
	if proxy != null:
		proxy.visible = false
	for i in 5:
		pivots.append(_find(root, "pivot%d" % i))
		spins.append(_find(root, "spin%d" % i))
	for k in ["L", "R"]:
		var s := -1.0 if k == "L" else 1.0
		legs.append([_find(root, "thigh" + k), _find(root, "shin" + k), _find(root, "foot" + k), s])
		arms.append([_find(root, "arm" + k), _find(root, "elbow" + k), _find(root, "hand" + k), s])
	for node: Node3D in [torso, head, seat, badge, belly]:
		if node != null:
			_base[node] = node.position
	for node: Node3D in [torso, head, necktie, silk, tail, locks, bag, brows, badge, mouth, eyes]:
		if node != null:
			node.rotation_order = EULER_ORDER_XYZ
	for k in legs:
		if k[2] != null:
			(k[2] as Node3D).rotation_order = EULER_ORDER_XYZ
	_springs.resize(9)
	_springs.fill(Vector2.ZERO)
	_cloth_on = fabric != null and body != null and seat != null and torso != null and head != null \
		and legs.all(func(k: Array) -> bool: return k[0] != null and k[1] != null and k[2] != null) \
		and arms.all(func(k: Array) -> bool: return k[0] != null and k[1] != null and k[2] != null)
	if _cloth_on:
		_build_cloth()


static func _find(root: Node, what: String) -> Node3D:
	return root.find_child(what, true, false) as Node3D


func _spring(i: int, target: float, hz: float, drag: float, time: float, dt: float) -> float:
	var j: Vector2 = _springs[i]
	if dt <= 0.0 or dt > .2 or time < _last_pose or time - _last_pose > .24:
		j = Vector2(target, 0.0)
	var steps := maxi(1, ceili(dt * 120.0))
	var h := minf(.1, dt) / float(steps)
	for k in steps:
		j.y += h * (hz * hz * (target - j.x) - 2.0 * hz * drag * j.y)
		j.x += h * j.y
	_springs[i] = j
	return j.x


static func _b(v: Variant) -> float:
	return 1.0 if v else 0.0


## Poses the rider for sim rider `r` at `time` seconds, `dt` since the last call, `distance` metres along
## the track from the player (0 in menus).
func update(r: RefCounted, time: float, dt: float, distance: float) -> void:
	if body == null or seat == null or torso == null or head == null:
		return
	var distant := distance >= proxy_m - (.33 if proxy != null and proxy.visible else 0.0)
	if proxy == null:
		distant = false
	body.visible = not distant
	if proxy != null:
		proxy.visible = distant
		proxy.rotation.y = r.seat
	if distant:
		return
	var speed: float = r.v
	var fast := minf(1.0, absf(speed) / 13.0)
	var phase: float = r.phase
	var lean: float = r.lean
	var idle := sin(time * 2.7 + id)
	var lock := _b(r.busy)
	var turn: float = r.seat
	var spinning: bool = r.spin > 0.0
	var moving: bool = r.gas and not r.brake and not r.busy and not spinning
	var rate := 1.0 if dt == 0.0 else 1.0 - exp(-maxf(.0001, dt) * 12.0)
	var on_phone: bool = (r.busy or r.kick or (not r.drifting and (id % 3 == 0 or id == 8))) and not spinning
	_phone += (_b(on_phone) - _phone) * rate
	_lift += (_b(moving) - _lift) * rate
	_peek += (r.glance - _peek) * rate
	_weight += (minf(.11, maxf(-.1, (speed - _last_v) * .008 / maxf(.01, dt))) - _weight) * rate
	_last_v = speed
	var snag := minf(1.0, r.snag * 5.0)
	var brace := minf(1.0, r.brace * 4.0)
	var surge := sin(PI * minf(1.0, r.surge / .34))
	if brace > 0.0 or spinning:
		_tidy = 1.16
	else:
		_tidy = maxf(0.0, _tidy - dt)
	var smooth := pow(sin(PI * minf(1.0, _tidy / .86)), 2.0)
	var tb: Vector3 = _base[torso]
	torso.position = Vector3(lean * (28.0 if r.drifting else 12.0), tb.y, tb.z)
	var suspension: float = r.suspension * 1000.0
	seat.position.y = 418.0 + suspension + _lift * 6.0 * sin(phase * 2.0) - (17.0 if id == 3 else 0.0)
	seat.rotation = Vector3(lean * .013, turn, -.034 * lean)
	_rolling -= speed * dt / .042
	for i in 5:
		if pivots[i] == null:
			continue
		var snag_turn: float = snag * .82 * (r.snag_dir if r.snag_dir != 0.0 else 1.0) if i == 0 else 0.0
		pivots[i].rotation.y = -r.yaw - atan2(r.vx, maxf(.1, absf(speed))) + (PI if speed < -.3 else 0.0) \
			+ (.015 * fast + r.charge * .085) * sin(i + time * 45.0) + snag_turn
		if spins[i] != null:
			spins[i].rotation.x = _rolling
	var tx := -pitch * (1.0 - lock) - fast * .12 + .015 * idle + _weight + .056 * _lift * cos(phase * 2.0) \
		+ .18 * _b(spinning) - .32 * snag - .14 * brace + .145 * surge
	if r.surge > 0.0:
		tx += .13 * surge
	torso.rotation = Vector3(tx, -.11 * lean - .04 * _phone + .045 * _lift * sin(phase), -.225 * lean - .029 * _lift * sin(phase))
	head.rotation = Vector3(-tx * .8 - .07 + .025 * sin(4.0 * time),
		-(.47 if r.drifting else .31) * lean - (.17 if r.kick else .51) * _peek + .07 * sin(time * 1.8 + id),
		.1 * lean - .084 * _phone)
	if eyes != null:
		eyes.scale.y = 1.0 - .96 * pow(maxf(0.0, sin(2.16 * time + id)), 240.0)
	if pupils != null:
		pupils.position.x = lean * 3.4 + _peek * 2.5
	if brows != null:
		brows.rotation.z = .082 * sin(time * 1.5 + id) + .084 * lean + (.21 * brace if id == 4 else 0.0)
		brows.position.y = 7.0 if spinning else 0.0
	if mouth != null:
		mouth.scale.y = 1.0 + _phone * maxf(0.0, sin(time * 15.0)) * .7
	var sway: float = r.vx * .042 + lean * .33 + (.45 * sin(time * 21.0) if spinning else 0.0)
	var wind := fast * (.63 + .26 * fast + .17 * surge)
	if tail != null:
		tail.rotation = Vector3(_spring(0, .03 + .36 * wind * cos(turn) + .12 * sin(phase * 2.0) * _lift, 16, .47, time, dt), .26 * lean, -.28 * lean)
	if locks != null:
		locks.rotation.z = -.064 * lean + .024 * idle + .1 * sway
	if briefcase != null:
		briefcase.visible = r.busy
	if screen_lid != null:
		screen_lid.rotation.x = 1.48 - 1.71 * minf(1.0, maxf(0.0, (fmod(r.s, 396.328) - 282.0) / 5.0))
	if badge != null:
		var loose := sin(PI * minf(1.0, r.terminated / 1.18)) if r.terminated > 0.0 else 0.0
		var bb: Vector3 = _base[badge]
		badge.position = Vector3(bb.x, 331.0 + loose * 150.0, -118.0 - loose * 94.0)
		badge.rotation.y = 2.0 * PI * (1.0 - r.terminated / 1.18) if r.terminated > 0.0 else -.42
		badge.rotation.z = _spring(1, .53 * sway + .15 * sin(time * 13.0) * wind + .28 * brace, 17, .4, time, dt)
	if necktie != null:
		necktie.rotation.x = maxf(.065, _spring(2, .18 + wind * (.36 - .61 * cos(turn)) + .17 * fast * sin(time * 17.0) + _weight, 22, .55, time, dt))
		necktie.rotation.z = _spring(3, .39 * lean + .67 * sway + .16 * wind * cos(time * 10.0) - .35 * fast * minf(0.0, cos(turn)), 17, .38, time, dt)
	if silk != null:
		silk.rotation = Vector3(maxf(.03, _spring(4, .22 - .61 * wind * cos(turn) + .38 * wind * sin(time * 16.0) + _weight, 19, .41, time, dt)),
			.18 * wind * sin(time * 6.0), _spring(5, .47 * wind * sin(time * 14.0) + .51 * sway, 23, .34, time, dt))
	if belly != null:
		belly.position.z = -54.0 + _spring(6, _weight * 120.0, 15, .57, time, dt)
	if bag != null:
		bag.rotation.x = _spring(7, .38 * lean + .19 * sin(phase) * fast, 14, .34, time, dt)
		bag.rotation.z = _spring(8, .46 * sway + .07 * fast * sin(time * 12.0), 17, .49, time, dt)
	_last_pose = time
	if not _cloth_on:
		return
	var sweep := distance < detail_m or dt == 0.0
	for leg: Array in legs:
		var thigh: Node3D = leg[0]
		var shin: Node3D = leg[1]
		var foot: Node3D = leg[2]
		var s: float = leg[3]
		var t := phase + (0.0 if s > 0.0 else PI)
		var plant: bool = (r.drifting and lean * s > 0.0) or (snag > 0.0 and s == r.snag_dir)
		var power := 0.0 if plant else _lift
		var step := power * pow(maxf(0.0, -sin(t)), 1.4)
		var rise := (134.0 if spinning else 0.0) + (52.0 if r.y > 0.0 else 0.0) + step * (154.0 if r.kick else 112.0) \
			+ (fast * 57.0 if not plant and not r.gas and not r.brake and not r.busy else 0.0)
		var z := -438.0 + (35.0 if s < 0.0 else 0.0) + (-90.0 if r.brake else 0.0) + power * (143.0 if r.kick else -126.0) * cos(t + .38)
		foot.position = Vector3(s * (176.0 + step * 62.0 + (206.0 if plant else 0.0) + (190.0 if spinning else 0.0)),
			rise - seat.position.y + 2.0 + s * lean * 6.0, z)
		foot.rotation = Vector3(.24 * step, -s * (.12 + step * .23 + (.55 if plant else 0.0)), lean * .035)
		var a := Vector3(s * 88.0 * width, 116.0, -16.0)
		var b := foot.quaternion * Vector3(0, 83, 0) + foot.position
		_solve(thigh, shin, a, b, Vector3(s * .16, 1, -1), 411.0, 428.0)
		if sweep:
			_dress(0 if s < 0.0 else 1, a, _mid, b)
	var tq := torso.quaternion
	for arm_set: Array in arms:
		var arm: Node3D = arm_set[0]
		var elbow: Node3D = arm_set[1]
		var hand: Node3D = arm_set[2]
		var s: float = arm_set[3]
		var a := tq * (Vector3(185.0 * s, 400.0, 0.0) * torso.scale) + torso.position
		var b := Vector3(279.0 * s, 265.0, -104.0)
		if mail:
			b = Vector3(153.0 * s, 208.0, -187.0)
		if s < 0.0:
			if id == 8 or id == 3:
				b = Vector3(-256.0, 336.0 + brace * 94.0, -293.0)
			b = b.lerp(Vector3(-92.0, 404.0 - 138.0 * (1.0 - _tidy / .86), -178.0), smooth)
			b = b.lerp(Vector3(-322.0, 297.0, -317.0), brace)
		if spinning and not (id == 8 and s < 0.0):
			b = Vector3(547.0 * s, 657.0, -80.0)
		if s > 0.0:
			var att := tq * ((head.quaternion * Vector3(117, -71, -48) + head.position) * torso.scale) + torso.position
			if id == 8:
				att = Vector3(270.0 + 19.0 * sin(time * 2.7), 628.0 + 16.0 * sin(time * 3.0), -429.0)
			b = b.lerp(att, _phone)
			hand.quaternion = Quaternion.IDENTITY.slerp(_phone_pose, _phone)
		if id == 0 and s > 0.0:
			b = b.lerp(Vector3(130, 386, -184), minf(1.0, brace * 1.6))
		if id == 6 and s > 0.0 and r.glancing > 0.0:
			b = b.lerp(Vector3(289, 545, -370), sin(PI * minf(1.0, r.glancing / .65)))
		if id == 3 and s < 0.0:
			b.y += brace * 52.0
		hand.position = b
		if s > 0.0 and _phone > .001:
			_solve(arm, elbow, a, b, Vector3(s * .21, -1, .88), 293.0, 253.0)
			var rest := a + Vector3(134, -177, -141)
			_mid = _mid.lerp(rest, _phone)
			_point(arm, a, _mid, 293.0)
			_point(elbow, _mid, b, 253.0)
		else:
			_solve(arm, elbow, a, b, Vector3(s * .21, -1, .88), 293.0, 253.0)
		if sweep:
			_dress(2 if s < 0.0 else 3, a, _mid, b)
	if sweep:
		_upload()


## Puts `node` at `start`, stretched along its Y to reach `end` (its rest length `length`).
static func _point(node: Node3D, start: Vector3, end: Vector3, length: float) -> void:
	var d := end - start
	var q := Quaternion(Vector3.UP, d.normalized()) if d.length_squared() > 1e-9 else Quaternion.IDENTITY
	node.transform = Transform3D(Basis(q) * Basis.from_scale(Vector3(1.0, d.length() / length, 1.0)), start)


## Analytic two-link IK, allowing a few mm of cloth extension at reach; leaves the knee or elbow in `_mid`.
func _solve(upper: Node3D, lower: Node3D, start: Vector3, end: Vector3, pole: Vector3, l1: float, l2: float) -> void:
	var axis := end - start
	var dist := maxf(1.0, axis.length())
	var h := minf(dist * .96, (dist * dist + l1 * l1 - l2 * l2) / (2.0 * dist))
	axis = axis.normalized()
	var bend := (pole - axis * axis.dot(pole)).normalized()
	_mid = start + axis * h + bend * sqrt(maxf(0.0, l1 * l1 - h * h))
	_point(upper, start, _mid, l1)
	_point(lower, _mid, end, l2)


## Sweeps the rings of one limb (`index`) along shoulder or hip `p`, elbow or knee `q` and wrist or ankle `end`.
func _dress(index: int, p: Vector3, q: Vector3, end: Vector3) -> void:
	var sleeve := index > 1
	var profile: Array = UPPER_R if sleeve else LOWER_R
	var u := q - p
	var v := end - q
	var lat := u.cross(v)
	if lat.length_squared() < .001:
		lat = u.cross(Vector3.BACK)
	lat = lat.normalized()
	for i in R:
		var t: float = AT_RING[i]
		var tangent: Vector3
		var centre: Vector3
		if i < 10:
			tangent = u
			centre = p + u * t
		elif i < 15:
			tangent = u * (1.0 - t) + v * t
			centre = q + u * (-.24 * (1.0 - t) * (1.0 - t)) + v * (.24 * t * t)
		else:
			tangent = v
			centre = q + v * (t * 1.089 if sleeve else t)
		tangent = tangent.normalized()
		var rad := tangent.cross(lat)
		var ny: float = SHOULDER_CAP[i] if i < 4 else (.88 if i == 21 else (.46 if i == 20 else .02))
		var c := 1.0 / sqrt(1.0 + ny * ny)
		var start := (index * R + i) * n
		var base_r: float = profile[i]
		for j in n:
			var d := lat * _cs[j] + rad * _sn[j]
			_pos[start + j] = centre + d * (base_r + _lines[i * n + j])
			_nor[start + j] = (d + tangent * ny) * c


## The cloth's index buffer and pleat pattern, the colours of the owner's exported suit (matched by
## position at the rest pose), and one first sweep.
func _build_cloth() -> void:
	var count := 4 * R * n
	_pos.resize(count)
	_nor.resize(count)
	_col.resize(count)
	_lines.resize(R * n)
	_cs.resize(n)
	_sn.resize(n)
	for j in n:
		var a := TAU * j / float(n)
		_cs[j] = cos(a)
		_sn[j] = sin(a)
	for i in R:
		for j in n:
			_lines[i * n + j] = (1.8 if i > 6 and i < 17 else 1.0) * sin(TAU * j / float(n) * 3.0 + i * 1.9)
	for k in 4:
		for i in R - 1:
			for j in n:
				var a := (k * R + i) * n + j
				var b := (k * R + i) * n + (j + 1) % n
				# Godot's front faces wind clockwise (three's counter-clockwise).
				_idx.append_array([a, a + n, b, b, a + n, b + n])
	var old := fabric.mesh
	_material = old.surface_get_material(0) if old != null and old.get_surface_count() > 0 else null
	if _material == null and fabric.get_surface_override_material(0) != null:
		_material = fabric.get_surface_override_material(0)
	var colours := {}
	var fallback := Color(.2, .2, .25)
	if old != null and old.get_surface_count() > 0:
		var arr := old.surface_get_arrays(0)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var cs: Variant = arr[Mesh.ARRAY_COLOR]
		if cs is PackedColorArray and (cs as PackedColorArray).size() == vs.size():
			for i in vs.size():
				colours[Vector3i((vs[i] * 2.0).round())] = (cs as PackedColorArray)[i]
			fallback = (cs as PackedColorArray)[0]
	_mesh = ArrayMesh.new()
	fabric.mesh = _mesh
	_rest_pose()
	for i in count:
		_col[i] = colours.get(Vector3i((_pos[i] * 2.0).round()), fallback)
	_frame = int(get_instance_id() % NORMAL_EVERY)
	_upload(true)


## The pose the owner's art was exported in (rider.js ends with `update({seat:0,lean:0,v:0,phase:0},0,0)`).
func _rest_pose() -> void:
	var rest := RestRider.new()
	var keep := _cloth_on
	update(rest, 0.0, 0.0, 0.0)
	_cloth_on = keep


func _upload(full := false) -> void:
	if cloth_off and _gpu_ready and not full:
		return
	if _gpu_ready and not full:
		var rid := _mesh.get_rid()
		RenderingServer.mesh_surface_update_vertex_region(rid, 0, 0, _pos.to_byte_array())
		_frame += 1
		if _frame % NORMAL_EVERY == 0:
			_pack_normals()
			RenderingServer.mesh_surface_update_vertex_region(rid, 0, _nor_at, _nb)
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _pos
	arrays[Mesh.ARRAY_NORMAL] = _nor
	arrays[Mesh.ARRAY_COLOR] = _col
	arrays[Mesh.ARRAY_INDEX] = _idx
	_mesh.clear_surfaces()
	# A plain vertex buffer, never ARRAY_FLAG_USE_DYNAMIC_UPDATE, and nothing read back from the GPU:
	# on the A56 (Xclipse, Vulkan) the dynamic buffer froze the game's loop on the first update
	# (2026-12-18). The normal and tangent bytes are packed here on the CPU (`_pack_normals`).
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var format := _mesh.surface_get_format(0)
	_nor_at = RenderingServer.mesh_surface_get_format_offset(format, _pos.size(), Mesh.ARRAY_NORMAL)
	if full:
		_nb = PackedByteArray()
		_nb.resize(_pos.size() * 8)
		_pack_normals(true)  # the normals and the engine's default tangents, packed here
		_gpu_ready = _nor_at > 0 and (format & Mesh.ARRAY_FORMAT_NORMAL) != 0
	if _material != null:
		_mesh.surface_set_material(0, _material)
	_mesh.custom_aabb = AABB(Vector3(-1050, -850, -1190), Vector3(2100, 2100, 2100))


## The normals as the vertex buffer holds them: after the positions, each vertex's normal and tangent
## interleaved (8 bytes), the normal octahedral as two 16-bit unorm values (`Vector3.octahedron_encode`).
## `tangents` (the full upload) also writes the tangent the engine makes when a mesh has none (an axis
## crossed with the normal, octahedral with the sign in y); the sleeves have no normal map, so later
## frames rewrite only the normals.
func _pack_normals(tangents := false) -> void:
	for i in _nor.size():
		var n := _nor[i]
		var e := n.octahedron_encode()
		_nb.encode_u32(i * 8, clampi(int(e.x * 65535.0), 0, 65535) | (clampi(int(e.y * 65535.0), 0, 65535) << 16))
		if tangents:
			var t := Vector3(n.z, -n.x, n.y).cross(n).normalized().octahedron_encode()
			t.y = t.y * 0.5 + 0.5
			_nb.encode_u32(i * 8 + 4, clampi(int(t.x * 65535.0), 0, 65535) | (clampi(int(t.y * 65535.0), 0, 65535) << 16))


## A rider standing still, for the rest pose.
class RestRider extends RefCounted:
	var v := 0.0
	var phase := 0.0
	var lean := 0.0
	var seat := 0.0
	var busy := false
	var gas := false
	var brake := false
	var spin := 0.0
	var kick := false
	var drifting := false
	var glance := 0.0
	var snag := 0.0
	var snag_dir := 0.0
	var brace := 0.0
	var surge := 0.0
	var suspension := 0.0
	var yaw := 0.0
	var vx := 0.0
	var charge := 0.0
	var y := 0.0
	var s := 0.0
	var terminated := 0.0
	var glancing := 0.0
