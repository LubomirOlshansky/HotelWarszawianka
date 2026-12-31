extends RefCounted
## Oskar's optional stop. StrikerLift owns the card, target and sofa. The beer line has no
## physics or wallet state, and exists only while the crate goes up.

const Activity := preload("res://scripts/activity.gd")
const Notebook := preload("res://scripts/notebook.gd")
const Heli := preload("res://scripts/heli.gd")
const HeliBody := preload("res://scripts/heli_body.gd")
const Sling := preload("res://scripts/sling.gd")
const Striker := preload("res://scripts/striker.gd")
const Models := preload("res://scripts/models.gd")

enum Stop { WAITING, OFFERED, ACCEPTED, CLOSED }

const LAT := 52.23438
const LON := 21.012551
const SEARCH_R := 20.0
## Beyond the carriageway of either rail network, including cross-street tram spans.
const WIRE_REACH := 36.0
const RING_R := 4.0
const TINT := Color("#ffb347")
const OFFER_LIFE := 10.0
const MIN_LEFT := 45.0
const APPROACH := 550.0
const PASSED := 75.0
const HOVER_SPEED := 2.0
const HOVER_HOLD := 1.0
const HOIST_TIME := 1.5
## Takes the crate to the open side of the seat, clear of the sling hook and rotor.
const SEAT_SIDE := Vector3(-0.5, 1.25, 1.55)

var at := Vector3.INF
## True under --autopilot: the test driver is never asked (the kit would tap "Dobra").
var off := false
var state := Stop.WAITING
var _nearest := INF
var _hold := 0.0
var _hoist := 0.0
var _line: MeshInstance3D
var _crate: MeshInstance3D


## Find the closest usable bit of Sienkiewicza by the pub. Roads and tracks are in the city index
## on both paths. The roof and crown grids account for the built city, including landmark models.
func locate(data: Dictionary, map: Node3D, graph: RefCounted) -> void:
	var origin: Array = data.get("origin", [])
	if origin.size() != 2 or not data.has("trams") or not data.has("rails"):
		return
	var pub := Notebook.project(origin, LAT, LON)
	for tracks: Array in [data["trams"], data["rails"]]:
		for track: Dictionary in tracks:
			var points: Array = track["p"]
			for i in range(0, points.size() - 2, 2):
				var a := Vector2(points[i], points[i + 1])
				var b := Vector2(points[i + 2], points[i + 3])
				if pub.distance_to(Geometry2D.get_closest_point_to_segment(pub, a, b)) < SEARCH_R + WIRE_REACH:
					return
	var best := SEARCH_R
	for road: Dictionary in data.get("roads", []):
		if road.get("name", "") != "Henryka Sienkiewicza" or road.get("bridge", false):
			continue
		var points: Array = road["p"]
		for i in range(0, points.size() - 2, 2):
			var a := Vector2(points[i], points[i + 1])
			var b := Vector2(points[i + 2], points[i + 3])
			var near := Geometry2D.get_closest_point_to_segment(pub, a, b)
			if pub.distance_to(near) >= best:
				continue
			var along := a.direction_to(b)
			for offset: float in [0.0, -4.0, 4.0, -8.0, 8.0, -12.0, 12.0, -16.0, 16.0]:
				var p := Geometry2D.get_closest_point_to_segment(near + along * offset, a, b)
				var d := p.distance_to(pub)
				if d >= best or (graph != null and not graph.in_play(p)):
					continue
				var y: float = map.ground_height(p.x, p.y)
				if _free_column(map, p, y):
					at = Vector3(p.x, y, p.y)
					best = d


static func _free_column(map: Node3D, p: Vector2, ground: float) -> bool:
	# The rope starts in the open street. The rotor and the sofa can overhang lower roofs
	# at cruise, with room for the sling and an extra metre of clearance below the sofa.
	return not map.crown_over(p.x, p.y) and map.top_height(p.x, p.y, RING_R) <= ground + 0.8 \
			and map.top_height(p.x, p.y, RING_R + HeliBody.BLADE_REACH) < ground + Heli.CRUISE - Sling.ROPE - Striker.TALL - 1.0


func reset() -> void:
	_clear_hoist()
	state = Stop.WAITING
	_nearest = INF


func active() -> bool:
	return state == Stop.ACCEPTED


func _can_offer(lift: Activity, pitch_d: float) -> bool:
	return at.is_finite() and not off and not lift.autopilot and lift.pixel_scenes == null \
			and lift.KICKOFF - lift.sling.secs >= MIN_LEFT and pitch_d >= lift._flat(at, lift.pitch_at)


## Called on the carry's slow tick after CLUB_CLEAR and after the stadium is marked.
func poll(lift: Activity, dt: float, pitch_d: float) -> void:
	var heli: Heli = lift.heli
	match state:
		Stop.WAITING:
			if not _can_offer(lift, pitch_d):
				state = Stop.CLOSED
			elif lift.hud.visible and not lift.hud.cards_up():
				state = Stop.OFFERED
				lift.cards_hold = false
				lift.card_face = lift._oskar()
				var yes: Array = lift._w("beer_yes")
				var no: Array = lift._w("beer_no")
				lift.show_side_card(lift._w("beer_ask"), lift._w("beer_place"),
						PackedStringArray(["%s|%s" % yes, "%s|%s" % no]), OFFER_LIFE, TINT)
				lift._log("beer offered")
		Stop.OFFERED:
			if not _can_offer(lift, pitch_d):
				answer(lift, false)
		Stop.ACCEPTED:
			var d: float = lift._flat(heli.global_position, at)
			_nearest = minf(d, _nearest)
			var passed := _nearest < APPROACH and d > _nearest + PASSED \
					and heli.vel.dot(heli.global_position - at) > 0.0 \
					and heli.vel.dot(lift.pitch_at - heli.global_position) > 0.0
			if pitch_d < lift.MATCH_R or passed:
				_finish(lift, false)
			elif _line == null:
				var seat := lift._beer_seat() as Vector3
				_hold = _hold + dt if _can_hoist(lift, seat) else 0.0
				if _hold >= HOVER_HOLD:
					_start_hoist(lift)


func answer(lift: Activity, yes: bool) -> void:
	if state != Stop.OFFERED:
		return
	lift.close_card()
	lift.cards_hold = true
	var heli: Heli = lift.heli
	if not yes or not _can_offer(lift, lift._flat(heli.global_position, lift.pitch_at)):
		state = Stop.CLOSED
		return
	state = Stop.ACCEPTED
	var ring := at + Vector3.UP * Heli.CRUISE
	lift._beacon.recolour(TINT)
	lift.set_target(Vector2(at.x, at.z), false, ring, RING_R)
	lift._target.y = ring.y


## The player can leave the ring at any time. The sling carries on with its normal physics.
func animate(lift: Activity, dt: float) -> void:
	if _line == null:
		return
	var seat: Vector3 = lift._beer_seat()
	if not _can_hoist(lift, seat):
		_clear_hoist()
		return
	_hoist += dt
	var from := at + Vector3.UP * 0.65
	if _hoist >= HOIST_TIME:
		_finish(lift, true)
		return
	var span := seat - from
	var end := from.lerp(seat, _hoist / HOIST_TIME)
	_crate.global_position = end
	_line.global_position = end.lerp(seat, 0.5)
	_line.quaternion = Quaternion(Vector3.UP, span.normalized())
	_line.scale.y = maxf(end.distance_to(seat), 0.001)


func _can_hoist(lift: Activity, seat: Vector3) -> bool:
	var heli: Heli = lift.heli
	var p := heli.global_position
	if lift._flat(p, at) > RING_R or heli.speed() > HOVER_SPEED or absf(heli.vy) > HOVER_SPEED \
			or p.y < at.y + Heli.CRUISE - 0.5 or seat.y < at.y + Heli.CRUISE - Sling.ROPE - Striker.TALL - 1.0 \
			or lift.sling.swing == Sling.Swing.WILD:
		return false
	var map: Node3D = lift.map
	return not map.has_method("roof_line_clear") or map.roof_line_clear(at + Vector3.UP * 0.35, seat)


func _start_hoist(lift: Activity) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Models.box(st, Vector3.ZERO, Vector3(0.68, 0.52, 0.55) * Striker.SIZE, TINT)
	Models.box(st, Vector3(0.0, 0.25, 0.0) * Striker.SIZE, Vector3(0.69, 0.12, 0.56) * Striker.SIZE, TINT.darkened(0.4))
	_crate = MeshInstance3D.new()
	_crate.mesh = st.commit()
	var wire := BoxMesh.new()
	wire.size = Vector3(0.14, 1.0, 0.14)
	_line = MeshInstance3D.new()
	_line.mesh = wire
	var world: Node = lift._beacon.get_parent()
	for part: MeshInstance3D in [_crate, _line]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(part)
	_crate.material_override = Models.material()
	animate(lift, 0.0)


func _finish(lift: Activity, delivered: bool) -> void:
	state = Stop.CLOSED
	_clear_hoist()
	lift._aim_pitch()
	if delivered:
		lift._say(lift._oskar(), "beer_handover")
	else:
		var text: Array = lift._w("beer_skipped")
		lift.hud.toast(str(text[0]), str(text[1]))


func _clear_hoist() -> void:
	_hold = 0.0
	_hoist = 0.0
	if _line != null:
		_line.hide()
		_crate.hide()
		_line.queue_free()
		_crate.queue_free()
		_line = null
		_crate = null
