- Plac Konstytucji comes alive: young trees, white market tents, café tables, people and parked cars on its red-patterned pavements.
- The MDM blocks get their real roofs, standing arcades and ochre yards, and four houses behind them get their real shapes, from Willa Struvego to the half-red roof of Mokotowska 25.

## Backlog
- fixed: a ground pass run twice could take out a scanned tree standing on the same spot as its own, which shifted every later tree edit (mdm_square_ground.py takes only its own; deska_ground.py keeps its rows in place)
- fixed: the old photo front of Piękna 44 would have stood inside its new model (photo_fronts.json, site_retired.json)
- fixed: the rule that moves pavement trees to the kerb leaves rows set by hand on a wide square where they are (bake_lots.py SQUARE_TREE_KEYS, check_tree_paths.py)
- found: Koszykowa 30, 33 and 47, Aleja Wyzwolenia 14A and 16 near Plac Konstytucji are still plain houses
- found: Willa Struvego has no street photo, so its windows are a guess (docs/landmarks/willa_struvego.md)
- found: the corner of plac Zbawiciela (`mokotowska_19`) has a plain flat roof; the 3D view shows a blue-grey sheet mansard round a sunk deck with air handlers
