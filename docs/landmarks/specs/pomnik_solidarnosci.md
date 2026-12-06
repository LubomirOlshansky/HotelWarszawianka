# Pomnik Solidarności

## 1. Identity

A horizontal concrete fragment crossed by an upward sweep of rust-orange steel at Świętokrzyska and Kopernika. The wall incorporates pieces of the Berlin Wall. [Unveiling report with photographs](https://www.warszawa.pl/pomnik-solidarnosci-w-warszawie/)

## 2. Massing

OSM sculpture point (−274.63, −333.08). Align the long concrete slab roughly northwest–southeast on the triangular green. The rust silhouette stands across the slab, reaching 2.8 m at the high end. Dimensions are estimated from inauguration photos.

3D check: refs/pomnik_solidarnosci/3dtiles/pomnik_solidarnosci_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py -282,-340,-267,-326 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Concrete memorial wall | Sculpture point, no footprint | Top and southern orbit show grass and the crossing path but no resolved concrete wall at the monument point. Contemporary inauguration photos show the slab | differs: add the documented 2021 wall to the mapped site |
| Rising steel silhouette | Generic three-slab sculpture | The top capture does not distinguish the steel. Photos show the rust-orange word cutting diagonally through the wall | differs: build the rising steel mass where the contemporary photos show it |
| Triangular grass paths | Existing city paving and planted areas | Top view clearly shows the grass paths and adjacent roadway | not ours: preserve the mapped public paths |

## 3. Facade

The concrete has two engraved fields facing the path and the darker Berlin Wall insert on the opposite face. The rust steel retains the signed rising envelope and abstract gaps. The sculpture has no window bays.

## 4. Roof

The top is a pale plane interrupted by the rust sheet crossing at an angle. The tile top provides the path orientation only.

## 5. Colour and material

Use grey concrete #ada9a1, an inset grey #77756f and weathering steel #895238 in M_STONE.

## 6. Ground

Put only the wall and its steel at the sculpture point. Keep the triangular paths and garden clear. Collision is confined to the solid slab.

## 7. Night and hours

Night check: no night photo (there was no monument-specific night image in the source set), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Public sculpture lit by the surrounding city |

By day and in rain: Low sun warms the rust-orange steel. In rain the pavement reflects street lighting beside the monument.

## 8. Detail level and budget

L1 triangle budget 320. The pre-build count includes 225 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=225 --budget=320
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wall | low concrete slab with inset | 8.0 × 1.2 × 1.45 m | triangular skwer | M_STONE concrete | Pale horizontal mass |
| steel | faceted rising sheet | up to 2.8 m | diagonally through one end | M_STONE rust steel | Stepped sculptural silhouette |
