# Bankowy Fundusz Gwarancyjny

## 1. Identity

The office at Skorupki 4 has a warm stone front with deep vertical piers, a recessed glazed entry, a small curved cap over the front and a much longer blue-grey barrel over the roof. A pale plant block rises behind the barrel. The office opened in 1999. [Building listing and front photograph](https://www.urbanity.pl/mazowieckie/warszawa/bankowy-fundusz-gwarancyjny,b950)

Daylight references are the January 2023 Skorupki approaches in `refs/bfg/photos/` and `bfg_face071.png`, `bfg_face161.png` and `bfg_face251.png`. The approaches show the glass canopy, stone colour and entry piers. The oblique 3D views show the roofs and both sides of the steps in plan.

## 2. Massing

Use the named outline for replacement. The local origin is the west end of the front at (−580.4, 931.4), with the Skorupki axis running towards (−566.3, 926.4). Depth increases towards the rear. Keep the jogs on both side walls, the raised northeast front bay and the boundary at the rear tenement.

3D check: refs/bfg/3dtiles/bfg_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -610,896,-518,984 --heights=refs/bfg/lod2.png`. Visible storeys use 3.7 m for offices and 3.2 m for flats. Heights for distant or partly hidden neighbours are approximate.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| BFG office at −569, 942 | Named 32-corner outline, 28 × 32 m, 683 m², h 24.1 m. LoD2 broad deck at 26 m | Ground and six office tiers at the side, about 25.9 m. Stepped stone block with a pale flat roof and a sheltered street entrance | fixed: raise the main deck to 25.9 m and keep the changes of plane on the west and east walls |
| West-side mapped part at −578, 942 | 20 corners, 21 × 7 m, 118 m², h 14 m | Much of the strip is open beside the west wall. A compact dark bowed bay projects into it, around three to four storeys below the continuous stone upper wall | fixed: use a bowed stair volume against the west wall and leave the passage clear |
| Northeast front part at −562, 929 | 8 × 6 m, 42 m², h 14 m, min 6.6 m. The main LoD2 run carries the upper wall over this area | The upper front continues over the corner. The canopy view shows a recessed lower frontage beneath it | fixed: continue the upper body across the corner and leave the setback beneath it |
| Main barrel roof | LoD2 band near 29 m, also visible in the run profile | Long blue-grey segmental vault across the middle of the pale terraces. Starts about 5 m behind the street and meets the plant block | match: 11.3 × 18.8 m barrel, spring near 26.8 m and crown at 29.8 m |
| Street barrel cap | Smaller rise in the main run | Shorter, lower blue-grey crown over the front entry axis with an exposed pale deck between the two roofs | match: 5.4 × 4.0 m cap and crown at 27.45 m |
| Rear mechanical block | LoD2 band near 32 m at the south end | Tall pale rectangular block above the barrel, flat enclosed top, grey lid and a small plant bank | match: roughly 16.6 × 8.0 m to 31.7 m, with a low plant bank |
| Part at −601, 944 | 26 × 13 m, 339 m², h 24.1 m, LoD2 roof near 24 m | Grey-roofed pale building west of the gap, around seven levels | not ours: separate west block |
| Part at −555, 963 | 40 × 25 m, 389 m², h 20.8 m, LoD2 20–22 m | Older reddish rear tenement, around six storeys with a dark pitched roof directly behind the BFG | not ours: rear tenement and its returning wing |
| Part at −599, 903 | 31 × 4 m, 122 m², h 17.5 m, LoD2 around 23–25 m | Narrow attached range on the far side of Skorupki | not ours: north-side range across the street |
| Skłot “Syrena” at −523, 971 | 24 × 26 m, 393 m², h 14.2 m, LoD2 17–18 m | Four to five levels around the next court, mottled grey roof | not ours: independent eastern property |
| Part at −550, 980 | 39 × 22 m, 633 m², h 14.2 m, LoD2 18–19 m | Low grey pitched ranges farther into the south block | not ours: south court ranges |
| Skłot “Przychodnia” at −536, 926 | 41 × 13 m, 500 m², h 7.6 m, LoD2 near 10 m | Low dark 2–3-storey flat-roofed range east along Skorupki | not ours: the separate low block seen beside the entrance |
| Part at −538, 965 | 12 × 7 m, 81 m², h 7.6 m, LoD2 near 8 m | Small flat grey roof between trees and the rear tenement | not ours: east courtyard service range |
| Part at −537, 957 | 13 × 3 m, 44 m², h 4.3 m, LoD2 at the edges | Narrow service strip in the east court partly hidden by trees | not ours: outside the BFG rear boundary |
| Part at −548, 976 | 7 × 7 m, 46 m², h 4.3 m, LoD2 near 5 m | Small covered yard structure behind the pitched range | not ours: south yard outbuilding |
| Stratos across Skorupki | Named nearby outline, outside the survey box | Taller bands of glass and honey-coloured stone on the opposite pavement | not ours: existing `stratos` landmark |

## 3. Facade

On Skorupki, read the seven upper fields west to east as `kit_rhythm` `[-0.2, 0.8, 1, 1, 1.25, 1, 1, 0.85, -0.2]`. The centre field runs up to the small front cap. Use six rows of dressed windows, with the vertical stack in the centre and the shoulder fields divided by stone piers. Use dark grey mullions and blue-grey glass. At the base use the broad central lobby glazing and taller panes between the piers under the canopy.

Count the east-side row in short groups from the street to the back as `[-0.2, 1.15, 1.15, -0.35, 1, 0.8, 1, 0.8, -0.35, 1, 1, 1, -0.2]`. Use six rows of bare casements on the principal side bands, with the forward and rear planes offset. On the west return the face view shows the front four-pane and rear four-pane groups, split by a recessed bay. Use `[1, 1.05, 1, 0.85, -0.65, 0.8, 1, 1, 1.05]` as the group widths and use short ribbons where the panes share a frame. Keep the rear party wall plain apart from the few slit openings and use simple panes in the sheltered returns. The bowed stair bay can use a short curtain strip on the facets. Reserve shade bands for the main head, the entry and the roof edges.

## 4. Roof

The north-up `refs/bfg/3dtiles/bfg_top.png` shows two blue-grey curved roofs separated by a pale strip. The larger barrel runs from about 5 m to 23.9 m behind the street and meets the rear block. It is about 11.3 m wide. The short front cap is 5.4 m wide and extends about 4 m in depth. The rear block spans the centre of the south end with a pale rim, a dark grey deck and one pale bank of vents. Keep the terraces warm and much lighter than the barrel.

## 5. Colour and material

Wall colour is warm limestone `#c2ae95`, the base and entry accent is smoked bronze `#76695b`, and the window frames are graphite-grey `#60686b`. Use M_STONE for the masonry and roof solids and M_PANE for the slate-blue glazing. The pale terrace is `#b7aa91`, the roof vaults are `#4c6070`, and the rear crown is pale concrete `#d3cbc0`. The entrance takes cream M_PAVILION glass.

## 6. Ground

The Skorupki door sits back under a transparent canopy between tall piers. Keep the side drive clear, especially below the raised east corner and beside the bowed stair bay. The proposed entry plaque reads “FUNDUSZ SPOKOJU” in plain lettering.

## 7. Night and hours

Night check: no night photo (the address search yielded daylight fronts and the dark street frames did not resolve the BFG lighting), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Skorupki entrance under the canopy | warm cream | all night | kit_lobby |

By day and in rain: Late sun warms the west return while the barrel catches the cool sky. A wet pavement catches a small warm reflection below the lobby.

## 8. Detail level and budget

L2 triangle budget 1900. The 1751-triangle pre-build plan counts 42 dressed front windows and 48 bare side casements, with the remaining side and stair glazing grouped. The allowance includes the two barrels, plant volume, canopy and lobby. Review the top against the massing references first, then the day, dusk, night and dead-of-night facades after approval.

```sh
python3 -I tools/facade_budget.py casement_dressed:42 casement:48 panes:28 ribbon:10:5 curtain:2:30 shade:18 lesenes:1:22 canopy:1 --base=545 --budget=1900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped prism with a raised corner | 28 × 32 m, 25.9 m deck | Skorupki to rear boundary | M_STONE limestone | Stepped stone block and recessed foot |
| stair bay | bowed volume, later kit_curtain | 3.4 m wide, 1.85 m deep, 13.8 m high | recessed west side | M_STONE and M_PANE blue-grey | Rounded projection in the side passage |
| main barrel | faceted segmental vault | 11.3 × 18.8 m, to 29.8 m | middle of the upper terraces | M_STONE blue-grey roof | Long glazed roof silhouette |
| front cap | short segmental vault | 5.4 × 4.0 m, to 27.45 m | street roof edge | M_STONE blue-grey roof | Distinct lower crown over entry |
| plant | flat prism and vent bank | 16.6 × 8.0 m, to 31.7 m before vents | rear of the barrel | M_STONE pale concrete | Tall rear block |
| office fields | kit_casements, kit_ribbon, kit_lesenes and kit_shade | six upper rows | street and side faces | M_STONE and M_PANE | Tall stone piers and recessed glazing |
| entry | kit_curtain, kit_canopy and kit_lobby | one central entrance | Skorupki ground level | M_STONE and M_PAVILION | Sheltered glazed entry |
