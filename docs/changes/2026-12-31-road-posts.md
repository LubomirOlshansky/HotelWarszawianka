- Thin street lamps, bollards and young trees tip over when you hit them; old trees, traffic lights and tram masts stop the car. No tree grows into a house any more, and side streets have rows of black bollards by the kerb. The railing of tram stops no longer stands in the lane.

## Backlog

- fixed: the car could drive through mapped trunks, street lamps, traffic signals and overhead-line masts
- fixed: tree crowns and trunks went into house walls and balconies (983 crowns by more than 0.3 m, across the whole city)
- fixed: trees stood inside street lamps or in one another (377 within a metre)
- fixed: the black railing of 28 tram stops stood inside a lane (about 1.2 of 4.6 km), through the cars waiting there

## Roadmap

- added: "Roadside posts: verify falls, solid stops and frame time on the phone"

## Evidence

**Trees in walls.** The cause: a tree's crown is a round ball of the reach the laser scan measured, or a hand-placed row wrote. A real crown is flat towards a wall, and nothing compared the ball with the house beside it. `tree_room.gd` now does, for every tree `map_builder.gd` `_real_crown` hands out, so the drawn tree, the crown grid of the camera and the solid trunk agree. A crown by a wall is narrower, with room for a balcony where it can keep 1.7 m, and no deeper than four times its reach. A tree too close steps away from the wall by at most 1.8 m. A tree inside a street lamp, or in the trunk of a taller tree, is left out too. In all 54,864 of 55,272 trees stay and 5,868 of them were fitted. The house outlines miss a model that is wider than its house, so `data/tree_room.json` holds 143 trees found by rays in the built city (`check_tree_room.gd -- --write`). The check runs the same rays on every build and goes red on a new one; the fix is `--write` and a new bake.

**Posts.** The soft-fences setting also controls roadside posts. A fall takes one fence-sized share of speed under the existing cap. A bollard lies down within its own height of the car's way, so it is never seen standing inside the car. The trunk and any crown or shadow pieces turn together around the foot. Lamp halos and wet-road streaks go dark with their supports. Fallen posts come back under the fences' repair rule, at an activity's nearby repair or on reset.

Roadside posts are filed by `map_builder.gd` and owned at runtime by `soft_things.gd`. Solid posts use six wall bodies shared around the player. Trees over 9 m, tram and rail masts, signals, station lamps and sign poles hold; a big tree that stands in a lane gives way. Knee-high stone balls and the dressing merged into single landmarks keep their old behaviour.

Bollards moved from the merged street details to one batch a tile; `data/street_bollards.json` adds the 3,332 of the street rules (`tools/bake_street_seats.py`). The 3,751 of Tamka and Powiśle's side streets were drawn at start by `tamka.gd` with nothing behind them; `tools/bake_powisle_bollards.py` now places them by the same rule and the map builds them. Karowa's lower end stays as it was, because the rally pulls its posts out. Decorative Krakowskie Przedmieście chandeliers and the baked light map use shared emission, so their light is outside per-head switching.
