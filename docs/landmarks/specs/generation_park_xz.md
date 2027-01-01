# Generation Park X and Z (Towarowa 28 / Prosta 36, Rondo Daszyńskiego)

Site key `gpxz` in `game/scripts/landmarks/wola.gd` (`_find_gpxz`, `_build_gpxz`), registered in
`game/scripts/landmarks.gd` next to the other Wola sites. Modelling queue v2 row 2 (F, 2026-11-27:
"start with the buildings that have no model"), Gemini lane. Generation Park Y, the 140 m tower
between them, keeps its own TOWERS entry `gpy` and is not touched; `gpy` already draws the decked
roof terraces on the X and Z roofs (`terraces`), so this model keeps those roofs at their mapped
heights (37.3, 43.9, 53.8 m) and adds no terraces of its own.

Sources: 12 Google Street View frames, 2026-11-27 (`refs/generation_park_x/streetview/`,
`refs/generation_park_z/streetview/`), and 8 Google 3D Tiles orbit views
(`refs/generation_park/3dtiles/`; their imagery predates Y, so they only confirm X's and Z's
roofs and massing). Reference only, gitignored, never copied. OpenStreetMap outlines in
`game/map/centrum.json`: landmarks "Generation Park X" and "Generation Park Z"; buildings 12183
(X body, 6.6-37.3 m; 12184 is a duplicate of it), 12178 (X first floor, 3.3-7.6 m), 12185 (X ground
floor, 0-4.3 m), 12187 (Z body, 3.3-43.9 m), 12186 (Z top, 42.9-53.8 m), 12188 (Z ground floor).
Find them by a point and height, not by index (indices move on a re-bake).

The 2026 street refit used the supplied `refs/genpark/street/` panoramas. X fronts Wronia on its
90 m east face and Prosta at the south tip. Z fronts Towarowa on its west face and the Łucka
forecourt to the north. The upper `cyti` signs and 4.8 m bay grid stay.

## Identity

Two calm 2017-2019 office blocks by Rondo Daszyńskiego that frame Generation Park Y. What makes
them read as themselves from the iso camera:
1. A light grey stone grid over blue-grey glass: square-ish bays, two panes per bay between
   storey bands, deep reveals (both buildings, Street View frames 1-6).
2. X: a long 11-storey slab along Towarowa (about 90 m) with a wider head at the north end where a
   white name sits high on the corner (the real one is a bank; ours is the parody `cyti`).
3. X has a 4.3 m base with 0.5 m glazing recesses, silver frames, lit reception, LUSTRO and
   MENAŻKA. The green first-floor glass band remains.
4. Z steps from 13 to 16 storeys. Pale piers mark the base, with KAWKA on the two public faces
   and a low canopy over the reception.
5. Flat roofs with a parapet; Y's decked terraces (drawn by `gpy`) sit on X's roof and Z's low east
   wing.

## Massing

3D check: refs/genpark/3dtiles/genpark_top.png 2027-01-01; true-scale frames refs/m_gen_top, m_gen_w and m_eur_n; the plan of building X agrees, its height does not. Z and Y are still an open building pit in the tiles of that date, so for them there is no 3D comparison and they rest on photos and map heights. Measured by laying the map outlines and a metre scale over straight-down and 20° views, to about 0.5 m in plan and 1 m in height; heights are over the street in front.

| Volume | Map | 3D view / street survey | Verdict |
| --- | --- | --- | --- |
| X body | 37.3 m, named outline | Plan within 0.5 m: a long slab with a wider north end and a brown roof. Parapet about 47 to 48 m | differs: the map height is about 10 m too low, two to three storeys; grid, parapet and plant match |
| Z body | 43.9 m, named outline | No 3D view, the tiles still show a pit; photos show a 4.3 m glazed base under the stone grid | match with the photos only: footprint and upper body |
| Z upper tier | 53.8 m; west outline | No 3D view, the tiles still show a pit; photos show three taller west storeys | match with the photos only: existing upper tier |
| Garage | Mapped shutter centred at (-2641.7, 260) | Planted canopy and guarded entry | fixed: shutter and frame at the mapped service spur |

## Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| X east | Wronia | 90 | refs/genpark/street/map_1269383147193290.jpg | yes | Recessed glazing below green first-floor band |
| X south | Prosta | 0 | refs/genpark/street/map_631982081848724.jpg | yes | Pale grid, public reception and upper bank sign |
| Z north | Łucka | 180 | refs/genpark/street/map_449788840432692.jpg | yes | Street-floor glazing, stone piers and low hedges |
| Z west | Towarowa | 270 | refs/genpark/street/map_597358358553112.jpg | yes | Stone grid and café frontage |
| Service returns | Internal forecourt | 45 | none (the supplied survey shows the ramp approach) | no | Repeated narrower recessed glass between the stone piers |

The 4.8 m rhythm is carried down to the shared biuro ground kit. Pale stone piers and a thin bed
joint frame dark glazed openings, with silver door frames and black fascias with raked white letters.

## Roof

Flat, light grey membrane (#8d969c, as `gpy` uses), 1.0 m parapet in the facade stone with a thin
cap ledge. Two or three low plant boxes (3 x 6 m, 2.2 m tall, grey #6f767b) on Z's 53.8 m roof and
one on X's head, kept 3 m clear of the terrace points (-2605, 300), (-2654, 268), (-2687, 286).

## Colour and material

Pale stone #d3d4d0, dark blue glass and silver frames below the existing blue-grey office grid.
Black fascias, white lamp lettering and an olive planted cap use the site's shared materials.

## Ground

Each bay samples the pavement at its threshold. The hedges and black bollard rows follow planted
islands on the Łucka forecourt. The mapped garage spur carries a black shutter, a raised red and
white barrier and a ticket post under the planted concrete canopy. The garage's original map
shutter is replaced by the site mesh and collider.

## Night and hours

Night check: no night photo (the supplied December survey was photographed by day), family default

Family: office tower, screens and shop glass

Profile: office_rows

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | Main ground-floor entrances | Warm cream | Dusk to dawn | Shared biuro lobby and canopy |
| letters | Shop fascias and existing upper bank signs | White | Dusk to dawn | Lamp lettering |
| edges | Garage canopy lip and ticket post | Cream and green | Dusk to dawn | Lamp faces |

By day and in rain: the low sun catches the light stone and silver frames. The wet pavement
reflects the lit fascias and the bright reception glazing.

## Detail level and budget

L2 street refit. Mesh budget 14,000 triangles, an exception for the two existing towers in the
same mesh and their new street fronts. No additional materials or draw calls.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| x_body | prism of the X landmark outline | 4.3-37.3 m | X outline | M_STONE #d3d4d0 | 2 |
| x_ground | Shared biuro row and stone piers | 4.3 m, 0.5 m glazing setback | X outline | Stone and pavilion glass | 3 |
| x_band1 | glass band | 4.3-7.6 m | all X faces | M_STONE #4f6f64 | 3 |
| x_grid | piers 0.5 m every 3 m, kit_ledge bands, kit_panes | 7.6-37.3 m | all X faces | M_STONE #d3d4d0 / #33506f | 1 |
| x_entrance | Reception and low canopy | 4.3 m bay | X south and Wronia | Pavilion glass and lamp | 3 |
| x_name | parody word `cyti` | 1.6 m letters | X head, top storey, NE corner | M_LAMP white | 2 |
| z_body | prism of the Z landmark outline | 4.3-43.9 m | Z outline | M_STONE #d3d4d0 | 4 |
| z_top | prism of building 12186 | 43.9-53.8 m | Z west part | M_STONE / #2b4560 | 4 |
| z_grid | piers, bands, panes as x_grid | 4.3-53.8 m | all Z faces | M_STONE #d3d4d0 / #33506f | 1 |
| z_ground | Shared biuro row and stone piers | 4.3 m, 0.5 m glazing setback | Z outline | Stone and pavilion glass | 4 |
| z_lobby | Reception and canopy | 4.3 m bay | Z north forecourt | Pavilion glass and lamp | 4 |
| z_cafe | Parody sign `KAWKA` | Black fascia with white lettering | Z west and south | M_LAMP | 4 |
| roofs | flat slabs + parapets + plant boxes | 1.0 m parapet | 37.3, 43.9, 53.8 m | M_STONE #8d969c | 5 |
| garage | Slatted shutter, planted edge and ticket post | 4.18 m between piers | Mapped service spur | Stone and lamp | 3 |
| hedge | Clipped hedge and single bollard row | 0.9 m high and 3 m pitch | Łucka islands | M_STONE | 4 |
