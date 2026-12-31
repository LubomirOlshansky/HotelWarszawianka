extends RefCounted
## The circles in the street that start something (the races, the rally, the sightseeing bus, the doors of the pub and
## the office): one place for how a car gets into one (F, 2026-12-26: "when we drive into the circle it should go on at
## once, no braking for it"). One size, and what is drawn is what counts.
##
##   - The player chose it (START, SHOW ON MAP, the phone: main.gd's quest pin led here): driving in starts it, at any
##     speed, with no button and no card.
##   - The player only drives through: the offer card comes by itself, at any speed. Nothing starts without a yes, and
##     driving on puts the card down. It then keeps quiet for REST s, and until the car has been AWAY m off.
##   - Standing in a circle that keeps quiet (after a no, or in a game that begins there): the small button, so nobody
##     has to drive round the block.
##
## activity.gd `circle_tick` asks it four times a second and does what it says; jobs.gd (a chosen stand) and
## story_quests.gd (a friend's circle) ask `chosen` and `fresh`.

enum Enter { NO, BUTTON, ASK, GO }

## The circle's radius (m), as drawn: about a street's width.
const R := 8.0
## Slower than this (km/h) the car stands.
const STANDS := 6.0
## The card goes, and a chosen start that something held is given up, once the car is this far off (m).
const GONE := 50.0
## Driven through or turned down, a circle offers itself again after REST s and from AWAY m off.
const AWAY := 60.0
const REST := 300.0
## Between two looks a car drives less than this (m); further, it was put there.
const JUMP := 25.0
## Two places nearer than this (m) are the same one.
const SAME := 3.0

## Seconds, for the rests: a check gives its own.
var clock: Callable = func() -> float: return Time.get_ticks_msec() * 0.001

## The choice led to its start: the pin goes (main.gd).
var used: Callable = func() -> void: pass

var _aim := Vector2.INF
var _aim_group := ""
## place -> {"armed", "until", "last": where the car was, "in": a chosen start entered and not begun yet}
var _places := {}


## The player's pin stands at `at` now (Vector2.INF: none). The choice lives exactly as long as the pin: it stays on
## the map up to the start (quest_lines.gd STARTS), so whoever changes their mind can take it off.
func aim(at: Vector2, group := "") -> void:
	_aim = at
	_aim_group = group


## The player asked for the start at `at`.
func chosen(at: Vector2, group := "") -> bool:
	return _aim.is_finite() and _aim.distance_to(at) < SAME and (_aim_group == "" or group == "" or _aim_group == group)


## The car at `p` arrives at the start the player asked for, and that is not `at`: nobody else walks up now (a friend by the
## station took the car from the jars it came for, 2026-12-27). A friend's start can also share a circle's point.
func elsewhere(at: Vector2, p: Vector2, group := "") -> bool:
	return _aim.is_finite() and p.distance_to(_aim) <= GONE and not chosen(at, group)


## The start at `at` was not offered to a passing car lately.
func fresh(at: Vector2) -> bool:
	return not _places.has(at) or float(clock.call()) >= float(_places[at]["until"])


## It was offered or began: quiet for a while, and the choice is used up.
func rest(at: Vector2) -> void:
	var s := _place(at, Vector2.INF)
	s["armed"] = false
	s["in"] = false
	s["until"] = float(clock.call()) + REST
	if chosen(at):
		_aim = Vector2.INF
		used.call()


## The car at `p` (map x, z), `kmh` fast, by the circle at `at`. `free`: nothing else holds the player. `may_ask` off:
## only a chosen start and the button.
func enter(at: Vector2, p: Vector2, kmh: float, flying: bool, free: bool, may_ask := true) -> Enter:
	var s := _place(at, p)
	var from: Vector2 = s["last"]
	s["last"] = p
	if p.distance_to(at) > AWAY and fresh(at):
		s["armed"] = true
	if flying or p.distance_to(at) > GONE:
		s["in"] = false
		return Enter.NO
	# The way driven since the last look: at speed that is most of the circle.
	var way := p if not from.is_finite() or from.distance_to(p) > JUMP else Geometry2D.get_closest_point_to_segment(at, from, p)
	var inside := way.distance_to(at) <= R
	if chosen(at):
		s["in"] = bool(s["in"]) or inside
		if not bool(s["in"]) or not free:
			return Enter.NO
		rest(at)
		return Enter.GO
	s["in"] = false
	if not inside or not free:
		return Enter.NO
	if bool(s["armed"]) and may_ask:
		rest(at)
		return Enter.ASK
	return Enter.BUTTON if kmh < STANDS else Enter.NO


func _place(at: Vector2, p: Vector2) -> Dictionary:
	if not _places.has(at):
		_places[at] = {"armed": p.distance_to(at) > R, "until": -INF, "last": Vector2.INF, "in": false}
	return _places[at]
