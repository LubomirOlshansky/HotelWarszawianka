# Plebania at Jagiellońska 40

## 1. Identity

The Orthodox rectory at Jagiellońska 40 sits across Cyryla i Metodego from the housing tower. Its ochre L has two lower tiled ranges behind it. Its creamy walls and sharply pitched roofs set it apart from the estate. The detached cathedral is a separate existing landmark. [Street and address index](https://fotopolska.eu/Warszawa/u79482%2Cul_Jagiellonska.html)

## 2. Massing

The map groups the branches into one 54-corner shell. Keep the deep court recess and the fork towards the cathedral garden. The main hip turns the street corner. The garden arms take warmer red hips and lower eaves.

3D check: refs/jagiellonska_middle/3dtiles/jagiellonska_middle_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 520,-2310,592,-2257 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Jagiellońska street range | 54-point outline, about 31 × 48 m, 975 m², tag 7.6 m, LoD2 11–13 m | Two tall levels and ochre hipped roof with a clipped corner | fixed: 8.5 m eave and 13.2 m ridge |
| Cyryla i Metodego return | Northwest arm of the same ring | Same two tall street levels and an ochre crossing hip | fixed: continue the 8.5 m eave into a 12.5 m hip |
| Inner courtyard seam and bay | Notches and a curved bay in the same plan | Small warm roof projecting into the courtyard with a clear passage around it | fixed: low yard bay up to 11.4 m |
| Red rear ranges | Two branches of the same ring and part of LoD2 11–13 m band | Lower wall line toward the garden. Two red tiled hips leave the branches separate | fixed: eaves 7.9–8.4 m and ridges 11.8–12.8 m |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Jagiellońska | SW, ul. Jagiellońska | 315 | refs/wil_house4/street/map_1033680066440634.jpg | yes | seven window columns on two tall floors, a moulded base |
| Cyryla i Metodego | NW, the side street | 225 | refs/wil_house4/street/map_1758455951497726.jpg | yes | three hooded bays at the corner, four over the entrance, the lower tiled extension |
| garden | NE, the cerkiew's yard | 135 | none (a closed church yard, seen only in the 3D view) | no | two red-roofed arms with plain windows |
| yard | SE, the garden towards the park | 45 | refs/wil_house4/street/map_1742596453424536.jpg | no | nothing but the garden trees from the street; plain yard windows taken from the 3D view |

On Jagiellońska use `[1.1, 1, 1, 1.25, 1, 1, 1.1]` with two tall rows and a moulded base. On Cyryla i Metodego the rose stone surrounds mark three hooded bays `[1.12, 1, 1.10]` at the corner, then four bays `[1, 1.2, 1, 1.2]` over the entrance and a smaller group `[1, 1.1, 1]` in the tiled extension. Use `kit_tenement_window` with `Bars.TEE`. The protected yard faces use simple panes.

## 4. Roof

Read the middle top and west-facing orbit. Warm ochre dominates the L at the street, with a red ridge cap and sharp hips. Tile behind it is muted red. Keep the two open recesses, roof junctions and the court-side bay. Eight white rendered chimneys stand on the ridges and slopes.

## 5. Colour and material

Wall pale yellow cream `#e3d3a4`, accent ochre `#b7833f`, frame pale cream `#eee8dc`. Roof pitch warm ochre `#a98650` with red roof `#a9504a` behind (taken again from the 3D view, 2026-12-22). Use M_STONE and M_PANE.

## 6. Ground

Retain the existing narrow forecourt and the separation to the cathedral grounds. Follow the rectory walls for street collision and leave the crosswalk open.

## 7. Night and hours

Night check: no night photo (the available night views feature the separate cathedral), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | small recessed rectory entrance | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun brings out the ochre pitch. On wet paving the rectory entry casts a small amber reflection.

## 8. Detail level and budget

L2 triangle budget 1800. The pre-build estimate is 1618 triangles, including all massing and the proposed facade pass. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:32 tenement_window:32 panes:42 gateway:2 shade:10 chimney:8 --base=370 --budget=1800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | two meeting hipped ranges | 30 m street run, 13.2 m high | Jagiellońska and Cyryla i Metodego | M_STONE sand plaster and ochre tile | main ochre roof |
| yard | two red hips and a small bay | 11.4–12.8 m high | inside fork | M_STONE brick-red tile | rear roof contrast |
| faces | kit_tenement_window and kit_gateway | two rows | street and yard | M_PANE and M_STONE | tall institutional rhythm |
