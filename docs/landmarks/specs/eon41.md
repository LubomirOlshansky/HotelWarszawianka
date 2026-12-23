# Wybrzeże Kościuszkowskie 41 (the power company's building): spec

Site key `eon41` in `game/scripts/landmarks/powisle.gd` (`_find_eon41`, `_build_eon41`). Written
2026-11-13 from F's three photos and Commons photos (`refs/asp37`); remeasured and rebuilt
2026-12-22 for the still reel (F's frame 9818): it was 25 m high where the roof is at 18 m, its glass
tower stood on the wrong side of the curve, and the Flisac flats stood inside its walls. The history: 1937-39, Czesław
Jabłoński and Józef Korszyński. The real roof sign is the company's; here it is the parody ELEKTRON.

## 1. Identity

1. **A long, plain five-storey L in pale stone**, rows of white-framed windows.
2. **The corner**: a slightly higher block with pilasters, a windowless curve with bronze medallions, and beside it on Tamka a round stair tower of glass blocks.
3. The red sign on the corner block's roof.

## 2. Massing

3D check: refs/bank/3dtiles/bank_top.png 2026-12-22

Heights are over the lowest ground under the building; the roofs are GUGiK's 2018 laser model
(`tools/massing_parts.py 330,-660,560,-440 --heights`) where it covers the building.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wings | an L, h 14.2 | flat, 18 m all round (GUGiK) | fixed: 17.8 m (was 21.5) |
| Corner block | in the outline | one low storey over the wings | fixed: 19.4 m (was 25.5) |
| Stair tower | a round bump west of the curve | round, a little over the wings | fixed: 18.9 m, on Tamka (was 30 m, on the river side) |
| Roof lantern | none | a stump in the 3D view, gone in the 2024-25 photos | fixed: removed |
| Roof plant | none | a long line on the Tamka wing | fixed |
| Court wing | a low block, h 7.6 | 11 m (GUGiK) | match: LoD2 draws it again |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| River front | north-east | 225 | refs/asp37/EON_Polska_SA_headquarter_Warsaw_Wybrze_e_Ko_ciuszkowskie_41.jpg | yes | 15 bays, the corner block's 4, two doors |
| Corner | north | 180 | refs/wk43/street/map_1346020126897753.jpg | yes | curve, medallions, glass tower |
| Tamka | north-west | 135 | refs/asp37/41_Wybrze_e_Ko_ciuszkowskie_Street_01.jpg | yes | 17 bays, attic windows, dark plinth |
| Court | south | 0 | refs/flis/street/map_184504610662065.jpg | no | not seen from any street: plain window rows after the 3D view |

Rows at 2.2, 5.9, 9.3 and 12.7 m, windows 2 x 1.9 m, small attic windows at 15.9 m.

## 4. Roof

Flat, grey, a low parapet, plant boxes.

## 5. Colour and material

Stone #c4b9a5, trim #d8cfbd, plinth #5b5852, frames #ece9e1, glass #56646c, bronze #8b8674.

## 6. Ground

The wings, the block and the tower collide.

## 7. Night and hours

Night check: no night photo (none found with an open licence), family default

Family: neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | corner block's roof | red | dusk to dawn | signs, ELEKTRON |
| stairwells | the glass-block stair tower on Tamka | warm white | dusk to dawn | M_PAVILION (a guess: stairs stay lit) |

By day and in rain: the tower mirrors the sky; the plinth goes nearly black in rain.

## 8. Detail level and budget

L2, triangle budget 2600

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | prism | 14 m deep, 17.8 m | the mapped L | M_STONE | 1 |
| windows | casements | 2 x 1.9 m | both street fronts | M_PANE | 1 |
| block | prism, 5 pilasters | 12 x 12 x 19.4 m | the corner | M_STONE | 2 |
| medallions | 6 discs | r 0.6 to 0.75 m | the curve | M_STONE | 2 |
| tower | 12-sided prism with ledges | r 2.5 m, 18.9 m | Tamka side of the curve | M_GLASS | 2 |
| sign | neon | 2.2 m | block's roof | neon | 3 |
