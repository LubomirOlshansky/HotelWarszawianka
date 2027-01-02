extends RefCounted
## Road life's rules (road_life.gd; F 2026-11-23, docs/design/road-life.md): what the ambulance on
## a call does to respect, and when a driver behind honks at a green. Pure and static, so
## game/tools/check_road_life.gd tests every case without a scene.
##
## F chose (2026-11-23, the plan's card "−10, але чесно"): hitting the ambulance costs HIT_LOSS
## respect, but only when the player is at fault (`at_fault`: their own car went into it, not the
## ambulance into a car standing or driving ahead), never below the respect of the ladder rung the
## player has already reached (`respect_floor`: an open race stays open), and never a police chase
## (police.gd leaves the "ambulance" role's bumps alone). Driving on in its way for BLOCK_TIME s
## while the road has room to pull aside costs BLOCK_LOSS; letting it through (it passes) gives
## THANKS_GAIN, once per ambulance.

const Ladder := preload("res://scripts/ladder.gd")

const HIT_LOSS := 10
const BLOCK_LOSS := 3
const THANKS_GAIN := 3
## A bump counts from this much speed lost (m/s; police.gd BUMP, car.gd's own floor).
const BUMP := 2.0
## The player's car is "in the ambulance's way": ahead of it by 0..WAY_AHEAD m, within WAY_SIDE m
## of its line (its lane), going its way (headings within WAY_COS).
const WAY_AHEAD := 40.0
const WAY_SIDE := 1.7
const WAY_COS := 0.6
## Blocking: in its way this long (s), moving at least BLOCK_MOVING m/s (a car standing at a red or
## in a queue has nowhere to go), on a road with 2+ lanes its way (room to pull aside).
const BLOCK_TIME := 4.0
const BLOCK_MOVING := 4.2
## Passed: the ambulance's front is this far past the player's car (m).
const PASSED := 3.0
## The honk at a green: the player's car stands (under STILL m/s) within GREEN_NEAR m of the stop
## line, the light has been green GREEN_WAIT s, a car stands behind within BEHIND_NEAR m.
const STILL := 0.5
const GREEN_NEAR := 14.0
const GREEN_WAIT := 2.5
const BEHIND_NEAR := 12.0


## The lowest respect a loss may leave: the threshold of the highest ladder rung (the final
## included) that `respect` reaches now, 0 below the first.
static func respect_floor(respect: int) -> int:
	var low := 0
	for i in Ladder.RUNGS.size():
		var t := Ladder.threshold(i)
		if t <= respect:
			low = maxi(low, t)
	if Ladder.FINAL_RESPECT <= respect:
		low = maxi(low, Ladder.FINAL_RESPECT)
	return low


## What a loss of `loss` takes from `respect` (never below the floor, never negative).
static func loss_from(respect: int, loss: int) -> int:
	return clampi(respect - respect_floor(respect), 0, maxi(loss, 0))


## Where the player's car is from the ambulance (at `amb`, heading `amb_fwd`, a unit vector on the
## ground): [metres ahead along its heading, metres to the side of its line].
static func relative(amb: Vector2, amb_fwd: Vector2, player: Vector2) -> Vector2:
	var rel := player - amb
	return Vector2(rel.dot(amb_fwd), absf(rel.cross(amb_fwd)))


## The player's car (its heading `player_fwd`) is in the ambulance's way.
static func in_way(rel: Vector2, amb_fwd: Vector2, player_fwd: Vector2) -> bool:
	return rel.x > 0.0 and rel.x < WAY_AHEAD and rel.y < WAY_SIDE and amb_fwd.dot(player_fwd) > WAY_COS


## A bump into the ambulance is the player's fault when their own approach was at least BUMP m/s while
## moving (`player_v`, m/s along their heading), and it was not the ambulance coming up behind
## them faster than they went (`rel`: the player's car from the ambulance, `relative`; `amb_v` its
## speed).
static func at_fault(own: float, player_v: float, rel: Vector2, amb_v: float) -> bool:
	if own < BUMP or absf(player_v) < 1.0:
		return false
	if rel.x > 0.0 and rel.y < WAY_SIDE and amb_v > player_v:
		return false  # it ran into the back of the player's car
	return true


## The player gave way as it passed: they moved out of the lane they were in when it came up
## behind (`lane_then`, `lane_now`: the lane graph's lane index; -1 off the road), or let it by
## slowly (under GAVE_WAY_V m/s). An ambulance that only went round a car driving on gets no thanks.
const GAVE_WAY_V := 4.0


static func gave_way(lane_then: int, lane_now: int, player_v: float) -> bool:
	return lane_now != lane_then or absf(player_v) < GAVE_WAY_V


## Count only continuous time spent moving in its way with a lane to give way into.
static func blocking_time(seconds: float, dt: float, in_its_way: bool, player_v: float, lanes_its_way: int) -> float:
	return seconds + dt if in_its_way and player_v >= BLOCK_MOVING and lanes_its_way >= 2 else 0.0


## A driver behind honks: the player's car has stood `still_t` s and the light ahead has been green
## `green_t` s, within GREEN_NEAR m of the line, with a car standing behind within BEHIND_NEAR m.
static func honk_at_green(green_t: float, to_line: float, behind: float) -> bool:
	return green_t >= GREEN_WAIT and to_line >= 0.0 and to_line <= GREEN_NEAR and behind <= BEHIND_NEAR


# --- Kontrola trzeźwości (crash_scenes.gd "sober", 2026-11-26) --------------------------------

## The breath test: 0,00 gives SOBER_GAIN respect; after THE TAPCZAN a fine (crash_scenes.gd
## SOBER_FINE) and SOBER_DRUNK_LOSS; waved in and driving on past the officer costs SOBER_PASS_LOSS
## (no chase, F 2026-11-23). Every loss is floored like the ambulance's (`respect_floor`).
const SOBER_GAIN := 2
const SOBER_PASS_LOSS := 3
const SOBER_DRUNK_LOSS := 5
## The player is near the waving officer: from SOBER_BACK m behind them to SOBER_FRONT m past,
## within SOBER_SIDE m to the side (the check's lane and the next one); stopped there: under
## SOBER_STOP_V m/s, at most SOBER_STOP_NEAR m behind the officer.
const SOBER_BACK := 26.0
const SOBER_FRONT := 3.0
const SOBER_SIDE := 5.0
const SOBER_STOP_V := 1.5
const SOBER_STOP_NEAR := 14.0
## Tipsy (tipsy.gd `amount`, 0..1) under SOBER_TRACE blows 0,00; above, SOBER_PER_AMOUNT per mille
## for each whole amount, never under SOBER_MIN_PROMIL.
const SOBER_TRACE := 0.03
const SOBER_PER_AMOUNT := 1.4
const SOBER_MIN_PROMIL := 0.1


## The player's car (`along` m past the officer along the road, `side` m to the side) is where the
## officer waves it in.
static func sober_near(along: float, side: float) -> bool:
	return along >= -SOBER_BACK and along <= SOBER_FRONT and side <= SOBER_SIDE


## Waved in, the car went on past the officer (out of the near zone by its front, still by the
## road): it did not stop.
static func sober_passed(along: float, side: float) -> bool:
	return along > SOBER_FRONT and along < SOBER_FRONT + 25.0 and side <= SOBER_SIDE + 2.0


## The car stopped for the test (`v` m/s).
static func sober_stopped(along: float, v: float) -> bool:
	return along >= -SOBER_STOP_NEAR and along <= SOBER_FRONT and v < SOBER_STOP_V


## What the breathalyser reads (per mille, two decimals; 0 sober).
static func promil(amount: float) -> float:
	if amount < SOBER_TRACE:
		return 0.0
	return maxf(snappedf(amount * SOBER_PER_AMOUNT, 0.01), SOBER_MIN_PROMIL)


# --- Street moments --------------------------------------------------------------------------
#
# The beat (docs/design/eventful-drives.md, pack 1 step 1; ADR-0021: no director). Four owners stage
# moments: crash_scenes.gd, road_life.gd, packs.gd and city_life.gd. Each keeps its own timers and one
# Recency, and asks the others' `moment_status` right before it stages something:
#   - big ones (the scenes with police, the ambulance, the wedding) share one slot and MAJOR_GAP;
#   - small ones (a van, a bump, a club, a scooter's wipeout) have SMALL_GAP of their own, so a big one
#     that is still on no longer silences the street. APART keeps the two sizes from landing together;
#   - a kind the player saw rests KIND_GAP. A missed one may come back.
# Gaps count moving seconds (a red light is no quiet road), the memories count game seconds. Statuses
# carry ages, so owners set up at different moments of the load need no shared clock.

const Pacer := preload("res://scripts/pacer.gd")
static var LOOKAHEAD: Vector2 = Pacer.span("street_moments", "lookahead")
static var APART: float = Pacer.num("street_moments", "apart")
static var SITE_METRES: float = Pacer.num("street_moments", "site_metres")
const PACING_SPEED := 2.0
const VISIBLE_SECONDS := 0.6
## A small moment staged but not seen yet holds the others back this long (s), then they may go.
const WAITING_SECONDS := 20.0


## One owner's memory. Only the first readable action of each occurrence counts. The owner calls
## `observe` with its own view and level test, whether or not a diagnostic report is enabled.
class Recency:
	# Here because an inner class cannot read the script's own static variables.
	static var MAJOR_GAP: Vector2 = Pacer.span("street_moments", "major_gap")
	static var SMALL_GAP: Vector2 = Pacer.span("street_moments", "small_gap")
	static var KIND_GAP: float = Pacer.num("street_moments", "kind_gap")
	static var SITE_GAP: float = Pacer.num("street_moments", "site_gap")

	var clock := 0.0
	var moving := 0.0
	var small_gap: float = SMALL_GAP.x
	var major_gap: float = MAJOR_GAP.x
	## Kind -> the clock when the player last saw one.
	var seen := {}
	var _small_at := -INF
	var _major_at := -INF
	## The last seen place of each size (major: true): [place, clock].
	var _sites := {}
	var _visible_for := 0.0
	var _credited := false
	var _staged_at := -INF

	func advance(dt: float, is_moving: bool) -> void:
		clock += dt
		if is_moving:
			moving += dt

	## This owner's gaps inside the configured spans, `f` 0..1.
	func vary(f: float) -> void:
		small_gap = lerpf(SMALL_GAP.x, SMALL_GAP.y, f)
		major_gap = lerpf(MAJOR_GAP.x, MAJOR_GAP.y, f)

	## A new occurrence is staged.
	func reset_action() -> void:
		_visible_for = 0.0
		_credited = false
		_staged_at = clock

	func needs_observation() -> bool:
		return not _credited

	func observe(visible: bool, dt: float, kind: StringName, site: Vector2, major: bool) -> void:
		if _credited:
			return
		_visible_for = _visible_for + dt if visible else 0.0
		if _visible_for + 0.000001 < VISIBLE_SECONDS:
			return
		_credited = true
		credit(kind, site, major)

	## Record a sighting confirmed by its producer, independent of any observation in progress.
	func credit(kind: StringName, site: Vector2, major: bool) -> void:
		seen[kind] = clock
		_sites[major] = [site, clock]
		if major:
			_major_at = moving
		else:
			_small_at = moving

	## The player has not seen this kind for KIND_GAP s.
	func rested(kind: StringName) -> bool:
		return clock - float(seen.get(kind, -INF)) >= KIND_GAP

	## What the other owners read. `major_active`: a big one is on. `small_staged`: a small one is on
	## the street; it holds the others back only until it is seen (then the gap does) or WAITING_SECONDS. `waiting`: one with its own record says so itself.
	## `owed`: a mission asked for a small one that has no place yet; only what merely fills a quiet street steps back for it.
	func status(major_active: bool, small_staged := false, prepared := {}, waiting := false, owed := false) -> Dictionary:
		var out := {"major_active": major_active, "prepared_near": prepared,
				"small_waiting": waiting or (small_staged and not _credited and clock - _staged_at < WAITING_SECONDS),
				"small_owed": owed, "small_age": moving - _small_at, "major_age": moving - _major_at,
				"small_site": _site(false), "major_site": _site(true)}
		out.make_read_only()
		return out

	## The last seen place of a size while it still counts, else INF.
	func _site(major: bool) -> Vector2:
		var row: Array = _sites.get(major, [Vector2.INF, -INF])
		return row[0] if clock - float(row[1]) < SITE_GAP else Vector2.INF


## Every owner asks every other one, and all share one `quiet` test. Null owners (a system switched
## off) are left out.
static func introduce(owners: Array, quiet: Callable) -> void:
	for owner: Variant in owners:
		if owner == null:
			continue
		var peers: Array[Callable] = []
		for other: Variant in owners:
			if other != null and other != owner:
				peers.append(Callable(other, "moment_status"))
		owner.peers = peers
		owner.hushed = quiet


static func ask(peers: Array[Callable]) -> Array:
	return peers.map(func(peer: Callable) -> Dictionary: return peer.call())


## Room in the beat for a moment of this size now. `mine` is the asker's own status, `others` the
## peers'. A peer's preparation of the same size goes first.
static func room_for(major: bool, mine: Recency, others: Array) -> bool:
	for other: Dictionary in others:
		var prepared: Dictionary = other["prepared_near"]
		if not prepared.is_empty() and bool(prepared["major"]) == major:
			return false
	return _spaced(major, mine, others)


static func _spaced(major: bool, mine: Recency, others: Array) -> bool:
	for other: Dictionary in others:
		if bool(other["major_active" if major else "small_waiting"]):
			return false
	for row: Dictionary in [mine.status(false)] + others:
		if float(row["major_age"]) < (mine.major_gap if major else APART) \
				or float(row["small_age"]) < (APART if major else mine.small_gap):
			return false
	return true


## `at` is away from the last place where one of this size was seen, for SITE_GAP s.
static func site_free(at: Vector2, major: bool, mine: Recency, others: Array) -> bool:
	for row: Dictionary in [mine.status(false)] + others:
		if at.distance_to(row["major_site" if major else "small_site"]) < SITE_METRES:
			return false
	return true


## One owner may turn its preparation into a moment. Two peers' preparations of the same size never
## both do: the earlier wins by game time, then by a stable site key containing its owner.
## Preparations get one owner tick to publish intent.
static func may_activate(prepared: Dictionary, mine: Recency, others: Array) -> bool:
	var major: bool = prepared["major"]
	if not _spaced(major, mine, others) or not site_free(prepared["point"], major, mine, others):
		return false
	for other: Dictionary in others:
		var peer: Dictionary = other["prepared_near"]
		if peer.is_empty() or bool(peer["major"]) != major:
			continue
		if is_equal_approx(float(prepared["time"]), float(peer["time"])):
			if String(prepared["site"]) > String(peer["site"]):
				return false
		elif float(prepared["time"]) > float(peer["time"]):
			return false
	return true


static func prepare_site(owner: String, edge: int, point: Vector2, time: float, major := true) -> Dictionary:
	var prepared := {"site": "%s/%d" % [owner, edge], "point": point, "time": time, "major": major}
	prepared.make_read_only()
	return prepared
