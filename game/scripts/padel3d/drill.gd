extends RefCounted
## The target challenge: twelve balls from the machine, each with a ring on the far side to land in.
## A ball in play is worth 1, in the ring 2, with the shot the ring asks for 3, struck cleanly 4.
## match3d.gd hands it the simulation's events and draws what it says.

const BALLS := 12
const MOST := BALLS * 4
## The ring's radius at Club, Tour and Elite.
const RADIUS: Array[float] = [1.96, 1.66, 1.35]
## Where (x, z with the player's end at +z), the word key of its name, the shot it asks for or &"".
const RINGS: Array[Array] = [
	[Vector2(0.0, -7.0), "deep_centre", &""], [Vector2(-3.4, -7.2), "deep_left", &""],
	[Vector2(3.4, -7.2), "deep_right", &""], [Vector2(0.0, -2.95), "short_centre", &""],
	[Vector2(3.4, -3.3), "short_right", &""], [Vector2(-3.4, -3.3), "short_left", &""],
	[Vector2(0.0, -8.1), "deep_lob", &"lob"], [Vector2(-3.4, -7.2), "slice_left", &"slice"],
	[Vector2(3.4, -7.2), "slice_right", &"slice"], [Vector2(-3.4, -8.1), "lob_left", &"lob"],
	[Vector2(0.0, -2.55), "drop_shot", &"drop"], [Vector2(3.4, -8.1), "lob_right", &"lob"]]

var level := 0
var total := 0
## Balls finished, 0 to BALLS.
var count := 0
## Points for the last ball and the word key that explains them.
var last := 0
var why := ""

var _shot: StringName = &""
var _clean := false


func ring() -> Array:
	return RINGS[mini(count, BALLS - 1)]


func radius() -> float:
	return RADIUS[clampi(level, 0, 2)]


func struck(kind: StringName, clean: bool) -> void:
	_shot = kind
	_clean = clean


## The ball is over: `good` when the return came down in the court, at `at`.
func land(good: bool, at: Vector3) -> void:
	var goal := ring()
	last = 0
	why = "target_miss"
	if good:
		last = 1
		why = "target_outside"
		if Vector2(at.x, at.z).distance_to(goal[0]) <= radius():
			last = 2
			why = "target_other_shot"
			if goal[2] == &"" or goal[2] == _shot:
				last = 4 if _clean else 3
				why = "target_clean" if _clean else "target_hit"
	total += last
	count += 1
	_shot = &""
	_clean = false
