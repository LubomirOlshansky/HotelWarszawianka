# Służba Wywiadu Wojskowego

## 1. Identity

The map name marks the pre-war frontage at Aleja Niepodległości 243.
Its exterior reads as a narrow grey-brown slab, with rows of small
white-framed pairs and a dark eave above a shallow attic band.
The adjoining blocks have separate outlines and rooflines.
[Museum of Warsaw street panorama](https://kolekcje.muzeumwarszawy.pl/pl/obiekty/21267/)

## 2. Massing

3D check: refs/sww/3dtiles/sww_top.png 2026-12-01

The supplied capture's sidecar is dated 2026-12-03. The subject is
blurred in the top, all orbits and the four face views. Street photos
give a clear long elevation in both directions. Use the mapped outline
for the plan and reserve the roof profile and yard-side heights for
review. The 110 m axis runs almost north–south, with the avenue at the
east and a 13 m building depth.

Survey used python3 -I tools/massing_parts.py -1399,1292,-1280,1451 --heights.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main slab at (−1334, 1367) | Named 9-corner part, 110 × 13 m, 1,344 m², 20.8 m tag, OSM only | Tiles obscured. Street views show a tall ground storey and four main rows with an attic strip above, about 5 × 3.7 m plus the plinth and attic | match: use a 20.8 m eave and the mapped long outline |
| Eave and roof | Same outline, no LoD2 bands | Tiles obscured. Street views show a strong continuous dark eave with a low grey roof edge | differs: use a shallow grey cap to 21.35 m as a provisional roof profile |
| South block at (−1352, 1450) | 85 × 39 m, 20.8 m tag | Tiles obscured. The outline widens separately south of the main frontage | not ours: separate broad block beyond the frontage |
| West block at (−1383, 1367) | 61 × 25 m, 14 m tag | Tiles obscured. The map separates it from the long slab with open yard | not ours: detached yard block |
| Angled yard building at (−1358, 1327) | 22 × 12 m, 10.9 m tag | Tiles obscured. Its distinct angled footprint stops short of the west wall | not ours: separate yard building |
| Yard part at (−1398, 1327) | 7 × 7 m, 7.6 m tag | Tiles obscured. Independent footprint west of the angled building | not ours: west yard structure |
| Yard part at (−1350, 1325) | 103 m², 4.3 m tag | Tiles obscured. Short map polygon beside the angled building and outside the named slab | not ours: adjacent yard structure, connection unverified |
| Northwest part at (−1366, 1295) | 50 m² outbuilding, 4.3 m tag | Tiles obscured. Mapped as a separate square beyond the north end | not ours: detached outbuilding |
| West yard part at (−1376, 1325) | 149 m², 4.3 m tag | Tiles obscured. Low map footprint west of the angled building | not ours: separate yard structure |
| West yard part at (−1391, 1324) | 155 m², 4.3 m tag | Tiles obscured. Independent footprint in the western cluster | not ours: beyond the named slab |
| Southwest part at (−1392, 1419) | 45 m², 4.3 m tag | Tiles obscured. Small map square at the yard's far end | not ours: southwest outbuilding |
| East part at (−1284, 1336) | 8 m², 3 m tag | Tiles obscured. Independent footprint across the avenue | not ours: east of the carriageways |
| Residential frontage north of the survey | Adjacent to the north end, beyond the survey box | Street photo shows a lower pale block beyond a break in the eave | not ours: the adjoining residential frontage |

## 3. Facade

Use five horizontal rows with a closely spaced tall ground row, upper
white-framed sash pairs and a pale relief band immediately below the eave.
The avenue rhythm from north to south in kit_rhythm is
[-0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.15, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.3, -0.7].
This is a first count from oblique street photos, with blind end margins.
Divide the modules at the visible pilaster and portal breaks. Use narrow
ribbons with paired mullions on the upper rows and a shadow line under
the cornice. Use simpler punched sashes on the rear.

## 4. Roof

The street photos show a slight dark overhang and a continuous
straight roofline. The Tiles top gives no usable roof detail.
Use a shallow dark cap rising 0.55 m above the eave.

## 5. Colour and material

Use warm graphite-grey wall #777771, lighter grey-beige plinth #a19a8b
as the accent, and pale aluminium frames #d2d5cc. Use cool grey-green
glass #637778 and a charcoal roof #505257. Use M_STONE for wall and
roof and M_PANE for sash glazing.

## 6. Ground

Follow the avenue's grade along the foot of the building. Keep collision
on the footprint and the pavement clear at the steps. In phase 2 use
short plain steps and recessed doors along the existing base line.

## 7. Night and hours

Night check: refs/sww/night/sww_night_1.jpg 2025-12-08

Family: office tower

Profile: office_rows

The tall ground ribbon uses the kit's sparse industrial schedule.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | The street photo reads as sparse lit office windows over a dark wall. Use the office_rows profile for the visible windows |

By day and in rain: Low morning sun picks out the relief and pale frames on the avenue side. In rain a few cool window lights and existing street lamps reflect in the pavement.

## 8. Detail level and budget

L2 triangle budget 1200 from the pre-build estimate of 1088, including
massing, base and eave allowance. Review the turntable in phase 1
and the day and night facade closeups in phase 2.

    python3 -I tools/facade_budget.py ribbon:5:44 casement:40 panes:100 lesenes:1:10 shade:4 --base=160 --budget=1200

The phase 2 estimate is 1162 triangles with double panes in the four
upper avenue rows, shared vertical piers, and simpler rear glazing.

    python3 -I tools/facade_budget.py ribbon:12:29 ribbon:3:14 lesenes:1:54 panes:40 gateway:2 shade:5 --base=100 --budget=1200

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | straight low-rise prism | 110 × 13 m, 20.8 m to eave | named outline at no. 243 | M_STONE grey-brown | Long street wall |
| roof | shallow capped prism | 21.35 m high | above slab | M_STONE charcoal | Low dark roof and continuous edge |
| rows | kit_ribbon and kit_casement | five levels | avenue and rear | M_PANE with pale frames | Paired lights and tall base row |
| relief | kit_lesenes and kit_shade | narrow attic strip | under the avenue eave | M_STONE grey-beige | Subtle shadow at the top |
| base | plinth and shallow steps | one ground storey | pavement edge | M_STONE grey-beige | Low foot and recessed portals |
