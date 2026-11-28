# Praga by Okrzei and Targowa: Rainbow Center, Kamienica pod Sowami, Manufaktura Praska, Na Okrzei

Four sites in `game/scripts/landmarks/praga.gd`: `rainbow_center`, `pod_sowami`,
`manufaktura_praska`, `na_okrzei` (`_find_<key>`, `_build_<key>`). Modelling queue v2 row 28
(F, 2026-11-27: buildings with no model first), Gemini lane. Today all four are the map's plain
prisms.

Sources: Google Photorealistic 3D Tiles via Cesium ion, 2026-11-28 (`refs/<slug>/3dtiles/` for
slugs rainbow_center, kamienica_pod_sowami, manufaktura_praska, na_okrzei: eight orbits at pitch
-30 and the top); Google Street View, 2026-11-28 (`refs/<slug>/streetview/`); Mapillary
(`refs/<slug>/street/`). Reference only, gitignored, never copied. OpenStreetMap landmarks found
by name: "Rainbow Center" (24.1 m, 20 nodes, about 48 x 50 m), "Kamienica pod Sowami" (24.1 m,
23 nodes, 42 x 40 m), "Manufaktura Praska" (27.4 m, 30 nodes, 58 x 44 m), "Na Okrzei" (27.4 m,
12 nodes, 58 x 60 m). The Google mesh is older than Na Okrzei (it shows the plot still a car park
with trees), so Street View is the authority for that one.

## Identity

1. **Rainbow Center** (Targowa / Okrzei corner): a seven-storey office block whose two street
   faces are wrapped in horizontal colour bands, one storey each from the top down: red #d23c32,
   orange #e8862e, yellow #f0c93a, green #3f9a4e, blue #2d4f9e (blue two storeys), with
   continuous ribbon windows #3a4a58 in every band; a glazed ground floor #8fa0a8 with a grey
   stone base; a set-back white top storey #eeeeea; flat grey roof with plant boxes; the side and
   rear faces plain cream #e6cf92 with punched windows.
2. **Kamienica pod Sowami** (the corner tenement by the Rainbow Center): a five-storey white
   Art Nouveau tenement #ecebe6 with rich window surrounds, iron balconies, a rounded corner bay
   with balconies rising to a small dome, a strong cornice and a grey mansard #6e7378 with
   dormers; café awnings at the ground floor.
3. **Manufaktura Praska**: a new seven-storey residential block with a dark grey #3b3f44
   structural frame grid and deep balconies, the recesses in warm terracotta render #c98a64,
   glass balustrades, a shop-front ground floor in dark grey; plus (if the outline holds it, see
   the 3D top) a restored three-storey white neoclassical wing #eeece6 with a dark grey mansard
   with dormers and pedimented windows.
4. **Na Okrzei**: a new six to seven storey apartment block in red brick #9b4a35 over a grey stone
   two-storey base #7d7b77, with rows of projecting balconies with glass rails, a dark set-back
   top storey #3b3f44 and a flat roof.

## Massing

Each from its own outline; ground = `_ground_under`; simplify only short wiggles; work out the
street fronts from the outlines and the 3D top views.
- rainbow_center: 0-4.5 m glazed ground floor, banded storeys to 24.0 m (3.0 m each), white top
  storey set back 2 m to 27.0 m.
- pod_sowami: ground floor 0-4.5 m, four upper storeys to 19.5 m, cornice, mansard 4.0 m; corner
  bay a half-cylinder about 5 m across, dome to about 27 m.
- manufaktura_praska: seven storeys to 24.0 m (3.2 m each) with the balcony grid; the neoclassical
  wing (if present) 0-12.5 m plus a 4.0 m mansard.
- na_okrzei: stone base 0-7.0 m, brick storeys to 20.0 m, dark set-back top storey to 23.0 m.


3D check: refs/rainbow_center/3dtiles/rainbow_center_top.png 2026-11-28 (also kamienica_pod_sowami_top.png, manufaktura_praska_top.png, na_okrzei_top.png, the orbits and the face views; the Na Okrzei mesh predates the building, so Street View counts its storeys).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Rainbow Center at 744, -1909 | h 24.1 m (LoD2), 20 corners, 47 x 27 m; LoD2 roof levels 31 m and 34 m above the part's lowest ground | glazed ground floor, six colour-banded storeys and a set-back white top storey with a rear plant spine, wrapping three street faces (top, face180, h090) | differs: the storey count and plan match; the model's roof is 27.0 m (plant 28.5 m) against LoD2's 31 m, which also counts the drop of the ground to the lowest corner; to be re-measured in this building's refit |
| part at 721, -1910 | h 4.3 m (LoD2), 16 x 10 m | a low separate building west of the block (top) | not ours: a neighbour, outside the outline, left as the map's box |
| Kamienica pod Sowami at 777, -1876 | h 24.1 m (LoD2), 23 corners; LoD2 roof levels 20 m and 22 m | U-plan tenement, cornice at about 20 m, grey mansard, rounded corner bay with a dome (top, h045) | match: cornice 19.5 m, mansard to 23.5 m, dome 26.8 m |
| Manufaktura Praska at 648, -1783 | h 27.4 m (OSM tag only), 30 corners, 51 x 28 m | U-plan block: five storeys of frame grid and a two-storey steep mansard with dormers (top, h180, h090) | match: 0-16.8 m grid storeys, mansard to 24.0 m; the OSM tag counts the roof ridge |
| part at 645, -1771 / 652, -1776 | h 4.3 m (OSM tag only), 2 x 2 m each | small entrance or kiosk boxes in the yard | not ours: outside the outline |
| part at 615, -1769 | h 4.0 m (LoD2), 13 x 7 m | a low shed south-west of the block | not ours: outside the outline |
| white neoclassical wing (spec mp_wing) | its own OSM building about 50 m south-west | a separate restored building down Okrzei (h180) | not ours: outside this outline, not built here |
| Na Okrzei at 658, -1863 | h 27.4 m (OSM tag only), 12 corners, 51 x 35 m | 3D mesh older than the building (a car park); Street View: two-storey stone base, four brick storeys, a set-back dark top storey | differs: built to Street View's storey count (0-23.4 m), not the OSM tag; the 3D mesh shows no building yet |
| Kamienica Juliana Różyckiego at 676, -1888 | h 10.9 m (LoD2), 27 x 31 m | the neighbouring tenement on the corner (top) | not ours: outside the outline, left as the map's box |
| part at 680, -1869 | h 7.6 m (LoD2), 8 x 6 m | a low yard annex next to it | not ours: outside the outline |

## Facade

Kit parts only: kit_window_grid / kit_panes for windows, kit_ledge for the colour-band edges and
string courses, kit_cornice_ring, kit_balcony (iron on pod_sowami, glass on the new blocks),
kit_dormer, kit_pilaster, kit_door. The ribbon windows of the Rainbow Center: long kit_panes
rows in each band. No signs, logos or shop names.

## Roof

Rainbow Center, Manufaktura's new block, Na Okrzei: flat grey #8a8d90 with parapets and a few
plant boxes. Pod Sowami: grey mansard #6e7378 with dormers and the small dome on the corner.
Manufaktura's neoclassical wing: dark grey mansard with dormers.

## Colour and material

As listed under Identity. All M_STONE (glass by the kit). No new material, light or node: one
site mesh each. No signs, shop names, logos or flags.

## Ground and night

Collision follows each outline. At night the Rainbow Center's glazed ground floor and the shop
fronts glow softly (M_PAVILION where the kit allows); the rest stays dark.

## Detail level and budget

L3 for rainbow_center (a Praga landmark people know by its colours) and pod_sowami; L2-L3 for the
new blocks. Budgets in both game/tools/check_mesh_quality.gd BUDGET and
game/tools/check_sites.gd BUDGET: `"rainbow_center": 2500`, `"pod_sowami": 3500`,
`"manufaktura_praska": 5000`, `"na_okrzei": 3500`.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| rc_bands | seven storeys in five colour bands with ribbon windows | 4.5-24.0 m | Rainbow street faces | M_STONE band colours | 1 |
| rc_top | set-back white top storey, flat roof, plant boxes | 24.0-27.0 m | Rainbow roof | M_STONE #eeeeea | 1 |
| ps_front | white Art Nouveau tenement, balconies, cornice | 0-19.5 m | Sowami street faces | M_STONE #ecebe6 | 2 |
| ps_corner | rounded corner bay with dome | to about 27 m | Sowami corner | M_STONE / #6e7378 | 2 |
| ps_mansard | grey mansard with dormers | 4.0 m | Sowami roof | M_STONE #6e7378 | 2 |
| mp_grid | seven storeys, dark frame grid, deep balconies | 0-24.0 m | Manufaktura new block | M_STONE #3b3f44 / #c98a64 | 3 |
| mp_wing | white neoclassical wing with mansard | 0-16.5 m | Manufaktura (if in outline) | M_STONE #eeece6 | 3 |
| no_block | brick block on a stone base, balconies, dark top storey | 0-23.0 m | Na Okrzei | M_STONE #9b4a35 / #7d7b77 | 4 |
| collision | outlines | full height | each outline | (collider) | 1 |

As built, 2026-11-28:
- **rainbow_center**: Per 3D Tiles (`rainbow_center_top.png`, `h180`, `h045`) and Street View, the horizontal rainbow bands wrap all three street faces (NE Jagiellońska, curved SE Okrzei, NW Kłopotowskiego) plus an 8.5 m corner return on the SW rear; the set-back white top storey carries the raised white rear mechanical penthouse spine alongside rooftop HVAC boxes.
- **pod_sowami**: Corner bay rounded to a 10-sided drum with corbel bowl and broad stepped grey dome to 26.8 m (no thin spire for the helicopter check); grey mansard fitted strictly inside all three wings of the U-plan with dormers along both Okrzei and Jagiellońska street slopes; plain dark grey café awnings with no logos or text.
- **manufaktura_praska**: The OSM outline holds only the U-shaped seven-storey residential block (`c=(647.9, -1783.5)`); the restored white neoclassical wing is a separate building ~50 m SW down Okrzei (`c=(599.6, -1750.0)`) and is not inside this outline, so `mp_wing` is not built here. Per 3D Tiles (`manufaktura_praska_top.png`, `h180`, `h090`) and Street View, storeys 0-4 (0-16.8 m) carry the dark charcoal structural frame grid and terracotta balcony recesses with glass balustrades, while storeys 5-6 (16.8-24.0 m) form a two-storey steep dark charcoal zinc mansard fitted inside the U-plan with two rows of projecting dormers and green-planted ridge terrace patches. Replaces overlapping photo front `b6131` via `replaces_photo_front`.
- **na_okrzei**: Built from Street View and the OSM outline (3D Tiles predates the building): two-storey grey stone base (0-7.0 m), four red-brick storeys (7.0-20.0 m) with projecting dark-slab glass-railed balconies, and a dark grey set-back top storey (20.0-23.4 m, inset 1.5 m) with a perimeter glass terrace rail and rooftop plant boxes.
