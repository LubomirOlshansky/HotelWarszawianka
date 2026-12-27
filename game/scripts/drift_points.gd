extends RefCounted
## The points of a free drift run at the stadium (docs/plans/2026-12-26-drift-rebuild.md), pure. The run is the
## painted line once, start to finish, and every metre of it pays ONE time, while the car is sideways: a metre pays
## by the angle, the speed and the multiplier. So circles on one spot, driving back and cutting over the grass pay
## nothing, with no rule the player has to learn. Nor does a slide on the grass.
##   - `pile` waits until the car is straight for BANK_S s, then goes to `total`. A swing to the other side in
##     between keeps it alive. A spin loses it; a wall costs half of it. A spin off the wall says both losses in one.
##   - `mult` grows with the metres slid (MULT_M each +0.1), a swing adds SWING, a wall takes WALL off it.
##   - The zones (the red and white boards, the cones) pay double while the tail or the nose is close to them.
##   - In the final (drift_tandem.gd) `boost` multiplies what a metre pays, and `bump` is a KONTAKT: a wall's price.
## What the stars count (drift_stars.gd) happens where the track asks for it: a swing at a change of sides (`crossed`,
## `chain` in one unbroken go), a hairpin the handbrake really turned the car in (`yanked`), which pays like a swing.
## What happened this frame is in `said`: "bank:N", "lost:N", "hit:N", "swing", "yank", "zona", "klip", "spin", "away".

const DriftLine := preload("res://scripts/drift_line.gd")

## A slide counts from FROM°; it pays in full from FULL° to DEEP°, then less, down to a spin at SPIN°.
const FROM := 12.0
const FULL := 42.0
const DEEP := 75.0
const SPIN := 110.0
## Points a metre at full angle and REF_V m/s; no points under SLOW m/s.
const PER_M := 10.0
const REF_V := 17.0
const SLOW := 5.0
const MULT_M := 7.0
const MULT_MAX := 5.0
const SWING := 0.3
const SWING_DEG := 18.0
const SWING_S := 1.6
const SWING_M := 5.0
## The handbrake counts for a bend from this far before it (m), once the tail has come YANK_DEG round since the pull and
## held HELD° or more for YANK_HOLD m of the bend.
const YANK_M := 14.0
const YANK_DEG := 15.0
const YANK_HOLD := 6.0
## A bend this tight (m) is a hairpin.
const HAIRPIN := 15.0
const HELD := 30.0
## A swing this near a change of sides (m) is that one's.
const FLIP_M := 22.0
## A spin this soon after a wall (s) is the same crash: one message with all it cost.
const CRASH_S := 1.0
const WALL := 1.0
const WALL_V := 1.5
const BANK_S := 1.3
## The car is on the track within this of the line (m); past AWAY_S s off it the run says so.
const REACH := 11.0
const AWAY_S := 2.0
## The search along the line round the last place (m), so the crossing never swaps the two roads.
const BACK := 5.0
const ON := 12.0
const RECENT := 40.0
const ZONE_NEAR := 2.0
const NOSE := 2.0
const TAIL := 2.1

## The final's BLISKO: what a metre pays times this.
var boost := 1.0
var s := 0.0
## The furthest metre reached: only new ones pay.
var far := 0.0
var off := 0.0
## How long it has been off the track (s).
var away := 0.0
var total := 0.0
var pile := 0.0
var mult := 1.0
var slid := 0.0
var swings := 0
var spins := 0
var hits := 0
var best_angle := 0.0
var longest := 0.0
var finished := false
var zones_hit: Array[int] = []
## The bends slid through with the handbrake (their segments).
var yanked: Array[int] = []
## The changes of sides swung through (indices of the line's `flips`), those since the last bank or spin, the most in one go.
var crossed: Array[int] = []
var chain := 0
var chain_best := 0
## How much of the time to link the next slide is left, 1..0 (0 with nothing waiting).
var fuse := 0.0
var said: Array[String] = []
var _side := 0
var _side_t := 99.0
var _straight := 0.0
var _lost := false
var _away_said := false
var _zone_m := {}
var _run := 0.0
var _new := 0.0
var _swing_at := -INF
var _pull := -1
var _pull_deg := 0.0
var _pull_m := 0.0
var _wall_t := INF
var _wall_cost := 0


## One frame: `body` is the car (drift_body.gd), `line` the track (drift_line.gd).
func tick(body: RefCounted, line: RefCounted, dt: float) -> void:
	said.clear()
	if finished:
		return
	var was := far
	_find(body.pos, line, dt)
	var metres := maxf(0.0, far - was)
	var deg := absf(rad_to_deg(body.angle()))
	var v: float = body.speed()
	var side := int(signf(body.angle()))
	_side_t += dt
	_wall_t += dt
	if body.hit > WALL_V:
		_touch()
	if deg > SPIN and v > 1.0 and not _lost and (_run > 0.0 or pile >= 1.0):  # out of a slide: a car in reverse is no spin
		_drop("spin")
	var sliding: bool = deg >= FROM and deg <= SPIN and v >= SLOW and not _lost and not body.grassy
	_yank(body, line, metres if sliding else 0.0)
	if sliding:
		_straight = 0.0
		if deg >= SWING_DEG and side != _side:
			if _side != 0 and _side_t < SWING_S and far > _swing_at + SWING_M:  # wagging on one spot is no swing
				_swing_at = far
				swings += 1
				mult = minf(MULT_MAX, mult + SWING)
				said.append("swing")
				_cross(line)
			_side = side
		if deg >= SWING_DEG:
			_side_t = 0.0
		best_angle = maxf(best_angle, deg)
		slid += metres
		_run += v * dt
		_new += metres
		longest = maxf(longest, _new)
		if metres > 0.0:
			var pay := metres * PER_M * angle_share(deg) * clampf(v / REF_V, 0.3, 1.4)
			pile += pay * _zones(body, line, metres) * mult * boost
			mult = minf(MULT_MAX, mult + metres / MULT_M * 0.1)
	else:
		_straight += dt
		if _straight > BANK_S:
			_run = 0.0
			_new = 0.0
			if deg < FROM:
				_lost = false
				_side = 0
			bank()
	fuse = clampf(1.0 - _straight / BANK_S, 0.0, 1.0) if pile >= 1.0 else 0.0
	if far >= line.length - 1.0:
		bank()
		finished = true


## What the angle pays, 0..1.
static func angle_share(deg: float) -> float:
	if deg <= DEEP:
		return lerpf(0.25, 1.0, clampf((deg - FROM) / (FULL - FROM), 0.0, 1.0)) if deg >= FROM else 0.0
	return clampf(1.0 - (deg - DEEP) / (SPIN - DEEP), 0.0, 1.0)


func bank() -> void:
	if pile >= 1.0:
		total += pile
		said.append("bank:%d" % roundi(pile))
	pile = 0.0
	mult = 1.0
	chain = 0


## A swing at one of the track's changes of sides, each counted once.
func _cross(line: RefCounted) -> void:
	for i: int in line.flips.size():
		if absf(s - float(line.flips[i])) < FLIP_M and not i in crossed:
			crossed.append(i)
			chain += 1
			chain_best = maxi(chain_best, chain)
			return


## The handbrake (pulled before the slide, or in it): the pull picks its bend, the bend counts once the tail came round and held.
func _yank(body: RefCounted, line: RefCounted, metres: float) -> void:
	if body.hand:
		for i: int in line.bends:
			var bend: Dictionary = line.segments[i]
			if float(bend["r"]) <= HAIRPIN and s > float(bend["s0"]) - YANK_M and s < float(bend["s1"]) and not i in yanked:
				var deg := rad_to_deg(body.angle()) * int(bend["sign"])
				if _pull != i:
					_pull = i
					_pull_m = 0.0
					_pull_deg = deg
				_pull_deg = minf(_pull_deg, deg)
				break
	if _pull < 0:
		return
	var at: Dictionary = line.segments[_pull]
	if s > float(at["s1"]):
		_pull = -1
		return
	var now := rad_to_deg(body.angle()) * int(at["sign"])
	if s >= float(at["s0"]) and now >= HELD and now >= _pull_deg + YANK_DEG:
		_pull_m += metres
	if _pull_m >= YANK_HOLD:
		yanked.append(_pull)
		_pull = -1
		mult = minf(MULT_MAX, mult + SWING)
		said.append("yank")


func _touch() -> void:
	hits += 1
	var cost := _half()
	_wall_cost = cost + (_wall_cost if _wall_t < CRASH_S else 0)
	_wall_t = 0.0
	said.append("hit:%d" % cost)


## The rival's car touched by the player's fault.
func bump() -> void:
	said.append("contact:%d" % _half())


## Half of what waits, gone.
func _half() -> int:
	var cost := roundi(pile * 0.5)
	pile -= cost
	mult = maxf(1.0, mult - WALL)
	return cost


## A run that starts `metres` along the line (the final's leader).
func start_at(metres: float) -> void:
	s = metres
	far = metres


func _drop(why: String) -> void:
	_lost = true
	spins += 1
	var cost := roundi(pile) + (_wall_cost if _wall_t < CRASH_S else 0)
	if cost >= 1:
		said.append("lost:%d" % -cost)
	else:
		said.append(why)
	pile = 0.0
	mult = 1.0
	chain = 0


## The car's place along the line, near where it was. Off the track for a while, it is found again anywhere on
## the part already driven, never further on.
func _find(p: Vector2, line: RefCounted, dt: float) -> void:
	var near := _nearest(p, line, s - BACK, s + ON)
	if near.y > REACH and away > 0.5:
		# Where the run got to first: a track's roads pass close by, and an old one would hold the car.
		var again := _nearest(p, line, far - RECENT, far + 1.0)
		if again.y > REACH:
			again = _nearest(p, line, 0.0, far + 1.0)
		if again.y < REACH:
			near = again
	if near.y > REACH:
		away += dt
		if away > AWAY_S and not _away_said:
			_away_said = true
			said.append("away")
		return
	away = 0.0
	_away_said = false
	s = near.x
	off = near.y
	far = maxf(far, s)


## Vector2(s, distance) of the nearest sample of the line between two places.
static func _nearest(p: Vector2, line: RefCounted, from: float, to: float) -> Vector2:
	var pts: PackedVector2Array = line.pos
	var best := INF
	var at := 0
	for i in range(clampi(int(from / DriftLine.STEP), 0, pts.size() - 1), clampi(int(to / DriftLine.STEP) + 1, 1, pts.size())):
		var d := pts[i].distance_squared_to(p)
		if d < best:
			best = d
			at = i
	return Vector2(minf(at * float(line.length) / (pts.size() - 1), line.length), sqrt(best))


## Double in a zone, the tail at the outer boards or the nose at the inner cones.
func _zones(body: RefCounted, line: RefCounted, metres: float) -> float:
	for i in line.zones.size():
		var z: Dictionary = line.zones[i]
		if s < float(z["s0"]) - 2.0 or s > float(z["s1"]) + 2.0:
			continue
		var tip: Vector2 = body.pos + body.ahead() * (NOSE if z["kind"] == "klip" else -TAIL)
		if DriftLine.board_distance(z, tip) > ZONE_NEAR:
			continue
		_zone_m[i] = float(_zone_m.get(i, 0.0)) + metres
		if float(_zone_m[i]) > 3.0 and not i in zones_hit:
			zones_hit.append(i)
			said.append(str(z["kind"]))
		return 2.0
	return 1.0
