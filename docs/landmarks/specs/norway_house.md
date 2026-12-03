# Norway House

## 1. Identity

Norway House at Lwowska 19 (1997–98) spans the block between Koszykowa and Piękna. On Lwowska, a slender glass shaft separates two broad honey-stone frames. Green-glass corner bays and a recessed top floor sit beneath silver rooftop hoods. [ARCHIwum Warszawy lat 90.](https://archiwumlat90.pl/obiekty/obiekt/?id=214&source=table), [Otwarta Warszawa](https://otwartawarszawa.pl/przewodnik/norway-house-budynek)

## 2. Massing

Use the thirteen-corner `centrum.json` outline for replacement, with its ends on Koszykowa and Piękna. Preserve the west court bite, roughly 13 m long and 5 m deep, between the two adjoining older wings.

3D check: refs/norway_house/3dtiles/norway_house_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -818,1207,-765,1267 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Norway House body | Named 13-corner, 37 × 24 m outline, 726 m², OSM h 24.1 m. LoD2 low band near 23 m over 93 m² | Two stone banks flank a shallow projecting glass shaft. The double-height shop base and stacked offices read as about six levels × 3.7 m to the stone rim. Rear follows the open notch | fixed: 22.6 m stone rim, recessed court and slight central projection |
| Setback top storey | LoD2 near 26 m over 355 m² | Dark green-grey glazing sits behind the stone rim. Flat blue-grey ledge wraps the top tier. Slender glass shaft rises alongside it | match: top 25.8 m, 2.5 m setback from most of Lwowska |
| Koszykowa roof hood | South end of the LoD2 band near 29 m over 238 m² | Silver hood above the terrace with a sloping side toward Lwowska and a darker flat cap | fixed: taper the metal housing to a flat top at 28.6 m |
| Piękna roof hood | North end of the same LoD2 band | Second wide silver hood with a sloping Lwowska shoulder, with a raised fan bank to its west | fixed: top 28.6 m with a lower fan bank |
| Centre roof housing | Inside the upper roof band | Low grey connector between the hoods leaves gaps in the raised silhouette | fixed: add the smaller housing to 27.15 m |
| North neighbour at −813, 1235 | 298 m², h 20.8 m, LoD2 about 23 m | Older northern wing with pitched grey roof on Piękna, wrapping toward the court | not ours: adjoining Piękna tenement |
| South neighbour at −811, 1242 | 284 m², h 20.8 m, LoD2 23–25 m | Older light wall on Koszykowa and a pitched roof returning toward the notch | not ours: adjoining Koszykowa tenement |
| Pale office across Lwowska | Outside the building outline | Large office east of Lwowska with green roof and convex glass | not ours: office across the street |

## 3. Facade

Use the h240 and h300 orbits, the 2022 Mapillary sequence and the ARCHIwum gallery for Lwowska. Count three fields per stone bank with a wider middle field, a narrow projecting glass shaft between the banks and narrow glazed corners. Across the front, use `kit_rhythm` `[0.56, 1, 1.33, 1, 0.72, 1, 1.33, 1, 0.56]`. Two lower office rows and three upper rows sit on either side of a broad horizontal stone band. Use `kit_casements` with transoms in the stone openings and `kit_curtain` on the three vertical glass strips. Six short `kit_balcony_run` glass rails mark the rounded balcony positions in the wider middle bays.

Koszykowa has three stone fields and a narrow green glazed corner, `[-0.45, 1, 1.25, 1, 0.57]` moving east from the older building. Piękna reads as four stone fields and a narrow corner, `[-0.35, 0.86, 1, 1, 0.86, 0.57]` looking from the older building to Lwowska. Use paired-office casements in those fields and a continuous dark `kit_ribbon` on the setback storey. Use fewer flat panes on the long faces of the west notch. Wrap the base in recessed shop glass, with the central entrance tight to the shaft.

## 4. Roof

The top view `refs/norway_house/3dtiles/norway_house_top.png` shows a flat silver-grey terrace around a long north–south equipment strip. Put two silver hoods about 2.8 m high above the dark recessed floor, with slanted faces toward Lwowska. The lower central housing links them and the northern hood has two short silver equipment banks at its west edge. Preserve exposed strips of grey deck between the higher volumes and the east cornice.

## 5. Colour and material

Wall honey limestone is `#c2aa88`. Use `#526b61` as the green-glass accent for the shaft, corners and setback, and `#aabbbb` for metal frames. Decks are muted zinc grey `#747d82`, with silver `#bbc2c4` on the sloped roof hoods. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Put the low glazed showroom and retail bays below the paired office fields. The central glass shaft marks the entrance on Lwowska. Use shallow wall collision along the footprint and preserve the pavement and crossings at either end. Keep the rear notch open.

## 7. Night and hours

Night check: no night photo (name and address searches returned daytime frontages), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | central Lwowska doorway below the glass shaft | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low light warms the honey stone at the Koszykowa corner and the glass shaft reflects the sky. Wet Lwowska paving reflects the narrow lobby glow while the upper office fields thin out.

## 8. Detail level and budget

L2 triangle budget 2200. The 1946-triangle plan covers the three street rhythms, two paired office levels per field, the three glass strips, shopfronts, balconies, roof volumes and lobby. Review the twin hood silhouette and exposed terrace in phase 1. Review the day-to-night facade sheet in phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:78 curtain:1:86 ribbon:3:10 panes:40 shopfront:12 balcony_run:6 shade:15 canopy:1 --base=400 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | notched prism with shallow shaft projection | 37 × 24 m, stone rim at 22.6 m | Lwowska and court | M_STONE honey stone | Two broad banks and a narrow shaft |
| top | inset prism and kit_ribbon | top 25.8 m, inset about 2.5 m | inside the stone roof edge | M_STONE and M_PANE green-grey | Dark set-back storey |
| hoods | two tapered prisms and plant boxes | max 28.6 m | roof centre | M_STONE silver-grey | Sloping silver shoulders |
| windows | kit_casements and kit_curtain | three fields per main bank and three glass strips | Lwowska, Piękna and Koszykowa | M_PANE and M_STONE | Vertical glass between paired stone fields |
| balconies | kit_balcony_run | six shallow runs | broad bays on Lwowska | M_STONE and M_PANE | Curved balcony accents |
| entry | kit_shopfront and kit_lobby | tall shop and entry glazing | base of Lwowska shaft | M_PANE and M_PAVILION | Warm lobby at the pavement |
