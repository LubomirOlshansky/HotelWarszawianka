# Kamienica Krakowiacy i Górale

## 1. Identity

Mokotowska 57 is Rodryg Mroczkowski's four-storey tenement. Its narrow
white street front has paired stacks of stone balconies held by four atlantes
in folk dress, an arched passage and a long set of courtyard wings.
The daylight Mapillary panorama shows the restored frontage.
[KONE restoration reference](https://www.kone.pl/informacje-referencje/referencje/kamienica-krakowiacy-i-gorale.aspx)

## 2. Massing

Use the named 31-corner outline, including its west-reaching wings.
The 23.7 m Mokotowska face runs from (−173.7, 964.3) toward
(−164.5, 942.5). Both the OSM vertex mean and the LoD2 bounds centre
land in the open yard beside the narrow west range. Its old street
block is `630544014`.

3D check: refs/krakowiacy/3dtiles/krakowiacy_top.png 2026-12-01 (differs/LoD2: the capture is under renovation tarps, so heights follow LoD2 and the street photo)

Map survey: `python3 -I tools/massing_parts.py -230,921,-148,987 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Mokotowska street house | Eastern end of the named 710 m² outline, h 14.2 m. LoD2 reaches about 21 m above its base | Tall shop base and three upper floors, 4 × 3.2 m with extra height at the shops and cornice. Stepped back edge and low grey pitched roof. The capture shows work in progress | differs/LoD2: 15.6 m street eave, grey hip and ridge around 18.0 m, using the restored street photo for the plaster |
| Bent party-wall link and long west range | Same 66 × 23 m outline. 162 m² in the LoD2 band around 17 m | Grey low slopes running roughly east–west. A shallow bend connects the last street bay to a thin range forming the south side of the yard. Four rows face the yard | fixed: 14.9 m eave and 16.7 m low ridge, open yard to the north |
| North crosswing off the west range | Rectangular branch of the same outline at about −205, 958 | Four to five closely spaced levels and a short grey pitched cap. The wider roof across the gap belongs to the neighbouring block | fixed: 14.9 m eave and 17.9 m hip within the crosswing |
| Northeast −172, 937 | h 27.4 m, 377 m², LoD2 24–31 m | Taller adjoining house beyond the party wall, with pale setback levels | not ours: keep its photo front and LoD2 |
| South −208, 982 | h 20.8 m, 893 m², LoD2 17–25 m | Taller separate south house with its own deep pitched roofs and west range | not ours: separate property |
| East −152, 979 | h 17.5 m, 449 m², LoD2 9–10 m | Low irregular roof on the opposite side of Mokotowska | not ours: across the street |
| Northwest −219, 945 | h 14.2 m, 578 m², LoD2 17–19 m | Light zinc-grey roof around an independent court behind Mokotowska | not ours: separate northwest group |
| West −229, 968 | h 14.2 m, 181 m², OSM only | West of the thin tail at the end of the yard, partly hidden by adjoining buildings | not ours: separate mapped outline and yard edge |
| North −189, 929 | h 4.3 m, 119 m², LoD2 about 6 m | Low roof by the north side of the adjoining yard | not ours: detached low building |

## 3. Facade

Mokotowska is the only street front. The June 2026 Mapillary panorama
`map_981624561151719.jpg` shows ten upper axes in a four–two–four
grouping beneath one continuous cornice. The `kit_rhythm` weights from
the south end are `[1, 1, 1.32, 1, 0.72, 0.72, 1, 1.32, 1, 1]`.
The third and eighth axes hold the stacked stone loggias. The narrow
middle pair shares an iron balcony on the second upper row. Each stack
has a pair of stone figures beneath its first slab, with a raised arm
and different hats. Use real projecting balcony runs, with shadowed
loggia glazing and three simplified rail openings at the driving zoom.

The lower upper row has the tall `Head.HOOD` windows, the next has
`Head.LINTEL`, and the short top row has `Head.ARCH`. Each uses dark
walnut with a mullion. The wider central arch beneath the
pair is the carriage gate; the other axes carry arched display bays,
dark door leaves and three short awnings. The base has horizontal
rustication, with a darker plinth and a thick stone course separating it
from the upper rows. Yard ranges have simple panes, with a warmer
stair strip on the north wall beside the bend.

The restored panorama confirms four full levels and the same street
alignment under the renovation tarps. The light cornice projects by a
few decimetres along that alignment. It leaves the signed wall, roof
and footprint dimensions intact.

## 4. Roof

The top view `krakowiacy_top.png` shows a narrow street roof over the
tarped frontage, joined to shallow slate and zinc pitches on the long
yard range and taller crosswing. Use muted zinc greys. Omit the
temporary crane and tarpaulins. The fresh street panorama supports
keeping the restored crown and the unobstructed roof silhouette.

## 5. Colour and material

Pale warm plaster `#ddd9d0` for the street, greige stone accent
`#9c8c78` for the base and balcony shadows, and dark walnut frames
`#55433b`. Use dusty greige `#b2a79a` for the court and slate zinc
`#686a70` for the roof. M_STONE for the shell and trim, M_PANE for
windows and M_PAVILION at the gate overlight. The rear range uses
lighter zinc `#868b8b`.

## 6. Ground

Keep the arched passage at sidewalk grade and carry solid-wall collision
around the outer and courtyard edges. The street base is flush to the
walk. The long southwest wing follows the higher grade beside the court.

## 7. Night and hours

Night check: no night photo (name and address searches yielded daylight and renovation views), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed overlight in the Mokotowska carriage gate | warm cream | dusk to dawn | kit_crown_band with M_PAVILION |
| stairwells | inside the bend, on the north-facing court wall | muted warm white | dusk, fewer panes late | kit_stair_strip |

By day and in rain: Morning light picks out pale Mokotowska plaster and the loggia shadows. Wet paving carries a small glow under the gate, below the brightness of the occupied flats.

## 8. Detail level and budget

L2 triangle budget 1450. The pre-build estimate is 1318, including the
shell, roofs and allowance for the atlantes. Phase 1 checks use the
turntable, the top pair and orbit comparisons. Phase 2 uses the facade
closeups at the driving zoom, including dusk and late night.

```sh
python3 -I tools/facade_budget.py tenement_window:30 loggia:4 balcony_run:4 shopfront:5 gateway:1 panes:76 shade:12 stair_strip:1:4 --base=350 --budget=1450
```

The phase 2 count was 1323 before geometry, using the signed L2 cap of
1450. The base allowance includes the shell, roof, stone courses and
stylised figures.

```sh
python3 -I tools/facade_budget.py tenement_window:30 loggia:6 balcony_run:7 shopfront:3 gateway:1 panes:64 shade:14 stair_strip:1:4 --base=315 --budget=1450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street house | stepped shell and low hip | 23.7 m face, 15.6 m eave | Mokotowska | M_STONE pale plaster and zinc | High ornate frontage |
| yard wings | bent narrow range and crosswing under grey pitches | 14.9 m eave, hip to 17.9 m | west and northwest of the frontage | M_STONE greige plaster and grey zinc | Open court and long rear plan |
| loggias | kit_loggia, kit_tenement_window and figure groups | two stacks, three tiers and four atlantes | Mokotowska | M_STONE and M_PANE | Folk-dress figures holding the loggias |
| gate and shops | arched kit_gateway and kit_shopfront | one gate and five shop groups | Mokotowska pavement | M_STONE and M_PAVILION | Tall commercial base |
