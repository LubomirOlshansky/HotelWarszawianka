- Karowa is whole in the game now: the convent garden, its work yard, the park, the lamps and the upper street come in together, with the riverbank by Karowa, the boulevard and the Syrenka.

## Backlog
- fixed: three landmark signs never lit, because their words were not in the neon atlas (the KEBAB FM board by Plac Powstańców, two kiosks at Elektrownia)
- fixed: `check_mesh_quality` looked for missing sign words only in the sites its first part builds; every part checks its own now
- fixed: a new row in `road_profiles.py`'s table laid all 26 older road profiles again and put a wall into a lane of Trasa Łazienkowska; a row already laid now stays as it is, and the `roadprofiles` step fails if one more row would move another
- found: `check_boat_race.gd`'s recorded v1 course follows the river's edge, so each change of the bank records it again

## Evidence
One bake and one check run for #1970, #2003, #1994, #1969, the convent yard, the Karowa park and the Syrenka; each has its own note.
