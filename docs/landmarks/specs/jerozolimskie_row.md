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
7. **51, the Hoser house**: dark hewn stone piers between pale bays, an ochre arch in the middle, a lead dome
   with a needle over it, spikes along the eaves.
8. **49**: the pale grey house with a green copper roof, one wide gable and two bowed fan windows below the console urns.
9. **47**: the cream corner house with a round dome at Poznańska, fluted strips and café script.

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
| north | Aleje Jerozolimskie, Nos. 47 to 53 | 180 | refs/r3/m192.jpg, refs/r3/m216.jpg, refs/r3/m240.jpg, refs/r3/m264.jpg, refs/r3/m288.jpg and refs/r3/m312.jpg | yes | cream corner, two bowed fan windows, hewn piers and ochre arch, black outdoor shop windows |
| north | Aleje Jerozolimskie, Nos. 55 to 63 | 180 | refs/jer/street/S_0654.jpg, refs/jer/street/S_0630.jpg | yes | the red house between the yellow and the white ones, billboard on 59 |
| north | the car park before No. 83 | 180 | refs/jer/street/S_0300.jpg, refs/jer/street/S_0277.jpg | yes | grey front, two glazed stair bays, giant advert on the gable of 85 |
| south | the yards | 0 | none (yards closed to the street; 3D view only) | no | plain rows of small panes |

The May 2026 photographs and surveys in `refs/r3/` establish the order of the openings. Some
photo ticks drift between captures. Read those ticks as approximate street metres increasing
west. The model uses local u increasing west, fitted to the game wall widths and to the surviving
bay above No. 47's entry and the chain sign at No. 53.

| Address | Avenue wall centre (x, z) | Photo metres | Width | North front, east to west |
| --- | --- | --- | --- | --- |
| 47 | (-999.3, 541.5) | m196–235 | 35.8 m | Chamfer door m196–197, glass m198–200.5, four panes m202.5–207, narrow shops m208.5–214, square passage m216–219.5, glass m220–221.5, café display, entry and display m223–233. White Warszawka na Łyka lettering on both display bays. |
| 49 | (-1028.3, 551.4) | m235–260 | 25.1 m | Display m235.5–238.5, Szary Wilczek m239.5–244, display m245–248, passage m249.5–252, Buty na Bruk m252–254, Bolek w Kropki m255–258. Bowed fan windows at 4.47–7.17 m and a balcony with ribbed consoles and urns above each. |
| 51 | (-1054.3, 560.5) | m260–290 | 29.8 m | Outer glass m261–266, crowned inner glass m267.5–272, ochre arch m273.5–276.5 with crest and flag, crowned inner glass m278.5–283, outer glass m284.5–288.5. Four 4.24 m shop heads between rock-faced piers. |
| 53 | (-1082.8, 570.0) | m290–322 | 29.6 m | FROGS glass and entry m290.5–297.5 with green panel m298.5–300.5, arched door m302–304.5, Szczyt i Spółka glass m305.5–307, 308.5–310, 310.5–312.5, 313.5–315 and 318.5–320. The central shop bay has a glazed double door. |

- **59** has the KEBAB FM billboard. **55** wears the invented 4 KÓŁKA roof sign. The gable of 85
  advertises PIEROGI NA ZAWSZE.
- **First-drive leases west of this refit.** No. 55 has APTEKA ZYGZAK and ALIBI BANK. No. 57 has
  OKRUSZEK, DRUK and GUZIK. See the round 2 street views in `refs/srodm3/`.

## 4. Roof

Seen first in this game, so each has its own: tile on 57, copper on 49, dark red and grey sheet on 51, felt with flues on
59 and 83, glass over the courts of 61 and 53, a slate dome on 47. Yards are cut open, not filled.

## 5. Colour and material

One vertex-coloured mesh per site, no new material or light. 83 #a9a398; 61 #e7e4dc; 59 #eceae5; 57 red #a9483f, plaster #e6e1df,
tile #9f543f; 55 yellow. The four fitted north fronts have distinct palettes and glass heads.

| Address | Ground wall | Joinery | Display head |
| --- | --- | --- | --- |
| 47 | Warm limestone #c7bfa9 | Dark green-grey #323b39 | 3.22 m |
| 49 | Pale grey #d2d0c2 and reddish plinth #806659 | Dark graphite #343839 | 2.00–3.22 m below the individual fascia panels |
| 51 | Brown-grey #645d55 and pale stone #ddd6c6 | Grey #525e60 | 4.24 m |
| 53 | Ochre #c5a979 and ivory #dad8be above | Black-green #252c2c | 2.66–3.15 m |


## 6. Ground

Each house stands on `_ground_under` of its plan. Each fitted mouth takes its own
`map.terrain_height` samples across the pavement. The shop sashes sit 0.18 m in, with side returns
and an opaque back at 0.78 m. Passage leaves are set back 1.68 m at 47, 2.12 m at 49, 1.92 m at
51 and 0.56 m at 53. The pavement, Śródmieście stairs and green frames belong to `underpass`.

## 7. Night and hours

Night check: no night photo (the May tram ride was by day), family default

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop rooms at 47 to 53 | warmest in the café, muted cream at 49, cooler at 51 and 53 | dusk to dawn | `_jz_display` |
| stairwells | recessed passages at 47, 49 and 51 | amber fixtures and ochre stone inside 51 | dusk to dawn | `_jz_portal` |
| letters | named leases and the existing FROGS front | white café script and clothes fascia, blue and red pottery lettering, white outdoor lettering and chain green | visible by day and after dark | `_jz_script`, `_jz_word`, chain fascia |

By day and in rain: the north-facing shops show a blue-grey sky strip above a darker opaque display.
Pale reveals, mid-tone lining and goods can be seen from either approach. Glass and lit fascia are
the bright surfaces seen over the wet street.

## 8. Detail level and budget

L2, with a triangle budget exception for the decorated north fronts at 47–53 and the yard wings.
The added budget for the four fronts together is 9,000 triangles. The per-site measured totals are
listed in the 2027-01-02 change note. The budgets for No. 55 and No. 57 are 3,100 and 2,600 respectively.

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
| shop recess | opaque case with returns | 0.78 m from wall face | 47–53 north | painted lining, glass strip, shop goods | 6–9 |
| passage | rectangle or round arch | 0.56–2.12 m to leaf | 47–53 north | stone reveal, dark leaf | 6–9 |
| fan window | faceted bow and split mullions | 0.90 m proud | 49 first upper floor | glass and pale joinery | 8 |
| rough pier | staggered bevels | variable relief | 51 lower shafts | brown-grey stone | 7 |
