# Hortus: spec

Site key `hortus` in `game/scripts/landmarks.gd` (`_find_hortus`, `_build_hortus`). Written
2026-11-02 in a cloud thread from the OpenStreetMap outlines and heights and the published
description (iwaw.pl, urbanity.pl, office listings); no photo reachable and no LoD2 here. It replaces the plain blocks the map
builder drew from the same outlines.
Rebuilt 2026-12-26 from Google's 3D view (eight sides and the top) and open street photos, all local refs only.

## 1. Identity

Hortus, Topiel 12 in Powiśle, built 2009-2011 (Naj studio: Beata Korwin-Szymanowska, Jadwiga
Romiszewska) on the plot of a sweet factory. A closed block between Topiel, Zajęcza and
Drewniana: offices on Topiel and Zajęcza ("big glass panes and a recessed ground floor"), flats
on Drewniana styled after a pre-war tenement, a garden with 12 m trees in the courtyard ("hortus"
is Latin for garden). Card: "Hortus", PL "Biura i kamienica wokół ogrodu, tam gdzie stała
fabryka cukierków. Hortus to po łacinie ogród."

## 2. Massing

3D check: refs/pw_topiel/3dtiles/pw_topiel_top.png 2026-12-26 (and the eight side views)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| offices on Topiel and Zajęcza | an L of 95 by 80 m, 12 to 15 m deep, 20.8 m high | the same L, 24.6 m with its glazed attic floor | fixed: attic floor added, dark coping |
| flats on Drewniana | one outline, 20.8 m | flat gravel roof at 25.3 m | fixed: the mansard and the cornice are gone |
| ground floor | not told apart | recessed behind piers on the street sides | match: 4.5 m high, 1.4 m deep |

The flats are found by `HORTUS_FLATS_AT` (110, -580). The L's box centre lies in the courtyard, so the zone
adds the outline's hull; only the garden is in it.

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-west | Topiel | 315 | refs/hortus/street/map_302469991470606.jpg, refs/hortus/street/map_1227869217648977.jpg | yes | stone bays with single windows, a tall glazed break, a recessed ground floor behind round-cornered piers |
| south-east | Zajęcza | 45 | refs/hortus/street/map_180413450629199.jpg, refs/hortus/street/map_1352430256681071.jpg | yes | the corner with its glazed attic floor, piers, a cafe under the overhang |
| north | Drewniana, the flats | 180 | none (no open photo of that side, 3D view only) | no | pale plaster, single windows |
| court | the garden | 0 | none (closed court, 3D view only) | no | plain windows, balcony stacks on the flats |

Offices: windows 2.8 m apart in pale stone, a glazed break from 40 to 61 % of each long street front, a glazed
attic floor under a dark coping. Flats: pale plaster with punched windows and balcony stacks to the garden.

## 4. Roof

Flat: a dark walkway along the offices' edge, pale gravel 0.4 m higher inside it, grey service decks at the Topiel corner and on the two wings, plant zones at the Topiel corner, on the cross wing and on the flats.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Offices, piers | #dedad1 | M_STONE |
| Glass | #506470 | M_SKIN S_GRID, S_FINS |
| Coping | #5c6165 | M_STONE |
| Flats | #e5ddd0 | M_SKIN S_PUNCHED |
| Roofs | #aaa193, decks #868e93 | M_STONE |

## 6. Ground

Car collision follows the mapped outline; the pavement and the garden come from the map.

## 7. Night and hours

Night check: no night photo (the open photos of 2020 and 2025 are by day or at dusk), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | lit windows and the ground floor's glass only | none | all night | none, the real house has no facade light |

By day and in rain: the glazed breaks mirror the sky between the pale stone; the wet street shows the cafe under the overhang.

## 8. Detail level and budget

L2, 2,168 triangles, budget 2,600. Shots: from Zajęcza (`--at=118,-494`), looking north and with
`--yaw=135 --pitch=-30` over the courtyard.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lobby | walls | 0 to 4.5 m | outline pulled in 1.4 m on the streets | S_DARK | recessed ground floor |
| offices | walls, panes | 4.5 to 21.2 m | mapped outline | M_STONE | stone bays |
| breaks | box | 21 % of a long front | Topiel and Zajęcza | S_GRID | glazed break |
| attic | walls | 21.2 to 24.6 m | mapped outline | S_FINS | glazed top floor |
| piers | 0.5 m square | 0 to 4.5 m | every 7.5 m on the streets | M_STONE | 3 facade |
| flats | prism | 25.3 m | Drewniana outline | S_PUNCHED | 2 massing |
| plant | boxes | 1 to 3 m | roofs | M_STONE | 4 roof |
