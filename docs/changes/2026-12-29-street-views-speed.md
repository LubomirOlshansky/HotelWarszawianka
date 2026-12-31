- On Low and Blocks, the views from behind the car and inside it draw less distant detail and lighter rain and snow.

## Decisions
- ADR-0028
- ADR-0035

## Evidence

Godot 4.7.2 at 93010c27d0a4 with the same moving diagnostic on both sides. These are
single headless pairs on the runtime graph, seed 17, no detailed sector meshes, collisions,
bikes or automatic events. Each row counts an average traffic update. The engine still
receives a whole buffer per nonempty family. Bytes count the floats passed to the engine.

| Behind | Distance and ticks | Active | Body rows | Beam rows | Bytes | Write median / p95 (µs) |
| --- | --- | --- | --- | --- | --- | --- |
| Blocks, Marszałkowska, day, launch, 120 s | 1333.3 m, 7200 | 8.64 → 7.93 | 10.67 → 2.65 | 0 → 0 | 10401 → 5738 | 44 / 76 → 37 / 63 |
| Low, Hoża, rain at night, from Classic, 30 s, both at 600×270 | 283.3 m, 1800 | 6.00 → 6.00 | 6.16 → 1.60 | 6.16 → 1.60 | 19840 → 12052 | 43 / 69 → 34 / 55 |

Traffic overall took 642 / 1019 → 621 / 916 µs and 505 / 689 → 483 / 621 µs.
Concurrent checks and varying populations limit CPU comparisons. The driver loop still
dominates. Counting turns instead of hidden zoom changes raised the Blocks recounts
from 90 to 97. Hoża stayed at 17. No AI scheduling, barrier or tile changes.

In runtime and prebuilt sector (-1, 0), the range test hid one batch of 69 ordinary
benches and left Chopin benches visible. The check measures from the outermost bench
using its actual transform. The cached bounds allow for yaw without the 20 m tree pad. The return threshold and the reset to Above passed.
This counts eligibility only. The renderer may already have culled a batch.

The Low lens budget from #2123
takes Sharp at 2400×1080 from 288000 to 162000 3D pixels. Blocks stays at 103680.
At 1280×576 Low saves no pixels. The HUD and Full keep their own resolution.

Compare rendered pairs with tools/view_pairs.py and --city runtime or --city prebuilt.
Pin Low with --gfx=budget=0.5 for
equal-size comparisons. Compare the two Low defaults separately with --budget.
The first switch, the equipped cabin after a garage change and the return to Above
need cold and warm checks for pipeline growth and hitches. Check road signals and the
kerb in rain. The 1.50× target and the separate ten-minute Auto drive remain open.
The live run requires a constant 30 FPS cap and scores 600 moving seconds at 2 m/s or
faster. Time parked counts only in live_s. The switch log includes camera and streaming
work from the first frame, including on tunnel entry and exit.
