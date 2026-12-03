# Pałac Teppera-Dückerta

## 1. Identity

Pałac Pod Czterema Wiatrami at Długa 38/40 frames an open entrance court
with two long cream wings and a set-back central range. Low orange-red
tile ridges turn around the court, with hipped pavilions at the street
and at the two garden corners. The three-axis sculpted frontispiece and
the four wind figures above the iron street fence identify the palace at
ground level. [Warsaw heritage inventory](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=187)
· [Courtyard photos](https://mwfc.pl/lokacja/palac-pod-czterema-wiatrami-warszawa/)

## 2. Massing

3D check: refs/teppera_duckerta/3dtiles/teppera_duckerta_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -1415,-1490,-1296,-1399 --heights`.
The reference source log records a 2026-12-03 export. Keep the named
outline's party-wall seams and open southeast court. The local origin is
the garden corner at (−1385.4, −1441.2), with u northeast along (0.717, −0.697)
and v toward Długa. The west wing is skewed away from the east wing.
Three tall floors at about 3.7 m each and the eave zone give an eave
around 12 m, with the main tile ridges at 16.8–17.3 m. The whole LoD2 run
has its bounds centre inside the court at (−1347.71, −1443.51).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named palace outline at −1349, −1448 | 40 corners, 53 × 62 m, 1525 m², h 14 m. LoD2 roof bands 14 and 16 m, ridge near 17.6 m | Three cream ranges enclosing the court on three sides. Tile pitches continue around the corners. The street edge is an iron gate and fence | fixed: replace the run and shell with three connected ranges and an open court |
| Central range and court projection | About 28 × 13 m between the rear corner pavilions, one outline with the wings | Three tall levels. Narrow projection on the central three axes facing the court, long tiled ridge between the end hips | fixed: 12.2 m eaves and 16.8 m central ridge, with the shallow court projection |
| Southwest wing and Długa pavilion | Long wing plus angled street end in named outline | Three levels, long tiled ridge, hip across the projected street end. Shares a seam with the grey roof at Długa 42 | fixed: preserve the skew and bring the red hip to the mapped party wall |
| Northeast wing and Długa pavilion | Wing tapers toward its eastward hook in the named outline | Three levels and a red ridge roughly perpendicular to the central range, including the short Długa return at the northeast end | fixed: connect the wing to its hip and keep the seam at Długa 36 |
| Two garden corner pavilions | Projections at the two ends of the rear range, inside the named outline | Hips stand forward of the recessed central garden wall. Roofs continue into the wings | fixed: retain both setbacks and raise the hips toward the 17.3 m ridge |
| Forecourt | Open cutout in the named outline | Paving and planted oval, open to the sky and to the gated street mouth | match |
| Długa 36 at −1312, −1471 | 9 corners, 173 m², h 14 m, LoD2 ridge near 17 m | Short adjoining street building. Separate pitched and grey roof surfaces beyond the northeast seam | not ours: retain its LoD2 and b792 front |
| Długa 42 at −1363, −1412 | 13 corners, 605 m², h 14 m, LoD2 bands 17–21 m | Grey-roofed connector and dormered taller roof on the southwest side | not ours: retain its LoD2 and b5929 front |
| Part at −1403, −1406 | 8 corners, 236 m², h 7.6 m, LoD2 grid intersects its edge | Detached green-grey roof and garden connections beyond the southwest service yard | not ours: separate service grounds |
| Part at −1347, −1489 | 4 corners, 90 m², h 3 m, OSM only | Low element behind Długa 36, partly obscured by trees | not ours: outside the palace parcel |
| Part at −1395, −1399 | 6 corners, 128 m², h 3 m, barely intersects LoD2 | Low roof beside the green-grey pavilion | not ours: outside the palace parcel |
| Part at −1407, −1424 | 4 corners, 45 m², h 3 m, OSM only | Small detached yard structure among the trees | not ours: outside the palace parcel |

[Ministry ground plan](https://www.gov.pl/attachment/f2b7ced9-56e7-4c1c-b0fb-39132fb61cc9)

## 3. Facade

The Długa ends are three-storey plaster pavilions. Count three axes on
the southwest end with a wider centre, `[1, 1.2, 1]`, and four across
the northeastern return, `[1, 1, 1, 1]`, with `[1, 1.15, 1]` at its
projecting end. Use quiet plinths, narrow
sill courses and white cross-bar casements. Across the court, read the
central range in three groups of three, `[1, 1, 1, 1.05, 1.25, 1.05, 1, 1, 1]`.
The middle group projects slightly and takes the raised curved stone
frontispiece above the upper row. The middle door takes an arched
`kit_gateway`. Let the tall first-floor casements and shallow
`kit_tenement_window` stone heads distinguish the formal range.
Use regular groups of eight courtyard axes on each long wing, with
dressed casements on the first floor and simple panes above and below.
The long garden face has simple panes in the recessed middle and
groups of three and four on the projecting ends.

## 4. Roof

The top view shows the open U around the forecourt and orange ceramic
slopes. Use one long ridge on each wing, turns at the two garden hips,
and shorter hips at the street pavilion ends. Lower the connecting ridge
behind the central range slightly relative to the garden corners. Tiles
use `#c05a34` from the Old Town roof palette. Map and orbit views place
plastered stacks at intervals along the ridges. The model uses nine
small stacks and two court-side dormers.

## 5. Colour and material

The warm plaster wall is `#ded0a8` from the cream court fronts. The
stone plinth and strong shadow courses use `#a59777`. Give the window
frames `#f7f3e9` and use dark blue-grey glass. The clay roof uses
`#c05a34`. Walls and roof use M_STONE, glazing M_PANE, and the
gate and roof ironwork use a muted dark iron.

## 6. Ground

The court stays open between the Długa pavilions, with the main entrance
at the back. The city supplies the paving, low planted oval and railings.
The model places four simplified wind figures on their stone piers
beside the mapped fence and gate gap.

## 7. Night and hours

Night check: no night photo (site searches and available Mapillary shots did not show the court after dark), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | centre pavilion of the main court range | warm cream | dusk to dawn | kit_flood(CREAM) |
| lobby | glazed entry behind the court's central arch | warm ivory | dusk to dawn | kit_lobby |

By day and in rain: Morning sun hits the Długa pavilions and catches the tile slopes. Damp court paving carries a small pool of cream light from the entrance.

## 8. Detail level and budget

L2 triangle budget 2175. The estimate is 1910 triangles, including
the shell, hips, roof stacks and allowance for the central frontispiece
and gate. Use the top and both orbit rings for massing review.

```sh
python3 -I tools/facade_budget.py tenement_window:27 casement_dressed:36 casement:24 panes:60 gateway:3 chimney:10 shade:14 --base=490 --budget=2175
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | joined U-shaped prism | 53 × 62 m overall, about 12 m at eaves | park side of Długa | M_STONE warm plaster | Three connected ranges and open court |
| hips | connected pitched planes | 16.8–17.3 m ridge heights | three ranges and four corners | M_STONE Old Town terracotta | Low connected red roofs |
| frontispiece | projecting wall and stone frontispiece | three axes, 0.8 m projection | middle of court front | M_STONE cream plaster and stone | Shallow central projection and shaped crown |
| openings | kit_tenement_window and kit_casements | three storeys | Długa pavilions, court and garden | M_STONE and M_PANE | Tall white sash rhythm |
| entrance | kit_gateway, kit_lobby and gated court | three primary arches and four stone piers | centre axis and street edge | M_STONE and M_PAVILION | Court entrance and wind figures |
