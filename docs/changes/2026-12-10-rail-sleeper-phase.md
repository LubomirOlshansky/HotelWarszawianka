- Railway: the sleepers run on evenly through bends and where two pieces of track meet, with no jump in the track.

## Backlog
- fixed: railway: the ballast's sleepers (ground.gdshader, every 0.65 m along street.x) jumped at every bend and at every join between two rail pieces, because street.x was each segment's own world projection; it is now the distance run along the track, carried from one piece into the next joined end to end (`MapBuilder.rail_phases`). 1,214 joins out of step on main, 1 now (where a ring of track closes). Seen in the Powiśle reel frame east of the platforms (2026-12-10)
- added: check_rail_network PHASE: at a bend or a plain join (no switch, no crossing within 3 m) the ballast over the track's centre must agree on where the sleepers fall within 5 cm; more than PHASE_LOOPS (2) fails

- found: railway: east of Powiśle's platforms (357,-26) two tracks draw their rails with no ballast or sleepers under them for ~25 m (same on main); next to look at in the rail-bed builder

## Roadmap
- added: "Railway: sleepers continuous along the track (docs/design/rail-network.md)"

## Decisions
- none: a fix inside the rail-bed builder's UVs; ADR-0020 already makes the network own its drawing
