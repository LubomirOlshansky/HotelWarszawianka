# Piano House: spec

Site key `piano_house` in `game/scripts/landmarks.gd` (`_find_piano_house`, `_build_piano_house`).
Written 2026-11-02 in a cloud thread from the OpenStreetMap outline and height; no photo and no
LoD2 here. It replaces the plain
block the map builder drew from the same outline.
Rebuilt 2026-12-26 from Google's 3D view (eight sides and the top) and open street photos, all local refs only.

## 1. Identity

Piano House, flats of the 2010s on Zajęcza by Topiel in Powiśle, just below the music university.
Card: "Piano House", PL "Dom na Zajęczej, tuż pod Akademią Muzyczną. Elewacja jak klawiatura:
białe klawisze, czarne okna."

## 2. Massing

3D check: refs/pw_topiel/3dtiles/pw_topiel_top.png 2026-12-26 (and the eight side views)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| body | three wings round an open garden, 50 by 80 m, saw teeth on the west | the same, 17.8 m | match |
| top floor | not told apart, 20.8 m in all | set back about 0.75 m on all three wings | fixed: it was 1.6 m and on a smoother outline |
| roof | flat | sedum with service units along the spine | fixed: sedum and units added |

The outline's centre lies in its garden, so the site's zone adds the hull (nothing else stands in it).

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-east | Zajęcza | 45 | refs/piano_house/street/map_2127854961173989.jpg, refs/piano_house/street/map_1038980311874920.jpg | yes | white grid of loggias with brown sides over a dark ground floor |
| north-east | the green by Topiel | 135 | refs/piano_house/street/map_1352430256681071.jpg, refs/piano_house/street/map_1865131324357205.jpg | yes | a narrow white end with tall black slits, the wings behind it |
| west | the slope | 270 | none (trees hide it from the street, 3D view only) | no | saw teeth with narrow slits |

White plaster with single windows; every third bay of a wide front is a loggia with a brown rail; the narrow ends
and the saw teeth have slits. The keyboard strips (`S_KEYS`) stay on the top floor only. Glazed dark ground floor.

## 4. Roof

Dark tar round a low sedum cover on the set-back floor, ten service units along the spine and the returns.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Body, top floor | #eeece6 | M_STONE, M_SKIN S_KEYS |
| Glass | #42494e | M_PANE |
| Loggia rails | #79564a | M_STONE |
| Roof | #555853 | M_STONE |
| Sedum | #90836b | M_STONE |

## 6. Ground

Car collision follows the mapped outline; the pavement and the garden come from the map.

## 7. Night and hours

Night check: no night photo (the street photos of July 2026 are at dusk, before the flats light up), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | lit windows and the ground floor's glass only | none | all night | none, the real house has no facade light |

By day and in rain: the white frames stand out in flat light, the dark ground floor and the wet Zajęcza run together.

## 8. Detail level and budget

L2, 1,547 triangles, budget 1,860. Shots: from the east end of Zajęcza (yaw 270), day and dusk.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lobby | walls | 0 to 3.6 m | mapped outline | S_DARK | dark ground floor |
| body | walls, panes | 3.6 to 17.8 m | mapped outline | M_STONE | 3 facade |
| loggias | kit_balcony_run | 2.8 x 0.7 m | every third bay of the wide fronts | M_STONE | brown rails |
| top | prism | 3 m | outline pulled in 0.75 m | S_KEYS | keyboard strips |
| sedum | prism | 0.08 m | top floor's roof | M_STONE | 4 roof |
| units | boxes | 1 to 3.8 m | along the spine | M_STONE | 4 roof |
