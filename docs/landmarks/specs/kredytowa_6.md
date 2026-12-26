# Kredytowa 6 and court wings

## 1. Identity

Kredytowa 6, centre (-950, -468), plan F6 3209. North side of Kredytowa facing southeast. The adjacent internal wings 4654, 3208, 5345 and 5346 use this key for placement. Their separate parcel addresses are uncertain. [Kredytowa 6 building inventory](https://www.iwaw.pl/obiekt.php?p=009003159).

## 2. Massing

3D check: build/mk/f6_lod2_top.png 2026-12-26, GUGiK height plot and Google Photorealistic 3D Tiles orbit at refs/zacheta_sq/3dtiles/zacheta_sq_h000.png, refs/zacheta_sq/3dtiles/zacheta_sq_h045.png, refs/zacheta_sq/3dtiles/zacheta_sq_h090.png. The height top can be regenerated with `python3 -I tools/massing_parts.py -1012,-590,-869,-415 --heights=build/mk/f6_lod2_top.png`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street range | 3209 h 17.5 m | laser roof 21–22 m, green sheet | fixed to the laser profile |
| Rear cross wing | arms of 3209 | dark green sheet with a higher shoulder and service cap | fixed with its own shallow folds |
| Court return | 4654 h 17.5 m, no usable laser area | low blue roof beside the tall green wing | differs from the map height because the visible return is a low shed |
| North yard range | 3208 h 17.5 m, no laser coverage | low straight garage roofs under trees | differs from the map height, based on the west orbit |
| Annex | 5345 h 4.0 m | low rectangle against the rear wing | match to the outline and approximate height |
| Service hut | 5346 h 2.7 m | small footprint at the north end | match to the service outline |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Kredytowa | 0 | refs/h3203_kredyt_h14/street/map_242839717633395.jpg | yes | Pale square grid of wide three-part windows above dark glass and awnings |
| West | yards toward Plac Dąbrowskiego | 270 | none (no ground-level view of the yard) | no | Green cross wing and low garage roofs with tree cover |
| North | access from Królewska | 180 | none (no ground-level view of the yard) | no | Low roof traces and a small service annex |
| East | Kredytowa 4 | 90 | none (no ground-level view of the yard) | no | Party wall and yard setbacks |

The street front uses seven groups. Exact yard window counts, use of the yard range and addresses of the small wings are provisional.

## 4. Roof

Green sheet with a shallow ridge at the front and a slightly taller shoulder at the rear. The low wings have dark or blue-grey roofs.

## 5. Colour and material

Sandstone #c3b7a8, charcoal shop plinth #47443e, cream sash #eeece3 and green sheet #66796a.

## 6. Ground

All five mapped outlines have ground-level colliders. The spaces between the wings remain open.

## 7. Night and hours

Night check: no night photo (the supplied Kredytowa photos are daytime), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | rooms and shops light through their own panes |

By day and in rain: the street grid catches the afternoon light and the dark stone reflects pavement glare after rain.

## 8. Detail level and budget

L2. Triangle budget 1429. Measured 1242 triangles.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | tripartite sash grid | about 32 m wide | Kredytowa | sandstone and marble | broad repeated lights |
| yard | green folded roof | 21–23 m to crown | principal rear wing | sheet metal | green court profile |
| sheds | individual low wings | 3–5 m high | north and west yards | painted masonry | open yards between them |
