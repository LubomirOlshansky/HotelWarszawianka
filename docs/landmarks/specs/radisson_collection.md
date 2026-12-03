# Radisson Collection Hotel, Grzybowska 24

## Identity

A long silver-green hotel facing Grzybowska. A shallow green roof strip runs into a raised D-shaped charcoal drum at the east, above a pale rear crosswing. From the street the cool glass alternates with copper panels, a deep entrance canopy and the warm-white Radysław Collection letters. The operator reopened the original Radisson Blu under its Collection brand after renovation. [Radisson Hotel Group](https://www.radissonhotels.com/en-us/corporate/media/press-releases/rhg-expands-in-poland)

## Massing

3D check: refs/radisson_collection/3dtiles/radisson_collection_top.png 2026-12-01

The check line uses the requested date. The local source manifest dates the captures to 2026-12-03. Map survey `python3 -I tools/massing_parts.py -1825,-350,-1665,-241 --heights`. Use the west corner (−1763.0, −256.7) and the street axis (0.862, −0.507). Grzybowska is south of the building. The service deck at the inner corner is open above its flat roof. The west link meets PZU on the named hotel plot line.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named hotel at −1742, −291 | 20 corners, 76 × 48 m, 2,372 m², tag 37.3 m, LoD2 12–40 m | Long street slab, rear crosswing, roof drum and low deck share one ring | fixed: separate the height bands and leave the space above the service roof open |
| Grzybowska range | LoD2 36 and 37 m bands, 372 and 366 m² | About ten levels × 3.7 m including the tall base and upper glass band. Slim pale rim and cool grey-green street wall | match: street shell to 35.8 m |
| Green strip | Higher part of the 36–37 m band | Two shallow green planes along the west half of the roof, ending at the drum | match: 37.4 m ridge above the 35.8 m shell |
| Rear crosswing | LoD2 33 m band, 497 m² | About nine rows × 3.7 m on the pale flat-roofed crosswing. Broad roof ledge around the drum and a shorter end bay | match: broad 33 m rear volume |
| Rear shoulders | Edge of the 33 m band and lower bands on both sides | Narrow stepped returns flank the crosswing in h120 and h180. Roughly seven rows × 3.7 m, with pale flat roofs | fixed: add the lower stair shoulders at about 26 m |
| East roof drum | LoD2 40 m band, 367 m² | Dark plant volume about two office-height bands above the crosswing. Flat west wall, curved east end, low green equipment shelter inside the pale rim | fixed: dark faceted D shape to 40.2 m with the central green deck and surrounding equipment banks |
| West link | Western strip of the named hotel ring next to PZU | Narrow silver wing about nine levels × 3.7 m with a low flat roof step and a splayed western wall | match: 32 m hotel link ends at PZU plot line |
| Service deck | LoD2 12 m band, 430 m² near −1749, −297 | Three levels × 3.7 m below a dark roof behind the range, visible around the tree line | match: dark 11.8 m deck behind the street range |
| PZU part at −1781, −264 | 106 m tag, 19 × 19 m, LoD2 | Tall tower elements west of the hotel | not ours: adjacent PZU Tower plot |
| PZU part at −1790, −285 | 97 m tag, 37 × 25 m, LoD2 bands 89–97 m | Curved tower and crown framing the west edge | not ours: adjacent PZU Tower plot |
| PZU part at −1784, −266 | 92 m tag, 25 × 39 m, LoD2 | Tower shaft and its glazed shoulder beside the hotel link | not ours: adjacent PZU Tower plot |
| PZU podium at −1792, −289 | 17.5 m tag, 55 × 40 m, OSM only | Wider foot below the tower, beyond the line of the west link | not ours: podium stands west of the hotel plot |
| Housing at −1690, −350 | 51 m tag, 87 × 15 m, LoD2 48/51 m | Tall flat-roofed slab facing the drum across the east lane and obscuring it in h240 | not ours: separate apartment slab |
| Housing at −1819, −349 | 51 m tag, 87 × 16 m, LoD2 48/52 m | Another long flat-roofed estate slab beyond PZU | not ours: separate apartment slab |
| Low building at −1752, −340 | 6 m tag, 38 × 20 m, LoD2 about 9 m | Separate silvery pitched roof behind the trees on the north side | not ours: rear neighbour across service court |
| Service object at −1777, −308 | 2.6 m tag, 2 × 2 m, OSM only | Tiny detached part beyond hotel outline, obscured in oblique views | not ours: separate map object |

## Facade

On Grzybowska use the three observed room groups west to east. The `kit_rhythm` lists are `[1, 1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` and `[1, 1, 1, 1]`. These 22 bays repeat in seven guest rows of paired panes. Keep the upper ribbon and the narrower band above the lobby distinct. A slim mullion divides the vision area in each room. A muted copper fin closes the edge of the bay. A broad silver panel hangs west of the entrance, while the entrance and restaurant glass are divided by the low charcoal letters panel. Use `kit_curtain`, `kit_ribbon`, `kit_shopfront` and `kit_shade`.

The small street-visible east return has rhythm `[-0.5, 1, 1, 1, -0.5]` across the punched openings and blind end piers. The west link has one broad ribbon bay between two narrow border strips `[-0.4, 2, -0.4]`. The north/service face can use regular panes in the nine crosswing rows and fewer at the lower shoulders. Use orbit h000 and face346 for the room grid. Mapillary `map_1004726253396608.jpg` shows the vestibule under the canopy, and `map_852663760755622.jpg` shows the room bands from Grzybowska during the 2025 street works.

## Roof

The top reference shows a light-grey perimeter around the green shallow ridge. The east volume has a pale D-shaped edge, a central green equipment cover and four grey equipment banks along the curved and straight sides. The outer crosswing roof is lighter and visibly lower. Use dark membrane behind the street range and a small pale coping on the service deck.

## Colour and material

Use pale silver limestone wall `#c6c8c3`, muted copper room accent `#b18670` and medium charcoal-silver aluminium window frames `#69777b`. The street slab has a subdued green-grey `#819c98` glass colour and the solid plinth is charcoal `#383c40`. Roof is pale grey `#c4c7c6`, with green `#65a182` on the ridge and dark charcoal `#5d6266` on the plant drum. Use shared `M_STONE`, `M_PANE`, `M_GLASS_ROOF`, `M_PAVILION` and `M_LAMP`.

## Ground

The vestibule sits behind a thin canopy facing Grzybowska. Place the letters on its adjoining charcoal wall. Use warm lobby glass around the entrance and in the adjoining base. The existing pavement carries the approach. Collision follows the named solid footprint and leaves the canopy overhang clear.

## Night and hours

Night check: no night photo (search found a Blu-era night exterior and a Collection dusk exterior, but the hosts denied the image downloads; street frames show daylight), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | Charcoal panel next to the Grzybowska vestibule | Warm white | all night | Shared glyphs in M_LAMP |
| lobby | Vestibule and adjoining glazed base | Amber-white | all night | kit_lobby |
| edges | Outside edge of Grzybowska entrance canopy | Warm white | all night | kit_edge_line |

By day and in rain: The west end catches the low sun and the street glass reflects the sky. Wet Grzybowska pavement reflects the canopy line and lobby in warm patches, with scattered guest-room lights above.

## Detail level and budget

L2, fixed budget **2,800 triangles**, inherited from the existing site ceiling. The counted plan is 2,526 triangles with an allowance for the shell, roof plant and shared lighting geometry. Review the top and the four useful orbits in Phase 1. Use the driving sheet at all four hours in Phase 2.

```sh
python3 -I tools/facade_budget.py curtain:3:82 ribbon:20:9 casement_dressed:30 casement:20 panes:126 shopfront:10 canopy:2 shade:34 --base=660 --budget=2800
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street_range | Prism with kit_rhythm, kit_curtain and kit_ribbon | 35.8 m to the street roof | Long Grzybowska front | silver stone, green-grey glass and copper | Long, paired hotel-room grid |
| west_link | Splayed prism with kit_ribbon | 32 m | Hotel side of PZU seam | muted silver M_STONE and aluminium | Separate west roof step |
| service_deck | Flat stepped podium | 11.8 m | Behind west half of street range | charcoal membrane | Open rear setback above deck |
| crosswing | Main prism and two lower shoulders, kit_casements and kit_panes | 33 m and about 26 m | North and east ends | silver limestone and grey glass | Punched rear volume under drum |
| roof | Shallow ridge and D-shaped prism with plant boxes | 37.4 m ridge, 40.2 m drum, about 41 m at plant | Over main range and east crosswing | green roofing and charcoal M_STONE | Hotel silhouette |
| base | kit_shopfront, kit_canopy and kit_lobby | About 5 m high | Grzybowska pavement edge | stone, metal and M_PAVILION | Recessed hotel entrance |
| night | Shared glyphs, kit_edge_line and kit_lobby | Two lines of letters and one warm edge | Entrance panel, canopy and vestibule | M_LAMP and M_PAVILION | Warm public base after dark |
