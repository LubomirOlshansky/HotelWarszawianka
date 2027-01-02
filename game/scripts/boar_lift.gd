extends Node3D
## The way home of the round-up's boars (F 2026-12-26: "once you have collected them, take them by helicopter to a park";
## docs/plans/2026-12-26-boar-flight.md): the full trailer hangs under a helicopter the zoo lends, the player flies it to
## Ogród Saski, and there everybody gets out. boar_rush.gd owns the mission; this owns the rope, the chains and where the
## boars go once they are down. sling.gd is the pendulum, the winch and how wild it swings.
##
## COME: the helicopter sinks over the trailer and the rope comes down. FLY: the player flies. Swinging wild costs a boar at
## a time: it leaves by umbrella and lands on its feet. DOWN: on the grass.

const Models := preload("res://scripts/models.gd")
const Sling := preload("res://scripts/sling.gd")
const Heli := preload("res://scripts/heli.gd")
const Herd := preload("res://scripts/boar_herd.gd")
const Trailer := preload("res://scripts/boar_trailer.gd")

enum Leg { OFF, COME, FLY, DOWN }

## The rope ties on this high over the trailer's wheels: over the tower of boars, where its four chains meet.
const TALL := 6.6
## The load's middle along the trailer (m).
const MIDDLE := 0.8
## The helicopter comes from so far over its place (m), hooks on this near it, and is the player's with the load so high.
const FROM := 24.0
const NEAR := 1.2
const UP := 5.0
const RING_R := 13.0
## So long wild (s) before the first leaves, then the next, and at most so many in all.
const WILD_S := 0.35
const NEXT_S := 0.9
const MOST := 5
## The set-off's own swing costs nobody: so long from the moment the player has it (s).
const FREE_S := 6.5
const CHAIN := Color("#c9ccd0")
## Within so many metres of the ring a plumb line falls from the load to the ground: from above nothing else tells where
## it would come down.
const PLUMB_M := 95.0
const PLUMB := Color("#ffd23f")

signal hooked
signal stuck
signal left(at: Vector3)
signal down

var leg := Leg.OFF
var sling := Sling.new()
var gone := 0
var ring := Vector3.ZERO
var _heli: Node3D
var _trailer: Trailer
var _herd: Herd
var _map: Node3D
var _chains := MeshInstance3D.new()
var _plumb := MeshInstance3D.new()
var _from := Transform3D.IDENTITY
var _yaw := 0.0
var _wild := 0.0
var _free := 0.0
var _stands := 0.0
var _coming := 0.0


func _init() -> void:
	name = "BoarLift"
	add_child(sling)
	_chains.mesh = _chain_mesh()
	_chains.material_override = Models.material()
	_chains.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_chains.visible = false
	add_child(_chains)
	_plumb.mesh = _plumb_mesh()
	_plumb.material_override = _chains.material_override
	_plumb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_plumb.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_plumb.visible = false
	add_child(_plumb)


## Find a level, dry place nearby with room both for the trailer and for the helicopter at the hook.
static func room(trailer: Trailer, map: Node3D) -> Vector3:
	var pose := trailer.global_transform
	var along := (pose.basis.z * Vector3(1, 0, 1)).normalized()
	var across := along.cross(Vector3.UP)
	for metres: float in [0.0, 3.0, 6.0, 9.0, 12.0, 16.0]:
		var directions: Array = [Vector3.ZERO] if metres == 0.0 else [along, -along, across, -across]
		for direction: Vector3 in directions:
			var at := pose.origin + direction * metres
			at.y = map.ground_height(at.x, at.z)
			if absf(at.y - pose.origin.y) > 1.0 or map.in_water(at.x, at.z, at.y):
				continue
			if float(map.top_height(at.x, at.z, 2.5)) - at.y >= 0.5:
				continue
			var tie := at + pose.basis * Vector3(0, TALL, MIDDLE)
			if float(map.top_height(tie.x, tie.z, Heli.RADIUS)) <= tie.y + Sling.ROPE + NEAR - 0.2 - 0.5:
				return at
	return Vector3.INF


## The helicopter (in the air already) comes for `trailer`; `to`: the middle of the lawn.
func start(heli: Node3D, trailer: Trailer, herd: Herd, map: Node3D, to: Vector3) -> void:
	_heli = heli
	_trailer = trailer
	_herd = herd
	_map = map
	sling.map = map
	ring = to
	gone = 0
	_wild = 0.0
	_free = FREE_S
	_stands = 0.0
	_coming = 0.0
	_from = trailer.global_transform
	_yaw = trailer.global_rotation.y
	var over := _tie() + Vector3.UP * (Sling.ROPE - 0.2)
	var ground: float = map.ground_height(over.x, over.z)
	_heli.place(over + Vector3.UP * FROM, _yaw, over.y - ground)
	_heli.guide = func(_stick: Vector2, _dt: float) -> Vector3: return Vector3.ZERO
	_chains.visible = true
	leg = Leg.COME


## Where the four chains meet.
func _tie() -> Vector3:
	return _from * Vector3(0, TALL, MIDDLE)


func stop() -> void:
	if leg == Leg.OFF:
		return
	leg = Leg.OFF
	sling.release()
	_chains.visible = false
	_plumb.visible = false
	if is_instance_valid(_heli):
		_heli.guide = Callable()
		_heli.sling = 0.0


func carrying() -> bool:
	return leg in [Leg.COME, Leg.FLY]


func metres() -> float:
	return Vector2(_heli.global_position.x - ring.x, _heli.global_position.z - ring.z).length()


## Over the ring with the whole rope out, and still short of the grass.
func too_high() -> bool:
	return leg == Leg.FLY and sling.too_high(Sling.anchor_of(_heli), ring)


func tick(dt: float) -> void:
	match leg:
		Leg.COME:
			var at := Sling.anchor_of(_heli)
			var over := at.y - _tie().y - Sling.ROPE
			sling.reach(at, at.lerp(_tie(), clampf(1.0 - over / FROM, 0.05, 1.0)))
			if over < NEAR:
				_hook()
			else:
				var before := _coming
				_coming += dt
				if before < 12.0 and _coming >= 12.0:
					stuck.emit()
					return
		Leg.FLY:
			sling.fly(dt, _heli, ring, RING_R)
			_yaw = lerp_angle(_yaw, _heli.rotation.y, 1.0 - exp(-1.4 * dt))
			var pose := sling.pose(Sling.anchor_of(_heli), _yaw, 0.85)
			_trailer.global_transform = pose * Transform3D(Basis.IDENTITY, Vector3(0, 0, -MIDDLE))
			# Straight up first: the player has it once the load is off the ground.
			if _heli.guide.is_valid() and _trailer.global_position.y > _from.origin.y + UP:
				_heli.guide = Callable()
			_free -= dt * float(not _heli.guide.is_valid())
			_shaken(dt)
			_stands = _stands + dt if sling.stands_on(ring, RING_R) else 0.0
			if _stands > 0.4:
				_land()
			_hang_plumb()
	_chains.global_transform = _trailer.global_transform


## From the load's foot straight down, its disc on whatever lies there.
func _hang_plumb() -> void:
	var foot := _trailer.global_transform * Vector3(0, 0, MIDDLE)
	var low := float(_map.top_height(foot.x, foot.z, 1.2))
	_plumb.visible = leg == Leg.FLY and metres() < PLUMB_M and foot.y - low > 1.5
	if _plumb.visible:
		_plumb.global_transform = Transform3D(Basis.from_scale(Vector3(1.0, foot.y - low, 1.0)), Vector3(foot.x, low + 0.12, foot.z))


func _hook() -> void:
	leg = Leg.FLY
	_heli.sling = 1.0
	_heli.alt_target = Heli.CRUISE + 5.0
	sling.hook(_tie() - Vector3.UP * TALL, TALL)
	_herd.scare(1.8)
	hooked.emit()


## It swings too wild, and that is the pilot's own.
func shaking() -> bool:
	return leg == Leg.FLY and sling.swing == Sling.Swing.WILD and _free <= 0.0 and sling.counts() and not sling.resting


## Swinging wild: the topmost one has had enough and takes its umbrella.
func _shaken(dt: float) -> void:
	_wild = _wild + dt if shaking() else minf(_wild, 0.0)
	if _wild < WILD_S or gone >= MOST or _herd.aboard() < 2:
		return
	_wild = WILD_S - NEXT_S
	if _herd.bail(sling.v, _map.top_height):
		gone += 1
		_herd.scare(0.8)
		left.emit(_trailer.global_position)


func _land() -> void:
	leg = Leg.DOWN
	sling.release()
	_chains.visible = false
	_plumb.visible = false
	_heli.sling = 0.0
	_heli.guide = func(_stick: Vector2, _dt: float) -> Vector3: return Vector3.ZERO
	_herd.settle(ring)
	down.emit()


## A disc on the ground and a line one metre high over it (`_hang_plumb` stretches it).
static func _plumb_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var c := Models.fin(PLUMB, Models.LIT_SIGN)
	s.box(Vector3(0, 0.5, 0), Vector3(0.3, 1.0, 0.3), c, true)
	for i in 12:
		var a := TAU * i / 12.0
		var b := TAU * (i + 1) / 12.0
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(cos(b), 0, sin(b))
		s.quad(p * 1.7, p * 2.3, q * 2.3, q * 1.7, c, Vector3.UP)
	return s.mesh()


static func _chain_mesh() -> ArrayMesh:
	var s := Models.Shape.new()
	var top := Vector3(0, TALL, MIDDLE)
	for corner: Vector3 in [Vector3(-0.97, 1.38, -0.95), Vector3(0.97, 1.38, -0.95), Vector3(-0.97, 1.38, 2.55), Vector3(0.97, 1.38, 2.55)]:
		var way := top - corner
		var side := way.cross(Vector3.UP).normalized() * 0.06
		var out := way.cross(side).normalized() * 0.06
		for d: Vector3 in [side, out]:
			s.quad(corner - d, corner + d, top + d, top - d, Models.fin(CHAIN), Vector3.UP)
			s.quad(top - d, top + d, corner + d, corner - d, Models.fin(CHAIN), Vector3.UP)
	return s.mesh()
