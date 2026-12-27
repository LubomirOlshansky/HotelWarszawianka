- The Wizytki convent's walled kitchen garden on Karowa is no longer a public lawn with paths: the footways through it are gone and no pedestrians stroll in it, and the small house in it has its cream walls and dark slate roof.

## Backlog
- fixed: OSM footways drawn through a private walled yard (the convent garden) made the city life walk pedestrians there; `remove_paths` in road_objects.json point_fixes (tools/object_fixes.py) now drops a footway by its first point, guarded by `object_fixes.py --check` (stale point fixes fail it)
- found: `building_colours` joins `remove_paths` in point_fixes for a building whose OSM colour is missing or wrong

## Roadmap
- ticked: none (Karowa pilot, job 3: convent garden, map-data follow-up)
