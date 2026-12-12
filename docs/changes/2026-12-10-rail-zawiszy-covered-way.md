- Plac Zawiszy: the paving where the trams leave the slab is whole again, the railway goes into a proper covered way under the square with clean mouths each side.

## Backlog
- fixed: railway: south of the Plac Zawiszy slab the outer tracks ran on under the square at the street's height, so their gravel and sleepers tore through the paving in white and tan patches (F, build 20 M4 spot 1); the tracks are cut on the slab's two edge lines (`Trains.COVERED`), a covered way with a mouth under each slab edge that trains run through out of sight
- fixed: railway: at the slab's east mouth the ground climbed in a ragged lip from the outer track to the street corner (M4 spot 2): a mapped footway stub ending on the slab's edge got an apron 10 m out over the tracks (rail_covers.py v9 gives a slab end an apron only where a ground way meets it), and a footway apron and Towarowa's landing at the corner held the ground 6 m over the outer track's floor (neither does now, `_fill_height`, `_landing_blend`)
- fixed: railway: a tunnel mouth under a street's slab drew its street-level headwall block over the carriageways; under a slab the mouth stops at the slab's underside
- found: railway: the two island platforms west of Plac Zawiszy (rail_yard.gd's, at Główna's east end) break where they cross the 512 m sector line x = -2560: both city paths draw each half shifted with square ends and a 3 m gap (F, build 20 M2 item 4, "kinked platform edges"); the yard's own edges are straight there (probe), so it is in how a sector draws them
- added: check_rail_network HELD: a track in the cutting drawn more than 1 m over its floor, gated per 50 m cell
- changed: check_rail_network baseline re-recorded: HELD 0 everywhere, 27 cells better at Plac Zawiszy; two cells a little worse and accepted: SUNK_rails -52,20 8.1 -> 11.6 m² (rails 0.1-0.7 m under the drawn ground by Ochota's west platform end, not visible: the cutting's floor is built from the trimmed rails, `Trains.trim_rails`, so it shifts there) and TRAIN -54,21 30 -> 35 m (car-end samples; trains now run through the covered way, so their timing moved)
- found: railway: Ochota's white jagged bank along Al. Jerozolimskie (build 20 M2 item 3) is next, separately

## Roadmap
- added: "Railway: Plac Zawiszy covered way (docs/design/rail-network.md)"

## Decisions
- ADR-0020
