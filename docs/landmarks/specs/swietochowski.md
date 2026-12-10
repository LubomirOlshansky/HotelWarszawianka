# Willa Feliksa Świętochowskiego

**Phase 1 status: parked at the east boundary.** The named outline reaches x = 2182.9 m. The playable rectangle ends at x = 2181.7 m.

## 1. Identity

The villa at Kawęczyńska 39 is a low 1903 courtyard outbuilding, partly hidden by mature trees and attached near taller brick ranges. It reads as a long dark-roofed strip with a shallow change in the wall line. The [heritage register entry](https://zabytek.pl/pl/obiekty/g-244333) identifies the building and its date. The [site photo account](https://bedeker.waw.pl/index.php/2025/12/20/kaweczynska-39-dawna-posesja-feliksa-swietochowskiego/) describes the surviving rear lot. The Mapillary photos in `refs/swietochowski/photos/` show the approach and the tenements in front.

## 2. Massing

3D check: refs/swietochowski/3dtiles/swietochowski_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 2135,-2650,2210,-2588 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Willa at 2172, −2619 | 4.5 m, nine corners, 20 × 7 m, 136 m² | Low dark strip obscured by trees, provisionally one storey and shallow pitched roof | differs: full outline crosses x = 2181.7 and the complete house is parked |
| Part at 2163, −2609 | 10.9 m, 143 m² | Taller attached-looking narrow roof with a clear pale ridge, around three levels | not ours: courtyard range oriented across the villa |
| Part at 2168, −2591 | 14.2 m, 278 m² | Taller edge building with its own flat-to-shallow cap, around four levels | not ours: neighbouring tenement |
| Neighbour east of the court | Beyond the survey centres | Separate pale roof and tall gable glimpsed past the tree canopy | not ours: outside the named footprint |

## 3. Facade

The villa sits behind the street front. Use provisional courtyard rhythm `[1, 1, -1.2, 1, 0.9]` for the low band, with a blind break at the access or junction. Court and end windows should remain modest. The dark strip is under tree cover in the orbit and street images show mostly the taller neighbour. Confirm the actual bay order from inside the court before any facade build.

## 4. Roof

The top tile suggests a shallow dark felt roof under foliage. The much taller pale-grey ridge southwest of it belongs to the adjacent range. Pending a clear face or leaf-off photo, plan roughly 3.2 m to the eaves and 4.7 m to the top.

## 5. Colour and material

Provisional wall warm grey-brown `#817067`, darker masonry accent `#5d514b`, aged cream window frames `#c7bdae`. Use charcoal grey `#555358` for the roof and shared M_STONE and M_PANE.

## 6. Ground

Keep the villa inside its courtyard access, set away from the tracks. Preserve the approach and tree cover. A plain house number is sufficient.

## 7. Night and hours

Night check: no night photo (register and project searches showed daylight views and the villa is screened from the street), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Sparse residential windows only |

By day and in rain: Sun reaches the court in patches through the trees. A lit interior would make a small warm reflection close to the wall.

## 8. Detail level and budget

L2 triangle budget 360 from the provisional 322-triangle plan. Review the surveyed massing and the visible bays if the whole outline comes into play.

```sh
python3 -I tools/facade_budget.py casement_dressed:14 panes:8 gateway:1 shade:3 --base=120 --budget=360
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| low_house | narrow prism and shallow roof | 20 × 7 m, about 4.7 m maximum | in the inner yard behind Kawęczyńska | M_STONE warm grey-brown | Low heritage strip |
| bays | kit_casements and kit_shade | one row | courtyard | M_PANE with aged cream trim | Short sash windows |
| entrance | kit_gateway square | single doorway | court access | M_STONE dark masonry | Modest threshold |
