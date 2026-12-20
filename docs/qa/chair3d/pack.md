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

V2 seed index `i` maps to `1 + ((17011 + 104729*i) % 1000000)`. Freeze the controller and level values after Tune. Holdout checks the standard win shares against [v2-targets.json](../../../tools/fixtures/chair3d/v2-targets.json), the intended pairings' pack metrics, contacts and adjacent-level drops. The paired challenger report compares identical seeds. It checks for a drop of at most 15 points in each intended pairing and uses the Wilson lower bound on discordant pairs to detect a systematic challenger advantage.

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

All measured fields passed the finish and rider state checks. Quick completed 24 reference Cups and 48 v2 Cups. Equipment stress sampled index 192 with all ten drivers and three levels. The 128-seed standard off-diagonal cells, 64-seed challenger matrix, remaining equipment seeds and six-person play check remain open. The reference rules stay the default.

The clock check passed determinism and the 1.50 ms p99.9 guard on a repeat after the pack jobs finished. Whole-tick p50 / p99.9 / max were 0.503 / 0.706 / 1.248 ms for reference and 0.520 / 1.371 / 2.415 ms for v2. V2 bots and snapshot measured 0.195 / 0.506 / 1.977 ms. During concurrent calibration, reported p99.9 was 1.298 ms for reference and 1.965 ms for v2, failing the unchanged v2 guard in that run.
