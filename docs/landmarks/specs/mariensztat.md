# Rynek Mariensztacki, fountain, Przekupka and balustrade

Site key `mariensztat` in `game/scripts/landmarks/mariensztat_square.gd`. Street views in `refs/mariensztat/square/` and local contact sheets `build/mz/sq_p.jpg`, `sq_w.jpg` and `n_rynek.jpg`.

## 1. Identity

The market square of the rebuilt Mariensztat estate. Its stone fountain with two small bronze-green boys, the market woman Przekupka and the turned balustrade give the square its identity from above.

## 2. Massing

3D check: build/mz/shots/rn.png and gar_e.png, 2026-12-26. ortho views of the current game and map, no 3D view of the real monuments supplied. Street photographs give their silhouettes.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| fountain | water and basin-rim loop centered at (-466.0, -1379.1) | stacked round steps and low rim in the north panorama | fixed, model at the centre of the mapped ring with two steps and a raised bowl |
| Przekupka | generic statue at (-529.32, -1342.15) | the western approach is visible in n_rynek.jpg | differs, the long skirt, scarf and hen follow the brief because the local photos give no close detail |
| terrace edge | bent low-wall strip near Garbarska | north and east photos show a moulded coping, turned balusters and square posts | fixed, stone rail on a low plinth with north and south returns |

## 3. Facade

The outer fountain steps are concentric. The thick rim has a slight overhang and an inward wall. A raised bowl sits on a stem, with the two figures on a small central base. Przekupka faces east with a flared skirt, a scarf framing the head, and the hen tucked against her side. The balustrade has a moulded stone rail and round urns with low conifers on every third post.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| fountain and north return | north approach | 180 | refs/mariensztat/square/pano_north.jpg | yes | stacked stone circles behind the coping and the turn of the balustrade |
| east balustrade | Garbarska | 90 | refs/mariensztat/square/pano_plaza_nw.jpg, refs/mariensztat/square/pano_fount.jpg | yes | turned balusters, moulded rail, piers and planting |
| south return | Mariensztat Street | 0 | refs/mariensztat/square/-470_-1350_a126_43378.jpg | yes | end pier, parapet and cobbled approach |
| inside of balustrade | square | 270 | refs/mariensztat/square/-482_-1365_a109_84760.jpg | yes | low curb and rail along the far side of the square |
| statue | Boczna and the square | 270 | none (local views show the approach at a distance) | no | pose and stone finish follow the supplied description |

## 4. Roof

The copings and rims are the topmost stone surfaces. Their bevels catch daylight and remain legible in the orthographic view. The raised bowl has a visible water surface beneath the two figures.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| steps, bowl and urns | #d6cdbb | M_STONE |
| terrace and basin rim | #b9b0a0 | M_STONE |
| Przekupka | #c3c2be | M_STONE |
| boys | #497767 | M_STONE |
| water | #497f7d with a lighter edge ripple | M_STONE |
| conifers | #395744 | M_STONE |

## 6. Ground

Each monument takes its own terrain level. The rail follows the heights of its posts. Its north corner bends through (-457.4, -1391.55) to leave room for the mapped cycleway. The fountain's steps reach into the lowest ground on its footprint. The Przekupka plinth is at (-533.25, -1343.5), 1.25 m east of the requested pin so its western face clears the Boczna carriageway by at least a metre. The basin, plinth and terrace have colliders. The generic map rim, water, shoreline and terrace wall are suppressed by the game’s map builders.

## 7. Night and hours

Night check: no night photo (the supplied street frames are daylight and dusk).
Family: residential grid
Profile: public_dark (warm street lanterns around the square)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | fountain, plinth and terrace | ambient | public at all hours | nearby street lanterns use the shared night emission in mariensztat_life.gd |

By day and in rain: the coping and step bevels catch low sun. The darker basin water stays distinct from the pale stone.

## 8. Detail level and budget

L2 with an exception for the continuous turned balustrade. Triangle budget 8000 for the landmark. The mesh check measures 7731 triangles. The accompanying place has its own budget.

Shot with an orthographic view centered near (-489, -1365) at -38° pitch, size about 92 m. Include a closer view of the fountain and another along the balustrade.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| outer-steps | stepped circular courses | radii 4.6 m and 4.25 m | (-466.0, -1379.1), base to +0.31 m | pale stone | broad base |
| basin | circular walls and moulded rim | outer rim radius 3.94 m, 0.8 m high above steps | same centre, +0.31 to +1.11 m | weathered stone | main basin |
| water | flat disks and ripple ring | main water radius 3.44 m, bowl radius 1.16 m | +0.65 m and +1.57 m | blue-green | water surfaces |
| bowl | turned stem and raised bowl | rim radius 1.37 m | same centre, +0.56 to +1.73 m | pale stone | upper fountain |
| boys | pair of faceted figures | 0.92 m and 0.75 m | raised bowl on central base | patinated bronze | fountain sculpture |
| plinth | block with shallow coping | 1.24 × 1.18 m, 1 m high | (-533.25, -1343.5) | pale grey stone | pedestal |
| przekupka | layered, faceted figure | 1.9 m high | plinth top, faces east | pale grey stone | skirt, scarf and hen |
| terrace | wall, posts, turned balusters and moulded rail | 0.34 m wall and 1.05 m rail above it | east x -454.6 from z -1384.6 to -1346, with a set-back north corner and two returns | weathered stone | square edge |
| urns | turned bowls with low conifers | 0.96 m diameter | every third post | pale stone and conifer green | recurring planting |
