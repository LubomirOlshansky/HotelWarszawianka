# Centrum Jasna

## 1. Identity

The 2004 offices at Jasna 14/16a are a thin city block with a rounded pale
north end, a long dark curtain wall and a shallow silver barrel above the
terrace. The dark glass at both ends, recessed street-level entrances and the
roof's long glazed strip distinguish it from the neighbouring TVP building.
[Owner’s building page](https://www.centrumjasna.com.pl/biurowiec.html) · [Façade supplier’s project photographs](https://www.schueco.com/en-th/fabricators/references/centrum-jasna-2217)

## 2. Massing

Use the named 74 × 27 m envelope. The Jasna axis runs south-southeast from
(−881.4, −172.0) along (0.4025, 0.9154). The width tapers through the rear
passage. Keep the small north-east stair tower and rounded north-west corner.
On Jasna the frontage shelters a dark, lower recessed level. Claim the full
named footprint and its LoD2 run, and retire photo front `b11867`.

3D check: refs/centrum_jasna/3dtiles/centrum_jasna_top.png 2026-12-01

The lane’s reference date is above. The local top and orbit captures were regenerated
on 2026-12-05. Survey `python3 -I tools/massing_parts.py -904,-179,-812,-104 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Flats southwest across Jasna | h 34.0 m (LoD2), 9 corners, 22 x 12 m, 250 m² | Tall light apartment slab behind the older post office roofs | not ours: lies west of Jasna |
| Main elongated office shell | h 27.4 m (LoD2), 38 corners, 72 x 22 m, 1009 m² | Long dark west glass field between pale ends. Five office rows, small attic row and tall ground level. Raised steel roof runs along the east half | fixed: use a 27.0 m main deck and a separate barrel roof to 32.0 m |
| Cantilevered Jasna face and rounded north nose | h 27.4 m (LoD2), 31 corners, 74 x 21 m, 370 m² | Rounded pale north end swings into the long street wall. Dark recessed ground level below the overhang and a continuous flat roof terrace above | fixed: keep the curved perimeter through 27.0 m and recess the foot below 5.2 m |
| Post office arcade projection | h 24.1 m (OSM tag only), 28 corners, 11 x 5 m, 37 m² | Masonry projections beneath the domed post office to the west | not ours: on the opposite side of Jasna |
| TVP office east of the passage | h 20.8 m (OSM tag only), 20 corners, 72 x 29 m, 1253 m² | Wide pale roof with oval caps, opposite the office’s long rear wall | not ours: preserve the existing TVP building |
| West TVP court link | h 7.6 m (OSM tag only), 11 corners, 23 x 13 m, 274 m² | Low structure extending into the eastern block at the base of the court | not ours: TVP courtyard |
| Support at -852, -106 | h 7.6 m (OSM tag only), 9 corners, 0 x 1 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -855, -113 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -858, -120 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -861, -127 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -864, -134 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -866, -177 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -868, -141 | h 7.6 m (OSM tag only), 9 corners, 0 x 1 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -871, -148 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -873, -175 | h 7.6 m (OSM tag only), 9 corners, 1 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -874, -156 | h 7.6 m (LoD2), 9 corners, 0 x 0 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -878, -164 | h 7.6 m (LoD2), 9 corners, 0 x 1 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Support at -879, -173 | h 7.6 m (OSM tag only), 9 corners, 1 x 1 m, 0 m² | Slender part beneath the street-front overhang | fixed: preserve the base setback and reserve individual piers for the facade |
| Post office pier at −899, −163 | h 7.6 m (OSM tag only), 5 corners, 2 x 1 m, 2 m² | Point-sized arcade element across Jasna | not ours: belongs to the post office |
| Post office pier at −903, −165 | h 7.6 m (OSM tag only), 5 corners, 2 x 1 m, 2 m² | Point-sized arcade element across Jasna | not ours: belongs to the post office |
| TVP court service block | h 4.3 m (LoD2), 5 corners, 3 x 2 m, 7 m² | Small projection inside the eastern block | not ours: part of the TVP court |
| North-east stair volume | Rectangular return in the outline near Świętokrzyska | Narrow dark glazed tower in the passage, with a square flat deck below the curved front’s roof | fixed: give the 8 × 7 m return a 24.5 m roof |
| Barrel cap | LoD2 roof bands ~29 and 32 m in the main outline | About 61 × 12 m raised silvery cap, starting behind the north terrace. The east slope carries a dark glazed strip | match: keep the 32.0 m crest and the low canted sides |
| South solar rack | Included in the lower roof range | Short, tilted blue rectangle over the Moniuszki end, separate from the long barrel | fixed: 4 × 11 m sloped colour plane over the terrace |
| Domed post office west of Jasna | Main outline outside survey centres | Large grey roof ranges and round dome on the opposite corner | not ours: maintain the separate post office |
| Rear passage | Gap in the named outline and between the separate eastern blocks | Open planted lane beside the rear office face | match: preserve the gap to the TVP offices |

## 3. Facade

Five office rows and a shorter attic row wrap the curved north end above
the tall glazed base. Use dressed stone openings on that nose, dark silver
frames and the small deep attic windows. Use grouped `kit_ribbon` with
shallow fins on the long Jasna face and regular panes on the passage side.
The Moniuszki end has a recessed dark curtain field bracketed by pale
stone, and a small column of balconies where it turns into Jasna.

| street face | kit_rhythm widths | treatment |
| --- | --- | --- |
| Jasna | `[-0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]` | Seventeen narrow office groups between the solid ends. Align them above the recessed foot |
| Świętokrzyska and rounded nose | `[-0.45, 1, 1, 1, 1, 1, 1, 1, 1, 0.9, 0.9, -0.5]` | Pale punched glazing, then smaller top openings. Count the curved return together with the north wall |
| Moniuszki | `[-1.15, 1, 1, 1, 1, 1, -0.85]` | Five narrower glass groups between the stone bookends. Keep the little side balconies clear of the corner |

Separate the warm stone from the darker fins and the grey-blue glazing.
Use the shadow under the Jasna overhang as one continuous tone break.
[Mapillary corner approach](https://www.mapillary.com/app/?pKey=1970263903708332)

## 4. Roof

Read `centrum_jasna_top.png` with the 180° orbit. The tan flat terrace
runs west of the raised silver barrel, with clear terrace at both ends.
The barrel has broad shallow canted shoulders, a continuous ridge, and
a dark eastern rooflight strip. The south rack reads as a single blue
rectangle from the game camera. The north-east stair has a separate dark
flat cap below the office parapet.

## 5. Colour and material

Use M_STONE warm limestone `#c8c0ad`, blue-grey glass mass `#596a75`
and slate-grey fins and stair mullions `#63727b`. The window frames
are gunmetal `#333c42`, with muted slate blue M_PANE glass. Roof colours
are sandy-grey terrace `#a7a094`, silver-grey zinc `#8995a0`, and
desaturated blue `#40566a` on the rooflights and south solar rack.

## 6. Ground

Recess the low ground shell by about 2 m under the long west side and
under the rounded end. Keep the open rear passage and the separate
north and south lobbies. Use the base walls' ring for colliders. Set a small
generic sign beside each door.

## 7. Night and hours

Night check: refs/centrum_jasna/night/centrum_jasna_night_1.jpg 2020-06-21

Family: office tower, neon and letters

Profile: office_rows

The 22:36 local-time view shows a cool white tenant sign and a short bright
band above the rounded north corner, warm strips just inside the limestone
window reveals, and low neutral light in the entrance glass. Give occupied
panes the office profile and keep the rest of the terrace rim dark. Use
generic copy at the crown. [Mapillary night view](https://www.mapillary.com/app/?pKey=918023592108762) · [Owner’s lighting description](https://www.centrumjasna.com.pl/biurowiec.html)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | north corner glazing and the entrance vestibules | neutral warm white | dusk to dawn | kit_lobby with M_PAVILION |
| letters | above the north end facing both streets | cool white | dusk to dawn | kit_letters with M_LAMP and generic copy |
| crown | short lit band on the curve at the north corner | cool white | dusk to dawn | kit_crown_band with lamp enabled |
| edges | narrow inside jambs on the rounded north stone face | warm cream | dusk to dawn | kit_edge_line, kept below the crown brightness |

By day and in rain: West sun warms the rounded limestone end in front of the slate-blue wall. Wet paving catches the cool crown light and the warmer glow around the stone reveals.

## 8. Detail level and budget

L2 triangle budget 2000. Pre-build estimate 1800, including 340 for the
volumes, roof planes and lobby allowance. Review a turntable first and
facade closeups after approval.

```sh
python3 -I tools/facade_budget.py ribbon:12:17 curtain:2:30 casement_dressed:35 casement:15 panes:65 shopfront:8 shade:15 letters:1:65 --base=340 --budget=2000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | rounded tapering prism | 74 m long, 27.0 m high | Jasna block | M_STONE limestone | Long plan and curved north end |
| base | inset prism | 5.2 m high | below the office overhang | M_STONE dark grey | Recessed glazed foot and open pavement |
| stair | square flat cap | 8 × 7 m, 24.5 m high | north-east end of the passage | M_STONE blue-grey glass mass | Separate lower glazed tower |
| barrel and panels | two-stage canted cap and a sloped rectangle | 61 × 12 m to 32.0 m, south rack about 4 × 11 m | raised roof and south terrace | M_STONE zinc and deep blue | Silver spine, eastern dark strip and lower solar rack |
| fronts | kit_ribbon, kit_curtain and panes | five office rows and a short attic | Jasna and both end faces | M_PANE and M_STONE | Glass long side and pale stone corners |
| lighting | kit_lobby, kit_letters, kit_crown_band and kit_edge_line | two vestibules, short crown band and warm reveals | north end and Moniuszki | M_PAVILION and M_LAMP | Warm entry glass and a cool crown sign |
