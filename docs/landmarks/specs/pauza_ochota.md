# Pauza Ochota

## 1. Identity

Joteyki 3 is a pale, warm-toned residential building completed in 2023.
A long framed street elevation with an entrance cut runs in front of
two short arms that frame a south-facing garden court. Tall brown
screens and deep balconies distinguish the sheltered side.
[Grupa 5 project and photo gallery](https://www.grupa5.com.pl/projekty/pauza-ochota)
[Unibep construction portfolio, p. 54](https://unibep.pl/images/Dla_mediow/katalog/2024/UNIBEP_katalog_handlowy_-_07_2024_-_EN.pdf#page=54)

## 2. Massing

Use the named OSM outline. The Joteyki axis runs along (0.9992, 0.040)
from (−3026.6, 1586.2); positive depth is south. The supplied top,
orbit and face tiles all show a low-resolution terrain mesh with no
resolvable building verticals. The footprint and street elevation
therefore come from OSM and the project gallery. Unibep describes five
storeys and the occupancy permit records six above ground. Keep the
five visible levels at the street rim and use a recessed sixth as the
working interpretation. The 3D manifest lists 2026-12-04.
[Developer's deed template citing the occupancy permit, p. 7](https://unidevelopment.pl/sites/default/files/paragraph.attachments.field_attachments/2024-03/pauza_ochota_wzor_aktu_przeniesienia_wlasnosci.pdf#page=7)

3D check: refs/pauza_ochota/3dtiles/pauza_ochota_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -3075,1515,-2900,1680 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pauza Ochota street bar at −2994, 1599 | h 20.8 m, 27 corners, 59 × 29 m envelope, 1062 m², OSM only | Tiles unresolved. Grupa 5 shows pale residential framing over a taller recessed level facing Joteyki | fixed: retain the long frontage and set its five visible levels to 17.0 m |
| West courtyard arm | West leg of same outline, projects about 16 m past the court wall | Tiles unresolved. Project describes the U and the open planted court | fixed: keep the deeper bar at the west end and the full-height return |
| East courtyard arm | East leg of same outline, ends at about 29 m depth with a narrower toe | Tiles unresolved. Project confirms a landscaped court with inward-facing terraces | fixed: retain the stepped tip and keep the eastern housing separate |
| Recessed upper tier | Included in the broad h 20.8 m tag | Tiles unresolved. Occupancy permit counts six levels and street material shows five dominant bands | differs: a 20.3 m recessed tier is a working fit. Its extent needs a current overhead image |
| Part at −3015, 1519 | h 19.0 m, LoD2 17–19 m | Unresolved in tiles; across the northern green space | not ours: separate northern residence |
| Part at −2914, 1527 | h 17.5 m, LoD2 20–22 m | Unresolved, northeast survey edge | not ours: independent northeast block |
| Part at −2946, 1642 | h 17.5 m, LoD2 20–22 m | Unresolved, behind the southeast boundary | not ours: south-side residential range |
| Part at −2958, 1598 | h 17.5 m, LoD2 28–30 m | Unresolved, immediately east of the site outline | not ours: older tall residential block at the east party line |
| Part at −2962, 1525 | h 17.5 m, LoD2 ~20 m | Unresolved north of Joteyki | not ours: separate estate block |
| Part at −2965, 1555 | h 17.5 m, LoD2 17–21 m | Across Joteyki in pre-construction street views | not ours: existing northern apartment row |
| Ambulance station at −3062, 1594 | h 15.0 m, LoD2 ~14 m | Unresolved, west of the plot | not ours: Wojewódzka Stacja Pogotowia Ratunkowego |
| Part at −2992, 1522 | h 14.2 m, LoD2 17–19 m | Unresolved northern row | not ours: separate northern residence |
| Part at −2993, 1559 | h 14.2 m, LoD2 17–19 m | Across Joteyki in pre-construction street views | not ours: existing northern frontage |
| Part at −3016, 1558 | h 14.2 m, LoD2 ~17 m | Across Joteyki in pre-construction street views | not ours: existing northern frontage |
| Part at −3037, 1517 | h 14.2 m, LoD2 17–18 m | Unresolved northwest row | not ours: existing northwest residence |
| Part at −3039, 1562 | h 14.2 m, LoD2 18–19 m | Across Joteyki in pre-construction street views | not ours: existing northwest frontage |
| Part at −3060, 1558 | h 14.2 m, LoD2 17–19 m | Northwest roof beyond the project frontage | not ours: existing northwest block |
| Part at −2959, 1635 | h 7.6 m, LoD2 ~10 m | Unresolved southeast service range | not ours: outside both courtyard wings |
| Part at −3060, 1603 | h 6.0 m, LoD2 ~7 m | Unresolved by the ambulance station | not ours: independent station annex |
| Part at −2942, 1666 | h 5.0 m, LoD2 2–6 m | Unresolved at south edge of survey | not ours: small southern structure |
| Part at −2960, 1668 | h 4.3 m, LoD2 ~4 m | Unresolved at south edge of survey | not ours: separate small southern roof |
| Part at −2964, 1628 | h 4.3 m, nearby LoD2 | Unresolved southeast of the court | not ours: outside the east arm |
| Part at −2976, 1663 | h 4.3 m, OSM only | Unresolved beyond the court | not ours: southern outbuilding |
| Part at −3049, 1632 | h 4.3 m, OSM only | Unresolved southwest of the courtyard | not ours: outside the west arm |
| Part at −3050, 1608 | h 4.3 m, nearby LoD2 | Unresolved at station's east edge | not ours: separate small structure |
| Part at −2949, 1619 | h 4.0 m, LoD2 ~5 m | Unresolved at the east neighbour's rear | not ours: separate outbuilding behind the eastern neighbour |

## 3. Facade

On Joteyki a recessed ground lobby divides the service front, with four
regular upper window bands framed in pale concrete. Use this working
`kit_rhythm` per section, based on the alternating broad window fields
and narrower screen fields in the gallery. The west section uses
`[-1, 1, 2, 1, 2, 1, 2, 1]` from its blind end, and the east section
uses `[1, 2, 1, 2, 1, 2, 1]`. The short physical return over the
entrance is blind as well. Final repeat counts need a
square-on current street photo. Give the broad panes tall dark mullions
and a slim sill. The warmer ceramic tone marks the edges of the wider
bays and the shop and entrance fascias.

On the garden side, fit grouped loggias and plate balconies to the
central bar and the two projecting arms. Keep the opposite party wall
at the east tip quiet. Simpler glazing on the two short outer returns,
with a one-bay vertical stair strip by each court entrance.

## 4. Roof

Use a flat neutral membrane and shallow coping along the pale street
rim. Add a flat grey upper tier with exposed terrace strips. The tile
top has no readable rooftop detail, so the first model uses clean decks
and reserves vents and the exact terrace divisions for a current roof
reference. The garden court stays open down to grade.

## 5. Colour and material

Use pale warm concrete `#ddd7cb`, one cedar ceramic accent `#956c4c`
and charcoal bronze frames `#484541`. Darker shaded base
`#a19b91`, muted glazing `#71818a`, roof `#747575`. Use M_STONE,
M_PANE and M_PAVILION.

## 6. Ground

Cut the street entrance into the ground plan and roof its recess
with the projecting residential floor. Keep ground-level shop bays
flush elsewhere. Collide with the outer ring and the courtyard walls
while leaving the void and pavement clear. Use an address plate or
the fictional `KWARTAŁ JOTEYKI` in place of the development mark.
[Entrance portico photo by the cladding contractor](https://www.bspsystem.com/realizacje/budynek-mieszkalny-pauza-ochota-w-warszawie/)

## 7. Night and hours

Night check: no night photo (searches found daylight project photographs and evening marketing renders), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glass inside the recessed entry on Joteyki | warm cream | dusk to dawn | kit_lobby |
| edges | short ceiling strips in the timber-lined entry recess | warm white | dusk to dawn | downward-facing M_LAMP strips |
| stairwells | narrow glazed bays facing the court entrances | soft warm white | dusk to dawn | kit_stair_strip with glass_lantern |

By day and in rain: The west return and concrete frames warm at dusk. At night, the wet Joteyki paving catches the entry lights. The residential panes stay irregular and fade flat by flat.

## 8. Detail level and budget

L2 triangle budget 2450. Pre-build estimate 2256 including the court
walls, upper terrace and the entrance lighting allowance.

```sh
python3 -I tools/facade_budget.py casement_dressed:92 casement:36 loggia:15 balcony_run:18 shopfront:4 stair_strip:2:5 shade:16 --base=330 --budget=2450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | recessed prism | 4.2 m high | north edge and court arms | M_STONE, M_PAVILION | Shop base and shaded entry |
| street bar | long rectangular part of U | 59 × 12.5 m, to 17.0 m | Joteyki | M_STONE, M_PANE | Four pale framed rows over the base |
| west arm | stepped prism | extends 16 m south of bar | west of court | M_STONE, M_PANE | Deep residential wing |
| east arm | stepped prism | extends 16 m south of bar | east of court | M_STONE, M_PANE | Shorter-width stepped toe |
| upper tier | inset flat prism | to 20.3 m | set back from street and arms | M_STONE | Recessed upper silhouette |
| court balconies | flat slab and rail | 1.2–1.7 m projection | inside the U | M_STONE, M_PANE | Garden-facing outdoor rooms |
