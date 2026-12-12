- The WKD entrance by Varso looks like the real one now: a thin curved canopy on slim columns over two stair wells going down under the street. The dark floating block is gone, and so are the holes and white slopes in the pavement and car park around it.

## Backlog
- fixed (build 20 map row M1, F 2026-12-10, B20-33 "Varso car park hole"):
  - The canopy (OSM roof part 11381) was drawn by the generic builder as a thick dark block. Site `mw_varso` (landmarks/centre.gd) now draws it as a 0.4 m slab on six columns.
  - The two flights (steps 114, 157) were drawn flat on the pavement. They are now SUNKEN wells `mw_varso_e`/`mw_varso_w` with parapets, treads and a mouth where the walkers go in.
- fixed: GUGiK's 10 m grid held 6-8 m pits under the pavement and car park (-1566 670, -1576/-1586/-1596 680). The four nodes are held at the level around them (GRID_HOLD).
- fixed: two street-block models stood here (fronts.gd LM_BLOCKS now drops them). blk_1429046485 was the old dark canopy block. blk_237168197 was the buried WKD station (OSM 3380, `train_station`, 2.5 m, 90 m long): it sat down in the pit, and once the pit was held it stood up as a shed over the strip beside the car park. Its OSM outline is in the site's zone too.
- found: other OSM roof parts with a min_height (`mh` > 2.5 m, thin) may have the same thick-block look elsewhere in the centre. Not swept here.
- spec: docs/landmarks/specs/mw-varso.md (own spec with the S5 volumes, S6 night and S7 sides tables; metro-wells.md is untouched and stays on the legacy lists).
- sector weight: s_-4_1 4,182,603 -> 4,320,695 bytes (+3.3 %), 70 -> 69 nodes, 49 -> 48 pieces (record vs this bake; the canopy, wells and the held grid cells).
- phone check: 21zzvarso1.

## Roadmap
- v1.0 checklist: "Beta feedback build 20 fixes" (map row M1 of /mnt/project-files/build20-feedback/PLAN.md v3)

## Decisions
- none: applies the existing SUNKEN wells pattern (metro wells, site per station) and GRID_HOLD to one more entrance.
