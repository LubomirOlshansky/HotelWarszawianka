extends RefCounted
## One pull curve for the player's car and every road car that races or chases it (F 2026-12-13:
## "AI racing, controls, speed, the cars must play together in one system"; the driving-feel
## design https://claude.ai/artifact/AWsjmLDCMLYjuejEyhkEQx, PR 3 + its C5 "shared acceleration").
## The gas pulls a = a0 × (1 - (v / top)^p): strong off the line, fading smoothly to the car's top.
## car.gd drives the player on it (`_pull`); race_session.gd `arm_racer` puts every racer and
## police chaser on the same curve (traffic.gd's racer pull), so a rival is the player's own
## physics times its skill, never a different car. check_car_balance.gd holds the numbers.

## The stock hatch's curve: 0-50 km/h 1.8 s, 0-100 km/h 6.0 s, top 116 km/h (was 108: TOP is the
## share on every car's own top). F chose it 2026-12-13 ("Steering + 6 s speed + rivals").
const A0 := 9.4
const P := 1.2
const TOP := 116.0 / 108.0
## How much longer the stock hatch's 0-100 km/h takes on this curve than on the old one (car.gd's
## old pull: 3.12 s against 5.99 s, measured by check_car_balance.gd, which holds this ratio).
const SLOWER := 1.92
## The old racer pull's shape (traffic.gd: a = race_accel × (1 - (v / v0)^4), v0 its straight's
## speed), the one ladder.gd's `race_accel` values were fitted on.
const OLD_P := 4.0
## The old stock hatch's launch pull (m/s², car.gd `accel`): the ceiling those values were fitted under.
const OLD_A0 := 15.0


## The pull (m/s²) at `speed` of a car whose curve is `a0`, `p` and top speed `top` (m/s).
static func pull(a0: float, p: float, speed: float, top: float) -> float:
	return a0 * maxf(0.0, 1.0 - pow(clampf(speed / maxf(top, 0.1), 0.0, 1.0), p))


## A racer's a0 on this curve from its ladder `race_accel` (fitted on the old player car), its
## straight-line share of the top `share` and the car's top `top` (m/s, already × TOP): the a0 that
## takes it to 90 % of its straight's speed SLOWER times later than its old pull did, the same
## stretch as the player's car got, so every rung keeps its place against the player.
static func racer_a0(race_accel: float, share: float, top: float) -> float:
	var v0 := maxf(share, 0.05) * top / TOP
	var old_t := _time_to(race_accel, OLD_P, v0, 0.9 * v0)
	var unit_t := _time_to(1.0, P, top, 0.9 * v0)
	return unit_t / maxf(SLOWER * old_t, 0.001)


## The a0 RaceSession.arm_racer gives a racer: `racer_a0`, never a harder launch than the stock
## hatch's A0 (the race bench's honest car).
static func racer_pull(race_accel: float, share: float, top: float) -> float:
	return minf(racer_a0(race_accel, share, top), A0)


## The racer's pull on the old scale that takes as long as it now does (for race_planner.gd's
## clock, fitted on the old shape): `race_accel` over SLOWER, and slower still when capped.
static func old_scale(race_accel: float, share: float, top: float) -> float:
	var a0 := racer_a0(race_accel, share, top)
	return race_accel / SLOWER * minf(1.0, A0 / maxf(a0, 0.001))


## Seconds from a stand to `to` (m/s) on the curve `a0`, `p`, `top` (64 steps of speed).
static func _time_to(a0: float, p: float, top: float, to: float) -> float:
	var t := 0.0
	var dv := to / 64.0
	for i in 64:
		t += dv / maxf(pull(a0, p, (float(i) + 0.5) * dv, top), 0.001)
	return t
