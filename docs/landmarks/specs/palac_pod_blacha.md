# Pałac pod Blachą

## 1. Identity

A late-Baroque palace below the Royal Castle with a high patinated copper hip,
a sculpted court entrance, two low flanking wings and an open stone court. The
pavilion's two court floors gain an exposed lower storey and basement openings
on the Vistula side of the escarpment.

## 2. Massing

Use the named Pałac Pod Blachą outline in centrum.json for replacement and
resolve the pavilion and both wings from its mapped corners. The separate Royal
Library is behind the north wing. The roof, cornice and main storey bands are
level. Sample every footprint corner and intermediate points on long edges so
the plinth follows the current terrain. Measured roof levels in the table are
relative to the corresponding LoD2 part's lowest ground.

3D check: refs/palac_pod_blacha/3dtiles/palac_pod_blacha_top.png 2026-12-01

The supplied capture is catalogued on 2026-12-04. Map survey used
`python3 -I tools/massing_parts.py -615,-1520,-505,-1435 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main pavilion around −533, −1469 | Offset 22 × 21 m parts, tags 7.5 and 9.2 m, LoD2 roof bands 20–25 m | Two levels at the court and a higher-looking east elevation with lower windows. High green hip with a short north–south ridge | fixed with a 21 × 22 m wall plan, about 12 m from court to eaves and a 6.2 m roof rise |
| Court risalit and engaged supports | Roof strips at −538, −1467 and four tiny pairs of 9.2 m and 2.5 m parts | Four supports flank the centre doorway beneath the raised sculpted attic | fixed as engaged supports and the central attic over the palace front |
| North wing around −562, −1475 | 61 × 8 m part, h 5.9 m, typical LoD2 roof band 17 m | Low green strip in front of the taller Library with a short jog at the pavilion | match with a 61 m stepped plan and low green deck |
| Road wing around −540, −1451 | 55 × 8 m part, h 7.6 m, LoD2 roof band unreliable on this small part | Two rows on the road, one principal row to court, grey-green very low roof | fixed with a shallow roof and a lower register exposed on the road |
| Small road end at −528, −1449 | 2 × 2 m adjacent part, h 4.3 m | Small terminal projection within the wing cornice line | fixed as a short terminal return |
| Paved court | Open within named site's arms | Grey stone in a pale-jointed rectangular grid, open at castle end | fixed with a draped grid on the existing ground |
| Biblioteka Królewska at −558, −1487 and shared junction at −591, −1482 | Separate named outline, 66 × 9 m, h 10.9 m | Taller cream wing with a rusty brown roof behind the green strip | not ours, separate Library site |
| Castle south return at −598, −1471, −602, −1502 and −592, −1498 | Castle outlines, tags 18.5 m, main LoD2 bands 24–31 m | Tall red and cream castle range and connecting wall | not ours, Royal Castle |
| Castle turret at −595, −1463 and nearby small parts | h 10 and 12 m plus adjacent 3 m pieces | Red turret with copper cap at the open end of the court | not ours, Royal Castle |
| Castle side fixtures west of x −610 and Grodzka tower near −601, −1518 | Small outlines with mixed cover, tower up to 34 m in LoD2 | Castle and its fixtures beyond the court | not ours, Royal Castle |
| Arkady Kubickiego and garden terrace | Named arcades north of the library with a site box extending to z −1485 | Lower arcade, terrace and garden walls north of the palace | not ours, arcades and gardens |

## 3. Facade

The court elevation has seven axes grouped 2–3–2. The central axis contains
the arched entry and taller upper sash between four engaged pilasters. Alternate
window hoods at the piano nobile, with smaller upper sashes. The east elevation
shows seven axes in the same grouping and the exposed storey and basement below
the continuing stringcourses. The short north and south returns are quieter,
with blank end fields at wing junctions.

The road wing has 19 upper axes grouped 3–7–6–3. Small lower openings follow
their spacing where the plinth drops. The court elevations use the repeated
narrow bays visible in the obliques, approximately 17 on the road wing and
16 on the north wing. Both have heavy heads to the windows and a continuous
cornice shadow. There is a single dressed opening at the road wing's west end.

## 4. Roof

The top view shows a steep green copper hip with a short ridge, two pale
chimneys near its ends and small copper dormers on the slopes. The road
wing reads as a nearly flat grey-green hip with three low dark roof fittings.
The north wing's green deck sits below the Library's brown roof.

## 5. Colour and material

Use cream-white wall stone #E8E4D8, limestone base #BDB1A0 and matching trim #D6C7B3,
and muted brown-grey frames #82796D with slate glass #56676B. The palace hip
is copper #8DBFA3. Use grey-green #7A9A92 for the lower roofs and dark grey
stone #6B6F72 for the court. Use the shared M_STONE, pane and pavilion codes.

## 6. Ground

Subdivide long foundation edges and sample terrain at each split as well as
each corner. The base and lower openings follow the exposure of each face
as the grade drops. Drape the open court's paving over the slope and bring
its paving to the wing walls and the main threshold. Keep the existing roads
and garden grades.

## 7. Night and hours

Night check: no night photo (photo hosts unavailable in this container), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | cream pavilion and wing walls | warm cream | all night | kit_flood(FLOOD_CREAM) |
| lobby | inner court entrance | warm amber | all night | kit_lobby |

By day and in rain: Low sun warms the court entrance and south wing. Wet court stone catches the light at the central threshold.

## 8. Detail level and budget

L2 triangle budget 3650. The court is the exception to the L2 limit because its
tessellated paving and the sculpted attic share the budget with all three buildings.
The pre-build count is 3318 triangles with a 1470-triangle allowance for the shells,
roofs, foundations, sculpture, stonework and paving.

```sh
python3 -I tools/facade_budget.py casement_dressed:90 tenement_window:32 gateway:3 chimney:2 panes:20 shade:14 --base=1470 --budget=3650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pavilion | corner-sampled wall shell and hipped roof | 21 × 22 m, 6.2 m roof rise | east head of court | M_STONE cream and copper | Main silhouette and Vistula-side lower storey |
| court front | kit_pilaster, kit_tenement_window, kit_door, kit_attic | seven axes, four pilasters, raised central attic | west of pavilion | M_STONE, pane, pavilion | Sculpted entrance and attic figures |
| wings | stepped shells, kit_cornice_ring, kit_casements | 61 and 55 m long | north and south court edges | M_STONE limestone and grey-green copper | Long low ranges over the falling ground |
| court | tessellated stone grid | about 47 × 21 m | between wings | M_STONE dark grey | Open paved enclosure |
