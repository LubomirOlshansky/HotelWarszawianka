# Trębacka 3 office slab

## 1. Identity

Trębacka 3 around (-714, -1014), south of Trębacka. Its short north end faces the street. Site key `trebacka_biuro` in `game/scripts/landmarks/moliera.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, orbit of 8 headings and top (`moliera_top.png`, `moliera_h000.png` to `moliera_h315.png`).

Map roof heights are LoD2 bands above the lowest sampled ground per footprint. The 3D view column records the lane session's description.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| office slab | 44 × 16 m outline, 20.9 and 21.5 m roof bands | Recessed base, five rows of narrow windows between brown panels, a slit strip under the eaves | fixed: full slab, corner terrace |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west long side | west forecourt | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Twenty-two small windows a row in six close rows over a recessed ground floor. Thin pale horizontal edging. |
| east long side | east lot | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Same six-row grid. The rear corner follows the mapped jog. |
| north end | Trębacka | 180 | refs/trebacka_w/street/map_955659627368513.jpg | yes | Cropped photo shows square piers, an open base and small end windows. The lane view shows the open top corner. |
| south end | rear lot | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Quiet slab end with a single small window column. |

## 4. Roof

Grey flat roof over the full slab, no set-back storey. Open corner terrace, a white hut at one third and two pale raised roof divisions.

## 5. Colour and material

Cream slabs #e9dfc9, brown panels #8a6650 between narrow windows, frames #6a6a66, roof #7b7e80 and pale coping. All faces use the shared building mesh and material codes.

## 6. Ground

The ground-floor glazing is set back behind a legible pier row. Both the cores and the free piers carry collision.

## 7. Night and hours

Night check: no night photo (the lane supplied daylight coverage and the orbit), family default

Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed west entry | warm white | dusk to late evening | kit_lobby with closing hours |

By day and in rain: the west ribbon bands catch oblique light and the lower glazing shows warm through the recessed base in rain.

## 8. Detail level and budget

L2, triangle budget 1500. Street and roof features carry the detail.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| grids | small casements and rear panes | 22 bays each side | long walls | M_PANE | six repeat rows |
| ground | recess and square piers | one storey | west frontage | M_STONE and M_PAVILION | entrance |
| cap | slit strip and divisions | one row | roof | M_STONE | slit strip and corner terrace |
