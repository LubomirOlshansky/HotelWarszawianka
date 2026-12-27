extends RefCounted
## The numbers of one match, counted from the simulation's events: what the result screen shows and
## what the padel job keeps. Every pair of numbers is (your pair, the other pair).

const Stroke := preload("res://scripts/padel3d/stroke.gd")
const OVERHEADS: Array[StringName] = [&"smash", &"bandeja", &"vibora"]

var your_hits := 0
var smashes := 0
var longest := 0
var points := Vector2i.ZERO
var winners := Vector2i.ZERO
var faults := Vector2i.ZERO
var clean := Vector2i.ZERO
var volleys := Vector2i.ZERO
var lobs := Vector2i.ZERO
var overheads := Vector2i.ZERO
var glass := Vector2i.ZERO
## km/h
var fastest := Vector2i.ZERO
var reason := ""
## Practice: balls fed, and returns that came down in the court.
var fed := 0
var returned := 0

var _off_glass := false
var _dead := true
const KEPT: Array[String] = ["your_hits", "smashes", "longest"]
const PAIRS: Array[String] = ["points", "winners", "faults", "clean", "volleys", "lobs", "overheads", "glass", "fastest"]


## The numbers as plain values for the save, and back.
func saved() -> Dictionary:
	var out := {}
	for key in KEPT:
		out[key] = get(key)
	for key in PAIRS:
		var v: Vector2i = get(key)
		out[key] = [v.x, v.y]
	return out


func restore(from: Dictionary) -> void:
	for key in KEPT:
		set(key, int(from.get(key, get(key))))
	for key in PAIRS:
		if from.has(key):
			set(key, Vector2i(int(from[key][0]), int(from[key][1])))


func take(e: Dictionary, practice: bool, rally_hits: int) -> void:
	var who := int(e.get("player", -1))
	var team := 0 if who < 2 else 1
	match e["type"]:
		&"hit":
			var pending_return := _off_glass and not _dead
			_off_glass = false
			_dead = false
			if practice and who != 0:
				fed += 1
				return
			var stroke: StringName = e["stroke"]
			if who == 0:
				your_hits += 1
				smashes += int(stroke == &"smash")
			longest = maxi(longest, rally_hits)
			fastest[team] = maxi(fastest[team], roundi((e["velocity"] as Vector3).length() * 3.6))
			if stroke != &"serve":
				clean[team] += int(Stroke.is_clean(float(e.get("timing", 1.0))))
			volleys[team] += int(stroke == &"volley")
			lobs[team] += int(stroke == &"lob")
			overheads[team] += int(stroke in OVERHEADS)
			glass[team] += int(pending_return and stroke != &"serve" and stroke != &"feed")
		&"glass":
			# A dead ball rolling into the glass after the point is nobody's return.
			_off_glass = not _dead
		&"fault":
			faults[team] += 1
			_off_glass = false
			_dead = true
		&"call":
			if e.get("reason") == &"let" or e.get("reason") == &"boar":
				_off_glass = false
				_dead = true
		&"point":
			_off_glass = false
			_dead = true
			reason = str(e["reason"])
			if practice:
				returned += int(e["reason"] == &"In")
				return
			var won := int(e["team"])
			points[won] += 1
			if won == team:
				winners[won] += 1


func analysis() -> Array:
	return [["points", points.x, points.y], ["clean", clean.x, clean.y], ["volleys", volleys.x, volleys.y],
		["lobs", lobs.x, lobs.y], ["overheads", overheads.x, overheads.y], ["glass", glass.x, glass.y],
		["speed", fastest.x, "%d km/h" % fastest.y]]


## What trend_job.gd keeps (the same keys as the pixel game's).
func kept(left: bool) -> Dictionary:
	return {"your_hits": your_hits, "longest": longest, "smashes": smashes, "quit": left}
