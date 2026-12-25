- The Vistula boulevard by the Syrenka is the real one now: a striped stone plaza over the river wall, long steps down to the water with people sitting on them, hammocks between rust-red masts, four red bars under strings of bulbs, a white tent barge, and a green bank with stones where the ground used to slide into the river.

## Backlog
- fixed: from Most Świętokrzyski to the railway bridge the left bank was one bare slope into the river, with no wall, steps or quay
- fixed: south of the water station the river's edge stood about 14 m too far inland
- fixed: an asphalt street was drawn across the Syrenka's plaza
- fixed: a long slanted sunken ring made the whole box round it fine ground (map_builder.gd `_fine_index`); one mesh had 231,000 triangles for it, now only the cells the ring touches are fine
- fixed: a car could get down the stair and the foot ramp by the water station (play test); steel posts close both, and the painted wall under the bridge is solid
- fixed: the boat race's course is laid again along the new bank (one ring would have stood on it); a lap changes by half a second
- fixed: the bank's drawn benches, tables, hammocks, barges, gangways and stones are solid, the car rides the long steps as they are drawn, and three old deck strips that stood inside the new bank are gone
- fixed: four old containers no longer stand inside the four red bars by the steps, and the bars are solid as drawn
- found: nothing is moored where the barge `barka_barkas` stands (705, -562); the real one is probably the tent barge further on
- found: the real Dworzec Wodny is an open deck barge with a red roof at one end; the model is a glazed pavilion on a barge
- found: the garden by the plaza lacks its brick bands and blue kiosk, and the street's park side its painted containers

## Decisions
- none: one place rebuilt to the city's aerial photo and height data; the ground is a map pass like tools/quay_water.py
