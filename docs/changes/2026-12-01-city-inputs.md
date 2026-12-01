## Backlog
- fixed: the prebuilt city's freshness stamp missed 26 scripts the bake reaches (props, small_buildings, osm_roofs, roof_dress, tenement_trim, rail_yard, map_edge, ...) and 5 data files they read, so a change to one of them left a stale prebuilt city "fresh" on the Mac and in local runs; the new `cityinputs` check fails when the bake reaches a file the lists miss
