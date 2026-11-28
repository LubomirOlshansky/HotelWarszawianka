- Around Dworzec Gdański and on Stawki five places now look like themselves: Babka Tower's foot is four different buildings, Słomińskiego 5 and 7 stand as white and grey blocks of flats with balconies, Gdański Business Center is a glass tower of two volumes, a sandstone house with its pylons and four glass blocks, and Apartamenty Murano has its red brick fronts under white towers.

## Backlog
- fixed: Słomińskiego 5 and 7 were plain extrusions (sites `slominskiego5`, `slominskiego7`, 4723 and 5729 triangles, budgets 6000)
- fixed: Babka Tower's block was one grey skin (v3: office, cream flats, white flats, 7619 triangles, budget 8000); Gdański Business Center's blocks were pale blue ribbons and its tower one outline under an invented slanted crown (v3, every volume from the 3D view: the tower's two volumes, the stone house that wore the glass dress, four bars of one height with a set-back top stage; 2913 triangles, budget 3600); Pokorna 2 was one tower under a loggia skin (v2: the whole Apartamenty Murano estate, blocks with towers on their ends from the LoD2 roof levels, 4758 triangles, budget 5000)
- fixed: one builder for blocks of flats (`_mf_site` in landmarks/muranow.gd): a building is a `look` dictionary (colours, bay rhythm, rail kind, which fronts get parts), not a new function; `kit_shop_band` joins the facade kit
- found: phone check owed: the lean parts' 2.5 cm layers at the far zoom (shimmer), the five sites by day and night; bench before/after owed on the Mac (triangles up about 21,000 over five sites, no draw call, material or shader change)
- fixed: shape against the 3D view is now a gate, not a look (F, 2026-11-28): `tools/check_spec.py` rule S5 wants a `3D check` line and a volumes table (map part, what the 3D view shows, verdict) in every new or changed spec, older specs sit on `tools/spec_massing_legacy.txt` (only shrinks; CI fails a changed spec still on it), `tools/massing_parts.py` prints the map side and, with `--heights`, the LoD2 roof levels inside each part; `kit_pier_windows` joins the kit
- found: a mapped outline is often several volumes (Murano's west block: a 26 m block and a 47 m tower under one 47 m height; one part with a 56 m tower mapped at 24 m); `_mf_site` now takes `cuts` and `rest` from the look, no map edit needed
- found: the 272 older specs have no volumes table; each refit owes one

## Roadmap
- added: "Landmarks: Słomińskiego 5 and 7, Apartamenty Murano, Gdański Business Center v3, Babka Tower v3 (facade recipe)"
