- The police search where they last saw you: turn off and hide, and they come to that place and look round it.
- You can no longer escape while a police car still sees you, however far behind it is.
- The bar under SZUKAJĄ CIĘ empties while they search, so you see how long you still have to hide.

## Backlog
- fixed: the police search's bar stood full for the whole search
- fixed: an escape from the police counted down while they still saw the car
- fixed: police who had lost the car still drove to where it was, and searched at 30 km/h so they never reached the place
- found: a police edge marker can cover a word of the police subtitle

## Evidence
Seconds to escape, test driver on six streets (Hoża, Marszałkowska, Tamka, Świętokrzyska, Wybrzeże Kościuszkowskie,
Aleje Jerozolimskie), level 1 start with the police car 40 m behind, headless prebuilt city, traffic Low:

| Driver | Main | This change |
| --- | --- | --- |
| 108 km/h, straight on | 14 to 30, median 23 | 24 to 39, median 36 |
| 58 km/h, straight on | 19 to 67, 6 of 6 | 41 to 71, 5 of 6 (75 s runs) |

Nearly all these chases reach level 2 (a second patrol sees the car), whose target is 28 to 45 s. Earlier builds of this
change, with a search 2 s shorter: 58 km/h turning off and stopping 28 to 60 s, 5 of 6; 79 km/h turning off and stopping
32 to 46 s, 5 of 6 in 54 s (main 16 to 42 s, 6 of 6).
police.gd per frame, same runs side by side: chase 0.72 ms before, 0.68 after; search 0.52 before, 0.56 after (loaded cloud machine).
