## The pixel padel's players: which of a person's 40 pictures shows now, and the drawing of it. The sheets
## are drawn by tools/pixel_padel/players.py (one a person, 64 x 64 a picture, everybody faces right); the
## list of moves here is the one there. Pictures change at the film's 12 a second or by the stroke's own
## clock, nothing is turned or scaled.
extends RefCounted

const PadelSim := preload("res://scripts/padel_sim.gd")
const PixelKit := preload("res://scripts/pixel_kit.gd")

const SHEET := "res://art/padel_px/%s.png"
const CELL := 64
const COLS := 8
const FOOT := Vector2i(30, 58)
## Where each move starts on a sheet, and how many pictures it has.
const MOVES := {&"idle": [0, 4], &"run": [4, 8], &"drive": [12, 5], &"volley": [17, 3], &"lob": [20, 4],
	&"smash": [24, 5], &"joy": [29, 4], &"sad": [33, 3], &"mark": [36, 2], &"serve": [38, 2]}
const PICTURES := 40
## After the hit: [picture in the move, until this many seconds after it].
const FOLLOW := {
	&"drive": [[2, 0.09], [3, 0.24], [4, 0.36]],
	&"volley": [[1, 0.10], [2, 0.26]],
	&"lob": [[2, 0.09], [3, 0.36]],
	&"smash": [[2, 0.08], [3, 0.20], [4, 0.38]],
}
## Head and shoulders on the first picture, for the cup's ladder.
const HEAD := Rect2(15, 10, 28, 27)
## Kuba's friends each have a sheet; anybody else on your side looks like Kuba.
const FRIENDS: Array[String] = ["kuba", "zuzia", "bartek", "iga", "olek", "magda"]

var _sheets := {}
## Per player: the last stroke [move, sim time], (-10: none).
var _strokes := [[&"drive", -10.0], [&"drive", -10.0], [&"drive", -10.0], [&"drive", -10.0]]


static func friend(who: String) -> String:
	return who.to_lower() if who.to_lower() in FRIENDS else "kuba"


func sheet(who: String) -> Texture2D:
	if not _sheets.has(who):
		_sheets[who] = load(SHEET % who)
	return _sheets[who]


## A new match: only the four on the court stay loaded (the cup's ladder asks for the rest again).
func start(who: Array) -> void:
	for key: String in _sheets.keys():
		if key not in who:
			_sheets.erase(key)
	for i in 4:
		_strokes[i] = [&"drive", -10.0]


## `idx` has just hit `shot`.
func strike(idx: int, shot: int, now: float) -> void:
	_strokes[idx] = [move_of(shot), now]


static func move_of(shot: int) -> StringName:
	match shot:
		PadelSim.Shot.SMASH, PadelSim.Shot.BANDEJA:
			return &"smash"
		PadelSim.Shot.VOLLEY:
			return &"volley"
		PadelSim.Shot.LOB, PadelSim.Shot.SERVE:
			return &"lob"
	return &"drive"


## The picture of `pl` at the view's clock `t`: the stroke, the wind-up for the one coming, the point's
## joy or sorrow, the run, or the ready stance.
func picture(pl: PadelSim.Player, sim: PadelSim, t: float) -> int:
	var stroke: Array = _strokes[pl.idx]
	var since := sim.time - float(stroke[1])
	for step: Array in FOLLOW[stroke[0]]:
		if since >= 0.0 and since < float(step[1]):
			return _at(stroke[0], int(step[0]))
	var over: bool = sim.phase in [PadelSim.Phase.POINT, PadelSim.Phase.GAME, PadelSim.Phase.OVER]
	if over and sim.point_team >= 0 and not sim.warming():
		var p := sim.phase_t if sim.phase != PadelSim.Phase.OVER else sim.phase_t + PadelSim.GAME_PAUSE
		if pl.team == sim.point_team:
			if p < 0.7 or sim.phase != PadelSim.Phase.POINT and p < 1.6:
				return _at(&"joy", int(t * 9.0 + pl.idx) % 4)
			return _at(&"mark", int(t * 3.0) % 2)
		return _at(&"sad", 2 if pl.idx % 2 == 1 and p > 0.5 else mini(int(p * 4.0), 1))
	if sim.phase == PadelSim.Phase.SERVE and pl.idx == sim.server:
		return _at(&"serve", 0)
	var wind := _wind(pl, sim)
	if wind >= 0:
		return wind
	if pl.vel.length() > 0.7:
		return _at(&"run", int(pl.run * 2.8) % 8)
	return _at(&"idle", int(t * 6.0 + pl.idx) % 4)


## The arm goes back before the ball comes: a booked swing of yours, or the contact the others planned.
func _wind(pl: PadelSim.Player, sim: PadelSim) -> int:
	if sim.phase != PadelSim.Phase.PLAY or sim.last_team == pl.team:
		return -1
	var left := INF
	var high := false
	var move := &"drive"
	if pl.human and not sim.auto_human:
		if pl.swing < 0.0 or pl.commit_at < 0.0:
			return -1
		left = pl.commit_at - sim.time
		high = sim.cue_p.z > 1.85
		if pl.swing_shot == PadelSim.Shot.LOB:
			move = &"lob"
	elif pl.planned and pl.will_reach:
		left = pl.plan_t - sim.time
		high = pl.plan_p.z > 1.9
	if left > 0.34 or left < -0.3:
		return -1
	if move == &"drive":
		if high:
			move = &"smash"
		elif absf(pl.pos.x - PadelSim.NET_X) < 3.4:
			return _at(&"volley", 0)
	return _at(move, 0 if left > 0.13 else 1)


static func _at(move: StringName, i: int) -> int:
	return int(MOVES[move][0]) + i


## Which way `pl` looks: across the net, or the way they run back.
static func faces_right(pl: PadelSim.Player) -> bool:
	var right := pl.team == 0
	if absf(pl.vel.x) > 2.0 and (pl.vel.x > 0.0) != right and not pl.planned:
		return not right
	return right


func draw(pen: PixelKit, who: String, pic: int, foot: Vector2, right: bool, tint := Color.WHITE) -> void:
	var src := Rect2(pic % COLS * CELL, pic / COLS * CELL, CELL, CELL)
	var x := foot.x - (FOOT.x if right else CELL - 1 - FOOT.x)
	pen.sprite(sheet(who), src, x, foot.y - FOOT.y, 1.0, tint, not right)


## The head alone, its top left at (x, y).
func head(pen: PixelKit, who: String, x: float, y: float, right := true, tint := Color.WHITE) -> void:
	pen.sprite(sheet(who), HEAD, x, y, 1.0, tint, not right)
