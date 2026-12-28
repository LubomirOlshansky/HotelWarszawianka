extends RefCounted
## The stadium's tracks as something to come back to (docs/plans/2026-12-26-drift-tracks.md), pure: each track of
## `game/data/drift_tracks.json` has three stars (its `goals`), each earned once, in any run that reached the finish.
## drift_event.gd asks here what a run earned and pays it, drift_picker.gd shows it.
## A goal is [kind, how many]: "reach" (points), "points" (the track's rival's), "swings" (the track's changes of sides
## swung through), "chain" (those in one unbroken go), "slide" (metres in one slide), "yanks" (bends taken with the
## handbrake). Easiest first: one most finished runs earn, the track's own trick, the rival.
## In the save (wallet.gd `keep`): the best run and the stars (a bit each) of a track, and "all of them, paid".

const DriftLine := preload("res://scripts/drift_line.gd")

const STAR_ZL := 50
const ALL_ZL := 600
const ALL_RESPECT := 100
const ALL_KEY := "bokiem_all"
const EACH := 3
## Which of the goals is the trick (it counts live on the screen) and which the rival's.
const TRICK := 1
const RIVAL := 2


static func run_key(track: String) -> String:
	return "bokiem_run_" + track


static func stars_key(track: String) -> String:
	return "bokiem_stars_" + track


## How much of a goal this run has: a number to hold against the goal's.
static func has(goal: Array, points: RefCounted) -> int:
	match str(goal[0]):
		"points", "reach": return roundi(points.total + points.pile)
		"swings": return points.crossed.size()
		"chain": return points.chain_best
		"slide": return int(points.longest)
		"yanks": return points.yanked.size()
	return 0


## The stars of a run, a bit for each goal reached; none without the finish.
static func earned(goals: Array, points: RefCounted) -> int:
	var out := 0
	if points.finished:
		for i in goals.size():
			if has(goals[i], points) >= int(goals[i][1]):
				out |= 1 << i
	return out


static func count(mask: int) -> int:
	var n := 0
	for i in EACH:
		n += (mask >> i) & 1
	return n


## A track's stars in the save.
static func kept(keep: Dictionary, track: String) -> int:
	return int(keep.get(stars_key(track), 0))


## Prefer a track with no stars, then the first with a star still to earn.
static func next_track(keep: Dictionary) -> String:
	var ids := DriftLine.ids()
	for few: int in [1, EACH]:
		for id: String in ids:
			if count(kept(keep, id)) < few:
				return id
	return ""


static func kept_in_all(keep: Dictionary) -> int:
	var n := 0
	for id in DriftLine.ids():
		n += count(kept(keep, id))
	return n


## Writes a run's stars into `keep`: [the new ones, zł, respect], paid once each.
static func take(keep: Dictionary, track: String, mask: int) -> Array:
	var fresh := mask & ~kept(keep, track)
	if fresh == 0:
		return [0, 0, 0]
	keep[stars_key(track)] = kept(keep, track) | fresh
	var zl := STAR_ZL * count(fresh)
	var respect := 0
	if not keep.has(ALL_KEY) and kept_in_all(keep) == EACH * DriftLine.ids().size():
		keep[ALL_KEY] = 1
		zl += ALL_ZL
		respect = ALL_RESPECT
	return [fresh, zl, respect]


static func line_of(mask: int) -> String:
	var out := ""
	for i in EACH:
		out += "★" if mask & (1 << i) else "☆"
	return out
