# Smolna 23

## 1. Identity

A contemporary apartment house on the triangular lawn between Smolna and Aleje
Jerozolimskie. Both streets see tall graphite sashes in pale stone and two stacks
of open black rails. The Aleje front has narrow paired balconies and an address on
its dark glass base. Smolna has deeper balconies with planters and a car-lift door.
The metal crown steps back behind two tiers of terraces and a planted parapet.

## 2. Massing

3D check: refs/aleje_west/3dtiles/aleje_west_top.png 2026-12-13, with the west and mid area orbits and `refs/aleje_mid/3dtiles/aleje_mid_top.png`.

Photo-built. The area tiles establish the triangular site, hedge gap and neighbours.
Their imagery predates completion. The OSM envelope and finished street views supply
the footprint and height. The NDI render shows the upper balcony offsets and planting.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Plinth | OSM part 12270, 445 m², 12 corners, 27 × 18 m | The old tile shows the site in the lawn. The finished views show a dark glazed base and pale ends. | match: use the existing simplified outline and the roughly 6 × 3 m Smolna recess. |
| Stone body | Same OSM part, height tagged 24.1 m overall | The finished photos show five stone rows on Aleje and four over the taller Smolna base. | fixed: bridge the entry recess, with the stone cornice about 19.6 m above the site datum. |
| Lower setback | Included in the 24.1 m envelope | August shows glass above the Aleje cornice. The developer render shows a continuous lower glass guard on Smolna. | fixed: set the glazing about 0.9 m back from Aleje and 1.45 m from Smolna. |
| Upper setback and roof | Included in the 24.1 m envelope | The developer render shows two asymmetrical upper Smolna slabs and trees above the metal crown. August shows a dark screen at the east end. | fixed: step the metal storey back again, add two black cantilevers on Smolna and place planting and screening on the roof. |
| Pavilion part at −78, 161 | OSM, 4.3 m, 13 × 7 m, 84 m² | Low part across the lawn gap in the mid and west orbits. | not ours: belongs to the east pavilion group. |
| Indigo at −191, 144 | LoD2, 14.2 m, 40 × 32 m, 1,190 m² | Historic street wall near the west end of Smolna. | not ours: leave the avenue approach and street gap open. |
| North parts at −164, 133 and −136, 127 | LoD2, 14.2 and 10.9 m, 1,005 and 949 m² | Historic Smolna front and courts across the street. | not ours: retain the older row across Smolna. |
| North part at −112, 120 | LoD2, 14.2 m, 43 × 26 m, 970 m² | Separate north-side mass near the pavilion end. | not ours: city-owned north row. |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Aleje Jerozolimskie and the stop | 0 | refs/smolna23/streetview/TGH7uxVST98ZSjkYzd_P8w_h012.jpg, refs/smolna23/photos/smolna23-day-2026.png | yes | Five rows of ten single casements, two five-high stacks of shallow paired balconies, dark base and ivory address, continuous glazed terrace guard. |
| east | Lawn and pavilion approach | 90 | refs/smolna23/photos/smolna23_corner_sv.png, refs/sv_aleje_n/streetview/P1glWbg3NQWZX38JlloLFQ_h300.jpg | yes | Blank pale end, faint panel joints, a fine corner rib, dark base seam and two short slots. Dark roof screen above a stepped top. |
| north | Smolna and its tenements | 180 | refs/smolna23/photos/smolna23_developer_render.jpeg, refs/smolna23/streetview/U5sN9FR5nAITx0Bk-MTBHg_h208.jpg, refs/smolna23/street/map_1673649963904486.jpg | yes | Four rows of eight dark openings. Four central guarded sashes and pairs of unequal doors behind two deep end stacks. Grey lift door on the left and dark glazed shopfronts to its right. |
| west | Lawn toward Nowy Świat | 270 | refs/smolna23/streetview/TGH7uxVST98ZSjkYzd_P8w_h012.jpg, refs/smolna23/street/map_2141713523350014.jpg | yes | Blank pale panels with a thin dark base joint, corner rib and the exposed balcony edges. |
| roof edges | Aleje approach and Smolna | 315 | refs/smolna23/photos/smolna23_developer_render.jpeg, refs/smolna23/photos/smolna23_corner_sv.png | yes | Pale cornice, blue-grey glass guards, two charcoal upper decks on Smolna, a metal upper wall, rooftop screen, low trees and trailing greenery. |

- Aleje, west to east. `kit_rhythm` is `[1.15, 1.02, 0.94, 1, 0.91, 0.91, 1, 0.94, 1.02, 1.15]`.
  Window groups are single, pair, four singles, pair, single. The narrow casements are `Bars.NONE`.
  Each of the five rows adds rails across axes 2–3 and 8–9. A broad pale surround marks each opening.
- Smolna, east to west. `kit_rhythm` is `[1.45, 1, 1, 1, 1, 1, 1, 1.45]`.
  The wide doors use `Bars.MULLION`, their narrow companions use `Bars.NONE`, and four central
  lights carry French guards. Four rows have both end balconies, with a planter in each run.
- The ends have panel joints with little contrast, a darker base and a narrow ribbed corner strip.

## 4. Roof

The Aleje top tiles predate the roof. The developer's Smolna render shows the full-width lower
terrace, the short upper cantilever to the east and a longer one toward Nowy Świat. The August
corner view confirms a projecting dark roof screen at the east end and small plants above the roof
line. NDI's brochure shows a warm deck surface and edge planting. The model uses a compact
screened canopy, a small timber deck and planting visible from the streets. The interior plan,
plant species and exact locations remain unverified. The crown cap is 24.1 m, with vegetation
and screening above it. [NDI project brochure](https://ndid.pl/wp-content/uploads/2025/12/smolna_folder_300x240_3.pdf#page=12)

## 5. Colour and material

- Wall, pale grey architectural stone `#d4d3cc`, with warmer `#eeece3` surrounds.
- Accent, near-black `#24272a` for rails and `#292d30` for the storefront frame.
- Window frames, graphite aluminium `#3a3d40`. Glazing is cool smoke `#3b4c58`, with blue-grey guards.

The crown uses grey zinc `#85847e` with charcoal slab edges, a grey-green membrane and muted foliage.
Stone, metal, planters and plants use `M_STONE`. Glass and letters use shared modes on the same
landmark surface.

## 6. Ground

Preserve the mapped outline, recess, collision perimeter, hedge gap and bus stop. On Smolna put
the closed car-lift door east of the dark shop and entrance glass. On Aleje place the street address
`SMOLNA 23` on the west half of the glass and a subdued Polish leasing panel on the east half.

## 7. Night and hours

Night check: no night photo (new house, none published yet), family default

Family: residential grid + screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | West half of the avenue glazing above the sidewalk | Ivory #FFF0D2 | All night | `kit_letters` with `M_LAMP` |
| lobby | Selected panes by the stop and inside the Smolna recess | Warm ivory | All night | `kit_lobby` with `M_PAVILION` |
| crown | Setback apartments above the terraces | Pale amber when occupied | Flats schedule | `kit_ribbon` with `kit_flat` and `kit_night` |

By day and in rain: Low sun warms the avenue and west stone. The terrace and shop glass take the
cool sky in daylight. At night the lettering and lobby carry the strongest reflections where wet
paving and the line of sight catch them near the stop.

## 8. Detail level and budget

L2 under rule S6 pending a documentary night photo. Triangle budget 4,250. The S4 exception
retains the existing reel mesh ceiling for the two documented setback floors, open balcony rails
and roof garden. Verify the complete turntable, driving-zoom
shots at day, dusk, evening, dead of night and rain, and day and night reel stills at X = −126, Z = 200.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | Recessed polygonal plinth and upper prism | 27 × 18 m, 19.6 m to cornice | OSM 12270, between the two streets | Pale stone | Freestanding envelope and recessed entry |
| avenue | `kit_rhythm`, `kit_casements`, `kit_balcony_run` PICKETS | Ten axes × five rows, 0.50 m rail depth | South | Pale stone, graphite, smoke glass | Two shallow paired balcony stacks |
| north | `kit_rhythm`, `kit_casements`, `kit_french_balcony`, `kit_balcony_run` PICKETS | Eight axes × four rows, 1.53 m rail depth | North | Graphite, pale stone and smoke glass | Deep end stacks and guarded centre |
| ends | Blind walls with `kit_joints` | About 18 m wide | East and west | Pale grey stone | Quiet end walls with a low dark seam |
| terrace | Stepped prisms, `kit_ribbon`, `kit_balcony_run` GLASS | Two setbacks below the 24.1 m cap | Above the stone body | Grey zinc, charcoal, blue-grey glass | Continuous lower guard and unequal upper slabs |
| roof garden | Screened canopy, planted boxes, low trees, trailing leaf faces | Small clusters at the perimeter and on the deck | Roof and terrace edges | Dark metal, muted foliage, warm-grey deck | Roof silhouette for the reel |
| foot | Car-lift door, shop glass, `kit_lobby` and `kit_letters` | One tall base band | Aleje and Smolna | Graphite, warm glass, ivory letters | Garage opening, lit entrance and street address |
