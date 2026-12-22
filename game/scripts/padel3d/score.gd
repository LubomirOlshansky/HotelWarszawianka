## Scoring and service rotation. The match supplies point winners and handles the court.
extends RefCounted

const MODES: Array[StringName] = [&"quick", &"tiebreak", &"full", &"story", &"practice", &"training"]
const DOUBLES_ORDER: Array[int] = [0, 2, 1, 3]

var mode: StringName = &"quick"
var points: Vector2i
var games: Vector2i
var sets: Vector2i
var sets_played: Array[Vector2i] = []
var service_game: int = 0
var ends: int = 1
var winner: int = -1
var finished: bool = false


## What every game starts from. The story match is one stop in a drive across town, so its games
## open at 15:15: a third fewer points, still padel scoring, still the right service box first.
func opening() -> Vector2i:
	return Vector2i.ONE if mode == &"story" else Vector2i.ZERO



## A tiebreak starts with one service, then alternates in pairs.
func server() -> int:
	var turn: int = service_game
	if is_tiebreak():
		turn += (points.x + points.y + 1) / 2
	if mode == &"training":
		return 0 if turn % 2 == 0 else 2
	return DOUBLES_ORDER[turn % DOUBLES_ORDER.size()]


func is_tiebreak() -> bool:
	return mode == &"tiebreak" or (mode == &"full" and games == Vector2i(6, 6))


func service_box() -> int:
	return 1 if (points.x + points.y) % 2 == 0 else -1


## Record one point, returning the scoring transitions for the caller's events.
func award(team: int) -> Array[StringName]:
	var calls: Array[StringName] = []
	if finished or mode == &"practice":
		return calls
	points[team] += 1
	var ahead: int = points[team] - points[1 - team]
	var breaker: bool = is_tiebreak()
	if breaker:
		if (points.x + points.y) % 6 == 0:
			ends = -ends
			calls.append(&"change_ends")
		if points[team] < 7 or ahead < 2:
			return calls
		if mode == &"tiebreak":
			winner = team
			finished = true
			calls.append(&"match")
			return calls
	elif points[team] < 4 or (mode != &"story" and ahead < 2):
		return calls

	points = opening()
	games[team] += 1
	service_game += 1
	calls.append(&"game")
	if (games.x + games.y) % 2 == 1:
		ends = -ends
		calls.append(&"change_ends")
	if mode == &"full":
		if breaker or (games[team] >= 6 and games[team] - games[1 - team] >= 2):
			sets_played.append(games)
			sets[team] += 1
			calls.append(&"set")
			if sets[team] == 2:
				winner = team
			else:
				# The first team to serve the breaker receives the next set's opening game.
				games = Vector2i.ZERO
	elif games[team] >= (2 if mode == &"story" else 3):
		winner = team
	if winner != -1:
		finished = true
		calls.append(&"match")
	return calls


## Keep score history independent between replay branches.
func copy() -> RefCounted:
	var result := new()
	result.mode = mode
	result.points = points
	result.games = games
	result.sets = sets
	result.sets_played.assign(sets_played)
	result.service_game = service_game
	result.ends = ends
	result.winner = winner
	result.finished = finished
	return result
