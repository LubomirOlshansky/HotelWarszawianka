# Vizja Park

## 1. Identity

The school and university campus at Okopowa 59 opened in 2019. Its
recognisable features are the long angled school wing, the gently bowed
north front, the contrast between pale horizontal bands and blue-grey
curtain wall, and the ground-level VIZJAPARK letters facing Okopowa.
The tall pale block with the painted gable is the apartment building at
Okopowa 59A. [Campus architect](https://www.kir-architekci.com/2019/10/07/vizja-park/),
[Facade supplier](https://www.yawal.com/en/vizja-park.html),
[Street overview](https://www.mapillary.com/app/?pKey=1311786392608666)

## 2. Massing

Use the 27-corner named outline in `centrum.json`. Its long wing runs
south-southeast from the curved north crosswing. Keep the open east elbow
and the canted south end. The mapped east edge meets Okopowa 59A, which
has its own outline. Use 25.9 m for the seven-level main walls
(7 × 3.7 m), and reserve 28.0 m for the highest raised roof volume.
[Architect's storey count](https://www.kir-architekci.com/2019/10/07/vizja-park/),
[Finishing contractor's height](https://pl.linkedin.com/posts/modzelewski-rodek_vizja-park-warszawa-vizja-park-to-budynek-activity-7445519197683658752-aaao)

3D check: refs/vizja_park/3dtiles/vizja_park_top.png 2026-12-01

The supplied top, orbits and face views show the parcel before the 2019
opening. They establish context and orientation. The completed body
uses the map, the daylight street photos and the construction team's
records. Map survey via `python3 -I tools/massing_parts.py -3135,-1917,-2980,-1738 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Vizja Park crosswing and long south wing at −3087, −1816 | Named 27-corner outline, 101 × 73 m overall, 3550 m², 24.1 m OSM height and no LoD2 roof | Tiles show cleared ground. In the completed street views, a light-banded wing and dark glass section form one flat-roofed school, with a bowed north wall and an open east elbow in plan. Ground and six upper levels | fixed: use the named plan with a 25.9 m main roof |
| Setback roof strip and end upstand | Included in school outline, no separate parts | School roof absent in Tiles. Completed east oblique shows a short flat, dark end above the long lighter rooftop strip, plus a small rise behind the rooftop edge. Its depth and far end are screened | fixed: use a low 27.5 m strip and a separate 28.0 m end block, with approximate plan extents |
| Okopowa 59A at −3043, −1819 | Separate 13-corner residential polygon, 42 × 35 m, 894 m², 30.7 m OSM height | Absent in Tiles. Completed street photos show a taller nine-level pale apartment block with deep balcony slots and a mural end facing the school | not ours: Okopowa 59A apartments |
| Izba Wytrzeźwień at −3036, −1899 | 18 corners, 74 × 28 m, 1273 m², 10.9 m tagged, LoD2 patch about 14 m | Long low pale institutional range with a dark flat roof north of the site | not ours: across the entrance road |
| Part at −3082, −1916 | 4 corners, 9 × 7 m, 68 m², 4.3 m tagged, near-ground LoD2 | Small service structure behind the north range; screened in the top crop | not ours: north service yard |
| Part at −3115, −1916 | 5 corners, 12 × 7 m, 74 m², 4.3 m tagged | Low ancillary roof beyond the north road, partly lost in foliage | not ours: separate service building |
| Substation at −3015, −1861 | 4 corners, 6 × 4 m, 22 m², 3 m tagged | Okopowa-side verge near the corner of the road and site fencing, outside the school plan | not ours: utility structure |
| White courtyard housing and adjacent construction to the west | Further mapped fabric outside the survey's centroid box | Several white flat-roofed ranges around courts and a construction deck on the west edge of the orbits | not ours: Kolska housing and the adjoining work site |

## 3. Facade

On the long Okopowa-facing wing, use five ribbon rows inside a wide pale
banded field on the left as seen from across Okopowa, with the sixth row
of smaller openings in the charcoal head. Reserve the
thicker dark end pier and a narrower opaque gap before the adjoining
reflective wall. Group the visible ribbon openings in eight bays
`[-1.25, 1, 1, 1, 1, 1, 1, 1, 1, -0.7]`, using `kit_ribbon`
below and small casements in the head. Across the taller glazed stretch,
use a continuous `kit_curtain` field with 14 groups counted across the
three plan faces. Keep their rhythms `[-0.7, 1, 1, 1]`, `[1, 2, 1, 1]`
and `[1, 1, 2, 1, 1, 1, 1]`.
Keep the south blind end darker. Read these counts as grouped openings
in the oblique street photo, with secondary mullions inside the groups.
[Okopowa street view](https://www.mapillary.com/app/?pKey=331646678786552)

For the bowed entrance road front, start with the two mapped frontage
groups of five and four visible bays from the existing survey
`b7050`. Use `[1, 1, 1, 1, 1, -1]` and `[2, 1, 1, 2]`, breaking the row at
the blind panel. Carry the cadence along the chamfered joints in smaller
glazed groups.
Use `kit_casements` with `Bars.NONE` and the sill omitted where the
cladding has separate punched openings. Use curtain glazing on the
entrance return and a simpler `kit_panes` grid on the yard and back.
The north and return grouping is provisional, based on the facade survey
and the available oblique views.

## 4. Roof

The tile at `refs/vizja_park/3dtiles/vizja_park_top.png` predates the
school. The photo from Okopowa and the PORR aerial preview support a flat,
grey deck with a shallow raised strip and a compact higher end above
the south wing. The facade contractor lists rooflights. Carry the two
large roof steps in massing and leave the rooflights and smaller plant
for the first current overhead check. [PORR campus film](https://www.youtube.com/watch?v=3C4dvVMy9RM),
[Rooflight and facade contractor](https://www.stolrad.com.pl/realizacje%2C10)

## 5. Colour and material

Use warm grey-beige facing `#b6aea0`, charcoal accent cladding
`#505861` and near-black aluminium frames `#232a31`. The mass of
the east glass run reads as subdued blue-grey `#627480`.
Use `#62676b` for the flat deck and `#707679` for the lighter
raised strip and `#728894` for the curtain-wall glazing. Use M_STONE for
cladding, the pane material for ordinary glass and the closing lobby, and
M_LAMP for the sign.

## 6. Ground

Keep the existing road, forecourt and drive clear. The steel-grey
entrance overhang and glazed vestibule face the approach off Okopowa.
Use a shallow `kit_canopy` and the visible low dark sign wall beside
the Okopowa pavement. Keep the letters at street level. Dark framed
ground glazing leaves the separately lit entrance easy to pick out.
School entrances along Kolska have separate doors.

## 7. Night and hours

Night check: refs/vizja_park/night/vizja_park_night_1.jpg 2025-11-30

Family: neon and letters, office tower

Profile: public_dark

The 17:32 street view shows cold-white ground letters and a dark upper
building, with individual rooms visible along the side. The higher
red lettering farther north belongs to Okopowa 59A.
[Mapillary night view](https://www.mapillary.com/app/?pKey=1343422580285919)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | low dark sign wall at Okopowa | cool white | all night | shared glyphs in M_LAMP |
| lobby | recessed campus entrance beside the sign approach | warm neutral | dusk through evening | `kit_lobby` with closing hours |

By day and in rain: Low sun catches the south end and warms the pale bands. The curtain wall mirrors the sky. Wet paving catches the ground letters first and the vestibule second.

## 8. Detail level and budget

L2 triangle budget 1900. The completed mesh uses 1865 triangles. The
pre-build estimate is 1714, including 440 for the massing, roof volumes,
sign and light allowance. Phase 1
uses only the shell, two roof volumes and the street collision ring.
Review the turntable top first, then compare the school and neighbour in
the orbit sheet. The facade pass uses the four-side closeups by day,
dusk, night and dead of night.

```sh
python3 -I tools/facade_budget.py casement:54 ribbon:6:8 curtain:1:105 curtain:1:56 curtain:1:63 panes:120 shade:14 canopy:2 shopfront:8 --base=440 --budget=1900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| crosswing | bowed flat-roofed prism | 57 m across its plan frame, 25.9 m high | north end along the entrance road | M_STONE and pane glass | Curved cap of the L |
| long wing | stepped attached flat-roofed prism | up to 101 m along the plan frame, 25.9 m high | south-southeast from the crosswing | M_STONE and pane glass | East elbow, banded wall and glazed half |
| roof strip | low inset rectangular volume | about 40 × 6.4 m, to 27.5 m | long wing above the glazed portion | M_STONE grey | Narrow raised silhouette |
| end upstand | small flat block | about 4.6 × 5.2 m, to 28 m | near the far south end | M_STONE charcoal | Raised end visible from Okopowa |
| entry | recessed glazing, canopy and sign wall | one tall ground level and low roadside sign | Okopowa approach | Scheduled pane glass, M_LAMP and M_STONE | Campus entry and white VIZJAPARK letters |
