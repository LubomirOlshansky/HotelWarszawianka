# Muzeum i Instytut Zoologii PAN, former Wilcza premises

## 1. Identity

Wilcza 64 is the former Zoological Museum and Institute building. The
institute now lists Twarda 51/55. The Wilcza building has a deep entrance
court, two projecting pale wings, a tall grey roof across the centre and
a narrow glazed roof lantern on its western half.
[Institute history](https://www.miiz.waw.pl/history) and
[current address](https://www.miiz.waw.pl/kontakt).

## 2. Massing

Use the named 588 m² property, with axes from (−1016, 1112) along
(0.946, −0.326) and perpendicular to it. Wilcza is south. Keep the open
south court about 14 × 8 m, and the lower roof between the north returns.
The northern residential block rises separately behind it.

3D check: refs/muzeum_zoologii/3dtiles/muzeum_zoologii_top.png 2026-12-01

Capture dated 2026-12-04 in the local source log. The top, south, northeast
and southeast orbits show the main roof divisions. Map survey
`python3 -I tools/massing_parts.py -1071,1070,-968,1160 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Transverse main range at −1015, 1115 | Named 24-corner outline, 29 × 26 m envelope, h 20.8 m, upper LoD2 bands 24–28 m | Pale six-level face at the back of the entrance court. Six levels × 3.7 m give about 22 m before the raised base and top allowance. The upper row clears the wing eaves under the grey cross ridge | fixed: 28.5 × 8.6 m central range with eave at 26.9 m and ridge at 28.8 m, following the measured 23° pitch |
| West projecting wing | Within named outline. Approx. 7 m wide, with an irregular south tip | Long grey wing visible either side of the central roof, with a single roof plane toward each court and a near-blank Wilcza end | fixed: wing wraps both courts and keeps its south tip, with dark grey shed slopes from about 23.3 to 26 m |
| East projecting wing | Within named outline, about 7 m wide | Grey roof planes step down from the main cross roof and slope inward. Wilcza-facing end is mostly blind. The east party wall rises behind the garage strip | fixed: wing near 23.3 m at the court edge and 26 m on the outside |
| North lower infill | LoD2 about 5 m in part of the named rectangle | Low dark roof occupies the floor of the rear recess while the tall wings remain visible above it | match: low roof falls from about 5.6 to 3.3 m toward the cross range |
| Roof lantern | No separate OSM outline. LoD2 roof band just under 29 m | One low rectangular grey-blue glazed monitor on the western half of the main ridge | fixed: 7.8 × 2.5 m roof monitor to 30.1 m |
| Housing at −1068, 1105 | h 30.7 m, LoD2 bands about 8, 21, 27 and 30 m | Red-and-glass residential range deeper in the block with grey roof pavilions and green decks | not ours: the taller block behind the former museum |
| Housing at −1045, 1155 | h 27.4 m, LoD2 about 26 m | Pale Wilcza frontage with bays and balconies south-west of the entry court | not ours: west street neighbour |
| Housing at −985, 1136 | h 27.4 m, older LoD2 strip shows low roof levels | Six or more pale floors above a separate street base at the east edge of the garden | not ours: east street neighbour |
| Court block at −1059, 1130 | h 17.5 m, LoD2 about 20–22 m | Red roofs around a court west of the grey museum. The red wing abuts the museum on its own parcel | not ours: independent red-roofed court building |
| Garage at −1000, 1108 | 108 m², h 4.3 m, LoD2 about 4 m | Low grey strip in the gap along the museum's east side | not ours: separate mapped garage strip alongside the wing |
| Garage at −1002, 1097 | 41 m², h 4.3 m, little LoD2 relief | Low surface along the same row farther north, hard to distinguish from the paving in shadow | not ours: separate garage outline |
| Garage at −1008, 1084 | 147 m², h 4.3 m, LoD2 about 3 m | Long strip at the north end of the same drive | not ours: behind the east row |
| Garage at −988, 1099 | 151 m², h 4.3 m, LoD2 about 4 m | Farther east, under the tall red party wall, with a pale roof | not ours: opposite side of the service drive |
| Garage at −994, 1078 | 147 m², h 4.3 m, LoD2 about 4 m | Another low roof north of the opposite strip | not ours: separate service run |
| Shed at −1000, 1132 | 25 m², h 4.3 m, OSM only | Red or dark roof fragments by the garden edge, partly hidden in trees | not ours: detached street-yard outline |
| Shed at −1001, 1128 | 24 m², h 4.3 m, OSM only | Low outline next to the other yard shed, with indistinct separation under vegetation | not ours: detached street-yard outline |

## 3. Facade

The recessed Wilcza wall in the [2023 courtyard photo](https://fotopolska.eu/2229380,foto.html)
shows four sash axes above the vestibule, `[1, 1, 1, 1]`. Keep the higher
row in the same axes and a strong horizontal shadow near its foot. Add
muted inset panels below the three intermediate sash rows. Use
two narrow axes `[1, 1]` on each visible inner wing, with sill shadows,
pale sashes and cross bars. Each street-facing wing tip has a blind outer
panel and a narrow return, `[-2, 0.65]` mirrored across the court. The
exposed east wall is largely blind: carry the two central slit axes and
the short upper groups with `[-1.8, 0.55, 0.55, -1.4]` and follow the
3D view for which openings are sealed. Use plain panes in the rear courts.
Keep the low green entrance canopy within the recess.

## 4. Roof

The top capture shows a muted grey shallow two-slope roof across the
main range, above four single-slope wing ends falling toward the courts. The low
rectangular glazed monitor sits on the western half of the ridge. The
roof inside the rear recess is dark grey. Keep the south recess open
down to the forecourt and retain the small step on the west wing tip.

## 5. Colour and material

Use warm grey plaster wall `#b7afa0`, moss-grey canopy and plinth accent
`#59685d`, ivory-grey frames `#e0dfd5` and cool blue-grey glass
`#74828a`. The main roof is zinc grey `#686c70`, the wings a slightly
darker grey and the low deck charcoal. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Leave a clear walk through the forecourt between the projecting wings.
Place the green entrance canopy and a modest unlit plaque at the former
museum door. Keep sign text generic, `ZBIORY PRZYRODNICZE`. Solid
collision follows the building's walls and leaves the entry court open.

## 7. Night and hours

Night check: no night photo (name and address searches found daytime facades and unrelated Wilcza night images), family default

Family: floodlit stone, screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed ground-level door at the back of the Wilcza court | warm cream | all night | kit_lobby |
| flood | inner entrance surround and low plaster above the canopy | soft warm white | all night | kit_flood(FLOOD_CREAM) on the entry wall |

By day and in rain: The west wing catches the last light along its end wall. The narrow glass and zinc stay cool in shade. Wet paving catches a small cream reflection from the door inside the recess.

## 8. Detail level and budget

L2 triangle budget 1220, from 1102 planned triangles. Review the signed shell, roof volumes and lantern from the top and low
orbits. Review the entrance close-up in daylight, dusk, evening and late night.

```sh
python3 -I tools/facade_budget.py casement_dressed:52 panes:42 gateway:1 canopy:1 shade:18 lesenes:1:16 --base=300 --budget=1220
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main_range | prism with shallow pitched roof | 28.5 × 8.6 m, 28.8 m ridge | across centre, parallel to Wilcza | M_STONE plaster and grey roof | high cross range |
| court_wings | two projecting shell ranges with shallow shed roof ends | each 7 × 25 m, to 26 m | each end of the transverse range | M_STONE | deep approach court and stepped side silhouette |
| rear_infill | low sloped prism | about 14 × 8 m, to 5.6 m | between north projections | M_STONE dark roof | low floor of rear recess |
| lantern | low roof monitor | 7.8 × 2.5 m, top 30.1 m | western half of main ridge | M_STONE grey-blue for massing, M_PANE in facade | identifiable raised roof block |
| window_axes | cross-bar casements and plain court panes | four axes across entry face, two in each wing return | upper wall and courts | M_PANE and M_STONE | deep window wells with narrow sash frames |
| entrance | flat canopy over glazed doors | about 5 m span | middle of entry recess | M_STONE and M_PAVILION | green canopy and small lobby glow |
