## Backlog

- found: B09, the boat story blurb says "three laps" and the lock line says chapter 6 (it is 7); left for the promotion PR so the flag-off path stays unchanged here
- found: the v2 slice needs F's phone run (22zzszprotka2) before phase B

## Decisions

- none: dev-flag slice. The redesign's phase B PR will promote it to the default and record any change in ownership.

## Evidence

- Audit pass (Godot 4.7.2 headless): `check_boat_race: OK (the play: 439 checks)`. The v1 baseline (seed 1, autopilot) matches origin/main e00aada exactly: 83.810015 s and the same 31-sample ring order. 300 race frames add 0 objects in both, and static memory grows 2,552 B in v1 against 6,134 B in v2. A mutation that skipped the cleanup on elimination failed two lifecycle asserts. Draw-call probe (lavapipe, runtime city, 640x296, auto race): v1 108 calls (main 54, 2D 54), v2 115 calls (main 56, 2D 59). Verify: 22 steps PASS plus the architecture WARN that main already has.

- Added a headless v2 regression block to the existing boat-race check. It covers the grid, rocket start, tap duration, held input, the mid-burn trick, the energy cap, rival bonuses and pier contact.
- Launch the slice with `--boat-race=v2`.
- Before the audit edits, Godot 4.7.2 headless: `check_boat_race: OK (the play: 315 checks)`; v1 unchanged (careful line 83.8 s, 0 misses). Duel probe: Szymek within 20 m at line 288 in 9 of 10 seeds. Also green: architecture, boot, callcards, questbook, hud, sfx, sounds, first10, storyarc, stories, uikit, save, fixedfps, juice, messages, hints, settings, activity, camera.

### Part B

- The v2 overlay moves the early approach gates toward the baked centreline and adds an 18 m training ramp at sample 34. It reuses the ramp mesh and shows at most one pad. The Poniatowski fork replaces two gates with one and batches both openings into one mesh.
- Checked the original fork coordinates using the baked pier circles and the bilinear water raster. The 26 m wide opening has 8.29 m pier clearance and 63.75 m shore clearance. The 12 m narrow opening has 13.24 m pier clearance and 23.90 m shore clearance. The training landing samples had 63.75 m shore clearance.
- The HUD projects the next opening through the final camera and places a distance arrow clear of HUD panels when needed. The camera leads the boat's travel, using its unboosted top for speed zoom and capping separate nitro widening at 1.05×.
- Szymek's off-screen pacing starts at sample 260 and ends at 288. Both of his sprint charges have stern-light warnings. The result card shows the duel margin in seconds when both finish, with distance remaining while Szymek is still racing after the player.
- Added Godot checks for both openings, the shortcut award, one miss between openings, the training pad and its landing, guide placement, the sprint charges, and the autopilot and ten-seed duel probes. Built by Codex Sol; Claude fixed three parse errors (Access preload, two untyped bools, main.gd `top`), the chained-burn count (a buffered second burn now counts and punches) and check_camera's wiring text. Phone framing, the fork and ramp at speed, and the live duel spacing still need playtesting.
