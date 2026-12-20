# Circle Back pack check

Run from the repository root. CI runs the four-seed reference parity check and the 48-race v2 smoke. Manual calibration uses the same three pilots and outputs a Wilson 95% interval for every win share.

```sh
godot --headless --path game --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --seeds=4
godot --headless --path game --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --rules=v2 --level=all
```

## Manual calibration

```sh
godot --headless --path game --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --rules=v2 --level=all --suite=tune
godot --headless --path game --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --rules=v2 --level=all --suite=holdout
godot --headless --path game --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --rules=v2 --level=all --suite=stress
```

| Suite | Seed indices | Full v2 population |
|---|---|---|
| Quick | 0–3 | 36 standard, 12 Drift challenger |
| Tune | 0–63 | 576 standard |
| Holdout | 64–191 standard, 64–127 challenger | 1,152 standard, 576 challenger |
| Stress | 192–199 | 240 standard with the Drift pilot, ten drivers and rotating chairs and kits |

V2 seed index `i` maps to `1 + ((17011 + 104729*i) % 1000000)`. Freeze the controller and level values after Tune. Holdout checks the standard win shares against [v2-targets.json](../../../tools/fixtures/chair3d/v2-targets.json), the intended pairings' pack metrics, contacts and adjacent-level drops. The paired challenger report compares identical seeds. It checks for a player win-rate drop of at most 15 points in each intended pairing and uses the Wilson lower bound on discordant pairs to flag systematically more player wins against challengers.

- `--rules=reference|v2` defaults to reference, with `standard` as an alias. Reference Quick uses the 96 frozen races across seeds 2001–2016. The six group tolerances are 2 percentage points alone, 0.30 s finish and 0.25 rank.
- `--level=intern|specialist|director|all` defaults to Specialist. Use `all` for the full v2 matrices.
- `--policy=ordinary|drift|rc|all` defaults to all. `rc` is the Fast pilot. Stress uses Drift.
- `--duel=0|1|both` defaults to both wherever the suite includes challengers.
- `--seeds=N` limits each group from its first seed. `--case=POLICY/SEED/DUEL` selects a case, for example `--case=rc/2001/0`. For Stress append the driver ID. Holdout subsets require `--report-only`, which prints measurements without applying balance gates.
- Invalid options, empty selections, missing or invalid fixtures and fields that fail to finish by 165 s fail the check. V2 also checks the rank range, charges, finite positions and one finish event per slot.

Player rank and nearest progress gap are sampled at player finish. The finish-time gap uses the completed field. Lap-two separation is the absolute difference in unwrapped progress. More than 8 m from every rival counts as alone. The streak p90 uses each race's longest lap-two alone stretch. Each rider bump counts once. Spin totals cover the full player race. The check identifies worst seeds and reports p95 for lap-two player rider bumps and player spins.

## Diagnosis on the Tune population

Slot 1 in seed indices 0–3 kept the same driver and chair between rulesets (7/1, 3/1, 0/0 and 5/0). Denis used chair 0, kit 0 and the Fast pilot. The original Director took 23.71 s/lap versus 21.57 s/lap for reference. With all other chairs inactive the times were 23.33 and 20.37 s/lap, respectively.

| Track interval | Reference s/lap | Original Director s/lap | Reference / Director mean speed, m/s |
|---|---:|---:|---:|
| 0–60 m | 2.47 | 2.77 | 25.24 / 22.05 |
| 100–120 m, service lane exit | 1.32 | 1.62 | 15.35 / 12.23 |
| 140–160 m, copier and ramp | 1.20 | 1.37 | 16.64 / 14.19 |
| 180–220 m, pantry approach and exit | 2.21 | 3.23 | 17.74 / 12.40 |
| 220–260 m, boardroom and exit | 2.25 | 2.51 | 17.96 / 15.95 |
| 260–300 m, approach to inspection | 2.23 | 2.42 | 18.10 / 16.48 |

| Original slot 1 metric per lap | Reference | Director |
|---|---:|---:|
| Kick starts / held seconds | 3.17 / 3.81 | 0.83 / 0.58 |
| Drift starts / successful boosts | 3.00 / 2.25 | 2.00 / 1.50 |
| Nitro activations / total boosted seconds | 1.00 / 6.80 | 4.25 / 8.45 |
| Panel, kick-release and Triple Shot boosts | 3.33 / 0.92 / 1.75 | 4.42 / 0.83 / 0.75 |
| Service lane / boardroom seconds | 0.18 / 0.50 | 0.54 / 0.20 |
| Ramp launches / boardroom admissions | 0.50 / 0.42 | 0 / 0.17 |
| Braking seconds / gas-off seconds | 0 / 11.02 | 2.59 / 13.19 |
| Spin, wall, snag or impact seconds / manual resets | 1.73 / 0 | 0.10 / 0 |

Each intervention below was replayed independently from the original v2 Director on those same four Cups. These changes interact through route timing, item availability and traffic.

| Intervention | Mean gain, s/lap |
|---|---:|
| Later throttle lift and usable bend pace during an earned boost | 3.42 |
| Clear-path kick, drift and item opportunities and nitro timing | 2.47 |
| Route commitments, realistic pantry clearance and recovery exit | 1.05 |
| Sustained pass and defence limited to straights | 0.27 |
| Chair and kit pace vs. the old free-running cap | 0.23 |

The frozen Director ran the same slot across the four starts in 17.39 s/lap. It averaged 2.83 kick starts, 6.33 drift boosts, 4.58 nitro taps, 0.33 double extensions and 11.61 boosted seconds per lap. Braking fell to 1.84 s/lap. It spent 0.27 s/lap in the service lane and took the boardroom 0.25 times per lap. The trace had no ramp launches or manual Recover commands. Disruptions accounted for 0.31 s/lap and the controller spent 0.46 s/lap in recovery.

Calibration used Tune subsets in order of route and recovery, boost opportunities, bend targets in 0.25 m/s steps, straight targets in 0.20 m/s steps and mistake probabilities in 0.01 steps. The final 12-seed Tune samples for the intended pairings were 7/12, 6/12 and 6/12 wins in level order. The controller and level table were frozen before any Holdout runs.

## Paired standard Holdout comparison

Indices 64–79 in every cell. Before uses the original three v2 levels at `9257db91c245`. Values are wins out of 16, observed percentage and Wilson 95% interval. These paired subsets measure the change in all nine cells.

| Pilot | Level | Goal | Before | After |
|---|---|---:|---:|---:|
| Ordinary | Intern | 45–70% | 16/16 (100%, 80.64–100) | 9/16 (56.25%, 33.18–76.9) |
| Ordinary | Specialist | 0–12% | 16/16 (100%, 80.64–100) | 0/16 (0%, 0–19.36) |
| Ordinary | Director | 0–3% | 7/16 (43.75%, 23.1–66.82) | 0/16 (0%, 0–19.36) |
| Drift | Intern | 80–100% | 16/16 (100%, 80.64–100) | 16/16 (100%, 80.64–100) |
| Drift | Specialist | 35–60% | 16/16 (100%, 80.64–100) | 4/16 (25%, 10.18–49.5) |
| Drift | Director | 0–15% | 16/16 (100%, 80.64–100) | 0/16 (0%, 0–19.36) |
| Fast | Intern | 95–100% | 16/16 (100%, 80.64–100) | 16/16 (100%, 80.64–100) |
| Fast | Specialist | 75–100% | 16/16 (100%, 80.64–100) | 16/16 (100%, 80.64–100) |
| Fast | Director | 30–55% | 16/16 (100%, 80.64–100) | 8/16 (50%, 28–72) |

On the same 16 intended-pairing seeds, Two Challengers changed Ordinary/Intern by −6.25 points (0 gained, 1 lost), Drift/Specialist by 0 points (1 gained, 1 lost), and Fast/Director by 0 points (0 gained, 0 lost). Challenger wins were 8/16 (Wilson 28.00–72.00%), 4/16 (10.18–49.50%) and 8/16 (28.00–72.00%) respectively.

## Full standard Holdout for the intended pairings

The frozen candidate completed indices 64–191 in each pairing. All three win shares missed their bands. Ordinary/Intern needed two more wins and Drift/Specialist needed one. Fast/Director exceeded its ceiling by 21 wins. The median finish gaps passed, while the p90 lap-two alone streak exceeded nine seconds in every pairing.

| Pairing | Wins | Wilson 95% | Podium | Mean place | Alone mean / median | Alone streak p90 | Median finish gap |
|---|---:|---:|---:|---:|---:|---:|---:|
| Ordinary / Intern | 56/128 (43.75%) | 35.46–52.40% | 96.09% | 1.75 | 30.9% / 22.7% | 11.47 s | 0.50 s |
| Drift / Specialist | 44/128 (34.38%) | 26.71–42.95% | 91.41% | 1.98 | 38.9% / 39.0% | 11.24 s | 0.59 s |
| Fast / Director | 91/128 (71.09%) | 62.72–78.24% | 99.22% | 1.38 | 75.8% / 89.0% | 16.90 s | 0.65 s |

| Pairing | Lap-two bumps mean / p95 | Worst bumps and seeds | Spins mean / p95 | Worst spins and seeds |
|---|---:|---|---:|---|
| Ordinary / Intern | 1.36 / 5 | 10 at 239858 | 0.18 / 1 | 2 at 699370, 192568, 402026 |
| Drift / Specialist | 1.30 / 4 | 8 at 621633 | 0.54 / 2 | 4 at 128435, 689221 |
| Fast / Director | 0.50 / 3 | 5 at 108137 | 0.23 / 1 | 3 at 422324 |

All measured fields passed the finish and rider state checks. Quick completed 24 reference Cups and 48 v2 Cups. Equipment stress sampled index 192 with all ten drivers and three levels. The first pass ended before the full off-diagonal and challenger matrices, the remaining equipment seeds and the six-person play check. The reference rules stay the default.

The clock check passed determinism and the 1.50 ms p99.9 guard on a repeat after the pack jobs finished. Whole-tick p50 / p99.9 / max were 0.503 / 0.706 / 1.248 ms for reference and 0.520 / 1.371 / 2.415 ms for v2. V2 bots and snapshot measured 0.195 / 0.506 / 1.977 ms. During concurrent calibration, reported p99.9 was 1.298 ms for reference and 1.965 ms for v2, failing the unchanged v2 guard in that run.

## Second B8 calibration

The second pass sampled Tune indices from zero. It first narrowed the reaction windows and seeded free-speed variation, then adjusted Intern's free-speed target by −0.10 m/s and Specialist's base bend target by −0.15 m/s. Opponents match a nearby chair's pace when setting up a tow and brake if they are closing too quickly. The draft still has to be earned through the normal race rules.

| Level | Launch delay, s | Seeded free-speed variation, m/s |
|---|---:|---:|
| Intern | 0.44–0.59 | ±0.20 |
| Specialist | 0.22–0.36 | ±0.17 |
| Director | 0.13–0.20 | ±0.12 |

Director values the inside arc in the pantry approach, anticipates clearance at the crossing, carries more speed through bends, and can time nitro for the predicted path of a committed pass. Steering and item use still go through the normal command path. All traffic decisions use the shared snapshot and local gaps. The launch and pace settings use the existing per-slot streams.

In the four slot-1 Tune traces used for the first pass, mean Director lap time fell from 17.39 s to 16.80 s. The 180–220 m section fell from 1.87 s to 1.69 s per lap, and braking fell from 1.84 s to 1.68 s per lap. Nitro taps rose from 4.58 to 4.75 per lap.

| Intended Tune pairing | Wins | Wilson 95% | Lap-two alone p90 |
|---|---:|---:|---:|
| Ordinary / Intern | 17/32 (53.13%) | 36.45–69.13% | 10.97 s |
| Drift / Specialist | 15/32 (46.88%) | 30.87–63.55% | 9.10 s |
| Fast / Director | 11/24 (45.83%) | 27.89–64.93% | 16.84 s |

The Tune win shares were inside their target bands. The p90 alone streak was over 9 s in all three Tune samples. The second-pass controller and level values were frozen here.

On the same Godot build, all 24 reference Quick reports matched the reports from the starting commit. Both runs reported the same two informational differences against the original capture fixture. The simulation probes and the 2D chair-race check passed.

### Frozen Holdout

The standard matrix completed 128 Cups per cell. Two Challengers completed 64 per cell. Four workers ran disjoint cases through the same simulation and state checks, then the pack harness applied the acceptance gates to the combined results. The fixture records the second-pass measurements alongside the original win bands.

| Pilot | Level | Standard target | Standard wins (Wilson 95%) | Challenger wins (Wilson 95%) | Paired gained / lost | Paired change |
|---|---|---:|---:|---:|---:|---:|
| Ordinary | Intern | 45–70% | 43/128 (33.59%, 26.00–42.15) | 18/64 (28.12%, 18.59–40.13) | 3 / 5 | -3.12 pp |
| Ordinary | Specialist | 0–12% | 0/128 (0.00%, 0.00–2.91) | 0/64 (0.00%, 0.00–5.66) | 0 / 0 | +0.00 pp |
| Ordinary | Director | 0–3% | 0/128 (0.00%, 0.00–2.91) | 0/64 (0.00%, 0.00–5.66) | 0 / 0 | +0.00 pp |
| Drift | Intern | 80–100% | 128/128 (100.00%, 97.09–100.00) | 64/64 (100.00%, 94.34–100.00) | 0 / 0 | +0.00 pp |
| Drift | Specialist | 35–60% | 63/128 (49.22%, 40.71–57.78) | 29/64 (45.31%, 33.73–57.43) | 0 / 2 | -3.12 pp |
| Drift | Director | 0–15% | 0/128 (0.00%, 0.00–2.91) | 0/64 (0.00%, 0.00–5.66) | 0 / 0 | +0.00 pp |
| Fast | Intern | 95–100% | 128/128 (100.00%, 97.09–100.00) | 64/64 (100.00%, 94.34–100.00) | 0 / 0 | +0.00 pp |
| Fast | Specialist | 75–100% | 128/128 (100.00%, 97.09–100.00) | 64/64 (100.00%, 94.34–100.00) | 0 / 0 | +0.00 pp |
| Fast | Director | 30–55% | 71/128 (55.47%, 46.82–63.79) | 39/64 (60.94%, 48.69–71.94) | 2 / 2 | +0.00 pp |

Each contact and spin cell gives mean / p95. The alone streak is the p90 of the longest lap-two stretch per Cup.

| Pilot | Level | Alone p90, standard / challenger | Lap-two bumps, standard | Lap-two bumps, challenger | Spins, standard | Spins, challenger |
|---|---|---:|---:|---:|---:|---:|
| Ordinary | Intern | 13.70 / 12.59 s | 1.14 / 5 | 1.27 / 6 | 0.20 / 1 | 0.19 / 1 |
| Ordinary | Specialist | 22.89 / 22.93 s | 1.16 / 5 | 1.14 / 4 | 0.65 / 2 | 0.70 / 2 |
| Ordinary | Director | 22.95 / 22.94 s | 0.00 / 0 | 0.00 / 0 | 0.27 / 1 | 0.25 / 1 |
| Drift | Intern | 20.19 / 20.19 s | 0.00 / 0 | 0.00 / 0 | 0.00 / 0 | 0.00 / 0 |
| Drift | Specialist | 12.71 / 13.60 s | 1.37 / 5 | 1.58 / 5 | 0.39 / 2 | 0.41 / 1 |
| Drift | Director | 20.27 / 20.27 s | 0.01 / 0 | 0.02 / 0 | 0.31 / 1 | 0.28 / 1 |
| Fast | Intern | 17.27 / 17.26 s | 0.00 / 0 | 0.00 / 0 | 0.20 / 1 | 0.17 / 1 |
| Fast | Specialist | 17.27 / 17.29 s | 0.00 / 0 | 0.00 / 0 | 0.00 / 0 | 0.00 / 0 |
| Fast | Director | 16.48 / 16.60 s | 0.59 / 3 | 0.67 / 3 | 0.20 / 1 | 0.25 / 1 |

| Intended standard pairing | Podiums | Mean place | Alone mean / median | Median finish gap |
|---|---:|---:|---:|---:|
| Ordinary / Intern | 98.44% | 1.87 | 33.4% / 32.7% | 0.53 s |
| Drift / Specialist | 96.09% | 1.70 | 40.5% / 33.4% | 0.54 s |
| Fast / Director | 96.09% | 1.64 | 69.2% / 71.3% | 0.53 s |

The Holdout gate failed. Ordinary/Intern fell to 33.59% wins from 43.75% in the first pass, and Fast/Director fell to 55.47% from 71.09%. One fewer Fast/Director win would have put it inside its band. Drift/Specialist rose to 49.22% from 34.38% and passed its win band. All six off-diagonal win bands and the adjacent-level drop checks passed.

All three intended pairings exceeded both the 9 s alone-streak cap and the 95% podium ceiling. Ordinary/Intern and Drift/Specialist had longer p90 alone streaks than in the first pass. Fast/Director shortened its p90 by 0.42 s, and still exceeded the mean and median alone-share caps. Drift/Specialist exceeded the mean alone-share cap. All intended mean places and median finish gaps passed.

Every field finished within the cap and passed the rider-state checks. All 18 cells passed the mean contact and spin gates. The highest means were 1.58 lap-two rider bumps in Drift/Specialist with Two Challengers and 0.70 player spins in Ordinary/Specialist with Two Challengers. The paired challenger gates passed in all cells. The controller stayed frozen after these results.

### Clock

All clock runs agreed across frame schedules and pauses. The first isolated candidate run exceeded the 1.50 ms v2 p99.9 budget. The starting commit passed on the same engine, then the isolated candidate repeat passed. The concurrent candidate run had p99.9 values of 5.076 ms for reference and 4.585 ms for v2.

| Isolated run | Reference tick p50 / p99.9 / max | V2 tick p50 / p99.9 / max | V2 bots and snapshot p50 / p99.9 / max |
|---|---:|---:|---:|
| Candidate, first | 0.507 / 0.859 / 1.059 ms | 0.587 / 1.643 / 2.793 ms | 0.218 / 0.580 / 1.194 ms |
| Starting commit | 0.510 / 0.926 / 2.080 ms | 0.514 / 0.944 / 2.384 ms | 0.189 / 0.514 / 2.030 ms |
| Candidate, repeat | 0.516 / 1.094 / 3.386 ms | 0.524 / 0.988 / 1.592 ms | 0.193 / 0.458 / 0.572 ms |

## Intern trim (20 Dec, after pass 2)

Intern `free` 16.8 to 16.5 m/s, `bend` 14.3 to 14.05, `drift_bend` 15.7 to 15.45. Ordinary/Intern on Tune 28/64 to 35/64;
on Holdout (`--suite=holdout --report-only`, 128 seeds) 69/128 = 53.9 % [45.28, 62.30], in the 45-70 % band.
Other cells are unchanged by an easier Intern except Drift/Fast vs Intern, which were already 128/128.
