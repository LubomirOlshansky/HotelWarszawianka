# Świętokrzyska 30

Site key `swieto30` in `game/scripts/landmarks/first_route.gd`. The base's east corner is
(-1204.6, -112.6) on the north side of Świętokrzyska. The south front faces the street and the east
end faces Bagno and the arriving driver. The quiet site replaces photo fronts `b8230` and `b8231`.
FROGS keeps the wall line and store record in `chain_stores.json`.

## 1. Identity

1. A long grey-white block of flats with pale two-bay balconies and white three-part windows.
2. A stone retail podium with red shop frames to the west, a passage gate, pale awnings and olive parasols.
3. The gallery (its board says GALERIA since 2027-01-01, before that MUZEUM, which drivers took for the museum) at the podium's east end, with a yellow portal and a giant taped kebab on a white gallery wall.
4. A tall yellow-tipped sign and the curator beside the road ring on the filmed first delivery.

## 2. Massing

3D check: refs/first_route_b/3dtiles/first_route_b_top.png 2026-12-24 (original block survey)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| flats at -1276, -100 | 125 x 22 m, 6.5 to 26 m | roof level 28 m over 1737 m2, two short wings to the yard | fixed: 28 m, the wings at the mapped height |
| shop base at -1289, -96 | 131 x 22 m, h 6.5 m | base runs 7 m past the west end | match: 6.5 m |
| yard strip at -1269, -109 | 100 x 10 m, 100 m2, h 6.5 m | a ledge of the base | fixed: inside the base |
| fictional gallery | east end of shop base | story addition | differs: fictional 5.4 m gallery, 0.9 m proud, wrapping the end |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Świętokrzyska | 0 | refs/first_route/street/089.jpg, refs/first_route/street/093.jpg, refs/first_route/street/095.jpg | yes | shop glass, pale piers, upper ribbon, awnings |
| east | Bagno | 90 | refs/swieto30/map_1075241295235500.jpg, refs/swieto30/map_1094098014818648.jpg | yes | pale framed upper window grid, stone podium, square and planted boxes |
| west | the pavilion's roof | 270 | none (hidden by trees, 3D view h270 only) | no | plain wall, few windows |
| north | the yard | 180 | none (closed yard, 3D view h180 only) | no | window columns |

The refit uses the cool grey-white end wall and the pale ground-floor stone from the 2022 and
2026 east approach photos. The 2025 carriageway panorama (`map_1151673047106936.jpg`) shows
the long balcony rhythm through the trees. The 2024 road view (`map_1159776318490579.jpg`) shows
the kerb and tree strip on the driving approach. Photo credits and licences are in
`refs/swieto30/SOURCES.md`.

Measured along the 128.8 m front from the west end, the red bays and double door fill 0.6–34 m.
The gate is at 34.5–38.5 m and the FROGS frontage is at 39–49.5 m. Wood-framed KSIĘGARNIA POD PÓŁKĄ
is at 54–63.5 m, KANTYNA at 64–68.5 m, NAPOLI Z WOLI at 69.5–94.5 m, the dark door at 94.8–97 m
and VELVET RYJ at 97–108 m. FRYZJER GRZYWKA fronts the rest of the east end.

Pawilon Muzeum takes the former JAMNIK corner from 109–128.8 m and the first 9 m of the east end.
The south portal spans 118–121.5 m. The 3.2 m foil-wrapped kebab crosses the 7 x 4.4 m east display
wall diagonally under a strip of grey tape, with a small exhibit label. A 1.6 m version is visible
through the south display at 112–116 m. Both names are heavy black kit lettering.

## 4. Roof

Flat dark grey with vents, ducts and small boxes in rows, behind a low pale edge.

## 5. Colour and material

| part | colour | material code |
| --- | --- | --- |
| walls | #dcdedb | M_STONE |
| balcony parapets | #cfd3d4 | M_STONE |
| base piers | #b9b6ac | M_STONE |
| white gallery slab | #fafaf6 | M_STONE |
| portal, mat and sign tips | #ffd21f | M_STONE |
| VELVET RYJ glass | #7fa58c | M_PAVILION family |
| roof | #5b5f66 | M_STONE |

The gallery and the totem use the existing site surface. Borys uses one actor surface.

## 6. Ground

The projected gallery stands on the walk inside the planters, and the yellow mat ends before
the first planter at 5.15 m out from the base. The portal starts at its own pavement height.
The totem at (-1205.1, -97.2) stands on local terrain between the parking bays and the hedge
alongside the cycle track. Its low collider uses the existing prop class.

The ring stays in the road. Borys stands at (-1200.4, -96.65) on the pavement side of the kerb
in the gap in the parking row. The projected 3.2 m right offset would put him in the
carriageway here. When the ring comes closer, Borys moves to the new road's right side. His spot
can shift a few metres to clear a parked car.

## 7. Night and hours

Night check: refs/swieto30/map_1011007009611144.jpg (dusk, 2022-08-04, warm shop windows beyond the cycle track)

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| screen | shop fronts and awnings | warm | from dusk | kit_display_window, M_LAMP |
| lobby | gallery and totem | warm white | visible by day, glow from dusk | M_LAMP |

By day and in rain: the gallery walls read warm white by day, and the lit panes and portal sit above
the wet street. Flats and upper ribbons follow their window profiles.

## 8. Detail level and budget

L2, triangle budget 5600 in `check_mesh_quality.gd`. Named exception: the long residential slab,
two finished retail faces, the gallery exhibit and its freestanding sign share this site.
The lit geometry and street furniture use
the existing site material. Borys is capped below 400 triangles with shadows off.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | prism | 131 x 22 m, 6.5 m | mapped base | M_STONE | 2 |
| flats | prism | 125 x 22 m, to 28 m | mapped flats | M_STONE | 1 |
| balconies | kit_balcony_run | two bays | street-facing floors | M_STONE | 1 |
| windows | kit_casements | 1.48 m high | south face and four columns by six rows on the east end | M_PANE | 1 |
| shops | kit_display_window, kit_shop_awning | 3 m bays, 3.55 m pier rhythm | both podium fronts | M_PAVILION, M_STONE | 2 |
| gallery | mitred slabs, posts, kit_letters | 19.8 x 9 m wrap, 5.4 m high | east end of base | M_STONE, M_LAMP | 3 |
| portal | frame, double doors, terrain mat | 3.5 x 4.2 m, 1.6 m proud | south gallery entry | M_STONE, M_PAVILION | 3 |
| totem | slab, rolled exhibit and kit_letters | 1.5 x 0.35 x 5.6 m | beside the ring | M_STONE, M_LAMP | 4 |
