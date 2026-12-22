# Mirek's shop, part 1: build plan

22 December 2026. F chose "Better Mirek shop first", after build 22. Research:
[what players spend money on](../research/2026-12-22-shop-economy.md). The garage's new place is PR #1874, not this plan.
Reviewed by a second Opus 5.6 against the code the same day; its findings are worked in below (last section).

**Goal:** half of the players who open the shop buy something. **Measure:** the `garage` play-stats event (visit, then
upgrade or paint), builds that carry this against builds 21 and 22, for all visitors and for those with 100 zł or more.
So few players visit today (19) that this shows a direction, not proof.

## Rules for all steps

- Every purchase is **felt** (driving, pay) or **seen from above**. No new draw call for anything on the car.
- Nothing is sold that makes a job worse. Nothing owned is lost: old saves keep every car, part and look.
- Owners: numbers and rules `upgrades.gd`, money and the shop `garage.gd`, screen `garage_card.gd`, kept values
  `wallet.gd` (`tune` for levels, `keep` for the goal; no version bump), words `dialogue.json` group `garage`.
- Parody names only. Each step is one PR with its change note; checks extend `check_garage` and `check_car_balance`.

## Step 1. Tyres that turn the car, and job gear (2 days, built)

**Tyres.** Cause: `set_tuning` puts grip on how fast a slide dies (and on Realnie's slip limit); the turn the wheel asks
for comes from `turn_pull`, which no part touches.

- `PARTS` tyres gain `turn: [0.10, 0.15, 0.20]`; `stats()` returns `turn`; `set_tuning(top, pull, grip, high, turn)` keeps it
  as `turn_mult`; `_apply_handling` multiplies `turn_pull` by it, in Realnie and Classic. `turn_cap` and `pivot` stay, so
  parking and slow turns do not change. The first level is the biggest, because it is the first thing most players buy.
- Measured at 50 km/h, full lock: Realnie 15.4 → 12.6 → 12.0 → 11.5 m, Classic 10.7 → 9.8 → 9.3 → 9.0 m. Prices stay 100, 180, 280 zł.
- **Trap:** ŁUBER takes half a star above 19 m/s² sideways and a jar cracks above 14. A car that turns tighter reaches
  more, so it would cost stars. Both measures divide the sideways pull by the car's own turning (`feel.turn` × `turn_mult`).
  This also ends today's penalty on the Mjata.
- The drift stadium drives its own cars and the drag its own numbers: neither changes. Rivals do not change.
- Guard: `check_car_balance` drives the car round at 50 and 100 km/h in both physics; each level turns tighter, level 1 by
  at least 6 %, and the turn at 15 km/h is the same.

**Job gear.** A new kind `gear`, bought once, kept in `tune` as level 1, on the TUNING tab.

| Id | Name | Price | What it does |
| --- | --- | ---: | --- |
| `bag` | Torba termiczna / Warm bag | 80 | a kebab cools half as fast |
| `seat` | Fotel z autokaru / Coach seat | 150 | the first driving mistake of every ŁUBER ride costs no star |

- The cooling formula exists twice in `jobs.gd` (the tick and the hint). It becomes one function, which the bag halves.
- `check_garage` buys every thing on sale and fails if the money goes and nothing comes back.
- Guards: `check_side_jobs` (heat and hint with and without the bag), `check_rides` (first mistake free, second not).

## Step 2. "Saving for" (1 day)

- In the shop a thing you cannot afford has a dead button, "BRAKUJE 70 ZŁ". It becomes live: "ODKŁADAM · BRAKUJE 70 ZŁ" /
  "Save for it · 70 zł short". The tile gets a pin. One goal at a time, `keep.saving_for`.
- On the road nothing new stands on screen. For four seconds after each payment the money shows "Maluszek 180/250".
- When the goal is reached, and no story call waits: one toast, once, "Masz na Maluszka. Mirek czeka." Buying it, or buying it elsewhere, clears the goal.
- F's 300 zł rule for Mirek's own call and the guide stays.
- Guard: pick, pay, reach, buy, reload, a goal that no longer exists.

## Step 3. Maluszek (1.5 days)

- `maluszek`, 250 zł, class D, a parody of the tiny 1970s Polish city car: 3.05 m long, 1.38 m wide, rear engine.
- Drives: top 0.92, pull 0.86 (0-50 km/h must stay under 2.2 s), turn 1.25, steer 0.75, a high engine note. Slower than the hatch, turns much tighter.
- Body: a `SCULPT` table for Low and Medium, a detailed body for High and up, from photos of every side. At most 10,000 triangles.
- The Bolonez stays 300 zł. `recommendation()` keeps its 300 zł floor as its own constant and never names a car slower than the
  one on the road; `best_buy()` the same. The collision box stays the shared 4 m one, so it stops about 0.5 m short of a wall.
- Guards: class, length, width, triangles, tile on the card, `check_hud` at every phone size.

## Step 4. Roof loads (2 days)

- Four things for the roof, one worn at a time, bought once: taxi sign 40, Christmas tree 80, giant kebab 120, sofa 150 zł.
- Built into the body's one mesh, on a roof anchor per car. The Mjata carries them on the boot lid.
- `player_meshes` takes a `roof` id beside `wing`; the cache key includes it. `car.gd` builds meshes in three places and
  `car_stage.set_car` returns early when nothing it knows changed: all four take the roof.
- Worn is `keep.roof_on`. `choose_item` branches by kind: today every "switch" writes the car's id, which would lose the car.
- STYL becomes three across with 50 pt tiles. MOJE AUTO shows owned loads.
- Body patterns wait: they need decals fitted to each of the eight detailed bodies.
- Guards: each load on each car sits on the body, stays under the width limit and adds no surface.

## Step 5. Test drives, then cars in the yard (3 days, after PR #1874 merges)

- **Test drive first**, as an activity of the kit: "JAZDA PRÓBNA" on a car you do not own and that is not retired, 60 seconds
  from `WM_WAY_OUT` with your own parts on it, then back to the lift with the screen open on that car.
- The wallet keeps the owned car the whole time, so a closed app never keeps or loses a car.
- **Then the yard.** The four cars there are part of the building's baked mesh. Real prices on their boards are cheap; cars that
  change with what you own need them taken out of the bake and drawn at run time, with a bench. That waits for the boards' effect.

## Order and risks

1 → 2 → 4 → 3 → 5: roof loads before the Maluszek, because they are cheaper to build and seen by more players. Steps 1 and 2 touch `car.gd`, `jobs.gd` and `hud.gd`, which open PRs also change (#1862, #1864, #1866,
#1876), so each step starts from main on its day. What only the phone can show: whether the first tyre level is felt.

## What the review changed

Tyres front-loaded and tested in Realnie; the comfort measure uses the car's whole turning; the seat forgives a mistake
instead of moving limits that Realnie never reaches; the bag is cheaper and stronger; roof loads get their own branch in
`choose_item`; the Maluszek's pull rose to pass the launch limit; test drives split from the yard; about 9.5 days, not 8.
