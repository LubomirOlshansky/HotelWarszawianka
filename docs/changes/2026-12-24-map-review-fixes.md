- Road edges are cleaner: the dark strip along the kerb no longer spills onto pavements and lawns.
- Crossing a grass median no longer rattles the car at invisible seams.
- The arcade at Plac Weteranów no longer has an invisible wall between its columns.

## Backlog
- fixed: gutter strips painted road colour past the asphalt, and shared one depth with the wheel tracks
- fixed: the corner house of Kłopotowskiego 36/38 stood inside its own model and was drawn twice
- fixed: every cross seam of a grass median counted as a kerb
- fixed: the arcade of Plac Weteranów 1 was walled by its whole footprint; the Florian statue's steps were wider than their collider; the second facade of Centrum Praha used the first one's width
- fixed: `open_passages.py` skipped the pavements once the lanes were joined and trusted the stored `scc`; `verify.sh --roads` left out `roadlayers` and six more road steps
- found: `check_colliders` has sweeps for the Targowa and Muranów sectors that its default sector list never runs
- found: about 120 m2 of wheel tracks, gutters and paint lie 1 m or more over or under their road, mostly on the two-level ramps at --at=-1937,-2718 and by --at=-1797,45

## Evidence

Whole map, `check_drape` pass 4 (new) and the other extended checks, before and after:

| Measure | Before | After |
| --- | --- | --- |
| Gutters past the asphalt, m2 (seen beside the kerb) | 97185 (3000) | 36 (2) |
| Gutters over wheel tracks without a clear order, m2 | 62094 | 0 |
| Wheel tracks past the asphalt, m2 | 319 | 34 |
| Triangles in the wear strips, whole map | 170482 | 214960 |
| `check_walk` median seams felt as kerbs, both city paths | 5316 | 0 |
| `check_colliders` in Plac Weteranów's sector | 11 problems | OK |
| `check_sites`, houses left inside a model | 1 | 0 |
| Drawn nodes in the 120 saved sectors | 4582 | 4606 |

The 24 more nodes are eight 256 m ground blocks that passed `chunked_surface.gd`'s LIGHT (10,000
triangles) and are now cut into four tiles each: at most 3 more draws a pass while such a block is in view.
