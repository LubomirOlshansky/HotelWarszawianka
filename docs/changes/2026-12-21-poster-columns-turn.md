- The poster band on an advertising column near Rondo Dmowskiego now turns slowly.

## Backlog

- fixed: `check_furniture.gd` printed OK while `furniture_dressing.gd` did not compile; it now fails when a script it covers does not compile

## Evidence

| Pilot fixture | World (x, z) | Poster band |
| --- | --- | --- |
| F, Rondo Dmowskiego | (-882.3, 419.9) | One turn every 41.86 s |
| U, comparison column | (-1225.6, 100.2) | Stationary |

One instance uniform on the existing band carries the opt-in, position-seeded phase and atlas row limits. The shared column poster material stays enabled on all quality tiers. Setting its `poster_band_motion_enabled` uniform to `false` would disable motion on Low if the device review calls for it.

The `eggs` check builds all 53 bands on the committed map and a flat billboard fixture. It checks the selected instance, shared material, node and surface counts, row bounds, text orientation and atlas seam pixels. `shaderbudget` reports 5 of 260 and `shaderids` passes its self-test and scan.

Renderer acceptance covers F, U, S and D on runtime and prebuilt, two matched 15 s clips and 22:00 wet-night emission. Check seam continuity and readability from both approaches, then compare Low and High for shimmer and verify draw counts.
