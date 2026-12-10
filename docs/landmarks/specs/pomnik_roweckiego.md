# Pomnik Stefana Roweckiego „Grota”

## 1. Identity

A 2005 grey granite monolith at Chopina. The upper half becomes a trench-coated figure with a squared military cap. Pedestal and figure share the same stone. [Public monument record](https://en.wikipedia.org/wiki/Stefan_Rowecki_%22Grot%22_Memorial)

## 2. Massing

OSM point (−17.96, 1242.66), approximately east toward the avenue. Use a 6.25 m overall height, shared between the pedestal and the faceted figure.

3D check: refs/pomnik_roweckiego/3dtiles/pomnik_roweckiego_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py -24,1236,-12,1249 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Square pedestal | Statue point only | The site is coarse in the top and orbit captures. Daylight photo shows a tall, square grey shaft | fixed: separate low ground pad and 3.2 m shaft |
| Coat, shoulders and cap | Generic bronze-like figure | Tile relief unreadable. Public photos show square coat planes emerging from the shaft and a low military cap | fixed: continuous angular granite silhouette |

## 3. Facade

Four recessed-looking lines and a dark anchor relief articulate the face. The letters P and W overlap into the anchor shape. The coat planes remain blocky and broad. The sculpture has no window bays.

## 4. Roof

The small square cap ends the sculpted silhouette. Its sideways brim and bevel come from the street image and are unresolved in the blurred top view.

## 5. Colour and material

Use cool-grey granite #9b9996, a darker carved plane #757774 and a pale chip edge #b8b6b1 in M_STONE.

## 6. Ground

Set the foundation below the path grade and keep the path open on the monument's edges. Preserve street furniture outside the pad.

## 7. Night and hours

Night check: no night photo (available images were taken by day and no dedicated fixture could be verified), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Public sculpture lit by the surrounding city |

By day and in rain: Side light picks out the projecting granite planes. Wet grey stone takes a muted highlight from the avenue lamps.

## 8. Detail level and budget

L1 triangle budget 190. The pre-build count includes 128 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=128 --budget=190
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | continuous granite prism | 2 × 1.8 × 3.2 m | at the Chopina point | M_STONE grey granite | Tall square shaft |
| carving | angular tapered figure | 3.05 m above shaft | same centre | M_STONE grey granite | Trench coat and squared cap |
