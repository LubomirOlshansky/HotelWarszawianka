# Kamienica Juliana Różyckiego

## 1. Identity

The tenement at Kłopotowskiego 30 has a light restored front, oversailing
iron balconies, an arched entrance, a cool metal roof and a tall blind
brick party wall. Two lower wings flank its rear court. The city recorded
work on both wings during the 2019–21 renovation.
[City renovation report](https://rewitalizacja.um.warszawa.pl/archiwum/sites/rewitalizacja.um.warszawa.pl/files/zalaczniki/artykul/raport_z_monitorowania_za_2019_m.k._08.pdf#page=56),
[2019 and 2020 facade photographs](https://foto.czarnota.org/warszawa/2020/11/07/warszawa-kamienica-ul-ignacego-klopotowskiego-30-w-2019-i-2020/)

## 2. Massing

3D check: refs/prokuratura_praga/rozycki/3dtiles/kamienica_rozyckiego_top.png 2026-12-01

The date is the lane's reference label. The local images were captured on 5
December. Survey: `python3 -I tools/massing_parts.py 620,-1950,735,-1838 --heights`.
Treat the main range and its two short wings as one site, with the existing
Na Okrzei model and adjoining rear block outside the zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named range at 676, −1888 | h 10.9 m, 24 corners, 456 m², LoD2 bands 14 and 16 m | Four visible residential levels × 3.2 m on the street range. Broad zinc ridge with chimneys and a high exposed brick wall | fixed: 12.8 m eave, 15.8 m zinc ridge |
| West side wing of named part | Long southward leg within the same polygon | Narrow, darker pitched strip along the open court. Blind brick side wall toward the later development | fixed: eave 10.6 m, top 13.0 m, leave the court open |
| East wing at 693, −1892 | h 10.9 m, 81 m², six corners, LoD2 11–13 m | Narrow grey-roofed wing between the two court walls | fixed: give the east wing its own 10.6 m eave and 13.0 m roof |
| Part at 680, −1869 | h 7.6 m, 46 m², LoD2 5, 9, 10 m | Low zinc piece at the west tail, with the dark court behind it | fixed: low stepped end, eave 7.4 m, peak 9.3 m |
| Rear block at 696, −1872 | h 10.9 m, 444 m², LoD2 about 14 m | Broad opposing roof and several attached pieces at the far side of the trees | not ours: separate mapped rear plot |
| Na Okrzei at 658, −1863 | h 27.4 m, existing model, the old survey has only ground samples | The old Tiles capture shows an open area against the brick wall | not ours: keep the later mapped residential block |
| Part at 704, −1904 | h 17.5 m, LoD2 17–21 m | Larger adjoining brick tenement northeast under a cool pitched roof | not ours: separate street property |
| Part at 714, −1921 | h 14.2 m, 123 m², partial LoD2 | Small part behind or beside the northeast block | not ours: beyond the party wall |
| Part at 721, −1910 | h 4.3 m, 156 m² | Low inner-court footprint of the next property | not ours: next courtyard |
| Part at 731, −1853 | h 20.8 m, 287 m², LoD2 22 m | Taller frontage beyond the rear part | not ours: outside the court |
| Praski Ogródek at 682, −1949 | h 4.3 m, 41 m², LoD2 about 3 m | Low detached street structure at the far north | not ours: across the street |
| Part at 632, −1921 | h 4.3 m, 642 m², LoD2 about 5 m | Long low roof beyond the west junction | not ours: detached block |
| Part at 640, −1940 | h 4.3 m, 211 m², LoD2 5–6 m | Low grey roof on the same far-side plot | not ours: detached block |

## 3. Facade

Use the conservation-era street photograph alongside the 3D images, which
show the more weathered roof. Read eight principal axes on Kłopotowskiego
`[1, 1, 1.1, 1, 1, 1.1, 1, 1]`, with the opening rhythm near the tree
checked at street level in Phase 2. Place an arched gateway and paired iron
balconies in the central group, lean stone heads on the upper rows, and
shorter sashes in the last row. The west party wall facing Na Okrzei reads
blind (`[-1]`). Use smaller regular casements on the court faces and
plain plaster by the side wings' walls.

## 4. Roof

The top and rear orbit views show a zinc double pitch over the main range
and low darker slopes along the west and east wings. Preserve the gap
between the two wings. Use a few restrained chimneys on the main ridge
and one low chimney on each side wing in the full detail pass.

## 5. Colour and material

Use warm cream render `#d2bba4`, pale stone trim `#eee4d1` and dark painted
wood frames `#6f5143`. The sheltered walls read as faded brick `#a7826d`
and the blind wall shows older brick variation. Use zinc blue-grey `#71808c`
on the street roof and charcoal-grey `#555e66` on the wings. Use M_STONE
and M_PANE.

## 6. Ground

The arched entrance is set into the street wall. Follow the actual walls for
collision, including both wing ends, and leave the planted court as city
ground. The exterior lift from the later restoration needs a field check on
the proper court side before adding detail.

## 7. Night and hours

Night check: no night photo (the address search and renovation gallery show daytime), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | arched gateway overlight | warm amber | dusk to dawn | kit_crown_band with M_PAVILION |
| stairwells | courtyard wing landings | soft warm white | all night | kit_stair_strip |

By day and in rain: The stone trim and zinc ridge separate in low sun. Lit
rooms and the gateway give small warm reflections on the wet pavement.

## 8. Detail level and budget

L2 triangle budget 1250. Pre-build estimate 1108, including 260 for
massing and roof forms.

```sh
python3 -I tools/facade_budget.py tenement_window:24 french_balcony:6 casement_dressed:9 panes:32 gateway:1 shade:8 chimney:5 --base=260 --budget=1250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front range | long prism, gable with short ridge ends | 31 × 12 m, top 15.8 m | Kłopotowskiego outline | M_STONE cream and zinc | High street house and blind brick end |
| side wings | tapered prisms and mono-pitch roofs | crests near 13 m | either side of court | M_STONE brick and charcoal | Lower court wings |
| west stub | low prism with short sloping cap | 8 × 6 m, top 9.3 m | west wing tail | M_STONE brick and zinc | Keeps the tail lower than the wall |
| street | kit_tenement_window, kit_french_balcony and kit_gateway | eight axes, four levels | street face | M_STONE and M_PANE | Pale stone surrounds and ironwork |
| night | kit_crown_band and kit_stair_strip | one overlight and two stairs | gate and court | M_PAVILION and M_PANE | Warm entries and small landings |
