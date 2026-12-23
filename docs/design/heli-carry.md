# Helicopter carries: the shared rope, and Mućka the cow

F's pick of 2026-12-23 ("Cow, then footballer"; ideas and research: the "Helicopter missions" page).
This is the build plan: the shared kit first, tried on the TESŁO tow, then the cow. The footballer and the
grand piano reuse the kit in their own pull requests.

## The rule behind it

Flying stays as easy as it is. The skill is in the load: smooth, quick, well placed. Finishing always
pays, time never fails a run, and nothing changes in free flight.

## 1. The kit: `game/scripts/sling.gd`

One node (the rope's mesh) an activity adds and calls `step(dt, hook, hook velocity, ring, radius)` on.

| Part | Rule |
| --- | --- |
| Swing | ev_tow.gd's `swing_step`, `swing_angle`, `can_hook`, `is_wall`, moved with a `tall` argument in place of the car's `SIZE.y`. No second copy stays in ev_tow.gd. |
| Rope colour | green under 0.45 rad, yellow, red over 0.6; back only 0.03 under a line. At full loaded speed the air alone holds the rope at 0.4, so a steady flight is green. Three shared meshes swapped, one draw call. |
| Churn | seconds of swinging, 0 at the yellow line, 1 a second at the red one, at most 2. The first 4 s after the hook and the lowering never count. Under 5 is a careful flight. |
| Lowering | over the mission's own ring, under 5 m/s, the ROPE pays out (6 m/s, to 45 m) until the load stands. The helicopter keeps its height: F's build 21 complaint was "it keeps wanting to land", and this cannot do it. Flying off winds the rope in. ▼ works as before. |
| Stars | finish (always) + careful + quick, "★★☆" on the result card. |

Measured on the real helicopter over 3.4 km: full speed eased off over 5 s = churn 2, a dead stop = 6,
turning all the way = 18 to 25, 131 s at best.

## 2. The cow: `game/scripts/cow_lift.gd` (story `cow`, an activity of the kit)

1. **Start.** KROWA 2.0's founder, Sylwia, phones by the pacer's clock, or the player meets her at the bar on
   Żelazna, or picks it in QUESTS. Only once the helicopter is open (as Bartek's chapter).
2. **The ask.** The bar's sign promises milk straight from the cow. An inspector comes today to see the
   cow. There is no cow: Mućka is on the Poniatówka beach and is not coming on foot.
3. **Pickup.** The helicopter takes off, the ring is on the sand (1234, -330), Mućka lies on a towel with
   sunglasses. The tow's own hook rule: low and slow over her for 0.8 s.
4. **The flight**, 3.4 km over the river, past the Palace, about 2 minutes. She hangs in a padded harness,
   legs paddling, chewing. The status bar fills with the churn: MLEKO, then ŚMIETANKA (5), then MASŁO (20).
   She and Sylwia talk; a wild swing has its own lines. She is never hurt or scared.
5. **Set-down** in the ring in front of the bar, on the lane by the kerb. An invisible parked car holds
   that lane (the tow's `_hold_lane`), so traffic queues behind a cow.
6. **Result.** Milk 320 zł, cream 270, butter 220, +60 under 170 s, 30 respect. Three stars = gold.
   The best stars are kept (`wallet.keep` "cow_stars") for the later hard version.

Drawn only on a run: six parts in the shared actor material (body with harness, head, jaw, two leg pairs,
tail), the beach towel, the rope and the ring.

## 3. Where it plugs in

- `activity.gd`: `carrying()` (false) beside `grounded()`, and `activities.gd` `carrying()` asks the
  running one; main.gd's landing block and its toast ask that instead of `ev_tow`.
- Clock and hours in `pacing.json` "cow_lift"; words in `dialogue.json` group "cow_lift"; questline through
  `story_def`; `quest_book.gd` icon row; flags `--cow=call|meet|carry|0`, `--cow-log`.
- Checks: `check_sling.gd` (the rules, the real helicopter's flights, winch only in the ring, helicopter
  height untouched, walls) and `check_cow_lift.gd` (the whole run on the fakes; pickup and drop on the real
  map: dry, flat, clear of roofs). `check_ev_tow.gd` keeps its cases on the moved rules.

## 4. Order

1. `sling.gd` and its check. 2. ev_tow.gd onto it, once its two open changes are in main; stars, colour and
lowering there. That is the first pull request. 3. The cow, second pull request.

## Only the phone can show

How the swing feels under the thumb, and whether the rope's colour reads in sun.
