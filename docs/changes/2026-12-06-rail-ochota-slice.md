- Ochota station: the tracks stay down in their cutting under the hall, the footbridge no longer sags into the trains, no catenary mast stands on a platform, and the trains tilt with the line.

## Backlog
- fixed: railway: under the Ochota hall the tracks climbed 6 m onto the 10 m grid (the footbridge's north end counted as a landing and switched the cutting off); a footbridge's landing now never holds up the tracks' floor (`_landing_blend`, `_deep_floor`)
- fixed: railway: the Ochota footbridge sagged to 9.3 m over rails at 8.0 m (the bake draped it on the grid); rail_covers.py kind "level" makes it a straight line between its ends, and its check asks for 5 m of air
- fixed: railway: tracks on the cutting's floor rode the grid's 0.5 m ripples where it lay within half a metre of the floor; the smooth floor wins there now
- fixed: railway: 125 of 456 catenary feet stood in a platform or under a deck; tracks either side of a platform share one portal, a leg steps past a platform's back edge, a mast under a deck is not built; portals stand square to their tracks (they ran up to 40 m on a slant)
- fixed: railway: train cars were level on grades, one end sunk up to 0.5 m into the rails; cars pitch with the line
- found: railway: Plac Zawiszy's street covers the outer tracks for ~30 m on ground (no tunnel there), so the walk counts them as buried; it needs a covered-way tunnel in the network bake (step 1)
- found: railway: neighbouring tracks' floors can differ by 0.2 m, so a sample flips between them (0.15-0.2 m steps by Główna's west throat, rail check cells STEP_V -61,22 and -52,18 got worse); one profile per network segment (step 1) ends it
- found: railway: pitched train cars meet the 8 m height samples at Wschodnia (rail check cell TRAIN 38,-39: 495 samples, was 453); trains read the network profile in step 4

## Roadmap
- added: "Railway step 1 at Ochota (docs/design/rail-network.md)"

## Decisions
- ADR-0020
