# Kościół Nawiedzenia Najświętszej Maryi Panny

## 1. Identity

The Gothic church at Przyrynek 2 stands along the Vistula escarpment.
A stepped brick west gable fronts the three-aisled nave. On the south
side a tall rectangular belfry with its own steep tiled roof projects
toward the street. A polygonal choir and two small white chapels with
green copper helmets cluster at the river end.
[Heritage inventory](https://zabytek.pl/pl/obiekty/srodmiescie-kosciol-par-pw-nawiedzenia-nmp)
· [Museum of Warsaw](https://kolekcje.muzeumwarszawy.pl/pl/obiekty/15635/)

## 2. Massing

Use the 72-point named outline to replace the old OSM shell and the
single 402-triangle LoD2 run. The local axis points east-northeast
(0.943, −0.333) from (−1022, −2247). Split its 43 × 36 m envelope into
the central nave, low lean-to aisles, stepped lower choir, two chapels,
low north-east service part and the independently roofed belfry. Use
the nave wall proportions and LoD2 roof heights because it is one tall
interior volume. Each chapel shows two full window tiers beneath its
crown, with the north chapel also showing a high oculus band.

3D check: refs/nawiedzenia_nmp/3dtiles/nawiedzenia_nmp_top.png 2026-12-04

Map survey uses `python3 -I tools/massing_parts.py -1060,-2280,-975,-2210 --heights`.
The south and north views show the nave stepping down into both aisles.
The west view establishes the stepped gable above the main entrance.
The west and south face views recheck the belfry against the nave.
Its ridge stands about 13 m higher, consistent with the 31.4 m LoD2
peak and the grade at the site, so keep the signed tower height.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Central nave and west gable | Named 993 m² outline, h 14 m, LoD2 central ridge about 18–19 m | Long steep red tiled roof with a stepped brick west end and a clerestory strip above the aisle slopes | fixed: 11.4 m eave and 19.7 m ridge with real stepped gables |
| North aisle | Outer north edge within the same ring, LoD2 southern and northern low roof bands 8–10 m | Lower red lean-to roof with three broader openings and visible pier rhythm | fixed: 6.2 m outer eave to a 9.1 m inner shoulder with a visible clerestory |
| South aisle | Same ring, behind the tower | Red lean-to under the clerestory, interrupted by the bell tower and the south chapel | fixed: 6.2 m outer eave to 9.1 m at the nave |
| Choir and polygonal apse | East end of the named outline, LoD2 ridge drops below the main nave | Lower red roof continues east and folds down onto a faceted brick termination | fixed: 11.0 m eaves and a 17.8 m ridge running into a polygonal hip |
| Belfry and roof | Projects south in the named ring, one LoD2 run with the church; top y 31.4 m | Thick feet, tall independent brick shaft and a steep red tiled saddle between stepped gables | fixed: 9.5 × 9 m shaft, 26.4 m shoulders and 32.6 m ridge on church grade |
| North chapel | North projection on the east third of the same outline, LoD2 green roof crown about 21 m | Tall white two-tier block with green flared helmet and narrow upright finial | fixed: carry the walls to 13.6 m, copper rising to 19 m and finial to 22.4 m |
| South chapel | South projection east of the belfry, LoD2 bands around 10 and 17 m | Lower two-tier white mass under an independent rounded green helmet | fixed: 10.8 m eave, helmet to 16.0 m and finial to 18.0 m |
| North-east service return | Rectangular portion of the same outline between chapel and apse | White low wing with green sloping roof beside the north chapel | fixed: 6.5 m outer eave, 9.2 m inner edge |
| Dom parafialny | Separate 155 m² outline at −1032, −2271, h 7.6 m | Terracotta-roofed house across the drive north of the nave | not ours: separate parish house |

## 3. Facade

Use `kit_rhythm([-0.7, 1.4, -0.7])` for the west entry axis. Place a
pointed brick portal with the shared lancet panel, one narrow pointed window
above, and five blind vertical recesses in the stepped top, arranged
`[0.65, 1, 1.25, 1, 0.65]`. Use the shared stone-window kit only at
the actual pointed surrounds, with dark grey mullions and sparse
vertical bars. Along both long clerestory walls keep the rhythm of
three openings `[1, 1, 1]`. The north aisle uses `[1, 1, 1]` between
masonry buttresses. The south rhythm `[1, 0.8, -2.2, 0.63]` leaves the
tower join blind. At the river end use a pointed aperture in
each of three outer choir planes and blind margins by the chapels.

Group the belfry openings as `[-0.82, 1, 1, -0.82]` in the lower
paired stage, `[-0.9, 1, -0.9]` for the central bell opening and
`[0.9, 0.82, -0.42, 0.93, 0.9]` for the small top register.
Seven narrow blind plaster fields follow the two stepped gables.
Both white chapels get `[-0.9, 1, -0.9]` on each exposed face
with two levels of dark framed windows. The low north-east service
return uses `[1, 1.1]`. Shade the brick string courses and hood edges.

## 4. Roof

The north-up 3D top separates the long tile ridge, the two lean-to
roofs, the lower faceted choir roof and the tower's transverse tiled
saddle. The north copper helmet is broader and taller than the
south helmet. Keep their flared hips and pointed finials in the
silhouette. The smaller service roof steps down east of the north
chapel and keeps its own muted copper.

## 5. Colour and material

Wall brick `#a66b52`, accent buff render `#d9c5ab`, window frames
charcoal-brown `#4a3c35`. Chapel limestone plaster is `#e0ddd0`.
Use terracotta roof tile `#935449` and aged copper `#73a99b`.
Use M_STONE for the shell, roofs and surrounds, and dark M_PANE for
the openings in the facade pass.

## 6. Ground

Keep both entrances and the small church plateau on actual terrain.
Use wall-foot collision along the mapped boundary, with the tower
base and the ends of the structural buttresses kept inside it.
The streets and the escarpment path are served by the surrounding map.

## 7. Night and hours

Night check: no night photo (the listed night image could not be fetched from the image host), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | west gable and street side of the belfry | warm amber | dusk to dawn | kit_flood(FLOOD_WARM) |

By day and in rain: Low sun warms the west gable and the south tower shoulder. In rain the wet forecourt reflects cool ambient light below the warm tower wash.

## 8. Detail level and budget

L2 triangle budget 1050. Pre-build estimate 911, including a 475
triangle massing allowance. Review the roof comparison first,
then the facade and night sheets in the facade pass.

```sh
python3 -I tools/facade_budget.py casement_dressed:22 casement:12 panes:14 gateway:1 lesenes:3:6 shade:12 --base=475 --budget=1050
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave | steep gable, lean-to aisles and structural buttresses | about 22 × 25 m, 19.7 m ridge | Przyrynek entry axis | M_STONE brick and terracotta | Tall clerestory between two lower aisles |
| choir | prism with faceted hip | 19 m deep, 17.8 m ridge | escarpment end | M_STONE brick and terracotta | Polygonal end below the main roof |
| tower | brick shaft and stepped saddle | 9.5 × 9 m, 32.6 m ridge | south aisle projection | M_STONE brick and dark tile | Separate square belfry |
| chapels | two plaster towers with copper helmets | north 22.4 m and south 18 m to finial | either side of choir | M_STONE plaster and copper | Two green caps frame the apse |
| service | shallow shed roof | 7 × 6 m, up to 9.2 m | east of north chapel | M_STONE plaster and copper | Low annex under the east roof shoulder |
| bays | kit_casement, kit_lesenes and kit_shade | two long fronts and tower tiers | nave and bell shaft | M_PANE and M_STONE | Slender Gothic openings and blind gable fields |
| entry | shared lancet panel | one pointed central doorway | west end | M_STONE brick and dark wood | Entry beneath the stepped gable |
