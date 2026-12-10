# Pomnik Ignacego Jana Paderewskiego

## 1. Identity

A low, seated bronze by the rose garden at the main entrance to Park Ujazdowski. The seat, coat and bent knees make a broad silhouette over a pale rectangular inscribed base. [Warsaw Parks Department](https://zzw.waw.pl/nasze-tereny/parki/park-ujazdowski/)

## 2. Massing

OSM point (86.36, 1319.77), facing west toward the gates. Approximate 3.25 m total massing from the Mapillary statue and approach views.

3D check: refs/pomnik_paderewskiego/3dtiles/pomnik_paderewskiego_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py 80,1313,93,1327 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Apron and pedestal | Statue point only | Top and orbit tiles are coarse. Mapillary shows a dark flush strip and pale short stone block | fixed: wide low pad with a pale 0.75 m base |
| Seated casting | Generic standing figure | 3D relief unreadable. Mapillary and closer park photos show a seated silhouette, with the knees and feet forward | fixed: seated group 2.4 m high, visible seat back |

## 3. Facade

Three dark engraving bands pick out the name and dates on the pale pedestal. The rear is the broad bronze chair back. The sculpture has no window bays.

## 4. Roof

From above, the shoulders and head sit over the rear half of the seat with knees in the front half. The top capture resolves park colour only.

## 5. Colour and material

Use muted dark bronze #46534e, buff granite #b7ad98, and a charcoal apron #525452 in M_STONE.

## 6. Ground

Set the thin apron into the path-side pad. Preserve the open rose beds and the approach from the main path.

## 7. Night and hours

Night check: no night photo (park day photos and local night searches yielded no clear sculpture light), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Public sculpture lit by the surrounding city |

By day and in rain: The west plane of the pale base takes low warm sun. The dark wet apron can reflect existing park lights.

## 8. Detail level and budget

L1 triangle budget 290. The pre-build count includes 220 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=220 --budget=290
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pad | rectangular apron | 3.5 × 3.2 m | path edge | M_STONE dark stone | Low foreground |
| base | short rectangular prism | 2.25 × 1.65 × 0.75 m | apron centre | M_STONE pale granite | Light band under bronze |
| seat | seated low-poly figure and chair | 2.4 m high | back half of base | M_STONE bronze | Bent knees and chair back |
