# Brief: build ul. Śliska 3 (site `sliska_3`) from photos

Read first: CLAUDE.md, .claude/skills/model-from-photos/SKILL.md ("Gates"), docs/design/facade-kit.md
(sections 1 to 3 and 9) and docs/landmarks/specs/sliska_3.md. Work only inside this worktree. Do NOT run
git and do not delete anything outside this worktree's shots/ and build/: the lane session commits.

## What and why
A plain 1960s block of flats, 50.5 m tall, right behind the InterContinental. The game draws it today as a
white box with stock windows. It must be recognisable from the driving camera (from above, 46 m across the
screen) and from Plac Defilad. It is a first house for you in this round: exact and calm beats clever.

## Code today
- Nothing of it exists as a site; the city draws map outline 478 (centre x -1506, z 193, no name).
- New file `game/scripts/landmarks/sliska.gd`, `extends "res://scripts/landmarks/shared.gd"`, tabs, static
  types, `##` doc comments. Follow `game/scripts/landmarks/okolnik.gd` (sites `szczygla_slab` and
  `smolna_10a`): `_find_ok`-style finder with an anchor point inside the outline, and `_build_sliska_3`.
  Every place that names `smolna_10a` shows a registration you need:
  `grep -rn "smolna_10a\|okolnik.gd\|_find_okolnik" game tools --include=*.gd --include=*.py`.
  That covers: the PARTS list, the name card (Polish and English, one dry friendly line, no brands), the
  `_find_*` call, the `match` arm, SITE_AREAS in tools/bake_sectors.py (small box inside the outline),
  the identity pin in game/tools/check_sites.gd, BUDGET 6000 in game/tools/check_mesh_quality.gd, and the
  night list in game/tools/check_night_kit.gd.
- Put your rows next to smolna_10a's, NOT near the InterContinental or Emilii Plater 49: another thread
  is editing those.
- Copy no other building's parts. Use kit parts; if the kit lacks one, add a kit style and document it in
  docs/design/facade-kit.md.

## References (local, gitignored, never copied elsewhere)
- 3D view: refs/sliska_3/3dtiles/. h090 and face090 show the whole west front, h135 and h180 the north end,
  h315 the south end and part of the east front, h270 the south part of the east front, top the roof.
  h000, h225 and face270 are mostly hidden by the neighbours.
- Street photos: refs/sliska_3/photos/.
  - map_998349090697546: the west front and the Śliska corner, the clearest picture of the windows.
  - map_224081675743943, map_282650906867985: the same corner nearer, the north end, the pharmacy, entrance.
  - map_1103779193433111, map_799098217684004, map_210794640546417: Śliska, the foot of the north end.
  - map_514962852872962 (2008): the south end and the whole east front in perspective from Sienna.
  - map_3021443328083650 (2008): the east front from its foot, looking straight up.

## SHAPE FIRST
Compare the volumes with the 3D view before any facade work: one straight slab, no setbacks, flat roof with a
kerb, a lift house, a lattice frame at the south-east edge. Render, then put the turntable's top and low
tiles beside the 3D views with `python3 -I tools/refs_compare.py sliska_3`.

## What the photos show (check it yourself against them)
- Long fronts: cream piers and floor bands form a flat grid; the panels between them sit a little deeper and
  are pinkish grey. In each panel there is one wide four-leaf window and one narrow French door that reaches
  down to the band, with a low rail of thin upright bars. On one floor the door is on the left of the window,
  on the next floor on the right, and the neighbouring bay does the opposite.
- West front, fourth bay from the north: no flats, but a staircase of dark glass and pale panels that swap
  sides on every half landing.
- 13 floors of flats. Over them, a dark line of very low attic windows above a thin ledge, then about 4 m
  of blank parapet.
- Under them one office floor with wider five-leaf windows between two thin ledges, then shop glass. At the
  Śliska corner the shop is a pharmacy: APTEKA in turquoise letters, a turquoise band.
- End walls: bare render, an upright groove in the middle with a small window a floor, and on each side of it
  one small square window a floor, moved left and right by turns.
If a photo disagrees with this brief or the spec, follow the photo and say so at the top of your report. Any
side you cannot see stays plain, and you say so.

## SOURCES, NOT MEMORY
Your first output, before any code, is an inventory written from the photos: per side, the number of bays, the
number of floors, openings, roof line.

## NIGHT AND HOURS
Build every row of the spec's light table that the kit can make. `Profile: flats_warm` goes in with
`kit_night`. Check the dusk and night rows of closeups.sh: could you name the building from the night tile
alone; are the lamps and letters brighter than the windows, and the windows brighter than the walls?

## Rules
Kit only (tools/check_facade_kit.py). One surface, no new material, light or draw call. Flat layers are at
least 2.5 cm apart. The slab collides. Budget 6000 triangles; do not raise it.

## Verify (iterate until every side matches)
1. `godot --headless --path game --script res://tools/check_mesh_quality.gd -- --site=sliska_3`
2. `TURNTABLE_JOBS=2 tools/turntable.sh sliska_3` and `CLOSEUPS_JOBS=2 tools/closeups.sh sliska_3`; look at
   the sheets next to the photos and fix what differs. At least two rounds.
3. `python3 -I tools/check_facade_kit.py`, `python3 -I tools/check_spec.py`, `python3 -I tools/check_architecture.py`,
   `godot --headless --path game --script res://tools/check_sites.gd`

## Report (write it to build/sliska_3/report.md)
The inventory; per side what was built and which photo it was matched against; what differs from the brief;
triangle count; the last line of every check; what you could not see or check.
