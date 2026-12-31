- Mućka spends her day off on the towel until you hover long enough to hook her harness.

## Backlog

- fixed: Mućka's beach scene showed the helicopter and hook before the pickup.

## Evidence

The beach reel and its quest invite were rebuilt at 12 fps. The invite opens on the resting cow.
The 3D pickup uses the helicopter's existing shadow. After a continuous hover, Mućka unfolds
her legs on the towel as the line straightens. The sling starts the swing at the visible line
length, and the helicopter climbs through its normal altitude controller.

The pickup adds up to three temporary draw calls for the sand, hook and slack span. Per-frame
hover sampling runs during the approach. The supported rise and rope take-up run briefly after
attachment. The three meshes are cleared at the start of the carry or on exit.

The headless cow check covers a missed hook, the supported rise and swing, scene skips, a replay,
restart from an in-memory save record, and one settlement per delivery. In-game shots and frame
timing still need a renderer.
