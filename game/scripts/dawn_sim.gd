extends RefCounted
## Do świtu ("Till Dawn"), the game inside Smoła (docs/design/smola-dawn.md): the pure rules. The hunter
## stands in the middle of the floor; vampires come at him from the left and the right, and a tap on a
## side strikes the nearest one there. When the kick drops out of the track the taps turn the crank of
## the iron sun instead, and on the drop whoever is in the room burns. Three times, the last one is dawn.
##
## A deterministic 60 Hz sim, seeded, no nodes and no engine time; dawn_match.gd draws it, plays the one
## track and feeds the taps in. The clock is the track's: beats at 155 BPM from its first kick, so the
## fights, the cranks and the drops sit on what is heard (`ROUNDS`). Every vampire is sent off so that he
## walks into the blade's reach on his half beat: tapping what comes is tapping in time, and nothing is
## ever judged for being off it. What is judged is looking: swinging at nobody again and again ends in a
## long stumble, and a blow in the last moment before a bite is worth more.
##
## Units: canvas px from the hunter (`d`, always positive) and a side (-1 left, 1 right).
##
## Input: `tap(side)`. Output: `events` (Array of {"name": ...}), which the view drains. Tuning:
## data/dawn.json, every key a var here. Cost: at most about 30 small objects while a night is on.

const DT := 1.0 / 60.0
const BPM := 155.0
const TICK_BEATS := BPM / 60.0 / 60.0
## The three rounds in beats: [the first vampire's arrival, the last one's end, the crank, the drop]. The
## track's kick is out in beats 88-96, 188-192 and 250-256.
const ROUNDS := [[12, 84, 88, 96], [104, 180, 184, 192], [200, 244, 248, 256]]
const SUN_BEATS := 8.0
const START := 262.0
const TUNING := "res://data/dawn.json"

# --- the phases ---
const FIGHT := 0
const CRANK := 1
const SUN := 2
const DONE := 3

# --- vampires ---
const WALKER := 0
const LEAPER := 1
const BAT := 2
const BIG := 3
const RUN := 0
const WIND := 1
const LEAP := 2
## In the crowd that gathers while the sun is cranked: he waits, and burns on the drop.
const WAIT := 3
const HELD_S := 0.1
## The last two never look: one thumb after the other six times a second, both at once five times.
const BOTS := ["perfect", "mid", "poor", "none", "mash", "both"]

class Vamp:
	var id := 0
	var kind := WALKER
	var side := 1
	var d := START
	var speed := 100.0
	var hp := 1
	var state := RUN
	var t := 0.0
	var stun := 0.0
	var look := 0
	## Where he stops in the waiting crowd, and how deep in it that is (who burns first).
	var stop := 0.0
	var depth := 0

static var _table: Dictionary = {}

# --- tuning (data/dawn.json) ---
var cloves := 3
var reach := 68.0
var bite_at := 23.0
var wind_s := 0.3
var wind_big_s := 0.55
var whiff_s := 0.2
var whiff_combo := 5
var safe_s := 1.1
var knock := 62.0
var speeds: Array = [104.0, 128.0, 150.0]
var bat_speed := 1.45
var big_speed := 0.72
var big_hp := 4
var queue := 15.0
var leap_s := 0.38
var grace_beats := 28.0
var crowd: Array = [12, 16, 20]
var pulls: Array = [14, 17, 20]
var point := 10
var sun_point := 20
var full_sun := 300
## A blow while he winds up to bite: the extra points.
var close := 20
## Turns past a full crank that light one of the meter's four bonus lamps, and a lamp's worth on the drop.
var over_turns := 2
var over_point := 25
## This many swings at nobody, each within `miss_s` of the last, end in a stumble of `stumble_s`.
var misses := 3
var miss_s := 0.75
var stumble_s := 0.4
var mult_every := 10
var mult_max := 8
var tiers: Array = [2000, 5500, 9500]
var tips: Array = [0, 30, 60, 120]
var respect: Array = [5, 15, 30, 50]
var waves: Array = []

# --- state ---
var rng := RandomNumberGenerator.new()
var beat := 0.0
var phase := FIGHT
var round_i := 0
var over := false
var bitten_out := false
var garlic := 3
var safe := 0.0
var lock := 0.0
var vamps: Array[Vamp] = []
## The crank: turns this time, and the share of the sun they opened (0..1, what the drop uses).
var pulled := 0
var power := 0.0
var score := 0
var combo := 0
var best_combo := 0
var slain := 0
var bites := 0
var suns := 0
var closes := 0
## The save's first night: the last clove cannot be lost before the first sun has been seen.
var gentle := false
var events: Array[Dictionary] = []

## Who is still to come this round: {"beat": sent off, "kind", "side"}, soonest first.
var _plan: Array[Dictionary] = []
var _next_id := 0
var _look := 0
## Taps that came in the last moment of a whiff's lock (HELD_S), by side, are played when it ends.
var _held: Array[int] = []
## The tick now and the one of the last swing at nobody: two thumbs in one tick are one moment, so the
## empty side does not take the other side's blow away.
var _tick := 0
var _whiff_tick := -1
var _missed := 0
var _combo_was := 0
var _miss_t := 0.0
var _bot := ""
var _bot_rng := RandomNumberGenerator.new()
var _bot_t := 0.0
var _bot_side := 1


func _init(seed_value: int, tune: Dictionary = {}) -> void:
	for k: String in table():
		if k != "about":
			set(k, table()[k])
	for k: String in tune:
		set(k, tune[k])
	rng.seed = seed_value
	garlic = cloves
	_plan_round(0)


static func table() -> Dictionary:
	if _table.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(TUNING))
		if d is Dictionary:
			_table = d
	return _table


## The share of the crank done, 0..1.
func cranked() -> float:
	return clampf(float(pulled) / float(pulls[round_i]), 0.0, 1.0)


## The bonus lamps lit past a full crank, 0..4.
func lamps() -> int:
	return clampi((pulled - int(pulls[round_i])) / int(over_turns), 0, 4)


## A tap now would count (or be held for the moment it does): the golden marks show only then.
func ready() -> bool:
	return phase == FIGHT and lock <= HELD_S


## The game was interrupted: nothing tapped before it is played after it.
func let_go() -> void:
	_held.clear()


## Whom a tap on `side` would strike now (null nobody): the taps, the marks under the vampires and the
## first night's arrows all ask here, so what lights up is always true.
func target(side: int) -> Vamp:
	var hit: Vamp = null
	for v in vamps:
		if v.side == side and v.state != LEAP and v.state != WAIT and v.d <= reach and (hit == null or v.d < hit.d):
			hit = v
	return hit


func mult() -> int:
	return mini(int(mult_max), 1 + combo / int(mult_every))


# --- who comes when -----------------------------------------------------------------------------

## Round r's vampires from data/dawn.json's bars: each reaches the middle of the blade's reach on his
## half beat, so he is sent off as long before it as his walk takes.
func _plan_round(r: int) -> void:
	_plan.clear()
	var bars: Array = waves[r]
	var n := (int(ROUNDS[r][1]) - int(ROUNDS[r][0])) / 4
	for b in n:
		var bar := str(bars[b if b < bars.size() else bars.size() - 2 + (b - bars.size()) % 2])
		var a := 1 if (rng.randf() < 0.5 if b > 1 or r > 0 else true) else -1
		for i in bar.length():
			var ch := bar[i]
			if ch == ".":
				continue
			var kind: int = {"j": LEAPER, "f": BAT, "g": BIG}.get(ch, WALKER)
			var side := -a if ch == "b" else a
			var v := _speed(kind, r)
			var at := float(ROUNDS[r][0]) + b * 4.0 + i * 0.5
			_plan.append({"beat": at - (START - (reach + bite_at) * 0.5) / v * BPM / 60.0, "kind": kind, "side": side, "speed": v})
	_plan.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return float(p["beat"]) < float(q["beat"]))


func _speed(kind: int, r: int) -> float:
	return float(speeds[r]) * (bat_speed if kind == BAT else (big_speed if kind == BIG else 1.0))


func _send(kind: int, side: int, speed: float) -> Vamp:
	var v := Vamp.new()
	_next_id += 1
	v.id = _next_id
	v.kind = kind
	v.side = side
	v.speed = speed
	v.hp = 2 if kind == LEAPER else (int(big_hp) if kind == BIG else 1)
	_look = (_look + rng.randi_range(1, 2)) % 3  # never two of a kind in a row
	v.look = _look
	vamps.append(v)
	return v


# --- the tick -----------------------------------------------------------------------------------

func tick() -> void:
	if over:
		return
	var was := beat
	beat += TICK_BEATS
	if int(beat) != int(was):
		events.append({"name": "beat", "n": int(beat)})
	_tick += 1
	safe = maxf(0.0, safe - DT)
	_miss_t += DT
	if lock > 0.0:
		lock -= DT
		if lock <= 0.0 and not _held.is_empty():
			var hands := _held.duplicate()
			_held.clear()
			for s: int in hands:
				tap(s)
	var r: Array = ROUNDS[round_i]
	# The next wave sets off while the last one still burns, so that it arrives on its beats.
	while phase != CRANK and not _plan.is_empty() and float(_plan[0]["beat"]) <= beat:
		var p: Dictionary = _plan.pop_front()
		_send(int(p["kind"]), int(p["side"]), float(p["speed"]))
	match phase:
		FIGHT:
			if beat >= float(r[2]):
				_start_crank()
		CRANK:
			if beat >= float(r[3]):
				_drop()
		SUN:
			if beat >= float(r[3]) + SUN_BEATS:
				_after_sun()
	if not over:
		_walk()


func _walk() -> void:
	var bitten := false
	# Nearest first: each one behind keeps his distance to the one before him on his side.
	vamps.sort_custom(func(a: Vamp, b: Vamp) -> bool: return a.d < b.d or (a.d == b.d and a.id < b.id))
	var front := {-1: -99.0, 1: -99.0}
	for v in vamps:
		v.t += DT
		if v.state == WAIT:
			v.d = move_toward(v.d, v.stop, v.speed * DT)
			continue
		if v.state == LEAP:
			if v.t >= leap_s:
				v.state = RUN
				v.t = 0.0
			continue
		if v.stun > 0.0:
			v.stun -= DT
		else:
			var stop := bite_at - 4.0
			if v.kind != BAT:
				stop = maxf(stop, float(front[v.side]) + queue)
			v.d = maxf(minf(v.d, stop), v.d - v.speed * DT) if v.d > stop else v.d
			if v.d <= bite_at and safe <= 0.0 and phase == FIGHT:
				if v.state != WIND:
					v.state = WIND
					v.t = 0.0
				elif v.t >= (wind_big_s if v.kind == BIG else wind_s):
					bitten = true
			elif v.state == WIND:
				v.state = RUN
		if v.kind != BAT:
			front[v.side] = v.d
	if bitten:
		_bite()


func _bite() -> void:
	bites += 1
	combo = 0
	safe = safe_s
	# The first bars teach: a bite there costs the streak and not a clove.
	var free := beat < grace_beats or (gentle and round_i == 0 and garlic <= 1)
	if not free:
		garlic -= 1
	# Back a step, one behind the other on each side, so that they stay apart.
	var rank := {-1: 0, 1: 0}
	for v in vamps:
		if v.d < 110.0 and v.state != LEAP:
			v.d = maxf(v.d, bite_at + knock + queue * float(rank[v.side]))
			rank[v.side] = int(rank[v.side]) + 1
			v.stun = 0.45
			v.state = RUN
	events.append({"name": "bite", "left": garlic, "free": free})
	if garlic <= 0:
		bitten_out = true
		_end()


# --- the taps -----------------------------------------------------------------------------------

## A tap on the left (-1) or right (1) half of the screen.
func tap(side: int) -> void:
	if over:
		return
	if phase == CRANK:
		var had := lamps()
		pulled += 1
		events.append({"name": "pull", "n": pulled, "full": pulled == int(pulls[round_i]), "lamp": lamps() > had})
		return
	if phase != FIGHT:
		return  # the dance after the drop: nobody to strike, nothing to miss
	if lock > 0.0 and _whiff_tick != _tick:
		if lock < HELD_S and not _held.has(side):
			_held.append(side)
		return
	var hit := target(side)
	if hit == null:
		if _whiff_tick != _tick:
			_combo_was = combo
			_whiff_tick = _tick
			_missed = _missed + 1 if _miss_t < miss_s else 1
			_miss_t = 0.0
			var stumble := _missed >= int(misses)
			lock = stumble_s if stumble else whiff_s
			combo = maxi(0, combo - whiff_combo)
			events.append({"name": "whiff", "side": side, "stumble": stumble})
		return
	if _whiff_tick == _tick:
		# The other thumb hit the air a moment earlier in this tick: the same as the other way round.
		combo = _combo_was
		_strike(hit)
		combo = maxi(0, combo - whiff_combo)
		return
	_strike(hit)


func _strike(v: Vamp) -> void:
	v.hp -= 1
	var near := v.state == WIND
	v.state = RUN
	v.t = 0.0
	if v.hp <= 0:
		vamps.erase(v)
		if near:
			closes += 1
			score += close
			events.append({"name": "close", "n": closes, "side": v.side, "d": v.d})
		_slay(v, point)
		return
	events.append({"name": "hit", "side": v.side, "d": v.d, "kind": v.kind, "id": v.id})
	if v.kind == LEAPER:
		v.kind = WALKER
		v.state = LEAP
		v.side = -v.side
		v.d = 48.0
		events.append({"name": "leap", "id": v.id, "to": v.side})
	else:
		v.d = maxf(v.d, minf(v.d + 7.0, reach - 6.0))
		v.stun = 0.2


func _slay(v: Vamp, pts: int, sun := false) -> void:
	slain += 1
	combo += 1
	best_combo = maxi(best_combo, combo)
	var worth := pts * mult() * (3 if v.kind == BIG else 1)
	score += worth
	events.append({"name": "slay", "side": v.side, "d": v.d, "kind": v.kind, "look": v.look, "id": v.id, "sun": sun, "points": worth, "combo": combo})


# --- the sun -----------------------------------------------------------------------------------

## The kick is out: the hunter has the chain, and everyone left in the club comes to look.
func _start_crank() -> void:
	phase = CRANK
	pulled = 0
	_plan.clear()
	var n := int(crowd[round_i])
	while vamps.size() < n:
		_send(BIG if vamps.size() % 9 == 8 else WALKER, 1 if vamps.size() % 2 == 0 else -1, 150.0)
	_held.clear()
	_missed = 0
	var k := {-1: 0, 1: 0}
	for v in vamps:
		v.state = WAIT
		v.stun = 0.0
		v.stop = 62.0 + 17.0 * float(k[v.side]) + rng.randf_range(-3.0, 3.0)
		v.speed = maxf(v.speed, 110.0)
		if v.kind != BIG:
			v.look = (int(k[v.side]) + v.side + 1) % 3  # no twins next to each other
		v.depth = int(k[v.side])
		k[v.side] = int(k[v.side]) + 1
	events.append({"name": "crank"})


## The drop: the sun as far open as it was cranked, and that share of the crowd gone (the nearest first).
func _drop() -> void:
	phase = SUN
	power = cranked()
	suns += 1
	events.append({"name": "drop", "power": power, "round": round_i})
	var n := int(ceil(vamps.size() * power))
	vamps.sort_custom(func(a: Vamp, b: Vamp) -> bool: return a.depth < b.depth or (a.depth == b.depth and a.id < b.id))
	# Who burns is the nearest; the points are counted in the order they came, whatever the places.
	var burn := vamps.slice(0, n)
	vamps = vamps.slice(n)
	burn.sort_custom(func(a: Vamp, b: Vamp) -> bool: return a.id < b.id)
	var was := score
	for v in burn:
		_slay(v, sun_point, true)
	if power >= 1.0:
		score += full_sun + lamps() * int(over_point)
	events.append({"name": "burned", "n": n, "points": score - was})
	if power >= 0.5 and garlic < cloves:
		garlic += 1
		events.append({"name": "clove", "left": garlic})
	for v in vamps:
		# Whoever the light missed runs back out and comes again.
		v.state = RUN
		v.d = START - 20.0 - rng.randf_range(0.0, 40.0)
		v.speed = _speed(v.kind, mini(round_i + 1, ROUNDS.size() - 1)) * 0.8
	if round_i == ROUNDS.size() - 1:
		vamps.clear()
		_end()
		return
	_plan_round(round_i + 1)


func _after_sun() -> void:
	round_i += 1
	phase = FIGHT
	events.append({"name": "round", "n": round_i})


func _end() -> void:
	over = true
	phase = DONE
	events.append({"name": "over", "tier": tier(), "bitten": bitten_out})


# --- the result ---------------------------------------------------------------------------------

func tier() -> int:
	var t := 0
	for i in tiers.size():
		if score >= int(tiers[i]):
			t = i + 1
	return t


func result() -> Dictionary:
	var t := tier()
	return {"score": score, "tier": t, "slain": slain, "best_combo": best_combo, "bitten": bitten_out, "suns": suns,
			"tip": int(tips[t]), "respect": int(respect[t]) if score > 0 else 0}


func digest() -> String:
	return "%d %d %d %d %d %.3f" % [score, slain, best_combo, garlic, bites, beat]


# --- the bots (check_dawn.gd and the test flag) -------------------------------------------------

## "perfect" strikes what is in reach and never the air, "mid" is a relaxed thumb with some misses,
## "poor" is late and often on the wrong side, "none" never touches the screen.
func bot_setup(skill: String, seed_value: int) -> void:
	_bot = skill
	_bot_rng.seed = seed_value


func bot_input() -> void:
	if _bot == "" or _bot == "none" or over:
		return
	_bot_t -= DT
	if _bot_t > 0.0:
		return
	if _bot in ["mash", "both"]:
		_bot_t = 0.166 if _bot == "mash" else 0.2
		_bot_side = -_bot_side
		tap(_bot_side)
		if _bot == "both":
			tap(-_bot_side)
		return
	if phase == CRANK:
		_bot_t = {"perfect": 0.12, "mid": 0.18, "poor": 0.31}[_bot]
		tap(1)
		return
	var near: Vamp = null
	if phase != FIGHT:
		return
	for v in vamps:
		if v.state != LEAP and v.d <= reach - 5.0 and (near == null or v.d < near.d):
			near = v
	if near == null:
		if _bot == "poor" and _bot_rng.randf() < 0.012:
			tap(1 if _bot_rng.randf() < 0.5 else -1)
		return
	var slip: float = {"perfect": 0.0, "mid": 0.04, "poor": 0.16}[_bot]
	# A hand that is late: it strikes only some ticks after he came into reach.
	if _bot != "perfect" and _bot_rng.randf() > {"mid": 0.19, "poor": 0.1}[_bot]:
		return
	_bot_t = {"perfect": 0.09, "mid": 0.13, "poor": 0.2}[_bot]
	tap(-near.side if _bot_rng.randf() < slip else near.side)
