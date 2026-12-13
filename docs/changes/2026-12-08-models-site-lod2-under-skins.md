- The model site at models.aroundwarsaw.app shows the whole building under recoloured landmarks and photo fronts (the Adwentyści church, the Archcathedral, 303 photo-front houses), not only their added details floating in the air.

## Backlog
- fixed: skins and photo fronts showed only their trims on the model site; export_sites.gd --dump now adds the LoD2 buildings each site shows in the city (skins recoloured by map_builder's `_skin_run`, made static so the tool calls the city's code instead of a copy; buildings kept in a site's zone; measured roofs over blocks that keep them). 41 sites that drew nothing (pure skins) now have a model; the GLB total is 126.3 MB (ceiling 140)
- found: 56 photo fronts have no LoD2 building in their zone (the city draws their OpenStreetMap outline); they keep the plain mass the site drew before

## Decisions
- none: a viewer-only export; `_skin_run` became static with no change to what it does (ADR none needed: no new owner or pattern, the city's recolouring stays the one owner)
