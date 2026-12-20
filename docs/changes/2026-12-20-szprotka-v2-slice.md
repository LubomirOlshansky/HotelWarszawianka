- Try sharper steering, two earnable nitro charges and airborne spins in the experimental Szprotka race.
- Take an early training jump and choose either opening under Poniatowski in experimental Szprotka. The gold shortcut earns a full charge. Follow the gate guide and race Szymek head-to-head out of the last bridge.

## Backlog

- fixed: B09, the boat race blurb and its story chapter number.

## Evidence

- Added a headless v2 regression block to the existing boat-race check. It covers the grid, rocket start, tap duration, held input, the mid-burn trick, the energy cap, rival bonuses and pier contact.
- Launch the slice with `--boat-race=v2`.
- Architecture, change-note, bilingual data and WAV checks passed. Headless Godot verification was blocked by the missing engine.

### Part B

- The v2 overlay moves the early approach gates toward the baked centreline and adds an 18 m training ramp at sample 34. It reuses the ramp mesh and shows at most one pad. The Poniatowski fork replaces two gates with one and batches both openings into one mesh.
- Checked the original fork coordinates using the baked pier circles and the bilinear water raster. The 26 m wide opening has 8.29 m pier clearance and 63.75 m shore clearance. The 12 m narrow opening has 13.24 m pier clearance and 23.90 m shore clearance. The training landing samples had 63.75 m shore clearance.
- The HUD projects the next opening through the final camera and places a distance arrow clear of HUD panels when needed. The camera leads the boat's travel, using its unboosted top for speed zoom and capping separate nitro widening at 1.05×.
- Szymek's off-screen pacing starts at sample 260 and ends at 288. Both of his sprint charges have stern-light warnings. The result card shows the duel margin in seconds when both finish, with distance remaining while Szymek is still racing after the player.
- Added Godot checks for both openings, the shortcut award, one miss between openings, the training pad and its landing, guide placement, the sprint charges, and the autopilot and ten-seed duel probes. The Godot checks await a runnable engine. Phone framing, the fork and ramp at speed, and the live duel spacing still need playtesting.
