# What the 3D padel port teaches the Circle Back port

Written 2026-12-17 before any Circle Back code, from the Padel branch `claude/project-thread-cvp0wy`
at 3d914eacc (36 commits over origin/main, not merged; its worktree also holds uncommitted lesson
work that this note does not judge). Evidence read: the 36 commit messages and the diffs named below,
`build/padel3d-ref/REPORT-{camera,hud,sim}.md`, Astra's critique `build/padel3d-out/astra/run/out-main.md`
(20 findings), the Padel change note, the side-by-side and uncut films (contact sheets at 1 frame per
5 s, then the DESKA side-by-side at 1x), and the Padel memory notes. The seven Padel checks were rerun
on a clean detached copy of 3d914eacc (results in the last column of table 2).

Evidence gaps: there was no Autopilot run on Padel and no phone run yet, so every touch-latency,
heat and memory-on-device statement below is unverified. The films are 8 fps captures in places
(Astra's note), so microstutter cannot be judged from them.

## 1. The three most expensive rework loops, and where Circle Back catches them

| # | Loop in Padel | Cost | Found | Chair: caught at |
| --- | --- | --- | --- | --- |
| A | **Clock and frame-rate coupling.** The contact forecast copied the match and ran it ahead in one go (up to 77 ms, a hitch after every hit, f58e8c74d: 520 lines of match_sim rewritten); the engine's physics interpolation smoothed poses the match had already blended (8bfc94d31); the check's test player rested in frames, so it played differently at 30 and 60 fps (461df08c5). | 3 commits, one a rewrite of the core | phase 3 to 7, by eye in films and by Astra | Day one, before any scene: `check_chair3d_clock` replays the same timestamped actions at 30, 60, 120 fps and with uneven and dropped frames, pause and resume, and demands identical sim state. The sim has no forecasts that copy the race. |
| B | **Lifecycle and settlement.** Leaving on the last point card lost the win; replay after the finish stuck; both courts shared one saved match; the last release served again in a rematch; pause kept a finger on the HUD. All found together by the outside critique at the very end (c0a1e49c2, 15 files). | One large late fix, still not phone-tested | last phase, by Astra | Before the menus: `check_chair3d_flow` drives the host contract (GO consumes the slot, a finish books once even on an immediate exit, replay reads a snapshot, every pointer released on every screen change, records keyed by mode) with a stub race, then again with the real one. |
| C | **Rhythm with a person on court.** Computer-only rallies matched the original within 20 %, so every check passed, but a steady human hand got rallies a quarter shorter and fewer glass balls (change note: 7.9/11.8/14.5 against 10.9/16.4/18.6). Two rounds of AI work (990a47c01, e6a36af27) did not close it; still open. | 2 commits, open | phase 6, after the AI was "done" | Before AI tuning: the pack check measures lap-two separation, gaps, contacts and passes for **three driving policies**, not only the bots among themselves, against the reference's 96 paired cups (`check_chair3d_pack`). |

## 2. Findings, decisions and the test that guards each

Status column: what is true at Padel HEAD 3d914eacc. Result column: filled in at the end of the
Circle Back work with the measured outcome of the named test.

| # | Padel evidence | What worked or broke, root cause | Found | Status at HEAD | Circle Back decision | Test | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | REPORT-camera: 14,589 frames, 9 anchors, worst 0.000601 px | Fitting the camera to recorded matrices gave an exact follow camera. But it says nothing about play. | phase 2 | worked | Fit the chase camera from recorded reference poses; keep projection, free-input and interaction suites apart. | `check_chair3d_camera` (projection), `check_chair3d_sim` (free input), `check_chair3d_pack` (interaction) | see §3 |
| P2 | Change note and Astra 09: shorter human rallies, fewer glass returns while AI-only averages matched | Averages over the bots hid the human case. Root cause still uncertain (Astra). | phase 6 | open | Measure lap-two time alone within 8 m, gaps, passes, contacts per policy; never accept on averages or screenshots. | `check_chair3d_pack` | see §3 |
| P3 | f58e8c74d: contact forecast copied the match (77 ms) | A presentation query ran the simulation. | phase 3 | fixed | The sim exposes state only; no presentation query steps or copies it. | `check_chair3d_clock` (step cost p99.9) | see §3 |
| P4 | 8bfc94d31: engine physics interpolation on top of the match's own blend | Two owners of interpolation, poses a tick late. | phase 3 | fixed | One owner: the race view blends the last two ticks; `physics_interpolation_mode` off on the race root; camera, rider and props read the same blended pose. | `check_chair3d_clock` (one-pose test) | see §3 |
| P5 | 461df08c5: test player rested in frames | Test driver tied to render rate. | phase 7 | fixed | Every automated driver (bots, test pilots, Autopilot start) decides in sim ticks. | `check_chair3d_clock` | see §3 |
| P6 | e0a8bae1e: seeded playtest start that waits for input | Needed for Autopilot; came last. | phase 7 | fixed | `--chairs3d=play:seed:N` from the first playable build: menu waits for a person, no pilot. | `check_chair3d_flow` (start waits) | see §3 |
| P7 | Astra 01, c0a1e49c2: booking waited ~4 s after the last point | Settlement tied to presentation. | end | fixed | Book on the finish-line crossing tick, once, before any overlay; immediate exit and backgrounding book the same result. | `check_chair3d_flow` | see §3 |
| P8 | Astra 02: replay shortcut during `over` stuck the match | Replay could start from live state. | end | fixed | Replay reads a frozen snapshot; it cannot touch settlement. | `check_chair3d_flow` | see §3 |
| P9 | Astra 03: both courts shared one 3D checkpoint | Saves not keyed by mode. | end | fixed | Pixel and 3D saves, records and ghosts in separate keys, 3D keyed by rules, track and tuning revision. | `check_chair3d_flow` (save isolation) | see §3 |
| P10 | Astra 04: rematch accepted the last release as a new serve | Input sequence survived reset. | end | fixed | Every transition clears held actions and edges; a release never becomes a press on the next screen. | `check_chair3d_controls` | see §3 |
| P11 | Astra 05: HUD kept pointer ownership across pause | Two pointer owners (HUD and controls). | end | fixed | One pointer table; focus loss, pause and screen change release every pointer. | `check_chair3d_controls` | see §3 |
| P12 | Astra 13: swipe power depended on render frames | Gesture timing by frames. | end | open in Padel | No gesture on the chair HUD reads frame count; hold times are sim ticks. | `check_chair3d_controls` | see §3 |
| P13 | Astra 16: walls drawn higher than the ball met them | Visible and physical geometry from two sources. | end | fixed | Panels, doors and desks built from the same definition the sim collides with. | `check_chair3d_geometry` | see §3 |
| P14 | 1268806fc: 190 MB kept after a court visit, 28 MB after the fix | Font sizes tried in a loop filled the glyph cache. | end | fixed | Labels measured once; one atlas for screens, signs and badges; ten-visit retained-memory bound. | `check_chair3d_memory` | see §3 |
| P15 | Padel memory: seven checks joined verify.sh only in phase 6 | Checks outside the gate do not run. | phase 6 | fixed | Every chair check joins verify.sh and ci_steps the commit it is written. | verify step list | see §3 |
| P16 | Astra 12: sound resumed while muted after pause | Audio state not owned by the pause. | end | fixed | Pause owns audio: active voices stop on mute, replay audio is separate. | `check_chair3d_flow` (audio on pause) | see §3 |
| P17 | Astra 18: HUD timers ran while paused | Presentation timers outside the sim clock. | end | open in Padel | HUD timers read sim time or freeze with it. | `check_chair3d_clock` | see §3 |
| P19 | Rerun of check_padel3d_camera on a clean copy of 3d914eacc: `SKIP Competitive-844 (no local recording)` then `OK` | The recordings live in the gitignored kit, so on a clean checkout (and in CI) the camera check measures nothing and still prints OK. | today, by this rerun | open | A chair check whose fixtures are missing fails loudly, or prints SKIP and exits non-zero outside dev runs; fixtures the check needs (trace excerpts, measured layout) are generated into a small committed file, the large traces stay outside res://. | `check_chair3d_sim` (fixture guard) | see §3 |
| P20 | Circle Back's own pack check (2026-12-17): 90 of 96 paired cups identical to the original, 6 split late on lap three | A V8 race and a Godot race round sin, cos, exp and atan2 differently in the last bit (V8's own maths against Apple's libm: 4 to 18 % of arguments, measured on 200 000), and contact multiplies one bit at tick 12 into another order by lap three. A port of fdlibm was tried and dropped: V8 takes sin and cos from glibc, so only a port of that would match, and nothing needs it. Found by this check, before any playtest. | Circle Back phase 2 | closed (by decision) | Parity is judged where it means something: recordings within 5 cm and 0.1 m/s, the pack by its distributions, never by single long races. Ghosts are 24 Hz samples, so a device's own rounding never reaches another player's ghost. | `check_chair3d_pack` (group means within margin; single races reported) | see §3 |
| P18 | Memory note: measure the running original first; 200 samples misled, 600 were needed | Small samples misled the AI tuning. | phase 6 | lesson | Pack measurements use the 16 paired seeds per policy and report medians and tails. | `check_chair3d_pack` | see §3 |

Rerun on a clean detached copy of 3d914eacc (2026-12-17 23:20): padel_door OK (both courts left
21.5 MB behind after ten visits), padel3d sim, athletes, controls, menus, flow OK; camera OK with
Competitive-844 skipped for want of the recording (finding P19).

## 3. Results

Filled in as the named checks run on the Circle Back branch (worktree build/chair3d-wt).

| Check | Result (2026-12-17) | Findings it guards |
| --- | --- | --- |
| `check_chair3d_sim` | All 14 recordings replay tick for tick; worst position error 4.2e-5 m (executive, 62.07 s), field snapshots and event order match; the seven spec probes pass. | P2, P5, P19 |
| `check_chair3d_clock` | The same stamped script gives one race at 30, 60, 120 fps, uneven frames, dropped frames and a pause (615 events each). It found a real bug on the way: a control stamped exactly on a tick boundary was applied one tick late at some frame rates; the clock now stamps with `horizon()`. Tick cost of eight chairs on the Mac: p50 0.35 ms, p99.9 0.51 ms. | P1, P3, P5, P6 |
| `check_chair3d_pack` | Lap-two pack, 16 seeds × 2 rules × 3 pilots against the original's CSV: alone share rc 96.2/91.4 %, drift 28.6/27.5 %, ordinary 54.8/60.5 % (identical to the original's table); finish and rank means identical; 6 of 96 single races split late (P20). | P2, P18, P20 |

