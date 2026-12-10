# Wydział Dziennikarstwa, Informacji i Bibliologii

## 1. Identity

Former Łaźnie Teodozji Majewskiej at Bednarska 2/4, reused by the University of
Warsaw. The low ochre front has two square end pavilions, a tall six-column
portico with a triangular pediment, and two single-storey wings beneath blue-grey
metal roofs. The older rear teaching hall and its neck complete the ensemble in
the 3D capture. [University opening notice](https://www.uw.edu.pl/otwarcie-dawnych-lazni/),
[Bednarska portico photo](https://fotopolska.eu/2955715,foto.html)

## 2. Massing

Set the street axis along Bednarska from Dobra towards the river, from
(−273.9, −1320.0) along (0.894, −0.450). The mapped 66 m front is built as
two ends and two lower wings around the proud central roof. Positive cross-axis
points towards Bednarska. The front and the attached hall share one GUGiK mesh run.
Use both mapped outlines to replace it and the OSM shells. Keep the city across
Dobra, Bednarska and the old bridge approach outside the replacement.

3D check: refs/dziennikarstwa/3dtiles/dziennikarstwa_top.png 2026-12-01

The reference uses the lane's 1 Dec label. The local images were
recaptured on 5 Dec. Map survey: `python3 -I tools/massing_parts.py -305,-1390,-183,-1301 --heights`.
Heights are relative to the lowest terrain at the baths.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named bathhouse at −245, −1324 | h 7.6 m, 25 corners, 66 × 17 m, 894 m². LoD2 bands 8, 11 and 13 m | Ochre, five pieces across a 66 m street range. Lower wings between three raised pavilions | fixed: split the silhouette into the five volumes below |
| Dobra end pavilion | Western 10 × 13.4 m in named outline | Two visible levels × 3.7 m and a tall ground band. A grey-blue hip and a chimney | fixed: 8.65 m eave, 11.0 m ridge |
| West connecting wing | 16.6 × 12.5 m in named outline, front steps back about 1 m | One row of arched windows over low basement openings. Cool metal pitched roof with small rooflights | fixed: 5.1 m eave and 8.8 m ridge on the wing's long axis |
| Central portico and body | Centre is about 13.3 m wide and 17.1 m deep to the portico line | Two tall levels, the six-column roof projects roughly 3.6 m. Blue-grey roof with a street gable and a hip towards the hall | fixed: body eave 9.05 m, roof crest 12.8 m and an open overhang to the street |
| East connecting wing | 16.5 × 12.4 m in named outline | One tall arched level with basement lights, same grey metal roof and one white chimney | fixed: 5.1 m eave and 8.8 m ridge |
| River end pavilion | Eastern 9.8 × 13.6 m in named outline | Two visible levels and low basement lights, hip blue-grey like the Dobra end | fixed: 8.65 m eave, 11.0 m ridge |
| Rear hall at −252, −1349 | Unnamed 46 × 32 m outline, 1311 m² including the neck. OSM h 7.6 m and kind `ruins`, LoD2 bands about 6 and 7 m | Broad low hall behind the baths. One full-height row over a low base, light walls, nearly black flat roof and pale perimeter | fixed: retain the captured era with a 32 × 37 m hall, flat deck at 6.65 m and pale rim |
| Rear neck | Part of the same unnamed outline | Short, flat dark link directly behind the portico, lower than the hall. Open side yards flank it | fixed: 13 × 8 m link with deck at 4.8 m |
| Hall roof monitor | High patch on the rear LoD2 roof | One broad low central rectangle, pale upstand around a dark grey cap | match with a 15 × 20 m inset monitor to 8.5 m |

The red-roofed houses across Dobra, the larger block at the far side of the
old bridge approach and the development behind the site are out of the
replacement. The current [UW construction page](https://www.uw.edu.pl/sniadanie-prasowe-na-uw-2/)
describes the new project at this address. The model follows the older building
state visible in the Tiles and GUGiK, including the rear hall.

## 3. Facade

On Bednarska, read west to east. Each end pavilion has three axes
`[1, 1, 1]` and two rows, with round-headed lower windows and upper crossbar
sashes. The low wings repeat tall arched lites over basement openings. Use
`[1, 1, 1, 1, 1]` west and `[1, 1, 1, 1, 1]` east. The upper wall under
the portico has regular framed sashes and an iron balcony across the middle.
The recessed entry is the wide bay of `[1, 1, 1.25, 1, 1]`. Put the six
columns in front of this row. The tympanum is pale stone with shallow relief.

The Dobra and river end returns each use `[1, 1, 1]` for the two visible
tiers. Ground arches use `kit_tenement_window` with `Head.ARCH`, upper rows
use `kit_casements` with `Bars.CROSS`, and the main doorway uses `kit_gateway`.
Use pale arch surrounds above the darker plinth. Keep the rear walls and the
hall on simpler `kit_panes` rows. Use `kit_shade` under the eaves and the
open iron balcony behind the columns.

## 4. Roof

`refs/dziennikarstwa/3dtiles/dziennikarstwa_top.png` shows two small hips,
two longer wing ridges and the back hip of the central portico roof. Keep the
front triangle, rear hip and central roof's long ridge from the portico back.
The two wing slopes carry three street-side rooflights each. The white masonry
stacks stand on the wings and near the pavilion ridges. Dress the six
rooflights with subdued zinc flashing and add five stack and vent groups.
Set the hall monitor
well in from its parapet on all sides.

## 5. Colour and material

Wall is warm buff plaster `#d7bd96`. Accent is darker sandstone
`#a48d6d` at base and recessed trim. The frame colour is ivory `#f1eee4`,
with muted glass `#646d74`. The blue-grey zinc roof uses `#8491a1`, the
hall membrane `#55585c` and its monitor `#74777a`. Structure and roof use
`M_STONE`. Use `M_PANE` for regular windows in Phase 2.

## 6. Ground

The Bednarska pavement runs in front of a narrow lawn at each end and the
raised portico landing. A short stair and low ramp dress the threshold.
The floor and building collision use the existing grade.
If a plaque is needed use the plain place label “Łaźnie przy Bednarskiej”
with no University mark or station logo.

## 7. Night and hours

Night check: refs/dziennikarstwa/night/dziennikarstwa_night_1.jpg 2020-06-22

Family: floodlit stone

Profile: public_dark

The Mapillary view is from Dobra. The west pavilion and visible wing read dark.
The bright white source at the corner is a street light outside the model. The
portico interior sits too far back to read a dedicated fixture from this angle.
[Mapillary night frame](https://www.mapillary.com/app/?pKey=496497504808832)

Keep the arches and rear hall glazing dark after hours. Let one recessed
portico room follow the evening window schedule.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | West silhouette reads by ambient street light. Use the public-dark window profile and leave the street lamp to the city. |

By day and in rain: Low sun turns the Bednarska plaster gold and the zinc stays cooler. The wet curb catches the street lamps while the bathhouse remains subdued.

## 8. Detail level and budget

L2 triangle budget 1650. The pre-build estimate is 1486 triangles with room
in the massing reserve for the portico and rooflights. Phase 1 takes the top
and the orbit comparisons. Phase 2 takes day, dusk, night and dead-of-night
facade rows.

```sh
python3 -I tools/facade_budget.py tenement_window:30 casement_dressed:18 panes:37 gateway:1 shade:12 chimney:5 --base=500 --budget=1650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ends | wall masses and hipped roofs | two at about 10 × 13.5 m | Dobra and river ends | M_STONE buff and zinc | Raised ends of symmetrical front |
| low-wings | wall masses and pitched roofs | two at about 16.5 × 12.5 m | between portico and ends | M_STONE buff and zinc | Continuous lower eave |
| portico | central body and gabled roof with rear hip | about 13.3 × 17.1 m | Bednarska centre | M_STONE buff and zinc | Projecting temple front |
| rear-hall | flat block and neck | 32 × 37 m plus 13 × 8 m | north of portico | M_STONE buff and charcoal | Attached hall under a lower roof |
| monitor | flat inset box | about 15 × 20 × 1.85 m | hall roof centre | M_STONE light concrete and grey | Bright rim against the roof |
| street-openings | kit_rhythm, kit_tenement_window, kit_casements and kit_gateway | 1.1–1.5 m openings and 2 m door | Bednarska and end returns | M_PANE and M_STONE | Arched lower lites and pale sash |
| roof-detail | kit_chimney and rooflights | five stack groups and six rooflights | zinc wings and hall | M_STONE and M_PANE | Roof rhythm |
| entry-detail | six columns with entablature, parapet shade and steps | about 13 m wide | beneath the projecting gable | M_STONE sandstone | Portico depth and threshold |
