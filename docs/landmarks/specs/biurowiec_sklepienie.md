# Senatorska office with the glass vault

## 1. Identity

The office immediately west of the clock tower on Plac Teatralny has a white
reconstructed square front, rounded shoulders on the modern rear block, a dark
mansard and a long glazed barrel over its enclosed atrium. The office shares a
street address with the church at the west end of the frontage. The church has
its own outline. [Building owner's 18A/B site plan](https://www.mddp.pl/wp-content/uploads/2023/02/Instrukcja-bezpieczenstwa-pozarowego.pdf),
[Senatorska corner photograph](https://commons.wikimedia.org/wiki/File:Warszawa,_Senatorska_18a_-_fotopolska.eu_(338877).jpg)

## 2. Massing

3D check: refs/biurowiec_sklepienie/3dtiles/biurowiec_sklepienie_top.png 2026-12-01

The date is the lane's reference label. The local images were captured on 5
December. Survey: `python3 -I tools/massing_parts.py -1125,-1230,-966,-1095 --heights`.
Use the unnamed commercial outline at (−1041, −1160). The square front follows
the axis from (−1012.6, −1143.3) to (−1047.2, −1127.5). Behind it the west
return steps and the north corners turn in short curves.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| White office at −1041, −1160 | 57 corners, 53 × 67 m, 2718 m², h 14 m, LoD2 bands 23, 26 and 28 m | Four levels to the plaza cornice (4 × 3.7 m plus a raised base), five shorter rows around the rear, shallow rounded corners and side steps | fixed: keep the plan steps, use a 16.3 m eave |
| Mansard and roof deck | Same unnamed outline, roof bands 23 and 26 m | Dark zinc-green steep skirt following the perimeter, with a flat charcoal service deck behind the curb | fixed: slope to a 22.5 m rim around the flat deck |
| Glazed atrium vault | Same run, highest LoD2 band about 28 m above the run's low sample | Long low blue barrel with its axis perpendicular to the square, about 38 × 16 m, with machinery around it | fixed: use a raised 23.0 m spring line and 26.8 m crest |
| Pałac Jabłonowskich | h 14 m, model `jablonowskich`, 39 corners | Clock tower and more articulated pale blocks to the east, with their own roofs | not ours: existing palace model |
| Two blocks at −1091, −1204 and −1097, −1147 | h 14 m each, LoD2 37–41 m | Tall light apartment slabs west and northwest | not ours: separate flats |
| Church at −1074, −1133 | h 14 m, 43 × 18 m, LoD2 14–18 m | Lower orange-red roof and pediment of the church on the square | not ours: church outline already has a model |
| Part at −1107, −1113 | 524 m², h 14 m, LoD2 17–22 m | Independent frontage beyond the church | not ours: separate street frontage |
| Part at −1119, −1137 | 41 m², h 4 m | Tiny service footprint at the edge of the block | not ours: outside the office |

## 3. Facade

The square face reads as eight axes with a wider central recessed door group.
Use `kit_rhythm` with `[1, 1, 1, 1.15, 1.15, 1, 1, 1]` above the arched
ground floor and `[1, 1.15, 1, 1, 1.15, 1, 1, 1]` for the arcade rhythm.
The narrow rounded west shoulder carries one vertical window stack per facet
and dark joints at the change in plane. The long modern returns have groups
of five and eight bays on one side and nine and four on the other, divided by
the solid returns at the steps. Each group uses `kit_rhythm` and individual
panes, leaving white masonry between them.
At the north end read the two glazed shoulders and nine central/rear modules
`[1.2, 1, 1, 1, 1, 1, 1, 1, 1.2]`. Use larger dark panes and lighter mullions
on the modern side. Face 132 is occluded by a residential slab, so its return
grouping follows orbits 087 and 177.

## 4. Roof

The top view and orbits 177 and 312 show the steep grey-green skirt, dark
membrane deck and its long shallow blue vault, with a small service bank at
each end and a second row along its east side. The vault occupies roughly
two thirds of the depth and one third of the width. Three small dormers
mark the plaza skirt. The vault uses the glass roof's dim preset, with an
office-scheduled strip below the spring.

## 5. Colour and material

Use warm white masonry `#e2ddd1`, a stone accent `#aaa394`, and window
frames `#686d6b`. The skirt is `#545c59`, the deck `#42464b`, and the
vault `#68859d`. Massing uses shared M_STONE and M_GLASS_ROOF, with brief
pale end walls below the curved glazing. Use M_PANE in the next phase.

## 6. Ground

Keep the paving of the square clear. The principal doors sit at the plaza edge
under the straight stone porch line. Use the office wall perimeter for collision
and preserve the separate passage and church limits.

## 7. Night and hours

Night check: no night photo (address searches gave daylight and the adjoining palace), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | square-facing central doors | warm neutral | dusk through evening | kit_lobby |
| crown | inner glazed atrium, low strip below the vault spring | pale blue-white | with the offices | kit_panes with office_rows |

By day and in rain: The square-facing stone catches late sun and the barrel
reflects the open sky. Wet paving picks up the door glow beneath the darker roof.

## 8. Detail level and budget

L2 triangle budget 1450. Calculated 1304 before the build, including 450 for
the roof, plant and massing.

```sh
python3 -I tools/facade_budget.py casement_dressed:27 arcade:1:8 ribbon:8:13 ribbon:5:9 panes:45 shade:12 canopy:1 --base=450 --budget=1450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| office | stepped prism with rounded shoulder facets | 53 × 67 m envelope, eave 16.3 m | unnamed outline | M_STONE warm white | Reconstructed front and modern rear in one body |
| mansard | sloping skirt and recessed flat deck | 16.3–22.5 m high | roof perimeter | M_STONE zinc and charcoal | Dark sloped rim around the atrium |
| vault | shallow faceted barrel | about 38 × 16 m, crest 26.8 m | inside roof deck | M_GLASS_ROOF blue-grey | Long glazed crown |
| plant | low flat prisms | three groups, under 2 m high | beside vault | M_STONE slate | Open roof deck around glass |
| fronts | kit_rhythm, kit_casements and kit_panes | four glazed levels, continuous stone piers at the returns | street and returns | M_PANE and M_STONE | Arched base and dark modern openings |
| entry | kit_gateway, kit_tenement_window, kit_canopy and kit_lobby | three doors, five arched windows | plaza base | M_PANE and M_STONE | Warm entrance set into stone |
