- Plac Bankowy rebuilt to look like the real square: the arcaded palace front with the colonnade wings and the green copper roofs, the car park full of parked cars with its bay lines and hatched borders, the long block on the east side with its supermarket (a parody "Kerfik Express") and the benches in front, and the Błękitny Wieżowiec's ground level with its arcades, entrance hall and metro entrances.

## Map data
- `tools/bankowy_ground.py` is a new stamped, idempotent post-pass (listed in `check_post_passes`), run BEFORE `lane_links` in `bake_osm.py` and in the check, because `lane_links` reads its 11 turn arrows as the approaches' turn:lanes. Result on the lane graph: three Plac Bankowy edges (1703, 2031, 3046) get turn codes `tl`, and edge 2031's custom link `lk` is recomputed (it had pointed at Marszałkowska edge 262). No other graph edge changes. Proof: main's centrum.json run through the whole post-pass list in its order equals the committed centrum.json byte for byte (all keys equal).
- New check in `check_map_data.py` ("bankowy routes"): from the square's north entry, Elektoralna's far end and Marszałkowska south are reachable on the directed graph, Elektoralna reaches Marszałkowska south, no Plac Bankowy edge dead-ends and every link of one leads to an edge that starts at its end.
- Parked cars +35 (43 authored bays), markings +117, symbols +11.

## Decisions
- none: a post-pass in the existing pipeline pattern (docs/architecture/pipelines.md row added), no new owner or rule.

## Triangle counts (phone bench still owed: A56 and iPhone 11 with Plac Bankowy in view)
- measured by check_mesh_quality: ratusz 5836 (cap 7000), gielda 3949 (5500), blekitny 2702 (4200), bankowy_east 3255 (4500); wojewodzki cap 5000 (passes in CI); `bankowy_east_strip` and `blekitny_plaza` places are capped at 6400 each.

## Backlog
- found: the old "Dom Bankowy Landaua" site was the unnamed east block itself (its outline held that slab), so it is now the Plac Bankowy 4 site and the Landau row is gone; the Słowacki monument and the Mniszchów palace were not touched, check them against 3D Tiles
- found: the window close-ups of the west palace still need F's accept

## Roadmap
- ticked: "Plac Bankowy remodel (Corazzi palace, east block, tower base)"
