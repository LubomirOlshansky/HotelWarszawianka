# Hangary nad kanałem · port_halls

## 1. Identity

A white shed with a blue ridge and a rigging yard, a dark two-storey workshop, a long pale-blue hall and two shorter grey sheds. The roof colours and changes of ridge direction read from above.

## 2. Massing

3D check: refs/port_spit/3dtiles/port_spit_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kayak hangar (1395,755) | 24 × 12 m, LoD2 about 5 m | One high bay, 4.0 m eaves and shallow white gable rising 0.9 m with blue ridge | match |
| WTW hall (1420,794) | 37 × 13 m, 14 m tag | Blue clubhouse facing the basin | not ours: port_wtw builds the clubhouse |
| WTW annex (1420,805) | 19 × 13 m, 14 m tag | Lower linked rear wing | not ours: port_wtw builds the annex |
| Dark workshop (1425,835) | 32 × 15 m stepped outline, 14 m tag, older LoD2 around 4 m | Two service floors, about 7.4 m. Flat charcoal lid | fixed: keep the stepped outline and flat silhouette |
| North shoulder (1429,825) | 20 × 7 m, 14 m tag | Low linked wing with dark flat lid | fixed: 3.4 m roof below main parapet |
| Pale-blue hall (1450,864) | 29 × 13 m, 14 m tag | One high bay, ~4.2 m eaves, pale-blue low gable | fixed: lower wall and ridge |
| Southwest shed (1456,890) | 15 × 10 m, LoD2 around 4 m | One storey, grey low-pitched lid | fixed: 3.5 m eave and grey shallow gable |
| Northeast shed (1468,883) | 16 × 11 m, LoD2 around 4 m | One storey, lighter zinc-grey gable parallel to its neighbour | fixed: 3.7 m eave and lighter roof |

Scans cover 1368,737,1415,774 and 1400,778,1483,905. The sand courts are south of the cut.

## 3. Facade

The orbits and Mapillary from the riverside path show the principal groupings. Trees hide individual frames on several sheds. Use two wide door bays [2,2] on the kayak shed's yard end, with a high ribbon [1,1,-1,1,1] along the yard. The workshop has paired windows above the service bays [1,1,-1,1,1]. On the smaller sheds use a wide door and narrower bay with blind margins. Side and rear openings are modest.

## 4. Roof

The port_spit top shows white slopes and a thin blue ridge on the kayak shed, a flat charcoal workshop lid and lower shoulder, and three separate shallow metal roofs at the south.

## 5. Colour and material

Chalk white #ecece4, service grey #969590 and warm timber #88684f walls. Kayak accent blue #315e94. Frames charcoal #343c43. Shared M_STONE and M_PANE.

## 6. Ground

A timber rigging apron east of the white hangar, with three simple racks for pale narrow shells. Keep the entrances and Zaruskiego clear.

## 7. Night and hours

Night check: no night photo (path imagery is daytime and night references cover the basin), family default

Family: bridge and river

Profile: industrial

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | short fixture above the kayak hangar's yard doors | warm off-white | dusk to dawn | kit_edge_line |

By day and in rain: The pale roofs hold sky colour. A short fixture marks the rigging apron after dusk.

## 8. Detail level and budget

L2 triangle budget 900, counted before the build with six shells and the rigging racks.

    python3 -I tools/facade_budget.py gateway:8 ribbon:2:4 casement_dressed:12 panes:12 shade:6 --base=520 --budget=900

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shells | six prisms | 3.4–7.4 m tall | along Zaruskiego | M_STONE | separate roof masses |
| doors and bands | layered quads | sill to eaves | yard and street | M_STONE and M_PANE | working hangars |
| rigging | deck and rack props | three racks | kayak yard | M_STONE | shells on timber |
