# Gmach Inżynierii Środowiska Politechniki Warszawskiej

Nowowiejska 20. Site key `inz_srodowiska` in `landmarks/srodmiescie.gd`, queue 32.
Stefan Jaczewski and Jan Reda designed the 1970–77 teaching building as a seven-storey south
wing and a ten-storey west wing. [PW campus profile](https://www.pw.edu.pl/kampus/gmach-inzynierii-srodowiska).

## Identity

- A long strip of horizontal concrete and glazing addresses Nowowiejska. A taller slab runs
  north into campus, with a lower neck at the elbow.
- The outer end wall is rough concrete, with a narrow stair opening stack. The courtyard side
  carries water-coloured mosaic panels and the south face has photovoltaic inserts.
- Flat charcoal roofs carry dark arrays and compact mechanical housings. The lower, older
  buildings east and north of the L have their own roof profiles.

## Massing

3D check: refs/inz_srodowiska/3dtiles/inz_srodowiska_top.png 2026-12-01

The supplied views drape the imagery over almost flat terrain at this address. The top identifies
the two perpendicular roof decks, the step between them and the arrangement of roof equipment.
Use the Mapillary street and west-side frames in `refs/inz_srodowiska/photos/` and PW's storey
counts for the vertical form. For teaching rooms the estimate is 7 × 3.7 = 25.9 m and 10 × 3.7
= 37 m. The LoD2 bands near 31 m and 42 m include the extra height of the real sections and
roof edges. The phase 1 decks use those measured bands as the closer fit.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main L at −1120, 1487 | Named 13-corner OSM shell, 73 × 65 m, 1989 m², uniform tag 24.1 m | Two flat roof decks of unequal width and length. The orbits flatten the walls | fixed: preserve plan and split the L at the neck and the west wing |
| Nowowiejska wing | South bar about 73 × 16.5 m, LoD2 roof band 31 m | Long charcoal deck with dark stacks and PV rows. Seven storeys from PW and street photos | fixed: roof deck 30.7 m, low charcoal perimeter edge and grouped panel banks |
| West wing | North-running bar about 17 × 42 m beyond elbow, LoD2 roof band 42 m | Narrow charcoal roof with two compact heads and panels. Ten storeys from PW, with a rough concrete end | fixed: roof deck 41.5 m, plant below 44 m |
| Elbow / neck | Approx. 12 × 6.5 m stepped part between the two bars | Light rectangle across the roof break, where the tall wing's end wall is folded into the top image. LoD2 shows the connector at about 29 m | fixed: narrower setback neck with flat 29.4 m cap below both slabs |
| Gmach Mechaniki at −1088, 1460 | 22-corner named part, 40 × 23 m, own LoD2 run | Separate pale building and pitched grey roof inside the visual L, across the yard | not ours: keep the city model and its gap to both wings |
| Budynek Starej Kotłowni at −1050, 1482 | 40-corner named outline with its own LoD2 run | Long pitched hall east of the south wing, associated chimney farther east | not ours: separately mapped historic boiler house |
| Vent at −1097, 1484 | Round 2 m wide, 4 m tag, marked `metro_vent` | Small service object in the courtyard, unclear in the flattened 3D view | not ours: city metro object |

Map side: `python3 -I tools/massing_parts.py -1138,1444,-1038,1514 --heights`. Remove the main
OSM shell and the single LoD2 run at (−1099.92, 1479.48), whose centre is out in the yard. Keep
the run centres of Mechaniki (−1087.26, 1459.41) and the boiler house (−1050.97, 1481.87).

## Facade

The Nowowiejska wing has horizontal strips of aluminium glazing. In Mapillary
`map_647158223830118.jpg` and the flattened front in `inz_srodowiska_top.png`, dark
PV bands run between the upper ribbons. The 2022 campus frames
`map_823613082160720.jpg` and `map_166137259416101.jpg` show the court mosaic,
low aluminium-framed glazing and the stair axis in the mostly blank north end.

| Face | kit_rhythm | Detail and levels |
| --- | --- | --- |
| Nowowiejska | `[1×6, -0.6, 1×17, -0.6, 1×6]` above `[1×24]` | Six window strips, with three dark PV bands between the upper central ribbons. Twenty-four lower modules pair a tall aluminium sash with a muted green panel |
| West end of the low wing | `[1, 1, -1.9, 1, 1]` | The covered entrance is below the blind centre of four upper axes |
| West side of high wing | `[1×7, -0.86, 1×12]` | Nine upper bands and a taller ground ribbon. Separation and module count are an estimate from the side views |
| North stair end | `[-3, 1, -2]` | A single narrow stack of nine landings in the rough concrete wall |
| Tall wing above the elbow | `[1, 1, 1]` within the middle 2.72 m | Three rows of triplets on the exposed south return |
| High wing facing court | `[1×6, -1.35, 1×10]` | Blue-teal glazed-tile accent in the wide gap between tall ribbons |
| Low wing facing court | `[1×5, -1.2, 1×10]` | Wider plain panes on the low wing, with one mosaic strip. The eastern party return is blind |

Numbers with `×` give repetitions of one weight. The lower south facade and the upper
PV break are visible from both directions along Nowowiejska. Trees and the flattened
tiles conceal some individual mullions. Preserve the visible divisions into fields and
the distinct low and high wing rhythms. Use `kit_ribbon` and `kit_shade` above the
taller base. Use `kit_lesenes` around the recessed west door, a shallow solid base beneath
it and a thin canopy over the steps. There is a small ledge at the lowest north stair pane.

## Roof

`refs/inz_srodowiska/3dtiles/inz_srodowiska_top.png` shows two nearly flat charcoal decks with
light parapet edges. South wing upper roof has several staggered rows of dark rectangular solar
banks, with bins and skylight/PV groups nearer the deck centre. West wing has a less crowded roof
with two pale service heads and dark panels. Group the largest silhouettes into seven banks on
the south deck and two panel fields on the west roof. Use muted blue-grey on the arrays.

## Colour and material

Wall grey-beige concrete `#b6b1a6` (M_STONE), accent blue-teal `#3f8289` for the court mosaic
and stair stripe, frames aluminium `#e1e3de` with smoky cool panes `#637983` (M_PANE).
South facade PV is dark blue-grey `#3d4c5e`. Main roofs are charcoal `#555a61`, parapet
copings are light concrete and the neck roof is warmer grey `#77776e`.

## Ground

The covered main entrance is off the west campus approach from the Nowowiejska gate. Show the
shallow stairs, nameboard and recessed glazed door, with the canopy clear of the pedestrian route.
The accessible secondary entrance is reached at grade on the campus side. The street edge is
a continuous low concrete base behind the parking strip. [PW accessibility survey, photos 1 and 6](https://is.pw.edu.pl/wp-content/uploads/2024/01/14-Final_Inzynierii-Srodowiska_4012024.pdf).

## Night and hours

Night check: no night photo (address, nocą and iluminacja searches yielded daylight or other PW buildings and the retrieved street views were daylight), family default

Family: office tower

Profile: public_dark

The faculty publishes weekday opening hours of 07:00–22:00. Allow occasional late classroom
light at dusk and a dark classroom grid after closing. The ground-floor labs use the kit's sparse
workroom ranks (`industrial`). The upper teaching rooms follow `public_dark`.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main west entrance at the covered campus steps | warm ivory | dusk to dawn | kit_lobby |
| stairwells | narrow vertical stack at the north end of the high wing | muted cool white | dusk to dawn | kit_crown_band, one cool M_PAVILION pane per landing |

By day and in rain: Low sun grazes the west concrete and the south strips reflect sky in their
aluminium-framed glazing. The wet west approach picks up the small pool of warm entrance light,
with cooler reflections under the stair axis.

## Detail level and budget

L2 triangle budget 2400. The full facade estimate is 2188 triangles. The original 560 base allowance
includes the shell, roof banks and plant, the entrance light and ground bands. Use plain panes
on the low court face and group the PV seams. The signed-off volumes are the basis of the
top-first comparison. Review the four light levels at driving zoom.

```sh
python3 -I tools/facade_budget.py ribbon:6:29 ribbon:9:19 ribbon:9:16 casement:24 panes:150 lesenes:2:10 canopy:1 stair_strip:1:9 shade:18 --base=560 --budget=2400
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| south_wing | low flat slab | 73 × 16.5 m, deck 30.7 m | Nowowiejska | M_STONE grey-beige | Long street frontage |
| west_wing | tall flat slab | 17 × 42 m, deck 41.5 m | campus side | M_STONE grey-beige | Ten-storey return |
| neck | stepped flat connector | 12 × 6.5 m, 29.4 m top | inside elbow | M_STONE concrete | Step between slabs |
| roof_equipment | low rectangular banks and plant heads | seven south banks, two west groups and two heads | both charcoal decks | M_STONE blue-grey and light concrete | PV roof silhouette |
| bands | kit_rhythm, kit_ribbon and kit_shade | six street and nine campus-facing upper rows | south, west and courtyard | M_PANE glass and concrete | Horizontal ribbons with PV and mosaic accents |
| stair | kit_crown_band on a shadowed frame | nine small openings | west wing's north end | M_PAVILION glazing | Single narrow stack in blank wall |
| entry | kit_canopy, kit_lesenes and kit_lobby | one sheltered door and shallow steps | west campus approach | M_STONE and M_PAVILION | Lit entrance at the elbow |
