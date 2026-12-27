## Who walks onto the pixel padel's court in the middle of a rally (F 2026-12-24: a boar runs in): the boar,
## who wants the ball, the food courier, whose map says this is a street, a granny on her way home. They come
## through the door beside the net and stay on one half. A ball they take or stop is played again, so nobody
## ever loses a point to a joke. The plan of the visits and the walk are here; the picture is guests.png
## (tools/pixel_padel/court.py). Nothing here touches the ball: padel_match.gd calls PadelSim.let().
extends RefCounted

const PadelSim := preload("res://scripts/padel_sim.gd")
const PixelKit := preload("res://scripts/pixel_kit.gd")

const SHEET := "res://art/padel_px/guests.png"
const CELL := Vector2(40, 36)
const KINDS: Array[StringName] = [&"boar", &"courier", &"granny"]
const ROW := {&"boar": 0, &"courier": 2, &"granny": 3}
const SPEED := {&"boar": 6.4, &"courier": 4.6, &"granny": 2.1}
## How long each stays before it goes home, whatever happened (s).
const STAY := {&"boar": 5.0, &"courier": 4.0, &"granny": 6.4}
## The door in the near fence stands this far from the net; they come from below the picture.
const DOOR := 1.3
const OUTSIDE := -5.5
## The first guest comes in the match's second or third point, the next ones after this many more.
const FIRST := 1
const PAUSE := 4
const MOST := 3
## They are seen for this long before the ball can be theirs (s).
const LOOK_ROUND := 1.7
## A rally is this long before anybody walks into it.
const HITS := 2

var kind: StringName = &""
var pos := Vector2.ZERO
var right := true
var has_ball := false
## What has just happened, read once by the match: "in", "take" (the ball stops here), "keep" (the boar
## finds it after the point) or "".
var news := ""
var _going := false
var _goal := Vector2.ZERO
var _side := 1.0
var _t := 0.0
var _sheet: Texture2D
var _came := 0
var _next := FIRST
var _points := 0
var _order: Array[StringName] = []


func reset(rng: RandomNumberGenerator) -> void:
	kind = &""
	news = ""
	_came = 0
	_points = 0
	_next = FIRST + rng.randi() % 2
	# The boar is always the first: the other two take turns after him.
	_order.assign(KINDS)
	if rng.randi() % 2 == 0:
		_order = [KINDS[0], KINDS[2], KINDS[1]]


func here() -> bool:
	return kind != &""


## A point is over: the plan counts it.
func point() -> void:
	_points += 1


func tick(dt: float, sim: PadelSim) -> void:
	news = ""
	if not here():
		if _came < MOST and _points >= _next and sim.phase == PadelSim.Phase.PLAY and sim.rally_hits >= HITS \
				and not sim.warming() and not sim.golden() and not sim.petarda and not sim.armed:
			come(_order[_came], sim)
		return
	_t += dt
	var playing := sim.phase == PadelSim.Phase.PLAY and not sim.held
	if not _going and (_t > float(STAY[kind]) or kind == &"boar" and sim.held):
		_going = true
	if not _going and kind == &"boar":
		_goal = Vector2(_within(sim.ball.p.x), clampf(sim.ball.p.y, 0.8, 9.2))
	if not has_ball and not _going and _t > LOOK_ROUND and pos.y > 0.0 and not sim.held and (playing or kind == &"boar") and _meets(sim):
		news = "take" if playing else "keep"
		has_ball = kind == &"boar"
		_going = true
	var to := _goal
	if _going:
		var door := Vector2(PadelSim.NET_X + _side * DOOR, 0.0)
		to = door if pos.y > 0.4 and absf(pos.x - door.x) > 0.5 else Vector2(door.x, OUTSIDE)
	elif pos.y < 0.0:
		to = Vector2(pos.x, 0.5)
	var step := float(SPEED[kind]) * dt * (1.3 if _going and kind == &"boar" else 1.0)
	if absf(to.x - pos.x) > 0.2:
		right = to.x > pos.x
	pos = pos.move_toward(to, step)
	if _going and pos.y <= OUTSIDE + 0.1:
		kind = &""
		has_ball = false


## `who` comes in on the half the ball flies to.
func come(who: StringName, sim: PadelSim) -> void:
	kind = who
	news = "in"
	_came += 1
	_next = _points + PAUSE
	_t = 0.0
	_going = false
	has_ball = false
	_side = signf(sim.ball.v.x) if sim.ball.v.x != 0.0 else 1.0
	pos = Vector2(PadelSim.NET_X + _side * DOOR, OUTSIDE)
	right = _side > 0.0
	_goal = Vector2(PadelSim.NET_X + _side * 4.6, 3.4)


## Only a low ball: a lob flies over all of them.
func _meets(sim: PadelSim) -> bool:
	var p := sim.ball.p
	return not sim.petarda and p.z < (1.3 if kind == &"boar" else 1.7) and pos.distance_to(Vector2(p.x, p.y)) < (1.1 if kind == &"boar" else 0.8)


func _within(x: float) -> float:
	var d := clampf((x - PadelSim.NET_X) * _side, 1.2, 9.0)
	return PadelSim.NET_X + _side * d


## A player this close jumps out of the way.
func scares(p: Vector2) -> bool:
	return kind == &"boar" and pos.y > -0.5 and pos.distance_to(p) < 1.7


func draw(pen: PixelKit, foot: Vector2, t: float) -> void:
	if _sheet == null:
		_sheet = load(SHEET)
	var walking := _going or pos.distance_to(_goal) > 0.1
	var pic := int(t * (12.0 if kind == &"boar" else 7.0)) % 4 if walking else 0
	var row := int(ROW[kind]) + (1 if has_ball else 0)
	pen.sprite(_sheet, Rect2(pic * CELL.x, row * CELL.y, CELL.x, CELL.y), foot.x - 20.0, foot.y - 34.0, 1.0, Color.WHITE, not right)
