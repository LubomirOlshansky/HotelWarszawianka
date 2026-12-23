- Mirek now sells things for your roof: a taxi sign (40 zł), a Christmas tree (80 zł), a giant kebab (120 zł) and a sofa (150 zł). Wear one at a time, swap them for free, and take them off when the neighbours start asking.

## Backlog
- found: the detailed striped hatch with the GT wing is at 9,888 of its 10,000 triangles, so nothing more can go on its body itself.
- found: the diamond badge on the detailed Bolonez grille sits close to a real maker's logo; parody rule, needs a look by the car models' owner.
- found: in Mirek's CARS tab the Bawarka tile's "win the drag" spills out of its tile, in English on a wide phone (seen in the real game).

## Evidence
A load is part of the car's one body mesh: no new node, material or draw call, at most 500 triangles (`check_garage` holds the cap). Turntable of every load on any car: `res://tools/car_sheet.gd -- --cars=hatch --roof=all [--wing]`. Played in the real game (prebuilt city, touches): bought the sign, earned the tree with a kebab order, swapped for free, took the load off and put it back on, pinned one that was too dear, drove with all four, the sofa at night.
