# Flisac, Tamka 2 (the apartment block by the Świętokrzyski bridge): spec

Site key `flisac` in `game/scripts/landmarks/powisle.gd` (`_find_flisac`, `_build_flisac`). Written
2026-11-13 from F's photos (a Hamilton May listing: the Tamka corner from above, the roof garden; a
visualisation with the bridge, the stadium and the church beside it). **Moved 2026-12-22**: the first
model stood on the south side of Tamka, inside Wybrzeże Kościuszkowskie 41. The real block stands on
the north side, between the church of St Thérèse and the stone cube of No. 43: Mapillary photos of
2022 to 2025 show it there across the street from No. 41 (`refs/flis/street`), the 2018 laser model
has a bare plot there, and OpenStreetMap maps it as the two unnamed parts at (400, -608) and
(404, -638). Reference only. Open *(photo check)*: the roof garden's exact plan.

## 1. Identity

Ghelamco's Flisac (2022): luxury flats: a narrow front on Tamka, a long one on the side street by the
church, and a wing behind No. 43. Defining: a light stone grid (thick piers and
bands round big dark windows, a copper blind here and there), shops at the foot with a coffee place
under a white canopy, four full floors, then two stepped floors: a set-back floor
behind a glass-railed green terrace all round, and a smaller second step that stays clear of the
corner (a big terrace), with a glass pergola, planters and a dark lift core on top. The
court side by No. 43 is clad in bronze fins.

## 2. Massing

3D check: refs/bank/3dtiles/bank_top.png 2026-12-22

The 3D view is older than the block (a car park stands there), so the heights come from the street
photos beside No. 43, whose 18 m roof the laser model measured.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Body | two parts, h 14.0 and 17.5 | a bare plot (older); photos: ground floor and four floors, level with No. 43 | fixed: 17.4 m, coping 17.75 m |
| Set-back floor | none | none; photos: one floor behind a glass rail | fixed: to 21.2 m, inset 3.6 m |
| Second step | none | none; photos: over the back wing only | fixed: to 24.7 m |
| The low block in No. 41's court | h 7.6 | No. 41's own court wing | not ours: it is No. 41's own wing, 11 m high in the laser model, drawn by the city again |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Tamka front | south-east | 315 | refs/flis/street/map_792706313602096.jpg | yes | four bays, a glass corner, dark shop glass |
| Church street | south-west | 45 | refs/flis/street/map_1101975927377325.jpg | yes | the long shop front under a dark fascia |
| Court by No. 43 | north-east | 225 | refs/flis/street/map_792706313602096.jpg | no | bronze panels, the back wing with balconies |
| River front of the back wing | north-east | 225 | refs/flis/street/map_1346020126897753.jpg | no | the stone grid behind the cube |

Near-white stone `#e9e6df`. Court walls by No. 43: bronze `#94703f` panels
with a fin 0.6 x 0.4 m between every bay, up the four floors. Ground floor: shop glass 3.6 m bays between 1.2 m stone piers (dark frame,
pane lit by chance at night), a dark fascia over it. Upper floors: a window in every bay (2.45 x 2.4 m
in a dark frame, 0.55 m above each floor), one bay in seven a loggia (a deep dark opening with a
glass rail), one in five a copper blind over the upper half. The set-back floors: darker stone,
floor-to-ceiling panes (2.6 x 2.5 m). Parody names in neon on the fascia: KAWOBIURKO on Tamka
(a coffee chain), KAROLEK by the church (a grocer), WINOSTORY at the back (a wine shop).

## 4. Roof

Flat green roofs (`#7b9a55`) at both levels, dark coping `#3d4044`. On the top: a pergola of glass
(pale blue-grey roof plate on slim posts every 3.6 m) along the longest edge, planters of grass
behind it, a dark lift core (6 x 4 x 3.4 m) and two air-conditioning boxes.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Stone walls | #e9e6df, upper #dcd8d0 | M_STONE |
| Courtyard fins | #94703f | M_STONE |
| Window and shop panes | #43505b, shop #2f3a42 | M_PANE (lit by chance at night) |
| Frames, fascia, coping | #33363a, #3d4044 | M_STONE |
| Copper blinds | #b9733f | M_STONE |
| Glass screen and rails | #a9bcc4 | M_STONE |
| Green roof | #7b9a55 | M_STONE |
| Canopy | #ebe7dd | M_STONE |

No new material; three new neon words (one sign atlas, no new draw call).

## 6. Ground

Car stopped by the walls (one ring). Card "Flisac, Tamka 2".

## 7. Night and hours

Night check: refs/flis/street/map_394846801910744.jpg 2026-12-22

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the shop front by the church, warm strips under the fascia | warm | dusk to closing | M_PANE |
| letters | three shop names on the fascia | the shops' own | dusk to closing | signs |

By day and in rain: the big panes mirror the sky; the coping stays the darkest line.

## 8. Detail level and budget

L3, 2431 triangles measured, budget 4200 (`check_mesh_quality.gd`, `flisac`; the exception to L3's
usual ceiling is not needed, 4200 is under 8000). Shots: `--at=395,-613 --solo=flisac --size=90`
(from above), and the street view `--at=436,-596 --heading=225`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | prism of the outline | 17.4 m high | the two OSM parts | M_STONE | 2 massing |
| coping | ring prism | 0.75 m high, 0.1 m proud | 17.25..17.75 m | M_STONE | 3 facade |
| shop glass | quads | 3 x 3.6 m per bay | ground floor | M_PANE | 3 facade |
| fascia | quads | 0.6 m high | 4..4.6 m | M_STONE | 3 facade |
| windows | quads, frame and pane | 2.45 x 2.4 m per bay and floor | floors 1-4 | M_PANE | 3 facade |
| loggias and blinds | quads | 2.7 x 2.5 m, 2.45 x 1.1 m | some bays | M_STONE | 3 facade |
| glass screen | ring prism | 1 m high | 17.75..18.75 m, inset 0.5 m | M_STONE | 4 roof |
| set-back floor | prism and windows | 3.45 m, inset 3.6 m | 17.75..21.2 m | M_STONE, M_PANE | 2 massing |
| second step | prism and windows | 3.5 m, inset 6 m, not within 17 m of the shop front | 21.2..24.7 m | M_STONE, M_PANE | 2 massing |
| courtyard fins | prisms | 0.6 x 0.4 m, every bay | courtyard walls, floors 1-4 | M_STONE | 3 facade |
| canopy | slab, 2 posts, screen, 4 tables | 11 x 3.6 m | the shop front by the church | M_STONE | 3 facade |
| hedges | boxes | 4 x 1 x 0.9 m | foot of the Tamka front | M_STONE | 3 facade |
| roof pergola | posts and glass plate | 3 m high | the top's longest edge | M_STONE | 4 roof |
| roof boxes | lift core, 2 AC units, planters | 3.4 m, 1.1 m, 0.8 m | the top | M_STONE | 4 roof |
