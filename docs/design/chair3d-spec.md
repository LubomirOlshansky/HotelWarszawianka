# Circle Back race rules: behavioural specification

The rules of F's Circle Back chair race (Goldmen Snacks, floor 38), written from the owner's
reference at CircleBack 41370c6 so that a native Godot implementation can be written without its
code. Units: metres, seconds, m/s, radians. One tick is h = 1/120 s. All arithmetic is in double
precision except the curvature table (single precision, §1.3). Where an order of operations is
given, it matters for tick-exact parity with the reference traces.

Notation: `clamp(x,a,b)`; `unit(x) = clamp(x,0,1)`; `ease(a,b,k,h) = a + (b-a)(1 - e^(-k h))`;
`sgn(0) = 0`. "Clock" means a timer in seconds that every tick lowers by h, floored at 0.

## 1. The circuit

### 1.1 Centre line
Closed, centripetal Catmull–Rom through 19 points (x, z) in metres:
(0,0) (0,-36) (6,-53) (24,-62) (47,-59) (66,-67) (89,-66) (101,-56) (99,-43) (83,-30) (86,-16)
(98,-4) (95,12) (82,25) (74,42) (55,52) (28,52) (9,46) (0,30).
Knot spacing between point i and i+1 is |Pi+1 - Pi|^0.5. Segment i runs P(i) to P(i+1) with the
tangents of the non-uniform form: with neighbours a=P(i-1), b=P(i), c=P(i+1), d=P(i+2) and spacings
u=w(i-1), v=w(i), w=w(i+1) (per axis):
m = ((b-a)/u - (c-a)/(u+v) + (c-b)/v)·v, n = ((c-b)/v - (d-b)/(v+w) + (d-c)/w)·v,
p(t) = b + m t + (-3b+3c-2m-n) t² + (2b-2c+m+n) t³, t in [0,1].
The parameter u in [0,1) maps to segment floor(19u) at t = frac(19u).

### 1.2 Arc length and lookup
Sample u = i/4000, i = 0..4000, accumulate chord lengths: L = total = 396.32766808686097 m.
Build 4097 lookup samples at s_i = i·L/4096: find the chord interval containing s_i, interpolate u
linearly within it, take the point there and the unit tangent from points at u±0.0001 (clamped to
[0,1]). `at(s, lane)` wraps s into [0,L), linearly interpolates point and tangent between the two
neighbouring samples (tangent not renormalised), and offsets the point by `lane` along the right
normal (x - lane·dz, z + lane·dx). Heading yaw = atan2(-dx, -dz).
`wrap(s) = ((s mod L)+L) mod L`; `diff(a,b) = wrap(a-b+L/2) - L/2`.
Curvature `curveAt(s,d)` = signed angle between the tangents at s-d and s+d, divided by 2d.

### 1.3 Curvature table
2048 entries, entry i = curveAt(i·L/2048, 2.4), **stored as 32-bit floats**. `bend(s)` interpolates
linearly between entry floor(f) and the next (wrapping) at f = wrap(s)·2048/L.

### 1.4 Width, edge and checkpoints
Half width W = 5. A rider's edge is EDGE = W - 0.41 = 4.59. Checkpoints along each lap at
0, 55, 132, 165, 182, 218, 250, 270, 316, 365, L. Rooms by s: Reception <55 or >=365, Trading <132,
Print room <182, Pantry <218, Boardroom <270, Executive corridor otherwise.

## 2. Chairs, drivers, kits

Chairs (mass kg, top speed, thrust, steering, lateral grip):
Mesh task 80/16.45/10.05/1.07/1.08; Oxblood executive 111/16.77/9.23/0.99/1.23; Mailroom special
74/17.1/9.81/1.00/0.92; Audit Sprint 72/16.0/12.14/1.14/1.04; Partner Reserve 119/16.88/8.52/0.94/1.34;
Courier Carbon 68/17.23/9.2/1.03/0.82.

Drivers (id: name, bot chair, preferred lane, kick probability, drift probability, risk):
0 June Bell 0/-0.8/1/0.39/0.61; 1 Nina Ford 2/0.29/0.65/0.64/0.98; 2 Omar Shah 1/-1.7/0.67/0.40/0.22;
3 Martin Hale 1/0.4/0.55/0.31/0.52; 4 Bea Costa 0/-0.1/0.54/0.5/0.28; 5 Elijah Brooks 0/-1.15/0.70/0.53/0.73;
6 Priya Lane 2/0.48/0.57/0.60/0.86; 7 Leo Vega 1/0.91/0.74/0.43/0.75; 8 Denis Litvinov 2/0.62/0.86/0.78/0.91;
9 Arjun Mehta 0/-0.34/0.57/0.53/0.63.

Kits: 0 Factory, 1 Quick bearings, 2 Grip casters, 3 Nitro tank.

A rider's **trait** is its driver id, or -1 when the race is *equalized* (a trial without Cup handling).
Trait effects are listed where they act (§4).

## 3. Race setup

Options: player driver id, chair, kit, seed (uint32), trial, cupHandling, appeal, duel, Cup rules and level.

| Contract | Revision |
|---|---|
| Physics and course | 1 |
| Cup field | 1 for `reference`, 2 for explicit `v2` |
| Solo rules | 1 |
| Ghost codec | 1 |
| Appeal protocol | CB1 |
| Incident snapshot | 2 |

The Cup freezes its effective seed, driver, chair, kit, level, duel setting and revisions at setup.
Restart and View incident construct their races from that configuration. Race Again uses
`1 + ((seed - 1 + 104729) mod 1000000)`. The default Cup uses the reference rules and Specialist
level. Intern, Specialist and Director currently share the same controller. The explicit v2 rules
use that controller with independent streams after the reference roster and delay draws.

- equalized = trial and not cupHandling.
- The private generator is an LCG on uint32: state = state·1664525 + 1013904223 (mod 2³²); a draw
  returns state/2³². Seed = the option's seed.
- Spawn slot k: s = -0.65 - 2.2·floor(k/2), x = +1.05 for odd k else -1.05, all else zero,
  nitro 1, lap 1, cp 0, lastPad -20, rank k+1. Slot 0 is the player.
- Trial: only the player. Otherwise fill slots 1..7: from the drivers other than the player's, in
  id order, repeatedly remove the one at index floor(draw·count); it takes its bot chair, and
  delay = 0.08 + 0.42·draw (seconds before it acts).
- Document trays (not in a trial): at s in 24, 62, 81, 108, 129, 179, 213, 265, 312, 341 and lanes
  -3, 0, 3 (s outer, lane inner, index n from 0): item = 5, 0, 3 for n = 0,1,2; else 5 if n mod 6 = 4;
  else (n + seed) mod 9.
- V2 advances each stream four times from `(seed + 2654435761 × index) mod 2³²` before the first
  draw. Indices 1–7 are bot decisions by slot, 8–37 are tray respawns in layout order, and 38–45
  are pickup waits by slot starting with the player.
- Duel (Two challengers): contenders = slots 1 + seed mod 7 and 1 + (seed+3) mod 7.
- Appeal: trial, one lap, the inspection active on lap one, seed 5071, standing setup (driver 0,
  chair 0, kit 0), sector lines at 132, 270, 316 m.
- The race clock starts at GO; the countdown is not simulated.

## 4. One tick

`step(h, input)`: time += h; documents (§6, not in a trial); furniture (§7); for each rider in slot
order: move with its input (player: the human input; finished: empty; bot: §8); then every pair
i<j in slot order resolves contact (§5.9); then ranking (§5.10); then each rider's career tier.

### 4.1 Input
Per tick: steer in [-1,1] (traces: integer q/127), gas, brake, drift, back, item (edge), recover
(edge), nitro (edge), sustain (nitro held). Edges are consumed by the first tick that reads them.

### 4.2 Rider move (order matters)
1. oldX = x. trait as §2. Per-chair: speed = top·1.037 + (kit1 +0.58, kit2 -0.23);
   thrust = baseThrust·1.082·f + (kit1 +1.18, kit3 -0.43), f = 0.97 for trait 8; 1.05 for trait 0
   when v<10 or recoverLaunch; 0.96 for trait 5 when v<10; else 1.
   grip = baseGrip·(1.05 if trait 2 and v>16)·(1.18 kit2, 0.91 kit1, else 1).
2. s' = wrap(s), k = bend(s'), p = s (unwrapped previous).
3. All clocks fall by h (list in §9). Trait 4 lowers spin by a further 0.06h; trait 5 slip; trait 7
   snag. When spin has just reached 0: turns += spinDir, and emit **save** if |x|<4.1.
4. Finished: no inputs; v = max(0, v-6h); s += v h; lean and yaw ease to 0 at rate 7; pose; stop.
5. **Recover** edge: padGuard 0.68; v = clamp(v,0,5); zero vx, y, vy, yaw, angular, charge, slip,
   spin, wet, boost, shield, drag, lock, snag, recoverWindow, brace, stage, stageHold; perfect off,
   target -1; x = -1.2 if 217<s'<248 else 0; protection 1.15; ramp, meeting, deflect, airborne,
   launched off. Emit **recover**.
6. Item edge (not trial): use item (§6.2).
7. Nitro refill: when nitroTime, wall, impact, spin are all 0 and v>5: nitro += h·(0.133 kit3 else 0.11), cap 2.
8. **Nitro** edge with nitro ≥ 1 and no spin, wall, brake or running nitroTime: nitro -= 1;
   nitroTime = (1.4 kit3 else 1.04)·(0.95 trait 9); nitroGate = nitroTime; hold = 0; boost (§5.1,
   duration nitroTime, cause nitro); then v = min(30.25, v+2.35). First time only: emit **five**.
   If sustain is not held: nitroGate = 0. While nitroGate>0, hold += h; once hold > 0.34 with
   nitro ≥ 1 and no wall, spin or brake: nitro -= 1, nitroGate = 0, nitroTime += (1.27 kit3 else 0.94)·(0.95 trait 9),
   boost (duration = the new nitroTime, cause double). So a short tap spends one charge, a held
   button a second one after 0.34 s; never more than two.
9. Drift and kick (§5.2).
10. brake flag = input brake. press = gas pressed this tick (gas was off, input gas on, no brake).
    press with trait 0 and v>1: recoverLaunch = 0.56. press with 0.015<time<0.21 and s<0 and not
    yet used: v += 3.4, surge 0.28, emit **clock** (the launch). gas = (input gas or kicking) and not braking.
11. Pushing feet: when gas and y<0.3: phase += h·2π·(1.03+0.075|v|)·(1.21 kick)·(1.18 boost);
    each half-turn crossed: v += (0.17 kick else 0.135)·80/mass, spring -= 0.118, emit **step**.
12. Surface: wood if 69≤s'<122 and x<-2.7; carpet if 55≤s'<132 and not wood; else stone.
13. Speed: high = unit(v/8); traction = grip·(1.19 carpet)·(0.36 slip)·(drifting: 0.79 trait 6 else 0.823).
    scrub = k v²·(0.29 kick, 0.141 drift, else 0.095)/traction. corner = unit(14|k|);
    cornerLoss = corner·(10.3 kick, 1.18 drift, else 2.18).
    ideal = speed + (kick: 3.895 trait 4 else 4.1) + (nitroTime 13.5, else boost 6.5) + (lock 3.5)
    + (wood 1.1) + (meeting 1.35) - (carpet 0.95) - cornerLoss - |steer|·(1.82 kick, 0.27 drift, 0.65)
    - (drag 4) - (shock 4.7).
    roll = (0.42 + 0.0054 v²)·(1.52 carpet)·86/mass; a = -sgn(v)·roll.
    Braking: reverse += h; a = -(19.38 trait 3 else 20.4) while v>0; when v≤0, a = max(-6, (-3.5-v)·4)
    once reverse > 0.24, else 0; never brake through zero in one tick (a = -v/h).
    Not braking: reverse = 0; with gas a += clamp((ideal-v)·2.65 + roll - 0.55, -8.4,
    thrust + (1.2 kick) + (nitroTime 9, else boost 4.8) + (lock 2))·(0.35 when y>0.38).
    |v|<0.05 without gas or brake: v = 0. v = clamp(v + h a, -3.5, 30.25) (30.25 m/s = 108.9 km/h).
    boost bleeds by h·|steer|·0.34 when |steer|>0.82 and not drifting. drag: v·=(1-0.16h).
14. Heading: authority = steering·(0.96 trait 7)·(0.925 when v>23)·(0.84 shot)·(0.58 kick, 1.11 drift)·(0.63 spin).
    target = -steer·authority·(0.38 + 0.104(1-high)) + 0.92 k high.
    ω = (18.9 trait 1 else 18)·max(0.54, traction); angular += h((target-yaw)ω² - 1.84 ω angular);
    yaw = clamp(yaw + h angular, -0.85, 0.85).
15. Lateral: rail = sgn(x)·unit((|x|-3)/1.6)·(1-|steer|)·high;
    wanted = -sin(yaw)·v - clamp(scrub, -5.65, 5.65) - 1.5 rail; vx = ease(vx, wanted, 8.5·traction·(0.21 when y>0.41), h).
    deflect: vx = min(vx, -7.8), yaw = 0.43, ends when x ≤ 0.46 or v<0. x += h vx.
    lean = ease(lean, clamp(0.78 steer + 4.2 k high, -1, 1), 9, h).
16. Walls: |x| > 4.59: x to the edge; if wall clock is 0: spin away (§5.3) when |vx|>5.1 and v>8,
    else v·=0.81; spring += 0.29, wall 0.94, charge 0, emit **bump** (other -1). Then
    vx = -edge·max(2.85, 0.73|vx|), yaw = 0.33·edge, angular 0.
17. Progress: path = clamp(1 - 0.81 k x, 0.70, 1.29); s += h v (1 - (1-cos yaw)(0.35 drift else 0.78))/path.
    Stats: top speed, backwards distance while kicking.
18. Office contact (§7.2) with previous s, oldX, steer and "released this tick". A new snag records
    the speed before it (refundCap); when a snag ends with steer·snagDir < -0.24, refund = 0.21.
19. Skills (§5.5) with press and "released" (held last tick, not now).
20. recoverWindow: when it runs out with |x|<4.18, v>5, no spin or wall: emit **save** (desk).
21. Slip angle = atan2(vx, max(0.55,|v|)) + yaw. While drifting: drift charge (§5.2).
22. Course (§5.6), trays (§6.3), pose (§5.8).

## 5. Rider systems

### 5.1 Boost(duration, cause)
boost = max(boost, duration); surge 0.34; v = min(30.25, v + 3.3 drift / 2.9 shot / else 2.25);
count; punch for presentation. Emit **boost** with cause.

### 5.2 Drift, kick, Full Circle
- A drift press (drift on, was off, back off) arms `loading` 0.15 s. brake, back or drifting clear it.
- held = (drift or back or (loading and |steer|>0.08)) and not brake.
- On the first held tick: kick = back (legacy single button: kick when |steer|<0.14); drifting = not kick;
  kickAge 0; charge, transfer, driftSide 0; count; emit **kick** or **drift**.
- While kicking and held: kickAge += h. readySpin = kick and 0.42 ≤ kickAge ≤ 1.12 and v>7 and no spin,
  wall, impact or kickLock.
- On release (held → not held): if readySpin and no brake: swivel -= 2π, turns += 1, afterSpin 0.38,
  stunt 1.05, kickLock 2.2, spring 0.39, boost(0.64, spin), refill 0.27, award Full Circle 150,
  emit **circle**. Then, if drifting with charge ≥ 0.36, no spin, wall, brake and |vx|<5.4:
  boost(0.26 + 0.74 charge + 0.49 if perfect, drift), refill 0.45 perfect / 0.22; perfect also
  v = min(30.25, v+1.32), award Overtime 150, vx·=0.72, emit **perfect**. A drift released without
  enough charge: v·=0.96. Then kick, drifting, perfect off; charge, stage, stageHold 0.
- Charge while drifting: slip = unit(7.4(|slipAngle| - 0.018)); clean = v>5.5, no spin or wall, |x|<4.43;
  cornering = unit(25(|k| - 0.007)); aligned = max(0, steer·sgn(k));
  intensity = cornering·max(slip, 0.45 aligned)·unit(0.25(v-5.5)).
  clean and intensity > 0.012: overtime stat += h, charge = unit(charge + h(0.26 + intensity(1.72 + 1.02 aligned)));
  else charge = max(0, charge - h·(0.081 clean, else 1.55)).
  stage = 2 at ≥0.75, 1 at ≥0.36; rising stage: stageHold = 0.75 trait 2 else 0.79, emit **stage1/2**.
  perfect = clean and stage 2 and stageHold > 0.03 and |vx|<3.15 and |yaw|<0.36 (the release window).

### 5.3 Spin(direction)
Not while protected or spinning: spin 0.68, spinDir = sgn(direction) or 1, protection 1.55, charge 0,
boost 0, v·=0.76, emit **spin**.

### 5.4 Threat(item, source)
Shielded: shield 0, protection 1, emit **block**, no effect. Protected: no effect. Else protection 1.7,
emit **hit**, effect applies.

### 5.5 Skills (per tick, after contact)
Skip and clear draft, draftCue, chainTime when v<10 or wall, spin or impact.
- Apex: |k|>0.034, |x|<2.7, s > apex+24, no brace, s>0: award Apex 75, apex = s.
- Transfer: drifting with a stage and k·steer > 0.007: if lastSide = -sgn(k) and linkTime: charge = min(1, charge+0.29), award Transfer.
  Then driftSide = lastSide = sgn(k), transfer 0.65, linkTime 0.954 trait 8 else 0.9.
- Landing timing: on release while airborne falling below y 0.56: landing 0.17.
- Refund: gas press with refund: v = max(v, min(refundCap, v+1.6)), refund 0, award Refund.
- Not in a trial, for each other rider with v ≥ 4 not finished: d = its s - s, dx = its x - x.
  Draft: 1 < d < (6.572 trait 9 else 6.2), |dx|<0.76, no draftLock: if another tail, draft = 0;
  tail = it; draft += 2h; draft > 0.54: draftCue (0.589 trait 1 else 0.62), draftLock 1.25, draft 0, emit **tow**.
  Slingshot: no lock, draftCue, it is the tail, |dx|>1.21, 0<d<7, |steer|>0.1: draftCue 0, slingshot 1.6,
  toPass = it, boost(0.689 trait 6 else 0.65, tow), award Fast Track.
  Alongside: |d|<0.48 counts the nearest gap left and right.
  Paper Cut: no paperLock and both gaps > 1.02 with sum < 3.12: paperLock 2, boost(0.46, gap), award 150, refill 0.29.
  Handshake (Golden Handshake): passWindow and a handshake target now 1.3 m behind: boost(2.1, deal), award 150.

Award(key, points 75 default): not while finished, spinning, at a wall, v<5, or within 18 m of the same
award's last place. chain = min(3, chain+1) if chainTime else 1; chainTime 3; value = points·chain; stats; emit **pay**.
Refill(amount): not at a wall, spinning, in an impact or within 13 m of the last refill; nitro = min(2, nitro+amount).

### 5.6 Course (per tick, only while on the current lap: s ≥ 0 and floor(s/L) = lap-1)
- AB panel crossing (§5.7): lastPad = s, padTime 0.98, padId, nitro += 0.24 (cap 2), gain in hundredths,
  boost(0.76, pad), emit **approved**. Panel 8 the first time: **checkout**.
- Crossing 55, 132, 270: spring += 0.11.
- Paper at 145 (centre -0.6) every lap, 151 (centre -2.5) from lap 2: |x-centre|<1.1 and y<0.24: emit
  **paper**; unprotected: spin when v>18.6, else v·=0.76, vx ±2 away, protection 0.89. Near miss within
  1.55 with no nearWait: nearWait 2, emit **near**.
- Ramp 154–159 m at x>2.5 and not airborne: ramp, y = 0.38(s-154)/5. Leaving it: airborne; vy = 2.4 + 0.09 max(0,v)
  if 159 was crossed this tick, else 0; launched when vy>0, emit **jump**.
- Pantry spill: circle radius 2.25 around (199, 0.6); entering it with y<0.23: wet 2.35, slip 1.04 (0.52 drifting),
  vx ±1.38 away, emit **coffee**.
- Boardroom door at 226 m, open when (time+2) mod 8 < 5 (or Priority Access for everyone, §6.2). Crossing 226
  at x>0.8: open → meeting, shortcut stat, emit **shortcut**; closed → deflect, s held at 225.92, vx -7.8,
  emit **door**, spin (unless protected). Inside 226–247 the meeting lane is x ≥ 1.17, the corridor x ≤ 0.43.
  Leaving the meeting: crossing 247 gives boost(0.88, shortcut).
- Inspection (lap ≥ 2, or Appeal): crossing 282 emits **inspect**; busy = 282 ≤ s' and previous ≤ 313 and no
  gas, drift or brake held (coasting). At 305–313 with x > -2.3 not yet inspected: not busy → caught:
  inspected, boost 0, v·=0.70, shock 1.12, emit **caught** with km/h; busy → coasted. Crossing 313 not yet
  inspected: inspected; outside route (x ≤ -2.3, not coasted) emits **outside**; coasted and still busy:
  clean stat, emit **busy**, boost(1.58, busy). Past 313 busy is off.
- Airborne: vy -= 10.4h, y += h vy; landing at y ≤ 0: spring -0.65, emit **land**; launched and |x|<4.17,
  |vx|<4.1, v>5: boost(1.36 with landing timing else 0.73, ramp) and Landing award with timing; else v·=0.89.
- Checkpoints: gate = (lap-1)L + CHECKS[cp]; crossing forwards advances cp. Passing the last (L): line time
  t = time - h(s-gate)/(s-p), lap time = t - lapStart; lap 3 (or Appeal) finishes at t; otherwise lap += 1,
  cp = 1, inspection flags reset, emit **lap**.

### 5.7 AB panels
Nine panels, one shared definition for artwork and crossing. Lengthwise 2.77 m (half 1.385), width 1.98 m,
the first pair (both at 12 m) 2.10 m wide openings. Centres (s, x): (12,-1.05), (12,1.05), (73,1.55),
(115,1.05), (157,3.54) on the ramp (slope 0.38/5), (207,-2.36), (253,0.18), (320,-0.5), (367,1.62).
Crossing test for a rider moving from p to s this tick (from oldX to x): not when v ≤ 3, s ≤ p, s ≤ lastPad+5,
spinning, at a wall, airborne or padGuard. For each panel in order, origin = (lap-1)L: ds = pad.s + origin - p,
travel = s - p; skip when ds + half-depth < 0, ds - half-depth > travel, or pad.s + origin ≤ lastPad+5; the ramp
panel needs ramp or x > 2.5, the others need y ≤ 0.12. Sweep x over the fraction of the tick inside the panel
(lo = max(0,(ds-depth)/travel), hi = min(1,(ds+depth)/travel)); credit the first panel whose half width
(±1e-8) overlaps that swept x range. At most one per tick, +0.24 charge each (cap 2), never twice
within 5 m.

### 5.8 Pose (presentation-relevant)
slide = clamp(-0.94 lean - 1.6 slipAngle, -1.23, 1.23) drifting, else -0.085 lean;
swivel = ease(swivel, π when kicking else slide, 14 with afterSpin else 10.7, h);
t = unit(1 - spin/0.68); seat = swivel + 2π(turns + spinDir·t²(3-2t) while spinning).
Suspension spring: spring += (-206 suspension - 19 spring)h; suspension = clamp(suspension + h spring, -0.044, 0.04).
The **seat** angle is where the rider faces; yaw is where the base travels.

### 5.9 Chair-to-chair contact (pair a, b)
Skip if either finished or |ya - yb| > 0.47. dz = diff(sb, sa), dx = xb - xa; skip if |dz|>1.05, |dx|>1.02,
or range > 0.99. Skip across the boardroom divider (different meeting flags, both inside 226–247).
n = (dx, dz)/range (or (1,0)). closing = (vxa-vxb) nx + (va-vb) nz. Masses = chair mass ×1.06 trait 3, ×0.95 trait 0.
Separation: side = sgn(nx) (or sgn(slot a - slot b) when |nx|<0.06); each moves 0.52(0.99-range) apart,
clamped to the edge. Stop if closing ≤ 0.08. impulse = min(7, 1.04 closing), split by mass on vx and v
(v clamped to -3.5..30.25). For each rider not already in an impact: spin away when closing > 5.6 and v > 6;
impact 0.38, spring 0.25, glance toward the other, glancing 0.65, emit **bump** (other id, seat, hit, closing).

### 5.10 Ranking and passes
Order: finished first by finish time; others by s descending, then slot. Newly ranked finishers emit
**finish** (the player's sets done). A rider who gains places after 1 s at v>4: glance at the one passed,
passes stat, clean pass stat when not spinning/impact/wall, Handshake target, Back Pay award when kicking,
slingshot credit (refill 0.39), lap-three lead photo, emit **pass**; near within 1.36 m: **near**.
Career tier = count of bonus ≥ 300, 1200, 2800, 5300; rising tier emits **career**.

## 6. Documents (inbox items)

### 6.1 Trays
Trays refill 1.25 s after they are taken with floor(9·draw). A rider with no item (or holding Hostile Takeover
with nobody to file on: an exchange) and no cooldown or lock takes the first active tray within 0.8 m along
and 1.07 m across: charges 3 for Triple Shot else 1, itemWait 0.55 + 0.68 draw (bots wait), emit **pickup**.

### 6.2 Use (cooldown 0.26 Triple Shot, else 0.42)
Hostile Takeover needs a target: the nearest rider 0.1–26 m ahead within 4.4 m across, not finished, fired or
rehired; none → emit **miss**, cooldown 0.35. Budget Airline is refused on the ramp or airborne.
0 Double Espresso: boost(2.15). 1 Reply All: three envelopes (wings -1,0,1) 1.25 m behind, 0.44 m apart, life 1.65,
moving back at 7 m/s and out at 3.35 m/s per wing; one hit then gone: drag 1.1. 2 Wet Floor: one sign behind,
life 5.25: wet 2, slip 1 (0.4 drifting), vx ±1.6. 3 Out of Office: shield 6 s. 4 Hostile Takeover: lock 3.15
on the target, its warning 2.25; arm after 0.12 s within 0–7 m ahead and 1.15 m across; then step out more than
0.78 m and pass it with more than 1 m between: the target is **fired** (terminated 1.18, rehired 3.5, protection
2.1), the filer gets boost(1.85). The lock drops (miss) on timeout, shield, finish, spin, impact, wall, falling
1.5 m behind, more than 26 m ahead or 3.7 m across. 5 Triple Shot: three charges of boost(0.62, shot), shot 0.55.
6 Priority Access: the boardroom door counts as open for 3 s. 7 Budget Airline: a jump, vy 3.45. 8 Golden
Handshake: a 4 s window: overtake someone and pull 1.3 m clear for boost(2.1) and Handshake.
Warnings: a hazard 0–11 m ahead within 2.1 m across warns each rider once, at most every 0.38 s.

### 6.3 Hazards
Hit zone: mail 0.66 m along × 0.60 m across, wet 1.04 × 1.27, not above y 0.4, never the owner; mail removed
on its hit; a wet sign hits each rider once. Hazards beyond the edge + 0.3 m or out of life vanish.

## 7. Office furniture

### 7.1 Layout (type, s, lane, width, depth, height, yaw; masses desk 31, table 19, chair 15, board 22, trolley 34;
bench, gate, cable fixed)
bench 13/3.8/2.3/4.2/0.8; trolley 19/-3.4/0.74/1.31/1.02; gate 34/±3.66/0.47/1.38/1.12; cable 43/-2.67/3.5/0.15/0.058/0.06;
bench 62/3.45/2.4/5.6/0.76; desk 69/-1.85/1.62/0.8/0.76/-0.07; chair 71.1/-2.75/0.65/0.63/0.94/0.18; bench 76/-2.85/2.36/5.2/0.76;
table 85/2.1/1.85/0.78/0.74/0.12; bench 91/2.85/2.36/5.3/0.77; desk 100/0.7/1.59/0.78/0.78/0.06; chair 102/1.5/0.63/0.63/0.93/-0.42;
bench 109/-2.85/2.36/5.7/0.76; board 117/-1.97/1.48/0.57/1.83/-0.17; desk 124/2.79/1.52/0.83/0.76/0.14; cable 134/2.84/3.5/0.16/0.053/-0.08;
trolley 142/3.74/0.69/1.3/1.01; trolley 186/-3.55/0.78/1.22/1.11/0.07; chair 206/3.55/0.64/0.64/0.98; board 240/4.11/1.1/0.56/1.8;
cable 269/-2.8/3.45/0.14/0.05/0.12; table 288/3.43/1.6/0.81/0.76/0.17; trolley 348/-3.73/0.71/1.34/0.98.
Each body lives in its own tangent frame at at(s, lane) turned by yaw; the render and the collision use this one list.

### 7.2 Rider against furniture
Riders above y 0.5 pass over. Cables: a lip at s + (x - lane)·sin(yaw); crossing it forwards at v ≥ 2 within the cable's
half width: spring 0.17; crossing it sideways (|vx|>1.24 or |yaw|>0.164) at v>5 unprotected: **snag** 0.48 toward
sgn(vx), brace 0.36, angular -6.4 snagDir, v·=0.96, emit **snag**. A snag ends saved (vx·=0.51, protection 0.44,
**save**) on a release or countersteer (steer·snagDir < -0.24), else spins the chair (angular -21 snagDir per s) and
costs v·=0.76 when it runs out.
Other bodies: sweep the caster centre (radius 0.348) from at(p, oldX) to at(s, x) through the footprint expanded by the
radius (slab test in the body frame; side contact when the x slab is entered last). Mobile bodies are **struck** (§7.3).
Fixed bodies: normal = -(v·along + vx·across); facing = |along|>0.68; front = facing and normal>0.2.
normal > 1.3 and no lockout: strike, lockout 0.51, v·=0.76 front / 0.94, charge·=0.42, wall 0.38.
Front: s = p, vx = 5.25 toward the open side, x = clamp(oldX + h vx), yaw = -0.29·side. Side graze: push out by depth+0.004
and keep 6 % of vx into the body.

### 7.3 Strike
Closing speed along the contact normal must exceed 0.3, once per body per 0.47 s. Reduced mass (fixed: the rider's),
impulse = 1.14 × reduced mass × closing; leverage from the contact offset; power = clamp(impulse/(1550 fixed, 300 mobile), 0.04, 1).
A mobile desk, table, board or bench (never a chair or trolley) tips over the struck edge when closing > 8.5,
leverage > 0.22 and torque = impulse(0.46+0.33 leverage)h exceeds mass·sqrt(9.81(h/2 + arm))(0.55 + 0.44 arm),
arm = half the struck side. The body slides (≤13.5 m/s), turns, sleeps below 0.096 combined speed; a tipping body rolls over
its edge in 0.34–0.57 s and lies upside down. The rider loses speed min(0.38, impulse/(mass·max(1,|v|)))·(0.82, 0.44 already
tipped, 0.11 for the boardroom table deck), gains vx from the push, a turn, brace, and a recover window 0.83 s on a flip.
Debris (presentation only, pooled, at most 118) when power first reaches 0.28. A moving body passes one secondary strike to
the next resting body; fixed bodies reflect it.

## 8. Bot drivers

Bots set only the inputs a person has. Never: speed, grip, position, nitro or checkpoint corrections.
Before `delay` they do nothing. Each decision lasts 0.86 + 0.94 draw s, renewed when it runs out or when the straight flag
changes (straights: s>367 or <34, 111–135, 291–334). On a straight the plan is kick with probability 0.83 × kick; in a bend
(|k|>0.025 at s+4) drift with 0.54 × drift. With probability 0.072 + 0.035 risk an error of 0.42 + 0.65 draw s (aim at
-2.6 sgn(k)). Lane noise ±0.4.
Lane choice in order: preferred + noise; grid lanes before 5 m; Omar's geometric outside line; risk lean into bends; fixed
lines (27–52: -1.52; 329–348: -1.89; Elijah, Omar, Bea, Nina on the service lane -3.53 at 55–121; print room 130–159 by
driver and lap; pantry 181–202; boardroom 209–246 by the door's predicted state and risk; inspection lane on lap ≥2 at 281–314,
Bea/Omar/Elijah take the outside -3.5); trays within 10 m when empty-handed; hazards; rivals within 6 m ahead (pass at
1.55 - 0.42 risk); the filing line; the error; furniture planning (§8.1); the high-risk gap at 54–68 m. Clamp ±3.93.
steer = clamp(0.55(lane - x - 0.26 vx) + 4.1 k, -1, 1), or -0.62 snagDir in a snag. Coast through the inspection
(301–313.6) unless avoiding. Drift button for the plan (kick on a straight holds steer 0 at the press; drift in bends while
|steer|>0.15 and charge < 0.94). Items by kind (§6) when itemWait is over. Gas: off when coasting or in an error above
7.6 m/s, and before blind bends (max(|k|, |k(s+8)|) > 0.034) above (15.5 drift plan, else 13.6) + 0.55 risk - min(1.05, 9 caution),
unless boosting on a drift plan. Nitro: the duel's two challengers spend a held charge at 65–87 m and 245–266 m when gassing above 9 m/s;
any bot with risk > 0.5 on the first straight (s<24, v>10, |steer|<0.25).

### 8.1 Furniture planning
Look ahead clamp(0.96 v, 6, 16) m; predict each body's position up to 0.8 s ahead; radius = half its width across the track
+ 0.65 - 0.19 risk; choose the side (left/right of the body with 0.19 m margin) nearer to x and the requested lane, avoiding
the walls (penalty 6 beyond 4.1).

## 9. Clocks
boost, shield, spin, wet, slip, protection, drag, impact, wall, glancing, shock, cool, draft, itemWait, aiError, decision,
nearWait, brace, surge, lockout, stageHold, chainTime, draftCue, draftLock, paperLock, refund, landing, transfer, passWindow,
shot, stamp, nitroTime, padTime, linkTime, kickLock, slingshot, afterSpin, loading, nitroGate, stunt, studio, jokeTime,
checkLead, traded, padGuard, noticeTime, rehired, terminated, gradeTime, defense, lockAlert, filed, recoverLaunch.

## 10. Host loop and controls

- Fixed 120 Hz with an accumulator; frame dt clamped to 0.18 s; a resume discards stale time. Controls are read once per
  simulated tick; item, recover and nitro are edges consumed by that tick.
- Keyboard: W/↑ push, S/↓ brake, A/D or ←/→ steer, Space drift, B back kick, Left Shift nitro, E document, R recover, P/Esc pause.
  Gamepad: left stick (dead zone 0.13) or d-pad, RT/A push, LT/B brake, RB drift, X back, Y nitro, LB document, View recover, Start pause.
- Touch: auto-throttle; left thumb stick, dead zone 0.09 of a half width 0.34 × stick width; buttons Drift, Back, Nitro, Document,
  Recover, Coast. Holding Coast coasts; held past 1.55 s outside the inspection it brakes. Each button keeps the pointer that pressed it;
  pointer up, cancel and lost capture release it; focus loss clears everything.
- Countdown 3 s; GO opens the race clock. The test drive is 18 s with Cup handling and a scripted side impact at 6 s.
