# Osiedle Graniczna, park block

## 1. Identity

The north building of Osiedle Graniczna is set back from Grzybowska 2.
Its short high bar faces the other estate building. Behind it two wings
frame a deep open court and descend by terraces towards the park. The
lower passage connects the two buildings. [Dembud estate description](https://www.dembud.pl/www/osiedle-graniczna)

## 2. Massing

Use the northern portion of the estate's named 30-corner OSM outline.
The park wing is rotated about 8° relative to the Grzybowska front.
Use local origin (−1458.2, −405.9), u along (0.969, −0.2479) and v
toward the park. Both blocks use the same estate grade. This site owns
the low eastern garage approach and raised gallery wing in the gap. It
also retires the old `pf_b2162` photo front on the combined OSM outline.

3D check: refs/graniczna_b/3dtiles/graniczna_b_top.png 2026-12-01

The lane's reference date is shown above. The missing local capture was
regenerated on 2026-12-04. Map survey:
`python3 -I tools/massing_parts.py -1540,-505,-1350,-365 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Osiedle Graniczna combined outline at −1442, −415 | 30 corners, 2331 m², tagged 43.9 m. North LoD2 run centred at −1445.84, −427.14 | A separate north block on a skewed axis, with a high crossbar and a broad U descending to the park | fixed: replace the north run with the stepped park block, split from graniczna_a |
| High south crossbar | LoD2 decks around 41 and 44 m | About nine 3.2 m rows above the taller commercial base. A recessed plant box and a shallow cut facing the passage | match: highest occupied deck at 40.9 m, with two lower passage-side terrace shoulders |
| West park arm | Part of the north LoD2 run, roof bands about 25–31 m | Broad return narrows in steps. Roughly nine levels at its inner head and seven to eight at the park end. Flat decks with a narrow pale edge | fixed: step the arm from the high bar through 31 and 25.5 m to the low park end |
| East park arm | Same north run, roof bands about 25–31 m | Narrower outside return, with a small outward dogleg and an exposed low north tip. Flat terrace roofs sit beside the open court | fixed: retain the offset shoulder and step down through 31, 25.5 and 19.3 m |
| Court and lower park deck | LoD2 band around 16 m with a smaller 20 m strip | Deep open slot between the arms, lifted above the park paths. Low flat paving at its floor, open to the sky. A ledge marks the lower park plinth | fixed: keep the court open over 16.3 m, with a 19.3 m end lip and a 7.6 m park-side plinth |
| Raised link and garage approach | Part of the shared OSM outline and low LoD2 run centred at −1422.10, −415.59 | Low dark slab beside the east entrance, with a raised gallery above part of the gap. Street photos show pavement continuing under the gallery | fixed: 3.6 m garage-side roof and one elevated plain volume, with the passage open beneath |
| Plant enclosure | LoD2 heights around 44 m, with small plant tops up to about 45 m | Long pale box with a flat grey-brown lid, inset from the bar edges. Two rectangular equipment groups project above the lid | fixed: separate the long crown from the inhabited deck, with two coarse service housings |
| Grzybowska block | Two south LoD2 runs on the same mapped estate | Broad parallel street front with two projecting bays, across the open gap | not ours: graniczna_a owns the Grzybowska volume |
| North slab part −1435, −497, h 54.0 m | 8 corners, 529 m² | Rooftop volume above the long neighbouring slab | not ours: Graniczna 4, across the north path |
| North slab −1435, −497, h 51.0 m | 18 corners, 1280 m², LoD2 about 48–51 m | Tall white slab with a vertical dark stair slit | not ours: older apartment block north of the estate |
| West group −1528, −422 | 72 corners, 3954 m², h 27.4 m; LoD2 bands around 28–61 m | Taller Grzybowska 4 complex with several beige and grey roofs and orange verticals | not ours: across the west lane |
| East core −1384, −402 | 6 corners, 492 m², h 34.0 m | Dark glazed block with pale fins and densely occupied roof | not ours: office across Graniczna |
| East lower part −1371, −410 | 13 corners, 386 m², h 21.0 m | Lower angular return by the office | not ours: across Graniczna |
| East seam −1378, −394 | 3 corners, 5 m², h 21.0 m | Thin appendage of the east office roof with no separately legible mass | not ours: across Graniczna |
| Northeast range −1367, −464 | 5 corners, 1213 m², h 13.0 m | Long grey-roofed range beyond the trees | not ours: separate northeast frontage |
| East shed −1396, −440 | 4 corners, 20 m², h 2.0 m | Low park-side object behind trees | not ours: beyond the east forecourt |

## 3. Facade

Graniczna's side faces the east return. Walk from the high south end
towards the park. Use `[1.2, 1.0, 1.4, -0.7, 1.15, 1.35]` on the
high part for the grouped casements and stacked loggias. The east
terrace wing uses `[0.8, 1.0, 1.05, 1.25, -0.6, 0.9]`, dropping
rows as the roof steps down. The park-facing ends use `[1.15, 1, -0.65, 1]`
and `[1.25, 1, 0.85]`. At passage level put a narrower glazed service
strip in the blank axis between stronger balcony fields. Use
`kit_casements` with pale frames and no default sill. Use `Bars.NONE` for
narrow openings and one mullion on wider panes. Use `kit_loggia` in the larger fields. The sheltered court and west
rear use smaller regular panes and retain the blank corners. Use five
base modules with `kit_shopfront` on the passage and one shop on the
short Graniczna return. Keep the link above the paved walk clear. Use generic shop names if lettering is needed.

## 4. Roof

`graniczna_b_top.png` shows the high flat warm-grey plant deck and
two lighter equipment groups, one toward each end. Below it two
south-facing pale terrace roofs flank a dark notch. On the park side,
the arms step through three levels with cool grey paving and warm edges.
The open court between them keeps its own lower deck colour.

## 5. Colour and material

Use cool pale plaster `#c4c5c3`, blue-charcoal `#41494e` as the
accent for recessed loggias and ground levels, and off-white
`#f3f3ec` for window frames. Terrace membranes are cool grey
`#85858a`, the plant lid warm grey `#94908a`, and the court deck
darker `#5c5e60`. Solids use M_STONE, casements M_PANE, lobby M_PAVILION.

## 6. Ground

Retain the path under the raised gallery and the separate garage approach
at the east end. Place collision on the solid lower walls. Keep paving
visible between the two buildings. The garage, gallery soffit and park
approach are visible in the 2020 Mapillary frames in
`refs/graniczna_b/photos/`.

## 7. Night and hours

Night check: no night photo (the address and park-side searches yielded daytime estate photos and older pictures of the adjacent slabs), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | eastern passage under the raised gallery | warm ivory | dusk to dawn | kit_lobby |
| stairwells | narrow circulation strip on Graniczna return, continued through the lower storeys | soft warm white | evening, thinning after midnight | kit_stair_strip with flats_warm |

By day and in rain: Low sun reaches the west ends of the terraces and picks out their pale rims. Wet paving below the covered passage catches the lobby and the lowest flat windows.

## 8. Detail level and budget

L2 triangle budget 2750 from the 2416-triangle pre-build estimate.
The base allowance covers the court, the terrace volumes, gallery and
roof plant. Review the park descent and court from above before
building the window rhythms or night elements.

```sh
python3 -I tools/facade_budget.py casement:156 loggia:46 panes:134 shopfront:5 stair_strip:2:10 shade:30 canopy:2 --base=570 --budget=2750
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| crossbar | stepped prism | 27 m wide, deck at 40.9 m | south of the north site | M_STONE pale | High bar over the passage |
| park arms | nested flat terrace prisms | tiers about 31, 25.5 and 19.3 m | west and east of court | M_STONE pale with grey deck | Descending U silhouette |
| court | low flat deck | court floor at 16.3 m | inside the U | M_STONE charcoal | Deep open slot |
| link | low roof and elevated prism | garage roof 3.6 m, gallery over path | east end between the buildings | M_STONE pale side and charcoal deck | Sheltered walk and open garage approach |
| plant | rectangular flat box and two caps | about 24 × 9 m, about 44–45 m high | centre of the crossbar | M_STONE warm grey | Setback roof crown |
| flat fronts | kit_casements, kit_loggia and kit_panes | rows step with terraces | street return, ends and courtyard | M_PANE with pale frames | Irregular residential rhythm |
| entry lights | kit_lobby and kit_stair_strip | one entrance and two strips | Graniczna and east passage | M_PAVILION and M_PANE | Sheltered warm glazing |
