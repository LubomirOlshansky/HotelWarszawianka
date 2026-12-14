# Smolna 23

## 1. Identity

A narrow freestanding 2020s apartment house at the bus stop off Aleje Jerozolimskie.
Ten dark window axes in pale vertical frames face the avenue. Two stacks of black
railings repeat on both long elevations, with deeper balconies on Smolna. A dark glass
base carries small ivory SMOLNA letters. The thin roof cap and stepped terrace stand
between two blank pale ends.

## 2. Massing

3D check: refs/aleje_west/3dtiles/aleje_west_top.png 2026-12-13, with the south, north and end area orbits.

Photo-built. These tiles predate the finished house. They establish the triangle, sightlines,
the stop, and the relation to the neighbouring blocks. The boundary and 24.1 m cap height come
from OSM part 12270 in `centrum.json`. The 2026 photos govern the building's visible volumes.
The ground plan preserves the approximately 6 × 3 m recess toward the west end of the Smolna
front. The residential volume spans above that recess as seen from Smolna.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street-level plinth | OSM 445 m², 12 corners, 27 × 18 m | Older open triangle. 2026 photos show a glazed ground level with solid pale end returns. | match: retain the mapped plan and its Smolna recess. |
| Residential body | Same OSM part, 24.1 m to the highest roof | Tiles predate the house. In 2026, five rows on Aleje, four on Smolna, and uninterrupted pale end walls. | fixed: finish the pale envelope and bridge the plinth recess upstairs. |
| Attic and terraces | Included in OSM envelope | The 2026 low views show an inset ribbon and projecting pale cap. On Smolna the deep outer terraces sit under a continuous cap. | fixed: separate the inset penthouse from the main terrace slab and cap it at 24.1 m. |
| Low part at −78, 161 | 4.3 m, 4 corners, 13 × 7 m | Part of the lower pavilion group across the garden gap. | not ours: belongs with the east-side pavilion. |
| Smolna north row | Includes LoD2 parts at −164, 133 and −136, 127 and the Indigo outline at −191, 144 | The historic street wall and courts stand across Smolna. | not ours: the gap, street and existing north-side houses stay in place. |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Aleje Jerozolimskie and the stop | 0 | refs/smolna23/streetview/TGH7uxVST98ZSjkYzd_P8w_h012.jpg | yes | Five rows of ten framed windows, two paired black rail stacks, dark foot with pale lettering, glazed top band. |
| east | Lawn and pavilion approach | 90 | refs/sv_aleje_n/streetview/P1glWbg3NQWZX38JlloLFQ_h300.jpg | yes | Blank panelled end, dark horizontal joint at the head of the plinth and a flat slab edge. |
| north | Smolna and its tenements | 180 | refs/smolna23/street/map_1673649963904486.jpg; refs/smolna23/streetview/U5sN9FR5nAITx0Bk-MTBHg_h208.jpg | yes | Four rows and four central punched openings, two deep balcony stacks, closely mullioned shop glass, recessed attic under projecting slab. |
| west | Lawn toward Nowy Świat | 270 | refs/smolna23/streetview/TGH7uxVST98ZSjkYzd_P8w_h012.jpg; refs/smolna23/street/map_2141713523350014.jpg | yes | Blank pale end, textured corner strip, plinth joint and the edges of the projecting Smolna balconies. |
| roof edges | Aleje approach and Smolna | 315 | refs/sv_aleje_n/streetview/TGH7uxVST98ZSjkYzd_P8w_h339.jpg; refs/smolna23/street/map_1673649963904486.jpg | yes | Flat grey slab, pale upstand, dark inset glazing and small planted groups. |

- South, west to east. `kit_rhythm` weights `[1, 1, 1, 1.1, 1, 1, 1.1, 1, 1, 1]`. The rails
  join windows 2–3 and 8–9. Five residential rows span from the 4.2 m high plinth to the
  terrace at 20.4 m. Frames are graphite, with an ivory surround and dark glass. Use
  `Bars.NONE` for the narrow single lights.
- North, east to west. `kit_rhythm` weights `[2.6, 1, 1, 1, 1, 2.6]`. Four rows of central
  casements and French guards on the lower two. Each outer bay has a deep single run with
  two glazed door lights behind it. The main north cap provides an overhang over the ground.
- East and west. Blank, with fine corner ribs, a few broad joint lines and a shadow break
  at the plinth. The black metalwork is on the two long faces.

## 4. Roof

The August Aleje views show an inset terrace band with dark glass, a thin pale cap and
small green planting groups. The June Smolna panorama shows wider outdoor bays at each
end of the north-facing penthouse and a tall band of central glazing below the projecting
slab. Model a flat grey roof and low pale coping. Use a simple roof field where the photos
run out above the visible sections. The Aleje area top shows only the pre-build lot.

## 5. Colour and material

- Wall, pale grey limestone `#d6d4c8` with lighter ivory casings `#eee9dc`.
- Accent, graphite storefront apron `#30373a` and dark graphite rails `#25282b`.
- Frame, warm medium graphite aluminium `#626466`. Upper and plinth glass are separately
  toned blue-grey. Roof membrane is `#666b69`, with pale exposed slab and coping.

Use `M_STONE` for the wall, frames, metal and roof, shared pane modes for glass, and
`M_LAMP` for the letters. All parts are emitted into the site's shared building surface.

## 6. Ground

Keep the triangular lawn, hedge gap and mapped bus stop clear. The existing pavement and
vegetation stay city-owned. The solid base follows the OSM footprint; collision runs around
its full perimeter, including the three exposed walls of the Smolna recess. Put the entrance
and its display glass on the northern sidewalk and keep the small SMOLNA word on the west
half of the south glass. Leave the commercial copy out of the frontage.

## 7. Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: residential grid + screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | West half of the avenue glazing, above sidewalk level | Ivory #FFF0D2 | All night | `kit_letters` with `M_LAMP` |
| lobby | Selected avenue panes by the stop and the recessed Smolna entrance | Warm ivory #FFF0D2 | All night | `kit_lobby` with `M_PAVILION` |

By day and in rain: Low sun warms the avenue frames and west end while the panes keep a blue sky
reflection. At night amber flats appear in pairs between black rails. Look for a short ivory echo
by the stop where wet paving and the shot framing catch the letters and selected glass.

## 8. Detail level and budget

L3. Triangle budget 4,250. The planning tool allowed 3,964 including the cost of open pickets,
dressed casements and 500 triangles for the shell, caps and terrace accents. Verify with the top
and side turntables, four driving-zoom elevations at day, dusk, evening, dead of night and rain,
and the reel still centred at X = −126, Z = 200.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | Surveyed polygonal plinth and upper prism | 27 × 18 m, main deck 20.4 m | OSM 12270, between Aleje and Smolna | Pale limestone and graphite | Freestanding slab with the hedge gap open |
| avenue | `kit_rhythm`, `kit_casements`, `kit_balcony_run` PICKET | Ten axes × five rows, 0.52 m rail projection | South | Ivory, blue-grey glazing, dark metal | Two shallow stacks of paired rooms |
| smolna | `kit_rhythm`, `kit_casements`, French guards, `kit_balcony_run` PICKET | Four central axes plus paired outer doors, four rows, 1.85 m rail projection | North | Graphite, ivory and blue-grey glazing | Two deep balcony stacks around the sashes |
| ends | Blank panel walls and fine corner joints | Two walls of 18 m | East and west | Pale limestone | Flat white ends with low grey bases |
| terrace | Inset penthouse, `kit_ribbon`, slab and upstand | Penthouse about 3.4 m high, cap at 24.1 m | On the main deck | Dark grey roof, ivory and glass | Dark ribbon and planted roof edges |
| foot | Mullioned glazing, `kit_lobby` and `kit_letters` | One high band with selected bright entry bays and a 0.8 m word | Aleje and Smolna | Graphite glass with ivory light | Dark podium and small house name |
