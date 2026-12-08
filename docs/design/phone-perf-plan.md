<!-- Copy of the live plan doc https://claude.ai/artifact/B6xMTg1AEBjP4xBUj3DLwR (2026-12-07). The doc is the working copy; this file is the record. -->
# Around Warsaw: phone performance and optimization plan

2026-12-06 (saved 2026-12-07). Live doc: https://claude.ai/artifact/B6xMTg1AEBjP4xBUj3DLwR

## Summary

Both iPhones hold 60 fps at Auto, the Samsung A56 runs an uneven 43 fps, and the Nothing Phone runs 26 fps even at Low. Goals, in order:

1. **Every phone steady.** Nothing Phone to a steady 30 (today 25.8, 1% low 9.6); A56 stops stuttering (High at a paced 30, or Medium at 60).
2. **Memory and launch safe.** Launch peak and running memory far from what Android kills; time to city down from ~40 s (A56) and ~60 s (Nothing).
3. **It can't slide back.** Bench floors for every phone, CI counts draw calls and memory.

Quality plan rows 4-8 (frame target, live rescue, OBRAZ tab) are folded in.

## Measured on 6 December

`--bench`, Auto, day, clear, traffic Low, build with #1411 + #1413. No crashes or kills.

| Phone | Auto picked | Image | fps avg | 1% low | Frame | Draws | Tris | Memory |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| iPhone 16 Pro Max | Ultra | 1434x660 | 60.0 | 48.9 | 16.7 ms | 153 | 1.76 M | 446 MB + 733 MB video |
| iPhone 11 | High | 896x414 | 59.9 | 44.3 | 16.7 ms | 155 | 1.78 M | 443 MB + 626 MB video |
| Samsung A56 | High | 1170x540 | 43.0 | 18.8 | 23.7 ms (GPU 20.5) | 152 | 1.80 M | 2.08 GB (native 1.07, graphics 0.92) |
| Nothing Phone | Low | 800x360 | 25.8 | 9.6 | 38.6 ms (GPU 27, render CPU 26) | 116 | 1.10 M | 1.09 GB (native 0.87, graphics 0.13) |

- iPhones: done for now; iPhone 11 passes its floor (55/36). Mesh buffers 474 MB, the biggest memory item.
- A56: GPU-bound (20.5 ms vs 16.7 for 60); 70% of frames late; Auto's High is one step too rich for 60. Code notes record 58.6 fps for the A56 at High earlier: real slowdown or heat (single runs swing 3-5 fps).
- Nothing: GPU and CPU both over the 33 ms budget; Low is the bottom of the ladder.
- Memory flat over 10 minutes on both Androids (no leak).
- Launch peak 582 MB desktop (1,333 before #1411); ~6 s of launch is places built at launch (TD-32).
- iPhone 11 at old x1: 48.2 (20 Nov) -> 41.3 (27 Nov) -> 35.2 (6 Dec), draws flat. 7 Dec repeated alternating runs: the 5-6 Dec step was HEAT, not code (both builds ~40 -> ~35 as the phone warms); panes #1397 ruled out. 20 Nov vs 6 Dec re-measured alternating: 42.8/42.1/39.4 vs 40.4/36.0/34.7 = real drop ~3-5 fps (not 13), likely ~17% more triangles, no single culprit; iPhone 11 holds 60 at the players' image. All phone comparisons now use several alternating runs vs a reference.

Why the 4 Dec quality work (#1354, #1359, #1361) did not move these numbers: it chooses which level a phone gets (the Nothing now starts at Low), steps down on resume, and measures. It never made a level cheaper; that was rows 4-8, held for the device test.

## Work, ranked

| # | Work | Helps | Target | Effort | Guard |
| --- | --- | --- | --- | --- | --- |
| 0 | Measure before cutting: Nothing Low frame split on the slowest frames; A56 High paced 30 vs Medium 60 (bench is uncapped); panes on/off with `--gfx=panel_holes=false`; bisect the 20-27 Nov fill step on iPhone 11 at x1 | all | a cause per slow phone | S | paced bench mode logging missed refreshes |
| 1 | Fill cost found in item 0 (20-27 Nov step if confirmed; panes ruled out) | all, most A56 | A56 GPU -3 ms | M | draw-call and fill ratchet on fixed views |
| 2 | Cheaper Low for weak Androids: panes/props off or nearer, fewer street draws (116 -> 80-100 trial), lighter traffic | Nothing, weak Malis | steady 30, 1% low > 20 | L | Nothing floor at Low |
| 3 | Script rates on Low/Medium where item 0 shows scripts | Nothing, A56 | scripts < 11 ms on Low | M | per-system ms in bench log |
| 4 | Frame target and pacing (row 4): paced 30 on Android (Low already caps at 30: the Nothing's gap is cost per frame); iOS keeps display-driven 60; 40 only where the screen paces it | A56, Nothing | 1% low near average | M | paced bench mode |
| 5 | Auto ladder and live rescue (row 5), relative to the frame target, one rule with the 180 s verdict and resume logic; manual and bench exempt | all Android | no session stuck far under target | M | check_governor replays |
| 6 | Shadow pass: tree crowns out beyond short range (hypothesis) | A56, iPhones High+ | 1-2 ms if confirmed | S | shadow tris in bench log |
| 7 | Launch: bake TD-32 places; time cold launch to first drivable frame first | all | Nothing well under 60 s | M | time-to-city floor |
| 8 | Memory: renderer buffers per sector measured; compressed vertex storage for full-detail sectors (only far stand-ins use it; ground test saved ~27 MB); models: repeated parts (windows, balconies, panes) shared as one copied shape, plain far version of each detailed building; then per-sector budget every new model must fit; free far sectors on OS memory warning (TD-46) | all | measured, then budget | M | absolute per-sector budget |
| 9 | Launch: fewer scripts at start (263 scripts / 207k lines) | all | peak 582 -> < 450 MB | M | loadmemory budget |
| 10 | OBRAZ tab (row 6) | everyone | clearer settings | M | screenshots at iPhone 11 width |
| 11 | Flagship extras one at a time (row 8) | 16 Pro Max | richer at held 60 | M each | 16 Pro Max floor |

Astra (Codex) review reordered the draft: measure before cuts, fill bisect before draw-count targets, rescue relative to target, launch bake before lazy loading.

## Settings at Auto

| Phone class | Today | After |
| --- | --- | --- |
| iPhone 15/16 Pro | Ultra 60 | Ultra 60 + extras |
| iPhone 11-14 | High 60 | unchanged |
| A56 class (Xclipse 540, Adreno 7xx) | High unpaced 43 | High paced 30, or Medium 60 if it wins item 0 (F's pick) |
| Weak Mali / Nothing class | Low 26 | cheaper Low paced 30 |
| Far under target live | waits for next cold launch | steps down in session, slow recovery |

## Guards

- Bench floors for all 4 phones (uncapped regression floors): iPhone 11 55/36; 16 Pro Max Ultra 55/40; A56 High 38/15; Nothing Low 22/8.
- No silent passes: the weekly run requires a fresh result for every phone and level.
- Draw-call and fill ratchet in CI on fixed views (spawn, Palace, river, air).
- Absolute per-sector budget instead of +10% per PR.
- loadmemory budget 800 -> ~650 MB now, again after item 9.
- Android bench lines in a non-store test build.
- Weekly 4-phone run on the Mac, recorded in the decision log.

## Order

1. Guards and tools. 2. Item 0 (one Mac evening). 3. Item 1. 4. Items 2-3. 5. Items 4-5. 6. Item 6 if confirmed. 7. Items 7-9 (memory measuring + compressed storage, ~1 day, can run in parallel from step 2). 8. Items 10-11.
Estimate: ~6 working days with two parallel threads, ~9 with one; Nothing steady 30 in ~4.

Before the beta (F 7 Dec "do the musts"): merge #1411; release-build drive on the 4 phones. Worth it: A56 paced 30 at Auto, panes-off/30-cap trial on Low, bench floors.

## Decisions for F

- A56 at Auto: High paced 30 (recommended) or Medium 60.
- Nothing class: steady 30 at a cheaper Low (recommended) or 60 much plainer.
- Floors: fail (recommended) or warn.
