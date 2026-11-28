- Around Dworzec Gdański and on Stawki five places now look like themselves: Babka Tower's foot is four different buildings, Słomińskiego 5 and 7 stand as white and grey blocks of flats with balconies, Gdański Business Center has its dark frame and green glass, and Apartamenty Murano has its red brick fronts.

## Backlog
- fixed: Słomińskiego 5 and 7 were plain extrusions (sites `slominskiego5`, `slominskiego7`, 4723 and 5729 triangles, budgets 6000)
- fixed: Babka Tower's block was one grey skin (v3: office, cream flats, white flats, 7619 triangles, budget 8000); Gdański Business Center's blocks were pale blue ribbons (v2: graphite frame, a pane per bay, 2547 triangles, budget 3600); Pokorna 2 was one tower under a loggia skin (v2: the whole Apartamenty Murano estate, 4461 triangles, budget 5000)
- fixed: one builder for blocks of flats (`_mf_site` in landmarks/muranow.gd): a building is a `look` dictionary (colours, bay rhythm, rail kind, which fronts get parts), not a new function; `kit_shop_band` joins the facade kit
- found: phone check owed: the lean parts' 2.5 cm layers at the far zoom (shimmer), the five sites by day and night; bench before/after owed on the Mac (triangles up about 21,000 over five sites, no draw call, material or shader change)
- found: the map gives Apartamenty Murano's west block one 47 m height for a tower and a lower wing; a part split would need a map edit

## Roadmap
- added: "Landmarks: Słomińskiego 5 and 7, Apartamenty Murano, Gdański Business Center v2, Babka Tower v3 (facade recipe)"
