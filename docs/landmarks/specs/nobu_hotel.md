# Nobu Hotel Warsaw

## 1. Identity

The 2020 extension at Wilcza 73 fills the acute island between Wilcza and Koszykowa.
Its rounded west nose, alternating charcoal floor bands and low glass base lead into
the cream former Rialto tenement at Emilii Plater. The historic corner has a chamfer
and stacked small balconies.
[Medusa Group](https://medusagroup.pl/projekty/uzytecznosci-publicznej/nobu-hotel/)
[Warsaw Architecture Award](https://www.nagroda-architektoniczna.pl/content-dir/uploads/2022/01/nagroda-architektoniczna_katalog_7-edycja-1.pdf#page=22)

## 2. Massing

3D check: refs/nobu_hotel/3dtiles/nobu_hotel_top.png 2026-12-01

The capture sidecar is dated 2026-12-03. The top resolves the roof plan and
colours. The obliques flatten the site, so use the street photos and architect's
seven-storey description for heights. Split the named outline near (−1097, 1203)
and (−1091, 1219). Three projecting storeys alternate with recessed ones above
the tall ground floor. The first projection extends about 1.45 m past the base.
Both street faces converge at the rounded west nose.

Survey used python3 -I tools/massing_parts.py -1165,1178,-1058,1243 --heights.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Modern Wilcza–Koszykowa wedge | West of the 84 × 37 m, 1,347 m² hotel outline. Tag 24.1 m. Pre-extension LoD2 run around (−1123, 1215) | Rounded acute west end, charcoal bands and grey flat roof broadening east. Street photos establish seven levels, about 7 × 3.2 m with a taller base | fixed: seven stacked plates, with alternating projections and a 24.1 m highest floor |
| Former Rialto on Wilcza and Emilii Plater | Northeast end of the same ring. LoD2 bands near 26, 28 and 31 m | Cream chamfered corner, five upper rows over the base on the street photo and a slate-grey attic. Top shows a short higher roof at the east end | fixed: 24.4 m eaves and a grey mansard to 28.7 m |
| Junction and terrace | Narrow elbow of the hotel ring | Street photos show a recessed dark seam west of the old wing, with a low connection and a terrace | fixed: 6.2 m recessed junction under the open seam |
| Modern roof plant | Roof over the western OSM wedge postdates LoD2 | Pale boxes grouped at the broad east end of the flat deck | fixed: three grouped rooftop volumes on the eastern half, tops at 25.5–26.4 m |
| Koszykowa 70 | Separate outline at (−1078, 1220), 369 m², 24.1 m tag, LoD2 levels near 26, 28 and 31 m | Pale frontage on Koszykowa and its own round roof feature, south of the hotel wing | not ours: Koszykowa 70 has its own address, map shell and LoD2 run |
| Wilcza 72 | Part at (−1122, 1184), 397 m², 17.5 m tag, LoD2 levels near 18–24 m | Separate roof range on the north side of Wilcza | not ours: across Wilcza |
| Gatehouse opposite the nose | Part at (−1131, 1242), 6 m², 4.3 m tag | Small street structure south of Koszykowa | not ours: beyond the Koszykowa pavement |
| Buildings beyond the survey box | Separate city outlines west, east and south | Long post-war frontage across Wilcza at the nose, apartments across Emilii Plater and a pale institution across Koszykowa | not ours: surrounding blocks across public streets |

## 3. Facade

Use long narrow panes in grouped modules. On Koszykowa use kit_rhythm with
[1.2, 1, 1, 1, 1, 1, 1, 1, 1, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, -0.6].
On Wilcza use
[1.2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, 0.8, -0.6, -0.8].
These are grouped glazing modules counted by eye, with narrow glazing
wrapping the nose. Use three narrow bays on the short Wilcza return
before the blind terrace junction. Use kit_curtain
with charcoal mullions, broad shadow breaks under the overhangs and
kit_loggia at the three recessed levels. The first elevated row has taller
clear glazing. Break the street-level glass into five shopfront modules per face.

On the historic wing use [1, 1, 1.15, 1, 1, 0.85] on Wilcza, [0.85]
on the chamfer and [1, 1.1, 1, 0.9] on Emilii Plater, with the party
wall at the end. Use kit_tenement_window on the dressed stone rows
and slimmer sashes with cross bars on the other rows. Keep the small
iron balconies above the chamfered corner door. The old base has
rusticated pale stone, a brown plinth and a slender glazed canopy.

## 4. Roof

The Tiles top shows a flat grey taper over the new wing with pale plant
toward the broad end. Group the plant into three boxes at 1.4–2.3 m
above the deck. The older zinc-grey roof has a short steep lower slope
and a shallow upper cap. The street photo shows small dark dormers
above the cornice. Allow four small chimney or vent boxes for the detail pass.

## 5. Colour and material

Modern wall is dyed charcoal concrete #404649, with a blue-grey glass and
terrace accent #698489 and near-black frames #20292b. The Rialto wall is
cream stone #d6c8b3, its base is tobacco stone #91785f and the old frames
are dark wood-grey #514943. Roofs are blue-grey membrane #656c70 and zinc
#535860. Use M_STONE for massing and M_PANE for glazing in the detail pass.

## 6. Ground

The recessed modern ground storey leaves a sheltered edge under the
first overhang. Use collision on the ground ring and at the old walls.
At the chamfer, retain the shallow entry steps and the clear pavement
under the canopy. Set the restaurant glazing behind the curved overhang.

## 7. Night and hours

Night check: no night photo (the published dusk photo host disallows local retrieval), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

The architect's published dusk exterior gives the colour reference for warm
ground-floor glazing. Higher bands stay cool while they reflect the sky.
[Medusa Group and Nate Cook exterior series](https://www.metalocus.es/en/news/a-fragment-new-york-warsaw-nobu-hotel-medusa-group)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | modern Wilcza entry, just above the glass | warm white | dusk to dawn | kit_edge_line, using the shared glyphs to spell NOBO in M_LAMP |
| lobby | Wilcza entry and glazed corner base | soft warm cream | dusk to dawn | kit_lobby |

By day and in rain: The south-facing curve catches low sun in its blue-grey glass. In rain the warm ground floor puts a low streak on the Koszykowa pavement.

## 8. Detail level and budget

L2 triangle budget 2550, from the pre-build estimate of 2286 including
massing, roof and sign allowance. Take the turntable for phase 1 and the day
and night closeup sheet with the facade.

    python3 -I tools/facade_budget.py curtain:12:20 loggia:6 shopfront:10 tenement_window:36 casement:36 panes:40 gateway:1 canopy:1 shade:16 chimney:4 --base=500 --budget=2550

The phase 2 estimate is 2466 triangles with short grouped ribbons on the
shallower storeys and the NOBO letters included in the base allowance.

    python3 -I tools/facade_budget.py curtain:6:13 ribbon:32:6 loggia:6 shopfront:8 casement:30 casement_dressed:29 tenement_window:20 french_balcony:5 gateway:1 canopy:1 shade:22 chimney:4 --base=510 --budget=2550

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wedge | seven stacked rounded triangular prisms | 56 m long, 24.1 m high | west of the seam | M_STONE charcoal | Alternating projecting and recessed plates |
| link | low recessed prism | 6.2 m high | between old and new | M_STONE charcoal | Terrace over the junction |
| rialto | chamfered prism and two roof slopes | 24.4 m eaves, 28.7 m roof | northeast of seam | M_STONE cream and slate | Stone corner and zinc attic |
| plant | three short boxes | 1.4–2.3 m high | broad half of modern roof | M_STONE grey | Flat rooftop group |
| ribbons | kit_curtain and kit_loggia | seven levels | Wilcza, Koszykowa and nose | M_PANE blue-grey | Glazed bands, dark recesses and planters |
| sash | kit_tenement_window and kit_casement | five upper rows | Rialto street fronts | M_STONE trim and M_PANE | Pale stone surrounds and darker sash |
| entrance | kit_shopfront, kit_lobby and canopy | ground storey | street bases and Rialto corner | M_PAVILION and M_STONE | Recessed lobby and old glass canopy |
