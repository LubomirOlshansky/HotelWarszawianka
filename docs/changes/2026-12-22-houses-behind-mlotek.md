- Nine houses round Szczygla, Okólnik, Foksal and Smolna now look like the real ones: the tall slab with the FROGS shop under its white canopy, the red-roofed palace at Foksal 10, the glass offices with grass on the roof, and the long red and cream balconies on Kopernika. Their windows light up like real homes.

## Backlog
- fixed: Foksal City and Foksal 10 stood 5 to 13 m too low (the map's guessed heights)
- fixed: random HOTEL and APTEKA signs on houses that have neither
- fixed: Smolna 10A, a white tenement in the yard by Młotek, was drawn as a glass office
- fixed: check_delivery measured the visited map's gain from 8 of the 32 open stands, so new houses could swing it; it walks from all of them now, the limit is the same
- found: with these houses that gain is 11 points (19 before, 8 needed). Players still see about as many new streets (79 %, 80 % before); the picks that ignore the visited map got luckier. If more modelled places bring it under 8, look at the weights in job_places.gd
