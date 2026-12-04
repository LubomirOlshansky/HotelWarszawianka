# Gmach Elektrotechniki

## 1. Identity

Czesław Przybylski's 1930–34 electrical engineering building at Koszykowa 75 has grey cement brick, a long stepped spine, a north crosshead and a lower high-voltage hall that turns west. A light two-storey entrance pavilion projects into the east court. [Politechnika Warszawska campus guide](https://www.pw.edu.pl/kampus/gmach-elektrotechniki)

## 2. Massing

3D check: refs/pw_elektrotechniki/3dtiles/pw_elektrotechniki_top.png 2026-12-01

The specified top capture is blank. The 4 December orbit captures, especially h060 and h120, show the roof and immediate neighbours. Use `python3 -I tools/massing_parts.py -1285,1320,-1181,1440 --heights` for the named outline and GUGiK levels. Five window tiers are visible above the plinth, including tall ground-floor openings. The university counts six levels above grade and gives a height of about 21 m, consistent with 6 × 3.7 m as a first pass. GUGiK places most of the main roof about 23 m above its lowest vertices. [University fire-safety inventory, p. 8](https://www.ee.pw.edu.pl/wp-content/uploads/2023/02/IBP-Gmach-Elektrotechniki.pdf#page=8)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North head and north–south spine | Named 40-corner outline at −1215, 1385, 77 × 77 m envelope, 2450 m², tag 20.8 m. Main LoD2 roof band 23 m over 1721 m² | Flat charcoal head and spine with a shallow step in the east court wall. Five visible window tiers, six above-grade levels in total | fixed: continuous 22 m flat roof with a short raised east risalit and north roof plant |
| High-voltage hall and west end | Southwest return in named outline, LoD2 band 18 m over 493 m² and taller western end | Flat dark hall across the southern end. A west end block with tall slots rises above the middle bay | fixed: 17.4 m hall and a 21 m west end, sharing the shallow oblique south wall |
| Entrance pavilion | Separate LoD2 run centred −1204, 1387, about 8 × 9 m with 10 m roof. The OSM outline runs around its east edge | Light grey two-storey box and flat cap against the dark court facade. Pavilion sits in front of the tall risalit | match at 9.1 m, with the pavilion fitted into the court return |
| Hall lean-to at −1230, 1425 | 6 corners, 26 × 2 m, 39 m², tag 4.3 m. Low separate LoD2 run centred −1227.22, 1425.15 | Thin low strip against the southern edge of the high-voltage hall | fixed: shallow 3 m strip under the hall's south wall |
| Service part at −1232, 1356 | 5 corners, 10 × 6 m, 57 m², tag 4.3 m, OSM only | North-west service-side edge is obscured. A very low form lies beyond the main wall | not ours: existing service shell retained pending a clear view of the join |
| Service part at −1234, 1427 | 4 corners, 5 × 3 m, 12 m², tag 4.3 m | Small ground element beyond the hall edge and its lean-to | not ours: separate map shell south of the hall |
| Service part at −1284, 1336 | 6 corners, 3 × 3 m, 8 m², tag 3 m, OSM only | Tiny object by the west-edge approach, outside the electrical grounds | not ours: west of the Lotniczy approach |
| Gmach Nowy Lotniczy at −1262, 1382 | 20 corners, 58 × 34 m, 1667 m², tag 14.2 m. LoD2 bands 11 and 19 m | Separate flat-roof mass across the west alley | not ours: Lotniczy complex across the alley |
| Gmach Lotniczy at −1251, 1440 | 18 corners, 58 × 61 m, 1466 m², tag 14.2 m, LoD2 about 19 m | Broader slab continues the separate west complex | not ours: leave its shared LoD2 run with Nowy Lotniczy |
| Gmach Fizyki, Gmach Technologii Chemicznej and Gmach Aerodynamiki | Named shells east, north and south of the survey box | Separate academic volumes beyond the three courts and lanes | not ours: Fizyki is a separate Row 79 key and the other two remain city buildings |

## 3. Facade

At the east entrance court, use the October 2026 Sulmar frames in `refs/pw_elektrotechniki/photos/`. The visible left wing is five narrow bays, a three-bay projecting group and a blind strip beside the entrance. Read it as `[1,1,1,1,1,1.25,1.25,1.25,-0.75]`. The visible right return is `[1,1,1,1,1,1]` above the tree. The upper part wraps into the court. Allow a separate glass strip of six panes over the door, broad ground glazing at the lab base and compact upper double casements. Keep the tall stair strips as a single stack each. From the oblique south view, the hall end reads as three tall slotted fields `[1.2,1.2,1.2,-0.7]`. The far west facade count is provisional because of the tileset seam. Use dressed casements with `Bars.MULLION`, shaded heads and thin sill lines on the campus fronts, and plain panes on the west service side. The academic block has no balcony runs.

## 4. Roof

In h060/h120 and the LoD2 height plan the long dark grey spine joins the flat north crosshead. The south hall drops a full level and rises at its far west end. Two dark arrays occupy much of the northern spine in the orbits. Group a few grey plant caps near the north and court edge, leaving the rest of the decks open. The stone pavilion has a separate shallow flat roof.

## 5. Colour and material

Use warm grey brick `#8c877b` for the main wall, pale yellow-grey masonry `#c9baa1` for the hall and pavilion accent, and ivory aluminium `#e4e8e6` for frames, with slate-blue glass `#778b9c`. Roof membrane is charcoal `#4c5159` and the array fields are `#303b4a`. Use M_STONE for the shell, M_PANE for teaching rows and stairwells, and M_PAVILION for the entry glass.

## 6. Ground

The east entrance opens to the paved campus court. Leave the path and ramp unobstructed. Use collision at the walls and the pavilion foot. The small canopy sits over the left end of the entry glass, with a separate unbranded plaque to the right. The pale stair frames flank the entry pavilion.

## 7. Night and hours

Night check: no night photo (campus and museum-night searches returned daytime exteriors or event interiors), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | east entrance pavilion, ground floor under the canopy | warm neutral | dusk to dawn | kit_lobby |
| stairwells | tall stacks beside the entrance projection | soft neutral white | dusk to dawn | kit_lesenes and fixed M_PANE stack |

By day and in rain: The west end of the hall takes the late sun. East pavilion glass reflects cool sky, with a small warm doorway reflection on wet court paving.

## 8. Detail level and budget

L2 triangle budget 2400. Pre-build plan 2178 triangles, including 430 for shell and roof. Review the massing turntable before the facade and four-hour closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:116 panes:125 ribbon:2:6 stair_strip:2:5 canopy:1 shade:18 --base=430 --budget=2400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| spine | stepped prism | 77 m long, 22 m high | north head and centre | M_STONE | Grey teaching spine and crosshead |
| hall | two attached prisms and a lean-to | 56 × 17 m, 17.4/21 m high | south-west return | M_STONE | Lower lab roof and higher west end |
| entry | low box | 8 × 9 × 9.1 m | east court | M_STONE then M_PAVILION | Distinct entrance volume |
| plant | low boxes and dark rectangular fields | two fields about 7 × 17 m | north spine roof | M_STONE | Flat roof texture and plant |
| bays | punched casements, ribbons and stairs | five visible rows, two stair stacks | academic fronts | M_PANE and M_STONE | Cement brick between white frames |
