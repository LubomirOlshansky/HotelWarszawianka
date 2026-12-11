# Warszawa Ochota (site `ochota`)

Written 2026-11-01 for F's railway ask (docs/design/railway.md, S1). No reference photos in the
cloud; the plan is measured from the OpenStreetMap outline "Warszawa Ochota" in `centrum.json`
(a 17.4 x 17.4 m square at (-2310, 928)) and the facts from published descriptions
(architekturaibiznes.pl "Ikony polskiej architektury: Warszawa Ochota"; Wikipedia). The Mac
photo check (`refs/ochota/`) is open: the stripes' direction, the supports, the stairs.

## 1. Identity

A thin white concrete saddle (a hyperbolic paraboloid) floating over a small glass box at the
edge of the railway cutting by Plac Zawiszy: two opposite corners lift high, two dip low, and
under it the shell is black-and-white stripes. Arseniusz Romanowicz and Piotr Szymaniak,
1962-63, on the monuments register. Seen from the isometric camera: the white saddle against the
dark cutting and the tracks under it.

## 2. Massing

3D check: refs/ochota/ortho.jpg 2026-12-06, no 3D view: the Google 3D Tiles load only their coarsest level on the cloud and on the Mac (blurred frames), so the shape was read from the Street View photos in the sides table instead.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| glass hall | OSM square, 17.4 m | none readable (blurred), Street View 2016: glass box under the shell | match: kept, walls glass to the shell |
| saddle shell | none, drawn from the outline | Street View bridge photos: white tilted shell, two corners up, two down | match: kept, bilinear patch, striped |
| footbridge deck | none | Street View: long deck with stone-faced parapets from the street | match: kept, slab over the cutting |
| platform canopy | OSM platforms only | Street View: long flat canopy on steel columns with a truss edge | fixed: added, 44 m slab on columns every 7 m |
| platform name board | the map already draws one on the platform | Street View: dark-blue board on two posts | match: kept, none added |

- The hall: the OSM square, 17.25 m a side, its u axis across the tracks (the outline's longest
  edge), +u the street side (higher ground), v along the tracks.
- The deck: a 1.1 m slab at street level (the highest ground across the cutting) from the shell's
  far corner over the cutting to 15 m past the hall on the street side, as wide as the hall plus
  0.8 m; two piers down into the cutting under the hall's edges.
- The shell over a square of the hall's half size + 1.4 m (about 20 m a side).

## 3. Facade, base to top

- A black-and-white mosaic band, 0.6 m tall, 0.6 m tiles, round the hall at the floor.
- Glass (M_PAVILION, lit warm at night) from the band up to the shell's underside: each wall a
  trapezoid, because the shell's edges are straight lines.
- Dark steel mullions every ~1.7 m from the band to the shell.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| street side | the bridge deck and Aleje | 135 | refs/ochota_b/streetview/mlbV2WV-nd1_eRtUvLHGGw_h101.jpg | yes | the white shell over the glass hall seen from the bridge deck, stone-faced parapet in front |
| platform side | the island platform and tracks | 315 | refs/ochota_b/streetview/J8LXDfbrHqL9TUM2FIjrug_h041.jpg | yes | the dark-blue Warszawa Ochota board on two posts, yellow edge line, canopy edge and a train |
| canopy side | the platform under its roof | 270 | refs/ochota_b/streetview/XlLOX7UNstW6Ds4S-Ps9PQ_h240.jpg | yes | the long flat canopy on steel columns with a truss edge over the platform |
| cutting side | the cutting wall under the deck | 45 | none (below the deck, seen only from the tracks) | no | the concrete cutting wall and piers under the deck, from the tracks only |

## 4. Roof

A deep saddle (after the Mac photo check, 2026-11-01): a bilinear patch on 14 x 14 rulings,
its high corners at 10.6 m over the deck and its low corners at 3.0 m, with the middle sagging a
further 1.1 m (`OCH_SAG`), 0.16 m thick at its edges, which follow the shell. The high diagonal is
the one whose far corner lies away from the game's camera, so the whole top reads. Stripes along
one family of rulings: black and white underneath (the mosaic), white and light grey on top (the
game's camera never sees the underside). The blue WARSZAWA OCHOTA letters stand on a dark steel
frame (two posts and a bar, 4.2 m) by the entrance on the street side. Supports: the two low corners on raked concrete struts with footing blocks on the deck,
one high corner on a slim dark column (the sliding bearing), the other high corner free.

## 5. Colour and material

White #e9e7e1 (shell top, tiles), black #2b2c2e (stripes, tiles), concrete #b9b4aa (deck,
piers, struts, stairs), glass #6a7c86, frames #3a3f44, kiosk #d7d2c4. Everything in the city's
one building surface (landmark material codes M_STONE and M_PAVILION): no draw call of its own.

## 6. Ground and night


The cutting, the rails and the platforms are the map's own. Stairs fold down from the hall's
cutting side along the tracks (-v) to the island platform (the cutting's floor + 0.9 m), 3.2 m
wide between two concrete parapets. A small kiosk (once a newsagent's) stands by the entrance
on the street side. At night the hall glows warm under the dark shell. Car collision round the
hall only, from the cutting's floor to 4 m over the deck.

The island platform has a flat canopy (44 m, 5.4 m wide, 3.4 m over the platform, columns every
7 m, deeper truss edge) from the hall's west end along the OSM platform (site frame: u axis, centre line v -5.6, measured on the Mac), no board added (the map already has the dark-blue name board on the platform), 2026-12-06, from Street View photos under refs/ochota_b/.

## 6b. Night and hours

Night check: no night photo (no night street-level photo of the station found), family default

Family: bridge and river

Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glass hall under the shell | warm white | all night | M_PAVILION lit glass |
| letters | the street-side blue neon name | blue and white | all night | Neon.place |

By day and in rain: low sun lights the white shell and its black-and-white stripes; the wet deck and platform reflect the hall glow.

## 7. Detail level and budget

L2 for now (it was L3; L3 needs a real night photo, none found, so the level drops until one is), budget 1450 triangles (in `check_mesh_quality.gd`; built 1178, 1410 with the platform canopy, ).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| deck | slab prism | hall + 15 m x hall + 1.6 m, 1.1 m deep | street level over the cutting | concrete | the hall on a bridge over the tracks |
| piers | two walls | 1 x (hall - 2) m | under the hall's u edges | concrete | the deck's supports in the cutting |
| band | tiles | 0.6 x 0.6 m | round the hall at the floor | black and white | the mosaic band |
| hall | glass trapezoids | 17.25 m square | the OSM outline | M_PAVILION | glass up to the shell |
| mullions | thin quads | 0.12 m, every 1.7 m | the hall's walls | steel | the glazing grid |
| shell | ruled grid | ~20 m square, 3.0-10.6 m, sag 1.1 m | over the hall | white / striped | the saddle |
| board | grey frame on two posts + neon, blank blue hexagon | WARSZAWA OCHOTA, 5.2 m | past the hall's east side, street end by the pavement, facing west | grey / blue | the station's name (Street View) |
| wedges | white plastered triangles | 3 m along each edge | the two low corners, down by the pavement (0.8 m) | white | the shell's feet |
| column | slim beam | 0.32 m | under one high corner | steel | the sliding bearing |
| canopy | slab on columns | along the platform from the hall edge, under the deck | the island platform under the hall | dark grey | the platform's roof |
| stairs | step prisms | 4-8 m wide (platform width) | from the hall's edge down along the platform's centre line | concrete | the way down to the trains |
| ticket machine | slim box | 0.6 x 0.9 x 1.9 m | against the hall's street wall, east end | red | Bilety (Street View) |

## 2026-12-10: the letters and the portal over the hall (build 20 map row M2)

F's photo-mode shot showed the blue WARSZAWA OCHOTA letters on a frame standing on the deck over
the tracks (u = hu + 7.5, along the line) and a catenary portal's beam through the shell. The
letters now stand 0.12 m proud of the hall's glass wall that faces the Aleje and the game's camera
(BEHIND_FACE), 2.2 m over the deck and 4 m off the middle so the footbridge does not hide them.
The portal is no longer built where its beam runs through the hall (map_builder `beam_hit`;
check_rail_network MAST why 4): the wire hangs from the hall there.

## 2026-12-10 (later): at street level, as in Street View (build 20 map row M2, F)

F: the hall stands at road level with the tracks under it, not on the rails. Cause: the hall is
square, so the frame's u axis ran along the tracks and the deck took the cutting floor (8.1 m);
now +u points at the highest ground (the Aleje, 14.2 m) and the deck sits at 14.4 m
(check_rail_network HALL). From F's Street View shots (2021): the roof's top is sand with dark grey
stripes along the rulings (the underside plain concrete), the low corners come down to the
pavement on white plastered wedges, the high diagonal runs from the street side's east corner;
the name board stands on two posts past the hall's east side with the railing over the cutting
behind it, a red ticket machine by the wall, paving on both sides of the hall out to the street
(no hole at the footbridge's end). The letters on the glass and the cream kiosk are gone. The WKD
kiosk row (`wkd_ochota`) is on the pavement at street level, awnings to the road.
