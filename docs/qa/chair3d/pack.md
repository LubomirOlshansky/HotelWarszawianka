# Circle Back pack check

```sh
godot --headless --path game --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --seeds=4
```

- `--rules=reference|v2` defaults to reference, with `standard` as an alias. Reference Quick runs the
  96 committed cases across seeds 2001–2016 and compares each selected group's means with the CSV.
  The limits are 2 percentage points for lap-two alone share, 0.30 s for finish and 0.25 for rank.
  V2 runs the current controller with independent streams and reports measurements for future tuning.
- `--level=intern|specialist|director` defaults to Specialist. It records the selected Cup level.
- `--policy=ordinary|drift|rc|all` defaults to all. `rc` is the fast pilot.
- `--duel=0|1|both` defaults to both wherever the suite includes challenger cases.
- `--suite=quick|tune|holdout` defaults to Quick. V2 uses `1 + ((17011 + 104729*i) % 1000000)` for
  each seed. Quick uses indices 0–3 and pairs the drift pilot with challengers. Tune uses indices
  0–63 without challengers. Holdout uses 64–191 with standard fields and 64–127 with challengers.
- `--seeds=N` limits each selected group's seed count, starting at its first seed.
  `--case=POLICY/SEED/DUEL` selects one case from that population, for example `--case=rc/2001/0`.
  An empty selection, invalid arguments, a missing or invalid reference fixture, or any rider
  unfinished after 165 seconds fails the check.

Player rank and the nearest progress gap are sampled when the player finishes. Finish-time gaps
use the completed field. Lap-two separation is the absolute difference in unwrapped progress,
with over 8 m counted as alone. The streak p90 is taken across each race's longest lap-two alone
streak. Event counts are per-Cup means for the full field, the player and the player's second lap.
Collision totals include rider bumps, wall bumps and furniture impacts. The paired notifications
for a rider bump count once. Document hits include landed hazards and successful Takeovers.
Player document hits count the ones the player received. Nitro expenditure counts the bars used
to start and extend a nitro boost.
