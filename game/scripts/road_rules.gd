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

const Pacer := preload("res://scripts/pacer.gd")
static var LOOKAHEAD: Vector2 = Pacer.span("street_moments", "lookahead")
static var MAJOR_GAP: Vector2 = Pacer.span("street_moments", "major_gap")
static var SITE_GAP: float = Pacer.num("street_moments", "site_gap")
static var SITE_METRES: float = Pacer.num("street_moments", "site_metres")
const PACING_SPEED := 2.0
const VISIBLE_SECONDS := 0.6

## Owner-local state. Report only the first readable action of each occurrence. The owner calls
## observe with its own view and level test, whether or not a diagnostic report is enabled.
class Recency:
	var last_visible_moment := -INF
	var last_major_moment := -INF
	var last_site := Vector2.INF
	var _visible_for := 0.0
	var _credited := false

	func reset_action() -> void:
		_visible_for = 0.0
		_credited = false

	func needs_observation() -> bool:
		return not _credited


	func observe(visible: bool, dt: float, now: float, site: Vector2, major: bool) -> void:
		if _credited:
			return
		_visible_for = _visible_for + dt if visible else 0.0
		if _visible_for + 0.000001 < VISIBLE_SECONDS:
			return
		_credited = true
		last_visible_moment = now
		last_site = site
		if major:
			last_major_moment = now


	func status(active: bool, prepared: Dictionary) -> Dictionary:
		var out := {"last_visible_moment": last_visible_moment, "last_major_moment": last_major_moment,
				"last_site": last_site, "consequential_active": active, "prepared_near": prepared}
		out.make_read_only()
		return out


## One slot across the participating owners. A peer's prepared site wins by game time and then
## by a stable site key containing its owner. Preparations get one owner tick to publish intent.
static func may_activate(prepared: Dictionary, other: Dictionary, now: float, major_gap: float,
		major: bool) -> bool:
	if bool(other.get("consequential_active", false)):
		return false
	if not _recency_allows(prepared, now, major_gap, major, other.get("last_major_moment", -INF),
			other.get("last_visible_moment", -INF), other.get("last_site", Vector2.INF)):
		return false
	var peer: Dictionary = other.get("prepared_near", {})
	if peer.is_empty():
		return true
	if is_equal_approx(float(prepared["time"]), float(peer["time"])):
		return String(prepared["site"]) < String(peer["site"])
	return float(prepared["time"]) < float(peer["time"])


static func own_recency_allows(recent: Recency, prepared: Dictionary, now: float,
		major_gap: float, major: bool) -> bool:
	return _recency_allows(prepared, now, major_gap, major, recent.last_major_moment,
			recent.last_visible_moment, recent.last_site)


static func _recency_allows(prepared: Dictionary, now: float, major_gap: float, major: bool,
		last_major: float, last_visible: float, last_site: Vector2) -> bool:
	if major and now - last_major < major_gap:
		return false
	return now - last_visible >= SITE_GAP or (prepared["point"] as Vector2).distance_to(last_site) >= SITE_METRES


static func prepare_site(owner: String, edge: int, point: Vector2, time: float) -> Dictionary:
	var prepared := {"site": "%s/%d" % [owner, edge], "point": point, "time": time}
	prepared.make_read_only()
	return prepared
