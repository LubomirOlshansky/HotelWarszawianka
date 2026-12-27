# Most Świętokrzyski: spec

Site key `swieto` in `game/scripts/landmarks/river.gd` (`_find_swieto`, `_build_swieto`, `_swieto_leg`).
Identity: the road bridge over the Vistula from Tamka to Wybrzeże Szczecińskie (2000), pylon at game
x 755.0, z -910.9 on the Praga bank, across a deck that runs west to (-0.8142, 0.5806). Rebuilt
2026-12-22 for the still reel (F's frame 9818): until then it was one shaft in the median with 21
stays in one plane, 21 m too far west. Sources: the 3D view (orbit views, face views, and F's own
frame, `refs/pylon/3dtiles`, `refs/swietokrzyski/3dtiles`, local only), 14 Mapillary photos on the
deck (`refs/pylon/street`, 2021-2026), four Commons photos (`refs/swietokrzyski`, sources in
`docs/landmarks/photo-reports/swietokrzyski.md`). The report there read photo 4 as an A along the
deck; the 3D view and photo 3 show it stands **across** the road.

## 1. Identity

1. **An upturned Y astride the road**: two concrete legs just outside the road's railings, leaning in
   to meet at half height, then two upright arms side by side.
2. **A dark steel core** between the arms, standing out over their tops.
3. **48 white stays in two planes**, four fans of 12, so the road runs through a tent of cables.
4. The deck widens round each leg: the footway and the red cycle track swing out past it.

## 2. Massing

3D check: refs/pylon/3dtiles/pylon_top.png 2026-12-22

Heights are map y (the deck at the pylon is -8.5). Measured on F's frame rendered from the 3D view
with the game's own camera, where one pixel is 0.17 m; the 3D view lies about 1.6 m south of the
map's deck, so the legs are set evenly about the map's axis.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Legs at the deck | none (one shaft in the median) | axes 22.4 m apart, 21 m east of the old shaft, by the footway's bulge | fixed: ±11.25 m at (755.0, -910.9) |
| Legs' meeting point | none | y 34 to 35 | fixed: 35.0 |
| Arms | none | top y 63.4, 5.6 m wide over both | fixed: top 63.5, outer faces ±2.8 m |
| Steel core | none | top y 66.2, long along the deck | fixed: 3.0 x 1.9 m to 66.2 |
| Web under the core | none | concrete between the arms from y 33 to about 43 | fixed: to 43.6 |
| Feet under the deck | none | the legs run on outwards to the bank, a tie beam low between them | fixed: feet at about ±13 m, beam 2.4 m thick |
| Stays over the river | 12 in one plane | 12 a side, first 14.6 m from the pylon, then every 12.4 m | fixed |
| Stays to Praga | 9 in one plane | 12 a side, the same step, the last ones close together at the anchor pier about 130 m back | fixed: 10 at the step, two at 3.6 m |
| Shelters | none | a small glazed shelter on each widened footway, beside the leg | fixed |
| Deck, footways, railings | the bake's | the same line, bulges included | match |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| River side, along the deck | west | 45 | refs/swietokrzyski/1.jpg | yes | the Y, the core between the arms, both fans |
| Praga side, along the deck | east | 225 | refs/swietokrzyski/3.jpg | yes | the Y over the bus lane, white anchor housings in a row behind the railing, the gantry under the web |
| North, from the water | north | 135 | refs/swietokrzyski/2.jpg | yes | one leg face on, 12 stays each way, anchor housings standing on the deck |
| South, from the bank | south | 315 | refs/swietokrzyski/4.jpg | yes | both legs, the feet under the deck |

Legs: plain pale concrete, 4.6 m long and 2.0 m wide at the deck, 3.4 x 1.7 m at the top. Each stay
ends in a white housing about 2.6 m long just behind the road's railing.

## 4. Roof

The arms end flat; the core's flat top carries one red aviation light.

## 5. Colour and material

Concrete #cfcdc6 (M_STONE, the pylon's own light profile), web a shade darker, core and gantry
#2c2f36, stays and housings #e6eaee (M_MEMBRANE's stay profile, M_STONE). No new material.

## 6. Ground

The feet stand on the bank. The colliders are sliced so the lean never reaches the lane: beside a car
or a bus a leg is solid only behind the railing.

## 7. Night and hours

Night check: no night photo (none with an open licence shows the lamps; the design is PR #1795's), family default

Family: bridge and river

Profile: public_dark, no windows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | both legs and arms, from the deck up | cool white | dusk to dawn | SWIETO_PYLON_MODE |
| edges | the stays, brightest at the deck, fading to the pylon | cool white | dusk to dawn | SWIETO_STAY_MODE |
| aviation | the core's top | red #c12420 | dusk to dawn | M_LAMP |

By day and in rain: the low sun lights the legs' long faces and one plane of stays; the wet deck mirrors the road lamps.

## 8. Detail level and budget

L2, triangle budget 1050

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| legs | tapered shafts | 4.6 x 2.0 to 3.8 x 1.84 m | ±11.25 m to ±1.95 m, deck to y 35 | M_STONE + 0.375 | 1 |
| arms | tapered shafts | 3.8 x 1.84 to 3.4 x 1.7 m | ±1.95 m, y 35 to 63.5 | M_STONE + 0.375 | 1 |
| feet | tapered shafts | 5.0 x 2.3 m | ground to deck | M_STONE | 1 |
| tie | box | 2.4 m thick | between the feet | M_STONE | 1 |
| web | box | 2.6 x 3.2 m | y 32.6 to 43.6 | M_STONE | 1 |
| core | box | 3.0 x 1.9 m | y 43.5 to 66.2 | M_STONE | 2 |
| stays | beams | 0.2 m | 4 fans of 12 | M_MEMBRANE + 0.75 | 3 |
| housings | beams | 0.5 x 2.6 m | each stay's foot | M_STONE | 3 |
| shelters | glazed box, flat roof | on each footway bulge | 16.6 m out from the axis | M_STONE, glass | 4 |
