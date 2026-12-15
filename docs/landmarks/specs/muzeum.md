# Muzeum Narodowe

Site `muzeum` in `game/scripts/landmarks/plac.gd`. Al. Jerozolimskie 3, Tadeusz Tołwiński, 1927–1938. Refit from the December 2026 orbits and street photos.

## 1. Identity

Four fingers of pale sandstone holding three courts, the paired ribbed glass ridges above the middle court, giant square piers, the dark-roofed park pavilion and the white zigzag mark and MUZEUM NARODOWE looking toward the palm.

## 2. Massing

3D check: refs/aleje_mid/3dtiles/aleje_mid_top.png 2026-12-13

Read with `refs/aleje_east/3dtiles/aleje_east_top.png`, `aleje_mid_h180.png` and `refs/muzeum/3dtiles/muzeum_h000.png`, `muzeum_h045.png`, `muzeum_h090.png`. The two area tops overlap across the skylights. Map survey `python3 -I tools/massing_parts.py -58,170,162,305`. The long projections stand perpendicular to Aleje. Dimensions are approximate metres in the museum frame. The lofted roofs and open courts come from the tiles, and the mapped outline still defines ownership.

Relative to the central court datum, the outer eaves are 17 m, the inner eaves 18.2 m, the low east link 5.4 m and the park pavilion 21 m. The hips, glass ridges and plant rise above those shoulders.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Museum at (3, 245) | 14.2 m LoD2, 481 corners, 194 × 96 m, 11,253 m² | One four-finger complex around three courts, with a cross range and projecting park pavilion | fixed: separate the roofs and recover the courtyard voids and lower east closure |
| West outer wing and garden cross range | Western bars of the mapped outline | Approx. 17 × 80 m wing, three tall gallery levels over a plinth, thin eaves and dark roof. The west garden is open to Aleje | fixed: cap the west wing and its rear cross range separately, retain the garden gap |
| Two internal fingers | First and second projections east of the garden | Approx. 17 × 80 m each. Full gallery height with four largely blind end fields and glass on the inner roof edges | fixed: place raised north heads and long glazed ridges either side of the paved court |
| Main entrance and transverse range | Middle mapped indentation | Approx. 35 m across, set behind the fingers, with a two-level entrance in a giant order and a glass return overhead | fixed: place the entrance in the paved court and preserve the legacy west access datum |
| East outer range | East portion is joined to the link in the mapped part | Approx. 18 × 80 m. Three tall levels at the end, quieter centre visible from the exhibit yard | fixed: restore the separate stone mass and charcoal cap |
| East court and avenue link | East court is absorbed into the mapped part | Deep rectangular court with a low cross range along the avenue and a full height range to the south | fixed: lower the avenue link to one level and open the middle of the court to the sky |
| South pavilion and plant | Projection on the park edge plus undifferentiated roof | Approx. 39 × 16 m pavilion with a dark shallow hip, and small rooflights and taller equipment on the roofs immediately north of it | fixed: add a distinct pavilion shoulder, secondary rooflights and a setback equipment group |
| Yard part at (93, 273) | 4.3 m LoD2, 8 × 6 m | Low service volume clear of the gallery eaves | not ours: separate city building |
| Yard part at (104, 272) | 4.3 m LoD2, 11 × 6 m | Low service volume clear of the gallery eaves | not ours: separate city building |
| Yard part at (112, 294) | 4.3 m OSM, 15 × 4 m | Low park-side garden part | not ours: separate city building |
| Yard part at (101, 298) | 4.3 m OSM, 6 × 4 m | Low park-side garden part | not ours: separate city building |

## 3. Facade, base to top

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| North | Aleje Jerozolimskie and court mouths | 180 | refs/muzeum/streetview/gGtmCj6o9LabTp2gkaRjtg_h124.jpg | yes | Four blind fields on each inner tip, lower tall dark panes in the inner courts, four stacked bays at each outer tip, nine bays on the main entrance screen |
| West | Palm, west approach and garden | 270 | refs/muzeum/streetview/GpV9bo9x4kmQmSR2y4KVdA_h113.jpg | yes | Twenty narrow axes with three register bands and two high ground arches, giant pilasters, cornice and the roof lettering near Aleje |
| South | Park | 0 | none (park face has only elevated 3D Tiles coverage) | no | Three window registers either side of the park pavilion. Deep square pier slots under the pavilion's dark cap |
| East | Army Museum yard | 90 | refs/muzeum/streetview/-pjGNf-Xa6i7BN5w5wxp_w_h239.jpg | no | Punched stacks toward the park, a largely blind central field, a row of small high windows and the low north link |

`kit_rhythm` uses four equal fields on the four finger ends, twenty equal axes to the west with two lower panes replaced by arches, and nine axes across the public entrance. The long central court returns each use thirteen tall slit bays, with punched upper and lower registers on the outer court faces. Use dark bronze crossbars and recesses with plain squared stone piers. Use a continuous overhanging eave with a shaded underside.

## 4. Roof

The area's top views show dark shallow caps on the outer ranges and two long, silver-blue ribbed rooflights along the inner fingers. Each broad hipped head sits toward the outside of its wing, so the long pale ridge meets the court-side half of the head. The two lanterns have smooth slopes, fine transverse ribs and a dark curb. A transverse glazed ridge connects them at the head of the main entrance. Two small hipped rooflights, a secondary ridge and grey mechanical housings sit behind the glass return. The west lettering (zigzag mark + MUZEUM NARODOWE in serif capitals, F's night photo 2026-12-15) stays on dark rails at the avenue end, facing the palm; by day the white letters hardly show against the sky. The two lantern heads and the ridge between them rise into clear peaks, as in F's day photo of 2026-12-14.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Stone wall and plain piers | pale cream limestone `#dbd0b2` and `#e6ddc6` | M_STONE |
| Plinth, shadow and caps | grey-brown `#b5ac97` and charcoal `#575b62` | M_STONE |
| Window frames and infill | dark bronze `#49423d` and blue charcoal `#3d444c` | M_STONE, M_PANE |
| Paired lantern slopes, ribs and curbs | silver-blue `#8cabb7`, pale metal `#c4d5d6`, charcoal `#383b42` | M_GLASS, M_STONE |
| Transverse return and smaller rooflights | silver-blue `#8cabb7`, pale metal `#c4d5d6` | M_GLASS_ROOF, M_STONE |
| Gate and banners | black steel `#1d1e21`, blue `#3a4496` | M_STONE |

## 6. Ground

Keep the existing entrance reference (-2.95, 276.7), interior reference (24, 251), and the Army Museum displays. The middle court keeps its open black iron gate and six blue banners, with shallow steps facing the entrance and terracotta bands around the mapped pool. Ownership keeps the original museum outline and covers the LoD2 centroid while leaving garden service buildings to the city. Ground the wings, gates and exhibits from the local terrain.

## 7. Night and hours

Night check: refs/muzeum/night/muzeum_night_1.jpg 2019-02-20. Warm amber wash up the west wing's piers. 2020-06-22 (night_2) shows it red and 2013 (night_3) blue with warm lamps at the pier feet, so the colour follows the occasion.

Family: neon and letters, screens and shop glass

Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Letters | Zigzag mark + MUZEUM NARODOWE on the west wing, facing the palm | White `#F4F6F8` | All night | M_LAMP beams + serif letters |
| Lobby | Behind the main entrance piers | Warm amber | All night | `kit_lobby`, M_PAVILION |
| Flood | Stone walls and piers | Soft warm #E7C9A4 | Dusk to dawn | `kit_flood(FLOOD_SOFT)` |

Lower public panes follow the public_dark profile and add sparse amber slots along the courts.

By day and in rain: Low sun warms the pale west piers and the glass ridges reflect the sky. In rain the warm lobby stays in the court and the white letters remain visible above the dark caps. The stone wash is backed by the night photos above.

## 8. Detail level and budget

L3, **7,600 triangles** including the rooftop letters, landscaping at the gate and the existing exhibits. Facade budget estimate 6,820 from `tools/facade_budget.py`, rounded up for hipped ends and rib silhouettes. Verify both reel cameras by day and by night, and all four closeup sides at day, dusk, evening, dead of night and rain.

## 9. Parts table

| Id | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Wings | Stone ranges and shallow roof caps | Four ranges approx. 17 × 80 m | Perpendicular to Aleje | M_STONE | Stone fingers and courts |
| Slots | `kit_pier_slots` and `kit_casements` | Four blind end fields, thirteen bays along the inner returns | North ends, inner courts and pavilion | M_STONE, M_PANE | Giant order and recessed gallery panes |
| West gallery | `kit_casements` and `kit_door` with arch | Twenty axes with two arches | Palm-facing outer wall | M_STONE, M_PANE | Regular window stacks and arches |
| Paired lanterns | `kit_rooflight` over charcoal curbs | Two long ridges with outward-offset hipped heads | Inner fingers | M_GLASS, M_STONE | Smooth slopes and fine transverse ribs |
| Other rooflights | `kit_rooflight` | Transverse ridge and smaller rooflights | Main entrance and rear cross range | M_GLASS_ROOF, M_STONE | Ribbed glass roofs |
| Plant | Boxes | Several compact housings and ducts | Set back on gallery decks | M_STONE | Layered rear and outer roofs |
| Entrance | `kit_pier_slots`, `kit_lobby`, shallow steps | Nine tall bays at the court head | Middle court | M_STONE, M_PAVILION | Warm window wall behind the pier order |
| Roof letters | Stylized zigzag drawn twice + MUZEUM NARODOWE serif capitals | cap 1.65 m, mark 2.8 m tall | West outer wing | M_LAMP | Palm-facing museum sign |
| Forecourt and displays | Existing gate, poles, banners, tank and field gun | Six poles and two exhibits | Main court and exhibit yard | M_STONE | Public approach and Army Museum |
