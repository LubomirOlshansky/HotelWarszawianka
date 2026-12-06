# Blok przy al. Jana Pawła II (east side, Solidarności to Grzybowska)

## 1. Identity

The long early-1950s socialist-realist block on the east side of Aleja Jana Pawła II, south of
Kamienica Trachtenberga. Sand-coloured render over a shop floor, two eight-storey wings, a taller
middle risalit with a low pediment and pilasters, and end bays with stone balconies. A follower
asked for this stretch on Instagram (5 Dec 2026); the game drew it as a plain LoD2 box.

## 2. Massing

3D check: refs/mirow_n/3dtiles/mirow_n_top.png 2026-12-06 (roofs re-read on the top view and orbit refs/mirow_n/3dtiles/mirow_n_h045.png; shape first read 2026-12-05 with the eight orbit views mirow_n_h000..h315)

Map measurements use `python3 -I tools/massing_parts.py -2035,-890,-1880,-625 --min-h=12 --heights`.
The avenue face is 114.4 m long, the body 13.6 m deep.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Two wings over the shop floor | 12311 (mh 9.9, h 27.4) and 12312 (mh 0, h 10.9) share one 29-corner outline, 115 x 18 m; LoD2 roof 29 m | Eight upper rows over a tall shop floor, flat grey roof with a light attic edge | fixed at 29.0 m to the LoD2 roof, OSM 27.4 m is the eave |
| Middle risalit | 12310, 8 corners, 22.5 x 17 m, h 30.7; LoD2 roof 31 m | Taller centre with a low pediment, 1.4 m proud on the avenue, 3.3 m on the court; its own higher hipped roof | match at 31.0 m with the pediment on top, hipped roof 2.4 m rise |
| End bays | Small 0.7-1.3 m steps in the outline at both ends | Balcony stacks in the end bays on the avenue | match, built as 0.7-0.9 m proud pavilions |
| Court stair projections | Shallow jogs on the east side of 12311 | Small stair risers on the court side | differs: drawn flat, too small to read from the driving camera |
| Kamienica Trachtenberga | Its own site to the north | Ornate corner house with green mansards | not ours, kept as `kam_trachtenberga` |
| Dark office and white corner block to the south | -1909,-663 and -1906,-645 | Separate buildings across a gap | not ours, keep the city buildings (later rows of this lane) |

## 3. Facade

Avenue face: 34 window columns, 3 in each end bay, 11 in each wing, 6 in the risalit; eight rows
2.95 m apart from 5.35 m. White casements with a T bar. Rusticated darker plinth over the shop
floor, string courses at 4.8 m and 10.75 m, a cornice and a balustrade attic. The risalit adds
seven pilasters and the pediment. Stone balconies: the middle column of each end bay and the
two centre columns of the risalit, rows 2 to 7. Shops: one shopfront per column, red awnings
on the south part of the risalit (seen in the top view and the orbit views).
Court face: flat panes, three doors per run. North end leans on the neighbour;
the south end has three window columns.

Sides (street-level photos read 2026-12-05/06, Street View in refs/mirow_jp2/streetview/, not committed):

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Aleja Jana Pawła II | 270 | refs/mirow_jp2/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRHFoZWliWkE._h045.jpg, refs/mirow_jp2/streetview/ynhu2-MT6eea6EjzPfGPag_h135.jpg | yes | the long cream front: shopfronts with awnings in the ground floor, 7 window rows, stone balconies, the pedimented centre risalit, cornice and attic |
| east | the inner court | 90 | none (a closed residential court, no street-level view), wall rhythm from the 3D orbit | no | plain court wall, stair doors, plain window grid |
| south | the side lane by Solidarności | 0 | refs/mirow_jp2/streetview/W2bE2Kj61YqDDwJJdjB7XQ_h080.jpg | no | the short end behind trees: plain cream wall with the window rows, shops at the ground floor |
| north | Kamienica Trachtenberga | 180 | none (party wall against the neighbouring tenement, never seen) | no | party wall only |

## 4. Roof

Low hipped zinc roofs behind the attic, read from the 3D Tiles top and the 45 degree orbit
(refs/mirow_n/3dtiles/mirow_n_top.png and mirow_n_h045.png, not committed; 2026-12-06, F asked "where are the roofs?"): one over each wing (2.2 m rise) and a higher one over
the risalit (2.4 m rise, 2 m up). Rows of chimney stacks on both slopes, about every 4.5 m
(40 on the wings, 8 on the risalit).

## 5. Colour and material

Render `#d9c49e`, plinth `#b8a47f`, trim `#ece3cc`, frames `#efe9da`, roof `#6b7178`,
awnings `#9b2a24`. Shared stone and pane codes.

## 6. Ground

The footprint follows OSM 12311 in the avenue frame; car walls round it.

## 7. Night and hours

Night check: no night photo (Street View and 3D Tiles are day only and no night photo of this address surfaced), family default

Family: residential grid

Profile: flats_warm
Eight rows of flats lit by flat (`kit_flat` 6.6 m); the shopfronts take the shop hours.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | Shopfronts use the pane lights of the flats profile | Warm white | Evening | kit_shopfront |

By day and in rain: the sand render warms at sunset; in rain the plinth darkens.

## 8. Detail level and budget

L2 triangle budget 7600 (built 7297 with the roofs), a named exception to the L2 limit of 3000: the block is
114 m long, the frontage of four ordinary houses, so per metre of avenue it stays inside L2.
The avenue's 272 casements take most of it; the court face uses flat panes (two triangles each).
One material (the city building surface), so no extra draw call.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | Stepped slab | 114.4 x 13.6 m, 29 m | OSM 12311 | M_STONE | Two wings and end bays |
| risalit | Box over the body | 22.4 x 17.6 m, to 31 m | Middle | M_STONE | Pediment and pilasters |
| avenue | Casement grid, shopfronts, balconies | 34 columns x 8 rows | West face | M_STONE and M_PANE | Shop floor with awnings |
| court | Casement rows and doors | Three runs | East face | M_STONE and M_PANE | Plain back |
