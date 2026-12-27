# Urząd Miasta Stołecznego Warszawy at Wierzbowa and Niecała

## 1. Identity

City offices on the southwest side of the Wierzbowa crossing, at game x −1024, z −989. The Wierzbowa street sign appears in the ground-floor photo. The cream U encloses a yard open to the west. Its street façades turn on the same cornice and on the rhythm of brown shop joinery and pale stone heads. Site key `wierzbowa_ratusz` in `game/scripts/landmarks/wierzbowa.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, niecala_w_h000.png to niecala_w_h225.png (six headings at 45° intervals), top view niecala_w_top.png.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Three connected ranges [813] | 14.2 m map height, 1042 m², 17–19 m LoD2 roof bands | Eaves about 17 m, ridge about 3 m higher. Wierzbowa and Niecała arms meet the short return. | fixed: open U with a folded roof |
| Wierzbowa 9 [814] | Wierzbowa 9 photo-front row | Adjoins the northwest end | not ours: the adjoining photo-front continues along Wierzbowa |
| Detached house [816] | 345 m², 17 m LoD2 roof | Offices across the yard to the west | not ours: rebuilt as ratusz_biuro |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Wierzbowa | street and crossing | 135 | refs/niecala_ug/street/map_1490829414915534.jpg, refs/niecala_ug/street/map_364260403413686.jpg | yes | Brown rectangular shops beneath blind stone lunettes and keystones alternate with narrow square-headed doors. Bracket hoods, plain windows and a small attic row above. |
| Niecała | street along the east arm | 45 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Eleven bays with the same base, hoods, plain upper row and attic. |
| Short return | south side of the yard wing | 315 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Street treatment runs round the short wing to the free end. |
| Free end | west end of the yard wing | 225 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Three bays under a terminating metal hip. |
| Short wing yard face | inner edge of the south return | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Four plain bays with a small attic row and thin cornice. |
| Niecała wing yard face | east wall of the open west yard | 225 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Five regular bays without rustication or hoods. |
| Wierzbowa wing yard face | north wall of the open west yard | 315 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Six plain bays and the small attic row under the cornice. |
| Northwest seam | Wierzbowa 9 party wall | 180 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | The adjoining street row takes over beyond the common party wall. |

## 4. Roof

Light grey-green standing-seam metal, hipped at the free west end, with joined ridges over the two bends. Twelve small rooflights on the Wierzbowa pitch, a sunk service tray over the Niecała corner and two slim chimneys.

## 5. Colour and material

Stucco `#e9e2d0`, trim `#f3eee0`, brown joinery `#6b4a34`, roof `#8fb09b`. Shared building material throughout.

## 6. Ground

One street datum, with foundations sampled along all walls and collision on the U perimeter. The shop heads are blind stone and the entrances are closed doors. The courtyard mouth stays clear.

## 7. Night and hours

Night check: no night photo (the supplied reference pack has no matched night view of this site).

Family: screens and shop glass / office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | upper street and yard office rows | warm and neutral white | dusk through office evening, a late cleaning row | `kit_night("office_rows")`, `kit_casement`, `kit_panes` |
| lobby | rectangular shop windows below the blind arch heads | warm amber | dusk to dawn | `kit_shop_pane` with room tint `#a56832` |

By day and in rain: Low light catches the pale cornice and bracket hoods. The amber shop glazing is closest to the wet pavement.

## 8. Detail level and budget

L2, triangle budget 4000 triangles maximum. The mesh check measured 3954 triangles. Exception for the two hero street elevations and fully modeled roofs. Hero sides carry the reel detail. One shared mesh with zero added materials, lights or draw calls.

Twelve Wierzbowa axes are a working count because the photo crops the run. The short return rhythm, tray dimensions and skylight spacing are estimates from the description.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | stone courses, blind lunettes and rectangular shop panes | courses at 0.45 m intervals; lunettes 1.78 m wide | street faces | M_STONE / M_PAVILION / M_NIGHT_LAMP | alternating shop rhythm |
| upper | bracket-hood windows, casements and attic panes | 2.50 m tall windows below; 0.94 m attic panes | outer ranges and yard | M_STONE / M_PANE | three upper rows |
| roof | linked folded pitches, tray and skylights | 17 m eave, 3 m rise, twelve skylights | whole U | M_STONE | roof silhouette |
