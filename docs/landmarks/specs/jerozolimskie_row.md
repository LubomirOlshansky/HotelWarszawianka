# Aleje Jerozolimskie 47 to 63 and 83: the south side from Emilii Plater to Pankiewicza

Eight sites in `game/scripts/landmarks/jerozolimskie.gd`: `jerozolimskie_83`, `jerozolimskie_61`
(61 and 63), `jerozolimskie_59`, `jerozolimskie57`, `jerozolimskie_55`, `jerozolimskie_53`, `hoserow`
(51), `jerozolimskie_49`, `jerozolimskie_47`. Replaces the specs `jerozolimskie57.md` (2026-11-15) and
`hoserow.md` (2026-12-01): the first stood one house too far west and called 61 and 63 "57 to 63".

Why now: this is the road of the first quest, from Kemal to the Rotunda, and it should be recognised by
anyone who walked there yesterday (F, 2026-12-25).

All positions are in the avenue's own frame: `s` metres east from Kemal's stop at (-1647, 753), `t`
metres south from the middle of the avenue. x = -1647 + 0.9423 s + 0.3348 t, z = 753 - 0.3348 s + 0.9423 t.

Sources, reference only, gitignored: Google 3D Tiles through Cesium ion, 2026-12-25 (`refs/jer/3dtiles/`),
sharp from s 415 eastwards; 81 street photos of 21 May 2026 from a tram (`refs/jer/street/S_*.jpg`).

## 1. Identity

1. **83**: a grey plastered house of five storeys that stands 24 m back from the avenue, two glazed stair
   bays, a row of tall flues. Beside it the blind gable of No. 85 carries a giant advert.
2. **61 and 63**: two white houses that share a court under two glass pyramids.
3. **59**: a small white house with a billboard on its roof larger than its own front.
4. **57**: the red tenement: loggia on the top floor, two pointed gables, a tiled roof. The May photos
   show a hoarding. Round 2 gives the house a reopened ground floor for the first drive.
5. **55**: the yellow corner house with a turret at each end.
6. **53**: the cream corner house with black iron balconies and a glazed court.
7. **51, the Hoser house**: dark hewn stone piers between pale bays, a red arch in the middle, a lead dome
   with a needle over it, spikes along the eaves.
8. **49**: the grey house with a green copper roof, one wide gable and two bays.
9. **47**: the white corner house with a round dome at Pankiewicza's far corner.

## 2. Massing

3D check: refs/jer/3dtiles/jer_top.png 2026-12-25, with s3, p_47 to p_59 (fronts) and t_1 to t_5 (from above).
No sharp 3D view exists at No. 83, so its shape is from the street photos and the map.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 83, s 63-95, t 40-53 | building 666, h 17.5 m | blurred; photos show five storeys with a felt roof and eight flues | fixed: eaves 16.6 m, ridge 18.6 m |
| behind 83, s 63-96, t 64-74 | building 3373, h 20.8 m | blurred | fixed: plain pale house, eaves 19.4 m, colour inferred |
| 61 and 63, s 410-453, t 15-50 | two outlines, h 20.8 m | two front ranges, side wings, a low court with two glass pyramids | fixed: ranges 20 m, court 16.2 m |
| 59, s 454-488, t 15-34 | h 17.5 m | low front range, two short wings, billboard 8.6 m high | fixed: eaves 14.6 m, billboard to 23.6 m |
| 57, s 488-522, t 15-43 | h 20.8 m | front range with two gables, two yard wings | fixed: eaves 21.7 m, ridge 27.4 m |
| 55, s 522-556, t 15-45 | h 20.8 m | front range, corner wing along Pankiewicza, two turrets | fixed: built as seen |
| 53, s 577-608, t 15-50 | two outlines, h 24.1 m | four ranges round a court with a glass roof, a barrel roof behind | fixed: ranges about 21 m, court roofed in glass |
| 51, s 608-638, t 17-46 | one U, h 17.5 m | steep dark red street pitch, higher in the middle, grey sheet to the yard, two yard wings | fixed: eaves 23.0 m, ridge 28.0 m, dome 30.7 m, needle 34.0 m |
| 49, s 638-664, t 15-60 | h 24.1 m | copper roof over the whole plot with two courts, wide gable | fixed: built as seen |
| 47, s 664-705, t 15-60 | four outlines | ranges round two courts, a dome on the corner | fixed: built as seen |

## 3. Facade

Kit parts only, axes counted from the street photos.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Aleje Jerozolimskie, Nos. 47 to 53 | 180 | refs/jer/street/S_0817.jpg, refs/jer/street/S_0863.jpg | yes | dome, copper gable, stone piers, black balconies |
| north | Aleje Jerozolimskie, Nos. 55 to 63 | 180 | refs/jer/street/S_0654.jpg, refs/jer/street/S_0630.jpg | yes | the red house between the yellow and the white ones, billboard on 59 |
| north | the car park before No. 83 | 180 | refs/jer/street/S_0300.jpg, refs/jer/street/S_0277.jpg | yes | grey front, two glazed stair bays, giant advert on the gable of 85 |
| south | the yards | 0 | none (yards closed to the street; 3D view only) | no | plain rows of small panes |

- **51**: five bays between six hewn piers. The outer bays bow out over three floors behind stone
  balconies, the inner ones have an arch on the third floor, the gate is a tall arch in the middle.
- **59**: the billboard is KEBAB FM's; **55** wears a roof sign of the invented 4 KÓŁKA; the gable of 85 advertises
  the invented series PIEROGI NA ZAWSZE.
- **First drive, round 2** (`refs/srodm3`, including the open street views `map_1451293455262925.jpg`
  and `map_517060629421758.jpg`): No. 53 at (-1084, 569) keeps FROGS and the stone entry and gains PARA and OPTYK,
  No. 55 at (-1133, 587) replaces its repeated dark panes with APTEKA ZYGZAK and ALIBI BANK,
  and No. 57 at (-1166, 599) opens its hoarded base for OKRUSZEK, DRUK and GUZIK.
  Each opening has an individual door and display. Letter capitals are 0.56 m. Three canvas awnings project 1.18 m.

## 4. Roof

Seen first in this game, so each has its own: tile on 57, copper on 49, dark red and grey sheet on 51, felt with flues on
59 and 83, glass over the courts of 61 and 53, a slate dome on 47. Yards are cut open, not filled.

## 5. Colour and material

One vertex-coloured mesh per site, no new material or light. 83 #a9a398; 61 #e7e4dc; 59 #eceae5; 57 red #a9483f, plaster #e6e1df,
tile #9f543f; 55 yellow; 53 cream; 51 stone #75695d, plaster #ddd6c6, roof #74413a, lead #8f98a1; 49 grey with copper; 47 white, zinc.

## 6. Ground

Each house stands on `_ground_under` of its own plan and is solid along its walls. The pavement, the stairs to
Śródmieście and their green frames belong to the site `underpass`.

## 7. Night and hours

Night check: no night photo (the May tram ride was by day), family default

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop glass along the ground floors | warm white | shop hours, dusk to dawn at the new units | `kit_display_window` and `kit_shopfront` |
| stairwells | the passage gates | warm | dusk to dawn | kit_gateway |

By day and in rain: the fronts face north and stay in shade, so the red house and the copper roof carry the row; the shop glass mirrors in the wet pavement.

## 8. Detail level and budget

L2, triangle budget 4600 a site at most, with an exception for the decorated fronts and yard wings. The new doors, displays, letters and canvas
raise the caps from 4,400 to 4,600 at No. 53 (4,470 measured) and 2,900 to 3,100 at No. 55 (2,935 measured).
At No. 57 the hoarding and its trim make way for the shops, which fit the 2,600 cap (2,460 measured).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | prism | 12 to 16 m deep | each front range | plaster | 1 |
| wings | prism | to the yard's end | yard sides | plaster | 1 |
| pitch | sloped sheets with seams | eaves to ridge | front ranges | tile, copper, felt or sheet | 2 |
| bays | half-octagon prism | 0.95 to 1.2 m proud | 49, 51, 55 | plaster | 3 |
| gables | triangle walls | 5 to 7 m high | 49, 57 | plaster | 3 |
| domes | stacked frusta and a needle | 4.8 m wide | 47, 51 | sheet | 3 |
| glass_court | pyramids or a glass pitch | 9 m | 53, 61 | dark glass | 2 |
| billboard | box, painted face, letters | 34 x 8.6 m | roof of 59 | painted board | 4 |
| gable_ad | box, painted face, letters | 24 x 16 m | east gable of 85 | painted board | 4 |
| flues | boxes | 1.4 to 3 m | roofs | brick | 2 |
| collision | outlines | full height | every house | collider | 1 |
