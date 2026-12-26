extends RefCounted
## A driver for the stadium's free car (drift_body.gd), for the checks and the videos: it has a player's thumb, gas
## and brake, nothing more. THINK times a second it tries a few ways to steer on a copy of the car, AHEAD s into the
## future, and takes the one that stays near the painted line, off the walls and about `want` degrees sideways in
## the bends, and off the car in `rival` (the final's). `late` s of delay and `shake` of noise make it a person. Too slow for a phone's every frame: a rival
## is recorded with it, not driven by it.

const Body := preload("res://scripts/drift_body.gd")
const Points := preload("res://scripts/drift_points.gd")

const THINK := 12.0
const AHEAD := 1.25
const FIRST := 0.3
const DT := 1.0 / 30.0
## A pull of the handbrake lasts YANK s at most, and not sooner than every YANK_EVERY s.
const YANK := 0.35
const YANK_EVERY := 2.0
const TRY := [-1.0, -0.5, 0.0, 0.5, 1.0]
const THEN := [-0.7, 0.0, 0.7]

var want := 38.0
var late := 0.0
var shake := 0.0
var rival: Body
## It may pull the handbrake too (a track of hairpins wants it).
var yanks := false
var _yank := 0.0
var rng := RandomNumberGenerator.new()
var _t := 0.0
var _next := [0.0, 1.0, false]
var _past: Array = []
var _ghost := Body.new()
var _stuck := 0.0
var _back := 0.0


## Sets `body`'s inputs for this frame; `s` is its place along the line.
func drive(body: Body, line: RefCounted, ground: Body.Ground, s: float, dt: float) -> void:
	_t -= dt
	_back -= dt
	_yank -= dt
	_stuck = _stuck + dt if body.speed() < 1.5 else 0.0
	if _stuck > 0.9 and _back <= 0.0:  # against a wall: back off it, the wheels the other way
		_stuck = 0.0
		_back = 1.3
	if _back > 0.0:
		body.gas = 0.0
		body.brake = 1.0
		body.hand = false
		var turn := wrapf(float(line.yaw_at(s)) - body.yaw, -PI, PI)
		body.steer = -signf(turn)
		_past.clear()
		return
	if _t <= 0.0:
		_t = 1.0 / THINK
		_next = _best(body, line, ground, s)
		if _next[2] and _yank <= 0.0:
			_yank = YANK_EVERY
		_next[0] = clampf(float(_next[0]) + rng.randf_range(-shake, shake), -1.0, 1.0)
	_past.append(_next)
	while _past.size() > 1 + int(late / dt):
		_past.pop_front()
	body.steer = _past[0][0]
	body.gas = _past[0][1]
	body.brake = 0.0
	body.hand = _past[0][2]


func _best(body: Body, line: RefCounted, ground: Body.Ground, s: float) -> Array:
	var best := INF
	var out := [0.0, 1.0, false]
	for a: float in TRY:
		for b: float in THEN:
			for gas: float in ([1.0] if body.speed() < 14.0 or b != 0.0 else [1.0, 0.0]):
				for hand: bool in ([false, true] if yanks and a != 0.0 and body.speed() > 11.0 and (_yank <= 0.0 or _yank > YANK_EVERY - YANK) else [false]):
					var c := _cost(body, line, ground, s, a, b, gas, hand)
					if c < best:
						best = c
						out = [a, gas, hand]
	return out


func _cost(body: Body, line: RefCounted, ground: Body.Ground, s: float, a: float, b: float, gas: float, hand := false) -> float:
	_ghost.copy(body)
	var at := s
	var cost := 0.0
	var n := int(AHEAD / DT)
	for i in n:
		_ghost.hand = hand and i * DT < FIRST
		_ghost.steer = a if i * DT < FIRST else b
		_ghost.gas = gas if i * DT < 0.5 else 1.0
		_ghost.step(DT)
		if i % 6 != 5:
			continue
		var near := Points._nearest(_ghost.pos, line, at - 2.0, at + 7.0)
		at = near.x
		cost += near.y * near.y * 0.25 + (60.0 if near.y > 5.5 else 0.0)
		if ground.contact(_ghost.pos, 2.4).z > 0.0:
			cost += 150.0
		if rival != null:
			var gap := _ghost.pos.distance_to(rival.pos + rival.velocity() * (i * DT))
			cost += maxf(0.0, 5.5 - gap) * 25.0
		var lean: int = line.bend_ahead(at, maxf(4.0, _ghost.speed() * 0.5))
		var deg := rad_to_deg(_ghost.angle())
		cost += pow((deg - want * lean) / 10.0, 2.0) * (1.0 if lean != 0 else 0.5)
	var way := _ghost.velocity()
	var road := Vector2(-sin(float(line.yaw_at(at))), -cos(float(line.yaw_at(at))))
	cost += absf(rad_to_deg(way.angle_to(road))) * 0.35 if _ghost.speed() > 2.0 else 30.0
	return cost - (at - s) * 1.6
