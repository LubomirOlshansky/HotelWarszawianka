# The Vistula boulevard by the Syrenka: area truth map

Claim: the left bank from under Most Świętokrzyski to the railway bridge, the river wall to the living street,
centre 660,-600, 400 m long. F, 2026-12-23: the boulevards on the other side in the Most Świętokrzyski frame
"are not yet redone". Evidence (local only, never committed): refs/bulwar_syrenka/ (GUGiK's current orthophoto,
its 1 m terrain, Mapillary panoramas of 2025-12 and 2026-08). The 3D Tiles are older than the 2019 rebuild:
do not check this place against them. Camera of F's frame: `--camview=0 --cam=678.03,-7.91,-840.76 --yaw=140.67
--pitch=-18.75 --size=335.79`.

## What the game drew before
The 10 m ground grid ran as one slope from the plaza into the river: no wall, no steps, no quay. South of the
water station the river's edge stood about 14 m too far inland. The plaza was plain grey with an asphalt street
across it, the lawn's four bars were empty outlines, and two moored barges were missing.

## Truth by layer
**(a) Levels and stairs.** Plaza and promenade -17.1; walkway and terrace -20.3; lower quay -21.9; river -23.1.
West: a wall, a walkway, five rows. Middle: a terrace with four rows, a stair and a long ramp. East: six rows,
a quay, a green bank. A wide stone stair climbs from the plaza to the upper level beside the bridge.
**(b) Edges.** The walls stand on OSM's own wall lines; the river's edge is the orthophoto's.
**(c) Surfaces.** Pale plaza slabs with 14 narrow grey bands square to the wall, and a grey-blue slab 10 m wide from
the monument to the wall. No street or walk is marked on it. The bank is rough scrub over pale stones.
**(d) Structures.** docs/landmarks/specs/bulwar_syrenka.md.
**(e) Furniture.** Four rust masts with hammocks, a U-shaped bench, light slits in the slab.
**(f) Life.** People sit on all three sets of rows (`crowds.gd` STEPS_KEYS); the bars' tables stand on decks.
**(g) Night.** Neon under the bridge, mast floods, lit slits, bulbs over the bars.

## Build
One PR: `tools/bulwar_syrenka_ground.py` (a post-pass like quay_water), SUNKEN `bs_*` and GRID_HOLD in
map_builder.gd, sites `bulwar_syrenka` and `bulwar_syrenka_bary` in `landmarks/river.gd`.

## Done
2026-12-23: built. Left: the garden's pink brick bands and blue kiosk, the lawn's exercise mat, the containers on
the street's park side. The real moorings differ from two older sites: nothing lies where `barka_barkas` stands,
and the real Dworzec Wodny is an open deck barge.
