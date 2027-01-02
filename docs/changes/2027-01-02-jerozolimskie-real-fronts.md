- Nine houses on Aleje Jerozolimskie, from Poznańska to Emilii Plater, now have the ground floors they have in real life: the corner bay of No. 47, the bowed windows of No. 49, the ochre gate of the Hoser house, the round windows of No. 55, the red No. 57 and the honey frames of No. 61. Their shops are lit at night without burning out to white.

## Backlog

- fixed: repeated ground-floor windows and invented shops at Aleje Jerozolimskie 47-63
- fixed: carved stone, balusters and mannequins drawn without wall coordinates stayed black beside a lit wall at night (`_lamp_uv` in facade_kit.gd, used on these houses so far)
- found: the same black carved pieces at night on every other house built with facade_kit
- found: parked cars with a lamp post through them at Aleje Jerozolimskie 49, and a pale slab over the tram track at Poznańska

## Roadmap

- added: "Street by street: Aleje Jerozolimskie 47-63, real fronts and ground floors"

## Evidence

Triangles per site, before (the caps on main) and now (`check_mesh_quality.gd -- --site=KEY`, no overlapping planes in any):

| Site | Cap on main | Now |
| --- | ---: | ---: |
| `jerozolimskie_47` | 4,100 | 5,853 |
| `jerozolimskie_49` | 3,000 | 4,707 |
| `hoserow` (51) | 3,500 | 5,904 |
| `jerozolimskie_53` | 4,400 | 5,554 |
| `jerozolimskie_55` | 2,900 | 5,066 |
| `jerozolimskie57` | 2,600 | 3,721 |
| `jerozolimskie_59` | 1,400 | 2,524 |
| `jerozolimskie_61` (61 and 63) | 3,700 | 6,269 |

No new material, light, node or draw call, and no change of centrum.json. `_lamp_floor` in facade_kit.gd
sets the lowest height that the stone walls of these houses report to the street lamps; both switches are off
for every other house. Five invented shop names of the old fronts (Apteka Zygzak, Alibi Bank, Okruszek, Druk,
Guzik) and Para and Optyk are gone on purpose: no such shops stand there.
