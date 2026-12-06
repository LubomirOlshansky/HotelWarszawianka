# Osiedle Graniczna, Grzybowska block

## 1. Identity

The south building of Dembud's Osiedle Graniczna at Grzybowska 2 puts two
projecting, chamfered window bays over a shaded shopping arcade. Behind them
a broad pale slab rises to a flat roof with a long recessed equipment well.
Across the estate passage, the north building turns slightly and steps down
toward the park. [Dembud estate description](https://www.dembud.pl/www/osiedle-graniczna)

## 2. Massing

Use the south portion of the single named 30-corner OSM outline, with the
front running east-northeast from (−1461.4, −381.8) along (0.9934, −0.1155).
The site replaces the two south LoD2 runs. Split the replacement zone in the
passage between the blocks. All heights are over the estate's shared grade.

3D check: refs/graniczna_a/3dtiles/graniczna_a_top.png 2026-12-01

The lane's reference date is shown above. The missing local capture was
regenerated on 2026-12-04. Map survey:
`python3 -I tools/massing_parts.py -1540,-505,-1350,-365 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Osiedle Graniczna combined outline at −1442, −415 | 30 corners, 65 × 50 m, 2331 m², tagged 43.9 m. LoD2 roof bands around 16, 25, 31, 41 and 44 m | Two buildings on different axes, with a gap above the linked retail levels | fixed: split at the passage, replace the street slab here and the park block as graniczna_b |
| Street slab | South LoD2 main run centred at −1434.52, −395.15, with the narrow west run centred at −1457.92, −390.88 | Tall pale slab parallel to Grzybowska. Ten readable rows at roughly 3.2 m each above a tall shop level. The LoD2 deck sets the full slab height | match: 40.8 m main flat deck, with the western return joined to it |
| Grzybowska projecting bays | No distinct OSM outline for the two bays | Two five-bay projections, each six rows above the arcade. Ends chamfer around the central narrow reveal. Flat light-brown terrace caps step back before the upper rows | fixed: two masses to 24.9 m, with a recess between them |
| Side and rear shoulders | Lower bands within the south LoD2 runs | Short terraces at the east and west ends, rising in steps of about two or three floors. The upper rear line has a shallow notch | fixed: keep the central passage wall vertical above the low 16 m ledge, with upper setbacks confined to the end shoulders |
| Recessed retail foot | Covered by the shared OSM ring | Dark-grey base recessed from the south bays, leaving the covered pavement open under them | fixed: inset the base, then start the pale upper walls at 5.7 m |
| Roof plant and well | Highest southern LoD2 band around 44 m | Long pale enclosure set in from the ends of the main deck. A covered north strip and dark open equipment well occupy most of its length | fixed: two roof levels, with a well inside the raised rim at 43.5 m |
| Park block and link | LoD2 run centred at −1445.84, −427.14 and separate low run at −1422.10, −415.59 | A separate pale slab with a U-shaped park side, terraced north arms and low passage volumes | not ours: graniczna_b owns the park block and estate link |
| North slab part −1435, −497, h 54.0 m | 8 corners, 529 m² | Upper floor and rooftop structure of the tall slab north of the estate | not ours: separate Graniczna 4 slab |
| North slab −1435, −497, h 51.0 m | 18 corners, 1280 m², LoD2 about 48–51 m | Long Za Żelazną Bramą apartment slab with a white end wall and vertical slit | not ours: Graniczna 4, across the gap |
| West group −1528, −422 | 72 corners, 3954 m², h 27.4 m; LoD2 bands around 28–61 m | Taller Grzybowska 4 group with orange vertical accents and flat layered roofs | not ours: separate development across the west lane |
| East core −1384, −402 | 6 corners, 492 m², h 34.0 m | Dark glazed office block with pale vertical fins and visible roof plant | not ours: office beyond Graniczna |
| East lower part −1371, −410 | 13 corners, 386 m², h 21.0 m | Lower return of the Graniczna office group | not ours: east of the street |
| East seam −1378, −394 | 3 corners, 5 m², h 21.0 m | Narrow mapped sliver at the office's street end, without an independently readable roof | not ours: office fabric across the street |
| Northeast range −1367, −464 | 5 corners, 1213 m², h 13.0 m | Long grey roof beyond the east green strip | not ours: beyond the estate grounds |
| East shed −1396, −440 | 4 corners, 20 m², h 2.0 m | Small low object beyond the east forecourt, partly screened by trees | not ours: beyond the estate boundary |

Saski Crescent sits farther east. The nearby Pasaż Saski, Grzybowska Park
and Radysław Collection already have their own entries farther west.

## 3. Facade

The Grzybowska front has six lower rows, with five visible fields on each
projecting bay. Use `[1.25, 0.85, 1.1, 1.05, 0.95, -0.5, 0.55, -0.45,
1.15, 0.9, 1.05, 1.1, 1.1]` in `kit_rhythm` from west to east. The narrow
centre window belongs to the inset spine. Use four visible upper rows
with `[-1.6, 0.8, 1.2, 1, 1, 0.95, 0.95, 1, 1, 0.95, 1.2, 0.8, -1.55]`.
The short Graniczna return reads as paired wider windows beside a mostly
blind shoulder. Use `[-0.8, 1.3, 1.2, -0.7]` at the upper tier and
`[1.4, 1.1, -0.65]` below. Use compact pale PVC frames, lean casements
with the sill off, and dark recessed loggias in the wider fields. Use `Bars.NONE`
on narrow casements and one mullion on wider panes. Put the
smaller courtyard panes on a regular rhythm with a narrow service strip.

Eleven glazed shop bays and the entrance sit behind pale piers on
Grzybowska. Two glazed bays turn the Graniczna corner. Use
`kit_shopfront` and `kit_shade` under the two projecting window fields.
Keep shop signage generic and in Polish, such as “Sklep” or “Kawiarnia”.

## 4. Roof

In `graniczna_a_top.png` the main roof is a flat warm-grey deck. The
two street projections have shallower, slightly warmer terrace tops.
A pale rectangular rim encloses the charcoal plant well, with the rear
strip under a higher flat cover. Keep the rectangular plan and the
small rear notch. Three low vent boxes sit inside the well below its rim.

## 5. Colour and material

Use cool pale limestone and plaster `#c4c5c3` for the wall, charcoal
blue-grey `#41494e` for the recess and arcade accent, and off-white
`#f3f3ec` for frames. The roof deck is warm grey `#94908a`, the terrace
`#a29b90` and the shaded roof well `#5c5e60`. Use M_STONE for solids,
M_PANE for casements and M_PAVILION for the entry glazing.

## 6. Ground

Keep the arcade path under the two projecting bays open. Put collision
on the inset shop wall and the solid side returns. The rear path feeds
the shared gallery and the eastern garage approach. Street photos
include the arcade and gallery soffit in the awizonosz
Mapillary sequence in `refs/graniczna_a/photos/`. Do not copy shop brands.

## 7. Night and hours

Night check: no night photo (the estate name and address yielded daylight views and unrelated night panoramas), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Grzybowska arcade entry | warm ivory | dusk to dawn | kit_lobby |
| stairwells | narrow circulation strip on passage face | warm neutral white | evening, thinning after midnight | kit_stair_strip with flats_warm |

By day and in rain: Southwest sun picks out the chamfered pale bays and terrace edges. The wet pavement reflects small warm patches from the sheltered shop and lobby glass.

## 8. Detail level and budget

L2 triangle budget 2800 from the 2542-triangle pre-build estimate. The
base allowance includes the shell, parapets and roof plant. Match the
top and orbital silhouettes in Phase 1. Review the windows and night
rows at street zoom in Phase 2.

```sh
python3 -I tools/facade_budget.py casement:175 loggia:38 panes:157 shopfront:12 stair_strip:2:11 shade:26 canopy:2 --base=550 --budget=2800
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| arcade base | recessed stepped prism | 5.7 m high | Grzybowska pavement level | M_STONE charcoal | Covered pavement below the street wing |
| main slab | stepped prism | about 44 × 17 m, 40.8 m to deck | south half of estate | M_STONE pale limestone | Long street silhouette |
| street bays | two chamfered prisms | about 14 m each, terraces at 24.9 m | projecting over arcade | M_STONE pale with warm terrace caps | Pair of visible frontal projections |
| roof well | long hollow enclosure and flat deck | about 28 × 10 m, up to 43.5 m | centre of main deck | M_STONE warm grey and charcoal | Pale rim surrounding the dark mechanical well |
| housing rows | kit_casements, kit_loggia and kit_panes | six lower rows and four visible upper rows | street, returns and passage | M_PANE with pale frames | Paired lower rhythms and broad upper field |
| entry | kit_shopfront, kit_lobby and kit_stair_strip | eleven street shops, two return bays and two stair strips | arcade, Graniczna return and passage | M_PAVILION and M_PANE | Warm entrance glazing |
