# Kancelaria WUM

## 1. Identity

The low campus building tagged Kancelaria WUM sits behind Oczki on the Chałubińskiego side. Its long shallow roof, low west-side wings and taller neighbor define its silhouette from above. The university lists Kancelaria Lindleya at Chałubińskiego 5. [University organization directory](https://bip.wum.edu.pl/attachments/4274/download#page=24)

## 2. Massing

3D check: refs/kancelaria_wum/3dtiles/kancelaria_wum_top.png 2026-12-01

The line follows the lane's reference date. The supplied and refreshed captures dated December 4 resolve only terrain. Use the named outline and the GUGiK roof survey. The Oczki imagery gives context around the gate, with the main building obscured in part by the street range. Map survey: `python3 -I tools/massing_parts.py -1600,960,-1460,1105 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kancelaria main range | Named outline at −1538, 1026, overall 44 × 28 m and 1067 m², OSM 7.6 m | Tiles unresolved. Survey has a 44 × 20 m two-storey bar (2 × 3.7 m plus base) with a shallow grey gable | fixed: 8 m eaves and 9.6 m ridge |
| West lean-to | Same outline, 27 × 5.3 m | Tiles unresolved. Survey shows a one-storey run with the roof stepping down west from the main bar | fixed: shed to 3.9 m with a western eave at 3.6 m |
| South link | Same outline, about 6.6 × 8.2 m | Tiles unresolved. Survey shows a separate one-storey volume touching the taller neighbor | fixed: low link under a near-flat roof at 4.25 m |
| North roof upstand | LoD2 only, about 4 × 2.7 m | Tiles unresolved. Low rectangular cap on the east pitch near mid-building | fixed: cap to 9.8 m |
| Southeast roof upstand | LoD2 only, about 4 × 2.4 m | Tiles unresolved. Low rectangular cap nearer the south end | fixed: cap to 9.7 m |
| Southwest roof upstand | LoD2 only, about 2.2 × 1.5 m | Tiles unresolved. The highest small volume on the west pitch | fixed: cap to 11.05 m |
| Oczki street range at −1559, 1039 | 498 m², tag 14.2 m, roof bands 17–21 m | Tiles unresolved. Its pitched roof and much taller street wall are separate in the survey | not ours: adjoining Oczki building west of the link |
| Dom Medyków | h 14.2 m, 484 m², LoD2 9–16 m | Tiles unresolved. Separate elongated roof across Oczki | not ours: across the street |
| Katedra i Zakład Medycyny Sądowej | h 10.9 m, 1,609 m², LoD2 7–17 m | Tiles unresolved. Distinct roofs around two courts southeast of the site | not ours: separate forensic-medicine building |
| Campus range at −1584, 990 | 1,507 m², h 10.9 m, LoD2 11–16 m | Tiles unresolved. Separate U-shape northwest | not ours: beyond the campus lane |
| Part at −1505, 994 | 51 m², h 7.6 m | Tiles unresolved. Short east-side shell | not ours: east of the service lane |
| Part at −1508, 999 | 185 m², h 7.6 m | Tiles unresolved. Narrow east-side shell | not ours: east of the service lane |
| Part at −1463, 1096 | OSM-only, 94 m², h 6 m | Tiles unresolved. Small separate plan at the southeast corner | not ours: beyond the campus frontage |
| Part at −1574, 1004 | OSM-only, 34 m², h 5 m | Tiles unresolved. Small rectangle within the northwest court | not ours: outside the named ring |
| Part at −1496, 988 | 55 m², OSM 4.3 m, LoD2 about 6 m | Tiles unresolved. Square roof in the east yard | not ours: detached east-yard building |
| Part at −1514, 1006 | 43 m², OSM 4.3 m | Tiles unresolved. Narrower part on the east service lane | not ours: independent of the Kancelaria |
| Part at −1579, 1023 | OSM-only, 14 m², h 4.3 m | Tiles unresolved. Isolated ground structure west of the site | not ours: in the neighboring yard |
| Part at −1524, 995 | OSM-only, 4 m², h 2.5 m | Tiles unresolved. Small footprint north of the east eave | not ours: clear of the named ring |
| Part at −1534, 972 | 253 m², OSM 4 m | Tiles unresolved. Low detached northern building | not ours: north of the lane |
| Street buildings farther west and tall hospital range east | LoD2 at −1596, 1042, −1606, 1064 and −1458, 982 | Tiles unresolved. Taller surrounding roofs in GUGiK and in views along Oczki | not ours: campus neighbors |

## 3. Facade

The Oczki photos show pale campus buildings and a fence. The decorated Oczki street range in `photos/map_288888496058203.jpg` is a separate LoD2 run. Its portico and window counts belong to that neighbour. The signed low south face and campus-lane side use provisional `kit_rhythm` groups `[1, -0.65, 1.4, 1]` and `[1, 1, 1, 1.35, 1, 1, 1]` respectively. Use warm-white framed cross-bar sashes, a darker plinth and taller lower openings. Apply plain punched panes on the courtyard side and a single row on the west lean-to. The vestibule sits in the existing recess between the two low roofs. Its exact bay needs a photo from the campus lane.

## 4. Roof

Use the LoD2 survey's low two-pitch longitudinal grey roof and its measured three upstands. Give the west roof a slight fall to the court and keep the south link lower than the main eaves. The roof colours are provisional under the blurred tiles.

## 5. Colour and material

Wall muted warm plaster `#cbc0ac`, accent darker base stone `#81786a`, frames warm white `#eeeae1`. Use M_STONE on the walls and grey roof `#666b70`, M_PANE for windows and M_PAVILION at the vestibule.

## 6. Ground

Keep the drive and fence line open along Oczki. Retain the small recess between the lean-to and south link. A modest unlit plaque marks the campus door. The INFO card gives its name in Polish and English. Run collision along the modelled perimeter.

## 7. Night and hours

Night check: no night photo (campus and address searches yielded daytime street context), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed door off the campus approach | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: The sun lights the southwest end and picks out the low roof edges. Wet paving reflects a small vestibule glow after the offices have emptied.

## 8. Detail level and budget

L2 triangle budget 775 from an estimate of 669. Phase 1 uses the top and orbit views. Facade and night closeups follow in phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:28 panes:26 shade:8 canopy:1 chimney:3 --base=215 --budget=775
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | shallow gabled rectangular bar | 44 × 20 m, ridge 9.6 m | long axis north to south | M_STONE | Low main range |
| lean-to | shallow shed | 27 × 5.3 m, height 3.6–3.9 m | west | M_STONE | Service roof facing court |
| link | flat prism | 6.6 × 8.2 × 4.25 m | southwest | M_STONE | Low connection to the adjacent range |
| roof caps | three prisms | 2.2 × 1.5 m and two about 4 × 2.5 m | main roof | M_STONE | Small raised roof volumes |
| walls and entry | kit_casements and kit_lobby | two window rows and one recessed door | campus approach and yard | M_PANE, M_PAVILION | Pale frames and small lighted vestibule |
