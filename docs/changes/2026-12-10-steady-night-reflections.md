- Night reflections hold still: the street lamps' streaks on wet roads no longer flicker, and the river's mirror of the bridges keeps a clean edge when the view turns.

## Backlog
- fixed: wet lamp streaks (wet_streaks.gdshader): the dashes were a pattern fixed on the asphalt while the streak itself moves with every turn and sway of the camera, so dashes popped in and out from frame to frame (F's phone video, 10 Dec). The dashes now ride on the streak (metres along it, a seed per lamp); check_wet_streaks fails if the dash noise reads world positions again.
- fixed: river and puddle mirror (post.gdshader): the march found a hit only on whole steps (3 m at 10 steps), so the mirrored bridge had a saw-toothed edge that jumped a step at a time as the helicopter turned (F's video, 10 Dec). A hit is now refined with three halvings inside its step; only hit pixels pay the three extra depth reads. check_deck_surface guards it.

## Decisions
- ADR-0036 (applied: the streaks stay one MultiMesh, only their dash pattern moved)
