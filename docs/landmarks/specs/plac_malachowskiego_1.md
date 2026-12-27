# Plac Małachowskiego 1

## 1. Identity

Plac Stanisława Małachowskiego 1, Reja school, centre (-906, -530), plan F6 303 and 5347. The 2026 GUGiK top-down view in `refs/zacheta/ortho.jpg` shows two solar arrays on the east classroom roof. The oldest wing faces east toward the church. The church photo shows the start of the motto at the cornice. [School contact and address](https://www.rej.edu.pl/kontakt/).

## 2. Massing

3D check: build/mk/f6_lod2_top.png 2026-12-26, GUGiK height plot and Google Photorealistic 3D Tiles orbit at refs/zacheta_sq/3dtiles/zacheta_sq_h000.png, refs/zacheta_sq/3dtiles/zacheta_sq_h045.png, refs/zacheta_sq/3dtiles/zacheta_sq_h090.png. The height top can be regenerated with `python3 -I tools/massing_parts.py -1012,-590,-869,-415 --heights=build/mk/f6_lod2_top.png`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Historic stem | part of T outline, h 17.5 m | laser roof near 25 m, pale high wall across from the church | fixed as the taller stem |
| Classroom crossbar | part of 303 | laser roof near 14 m, long yellow horizontal range | fixed as its own volume |
| Gym | 5347, h 14.2 m | 8 m low roof between the crossbar and Królewska | fixed to the measured roof level |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | church and Biskupia | 90 | refs/trojca/street/mly_757651944940164.jpg | yes | Cornice, sash head and a fragment of the sculpted lunette on the older wing |
| North | Królewska | 180 | none (the street view is blocked by Zachęta and trees) | no | Low gym end and north face of the classroom range |
| West | yard and side lane | 270 | none (no ground-level view of the yard) | no | Three-light groups on the crossbar visible from the oblique orbit |
| South | school court | 0 | none (no ground-level view of the yard) | no | Tall plain inner faces frame the court |

The photograph shows the crown of the old wing only. The aerial supports the other elevations and their broad window rhythm.

## 4. Roof

Grey-green shallow roof on the classroom crossbar, slightly darker sheet above the old school, dark roof on the gym. Low solar arrays stand on the classroom roof.

## 5. Colour and material

Old pale plaster #d3cdc4, yellow rendered classroom wing #d6cc9c, pale joinery #eeece3 and blue-grey sheet #778388.

## 6. Ground

The old stem meets the crossbar on a shared edge. The gym footprint closes its north edge and keeps the yard open.

## 7. Night and hours

Night check: no night photo (the supplied church-side photo is daytime), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | roof service housings and stacks share the stone surface |

By day and in rain: the pale older façade takes the morning sun and the yard panes reflect the bright sky.

## 8. Detail level and budget

L2. Triangle budget 2130. Measured 1852 triangles.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| school | tall notched stem | about 24.4 m | square side | plaster | older window, cornice and shallow lunette |
| classrooms | long crossbar | about 14 m tall | east–west | yellow render | repeated classroom windows |
| gym | low hall roof | 33 x 13 m | near Królewska | grey sheet | separate low volume |
