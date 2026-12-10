# Główny Inspektorat Sanitarny

## 1. Identity

The office at Targowa 65 fits between older tenements. Its grey and orange walls, recessed charcoal ground level, and light flat U-shaped roof distinguish the seven-storey office from the pitched roofs around it. The official [building description](https://www.gov.pl/attachment/93f2ae69-cc46-4c78-8215-4e9797575a40#page=3) places the public entrance on Targowa and describes its orange upper cladding and stone base. The [accessibility report](https://www.gov.pl/attachment/bdfa1c69-435d-4d3d-88ae-f66f740db2ec#page=2) confirms a high ground floor and six office floors.

## 2. Massing

3D check: refs/gis/3dtiles/gis_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 743,-2160,825,-2070 --heights`. The long axis runs southwest to northeast. Use the named ring and retain the open court on its northwest side. The outline's vertex mean and bounds centre both lie in that court, so the site also claims those two replacement points.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| GIS at 784, −2116 | 24.1 m tag, 16 corners, 59 × 21 m, 810 m² | Tall base and six office rows. Flat gravel roof across a U-shaped slab with two full-height ends | match: model the mapped U with a 24.1 m roof deck and a 0.42 m parapet |
| Inner court | Open notch, about 31 × 13 m | Deep northwest recess between both ends. The dark middle reads as a shaded open court in the orbits | match: preserve the open space |
| Mechanical groups | No separate mapped parts | Two long pale housings near the ends of the spine, squat vent clusters and single stacks on the returns | fixed: use the visible roof groups up to 25.7 m |
| Part at 778, −2139 | 14.2 m, 572 m² | About four levels of older masonry with pitched slate-grey roof around part of a yard | not ours: northwest tenement |
| Part at 808, −2106 | 17.5 m, 427 m² | About five storeys and attic, dark pitched roof and chimneys at Targowa | not ours: frontage adjoining the GIS |
| Part at 794, −2094 | 20.8 m, 515 m² | About five levels beneath dark pitched roofs, with return wings enclosing a court | not ours: rear part of the tenement cluster |
| Part at 780, −2082 | 17.5 m, 334 m² | About five levels in the long old brick wing on the back lane | not ours: separate tenement wing |
| Part at 817, −2079 | 14.2 m, 1,440 m² | Broad, lighter roof and about four levels across the far side of the block | not ours: separate southern range |

## 3. Facade

On the southwest service end (face056), seven narrow office slots follow the stair, `[-1.4, 1, 1, 1, 1, 1, 1, 1]`. Six office rows sit above the dark base and three terracotta spandrels. The kit uses narrow stair panes for the small circular openings. The Targowa end is partly hidden behind the old street wall in face236 and in the street sequence. The exposed central run gets four slots, with two and one on the shorter cladding panels. The entrance is centred in the four-slot run. The two blind return ends carry the three coloured spandrels from face146. Simple court panes follow the longer wing and both walls of the open U.

## 4. Roof

The top view shows one light warm-grey deck with a low pale parapet. Group the plant into two rectangular long housings, paired vent clusters on the long spine and several smaller stacks on the two returns. Keep the roof neutral relative to the orange facade.

## 5. Colour and material

Wall warm grey-brown `#9c9185`, accent terracotta orange `#a45036`, window frames dark graphite `#363638`. Use charcoal granite `#575651` at the base and warm-grey gravel `#aaa49a` on the roof. Use M_STONE with M_PANE and M_PAVILION in the facade phase.

## 6. Ground

Set the entrance at Targowa with a glazed recess, short threshold and authority lettering `INSPEKCJA SANITARNA`, with the sidewalk clear. Keep the asphalt service court open.

## 7. Night and hours

Night check: no night photo (address and lighting searches found daytime office references), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main Targowa entrance | warm cream | dusk to 01:00 | kit_lobby |

By day and in rain: Low western sun warms the exposed service end, and the Targowa lobby reflects on the wet pavement. Office rows fade late.

## 8. Detail level and budget

L2 triangle budget 1525, from 1370 planned triangles with rounding for roof and entrance detail. Phase 1 renders the U, base and roof groups. Phase 2 adds the driving-zoom facade sheet.

```sh
python3 -I tools/facade_budget.py casement:96 panes:144 stair_strip:1:6 shade:14 canopy:1 --base=450 --budget=1525
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | U prism and plinth | 59 × 21 m, 24.52 m parapet | Targowa and yard returns | M_STONE grey and charcoal | U-shaped silhouette |
| mechanical | rectangular housings and vents | up to 25.7 m | roof spine and ends | M_STONE pale zinc | Rooftop plant groups |
| offices | kit_casements and kit_shade | six office rows | exposed ends and inner walls | M_PANE muted blue-grey | Terracotta and grey window field |
| entry | kit_canopy and kit_lobby | one doorway | Targowa | M_PAVILION warm cream | Public entrance |
