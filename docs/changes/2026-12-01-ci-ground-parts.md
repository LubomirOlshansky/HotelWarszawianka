## Backlog
- fixed: after #1257 the CI job `drape and ground` was the long one (33 min on a slow runner); it runs in two parts now
- found: the prebuilt city's freshness stamp (CITY_INPUTS in bake_city.gd and tools/check_map_data.py) leaves out 26 scripts the bake loads (props, small_buildings, osm_roofs, roof_dress, tenement_trim, ...), so a change to one of them can be checked against a stale prebuilt city on CI and the Mac
