# Tower block on Senatorska, south-west

**Identity pin.** Game x,z (-1163, -1169), map building 1936, one of the three tower blocks between Senatorska and Canaletta. Site `canaletta_sw`.

## 1. Identity

A tower of two halves shoved past each other, one storey apart in height, with stacks of small pale balconies and flat dark roofs.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (`canaletta_top.png`, `canaletta_h000` to `canaletta_h315`).

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Tall half | LoD2 41 m, 259 m2 | 13 storeys over a ground floor | match |
| Low half | LoD2 37 m, 184 m2 | 12 storeys over a ground floor | match |
| Shop strip | LoD2 5 m, 54 m2 | one storey along Senatorska | fixed, own low volume |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Balcony front | SSW, Senatorska | 0 | refs/tower_sw/street/map_1059818301289450.jpg, refs/tower_sw/street/map_1842310746109387.jpg | yes | Single balconies with solid pale fronts in stacks, double windows in light frames between them, a dark recessed strip up the wall, one row of small lights under the roof. |
| Low half's front | ESE | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Three balcony stacks and four window columns. |
| Back | WNW | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | One stack of wide balconies on the tall half, four window columns on the low one. |
| Far side | NNE | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | A blank panel wall, a dark strip, one balcony stack and a window column. |

## 4. Roof

Flat, dark grey with a pale rim, a few small vents, a step of one storey between the halves.

## 5. Colour and material

Panels in cool mid grey `#b3b6b9`, frames, slab edges and rims `#e9e9e4`, balcony fronts pale, recessed strip `#5a524d`, deck `#5b5f65`.

## 6. Ground

One datum at the middle of the outline; the walls go 0.4 m under the lowest ground. The shop strip has a glazed front and a blue sign band without words.

## 7. Night and hours

Night check: no night photo (none of the street photos shows it after dark), family default.
Family: residential grid
Profile: flats_warm

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| edges | windows and balcony doors | warm amber | dusk through the night, thinning late | `kit_hooded_pane`, `kit_panes` |
| lobby | shop strip on Senatorska | warm shop white | until closing time | `kit_shop_band` |
| letters | sign band without words | blue | dusk to dawn | `_kquad` in `M_LAMP` |

By day and in rain: the balcony stacks draw pale vertical ladders on the grey walls.

## 8. Detail level and budget

L2, triangle budget 3000, shared material.

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shell | two prisms | 41 and 37 m | outline | stone | one-storey step |
| balconies | slab, solid front, shade | 2.1 to 4.6 m wide | eight stacks | stone | pale ladders |
| windows | framed double panes | 1.44 x 1.4 m | between the stacks | stone and pane | regular grid |
