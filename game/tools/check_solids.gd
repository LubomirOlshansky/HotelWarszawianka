extends SceneTree
## The city objects plan, step 1 (docs/design/city-objects-plan.md; build plan item 0): every
## collider face of the city knows its class (scripts/solidity.gd, data/object_palette.json).
##   S1 in each of SECTORS, the faces per class are the same on the runtime path (map_builder.gd
##      build_sector) and the prebuilt path (map/sectors/s_<i>_<j>.scn). The baseline total with fence answers off is
##      TOTAL_TYPED in the default look (panels since the walls look's switch-on, 2026-12-05) or
##      `--barriers=typed`, TOTAL with `--barriers=classic` (the prebuilt city baked in that look);
##   S2 every StaticBody3D in those sectors is a class's body: named Solid_<class> (or, TD-26, the
##      soft lines' SoftHard_<class>), with meta "solid" = a class solidity.gd knows, and nothing but
##      its own class's shapes;
##   S3 the map's own bodies (the edge walls, Edges; the roadworks' Barriers) carry `edge`, on
##      both paths (index.json built, index.res loaded);
##   S4 the dressing scripts' bodies (street_details.gd, park_details.gd with monuments.gd's,
##      tamka.gd, plac_pieciu_rogow.gd, skwer_zlota.gd, ratusz_hub.gd) carry a known class.
##   C09 the runtime kiosks, stopped EVs, car meet, first-scene props, Mermaid and event cordon
##      build bodies with their expected classes.
##   S7 the Christmas set (map_builder.gd XMAS_SET) goes whole and comes back whole on both paths: with it
##      away its bodies are off and its meshes hidden, nothing solid, drawn, on the roof grid or tappable is left
##      where the tree, the light basilisk, the skate hire and the market's tree stand.
## TOTAL_TYPED and TOTAL move only with the baseline map (a re-bake, a collider added or taken out on purpose):
## record the new number here with the reason (`--record` prints it, under the look's own name). Since
## 2026-12-05 verify runs TOTAL_TYPED (the default look); a change measures it with its own `--record`
## run, never from TOTAL's delta, and TOTAL with `--record --barriers=classic` on a classic bake.
## Prints `solids: OK (...)` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_solids.gd [-- --verbose --record --barriers=typed]

const MapBuilder := preload("res://scripts/map_builder.gd")
const CityBarriers := preload("res://scripts/city_barriers.gd")
const FenceAnswers := preload("res://scripts/fence_answers.gd")
const Solidity := preload("res://scripts/solidity.gd")
const EdgeRoadworks := preload("res://scripts/edge_roadworks.gd")
const StreetDetails := preload("res://scripts/street_details.gd")
const ParkDetails := preload("res://scripts/park_details.gd")
const Tamka := preload("res://scripts/tamka.gd")
const PlacPieciuRogow := preload("res://scripts/plac_pieciu_rogow.gd")
const SkwerZlota := preload("res://scripts/skwer_zlota.gd")
const RatuszHub := preload("res://scripts/ratusz_hub.gd")
const Fakes := preload("res://tools/fakes.gd")
const LaneGraph := preload("res://scripts/lane_graph.gd")
const Jobs := preload("res://scripts/jobs.gd")
const EvTow := preload("res://scripts/ev_tow.gd")
const LoudCars := preload("res://scripts/loud_cars.gd")
const FirstScene := preload("res://scripts/first_scene.gd")
const Eggs := preload("res://scripts/eggs.gd")
const EventDay := preload("res://scripts/event_day.gd")

## The sectors compared: Stadion Narodowy's grounds (3,-1 and 2,-1: fences, hedges, walls, the
## stands), Marszałkowska and the spawn (-2,0 and -2,1: buildings, LoD2, parked cars, shelters),
## Most Poniatowskiego's viaduct and the river (0,0 and 1,-1: piers, decks, guard rails, the shore).
const SECTORS: Array[Vector2i] = [Vector2i(3, -1), Vector2i(2, -1), Vector2i(-2, 0), Vector2i(-2, 1),
		Vector2i(0, 0), Vector2i(1, -1)]
## The faces of SECTORS together (2026-11-13, step 1: the colliders as main 2638826 had them, the
## same face set per sector before and after the split by class).
## 2026-11-14: +36 faces, the pocket hedge at Most Poniatowskiego (city_barriers.gd POCKET_HEDGES, PT-54).
## 2026-11-14, step 7: -6925 faces (53183 → 46258), the S fences and hedges have no collider now
## (soft_things.gd breaks them; their segments are the sector's `soft` list, check_soft_things);
## with them hard again (`--no-soft`: CityBarriers.soft_off, SoftThings.harden) the faces are main's.
## 2026-11-14, step 7 review: +320 faces (46258 → 46578), S lines kept hard again: inside or within
## 10 m of a landmark site's ring (city_barriers.gd LANDMARK_GUARD) and road_objects.json hard_lines.
## 2026-11-15, step 8a: unchanged: the parked cars' colliders are still filed (`Solid_parked`, main's
## faces); soft_things.gd turns that body off when the soft things are on (check_soft_things M2-M4).
## 2026-11-15, Narodowy grounds: +8 faces (46578 → 46586), the gates' four piers as hard boxes; the perimeter fence keeps its smash class (soft lines file no faces here).
## 2026-11-15, step 8b: -84 faces (46586 → 46502, measured after merging the Narodowy grounds
## and the phone's place data, #818),
## tools/parked_thin.py took 11 parked cars out of these sectors (8 faces a car, filed by face
## centre, so a car on a sector's border counts in part).
## 2026-11-15, Plac Defilad (#848): +260 faces (46502 → 46762), the TR site's wider plot, the
## market moved into sector (-2, 0) (a box per hut, the van, the tree) and the candelabras' pedestals.
## 2026-11-17, the obelisk's semicircle (#914, tools/defilad_obelisk.py): -8 faces (46762 → 46754), its
## garage door and the ramp's walls taken off; TOTAL_TYPED 46573 → 46565 the same way (each its own `--record`).
## 2026-11-19, Metro Centrum's glass pavilion (#933): -44 faces (46754 → 46710), the pavilion's ring replaces its
## box, and the two little boxes and the two plain fences beside it go; TOTAL_TYPED 46565 → 46533 the same way.
## 2026-11-19, Hotel Metropol (#942): -74 faces (46710 → 46636), the street block blk_28759009 (#495) on the
## hotel's outline is no longer built (a second model over METROPOLKA); the hotel's own site keeps its walls.
## TOTAL_TYPED 46533 → 46459 the same way (each its own `--record` on a fresh bake after merging #933).
## 2026-11-21, Teatr Ateneum as the whole L-block and Lipowa 1A (#988): -49 faces (46636 → 46587), the 47 m
## strip and the block's old masses under the theatre give way to its own ring; TOTAL_TYPED 46459 → 46406 the same way.
## 2026-11-21, Jarmark Warszawski 2026 (#980): +1127 faces (46636 → 47763), the finished market's chalets, stands,
## rides' bases and the tree platform on Plac Defilad and Plac Centralny (the car park's parked cars cleared under
## it); TOTAL_TYPED 46459 → 47586 the same way (each its own `--record` on a fresh bake of the branch).
## Merged (main 1d3a3ff with #988, then #980): both measured again with their own `--record` on a fresh bake
## of the merge: TOTAL 47714 (46636 - 49 + 1127), TOTAL_TYPED 47533 (46459 - 53 + 1127).
## 2026-11-22, Jarmark from the official map and Santa's Workshop (#1006): +3 faces in (-2, 0) (47714 → 47717),
## the market's kit landmarks (the CI's fresh bake has both paths equal; TOTAL_TYPED not measured again here).
## 2026-11-22 (#1008, Pasaż Wiecha at Christmas): +96 faces (47717 → 47813), the decorations' colliders
## (the photo frames, the gingerbread tunnel's rails, the neon fir, the wire bauble, the bauble benches)
## in sector -2,0, `--record` on a fresh bake of the branch after merging main, both paths equal;
## TOTAL_TYPED not measured again here.
## 2026-11-23 (Jarmark parked cars, F's Play 14 report): -53 faces in (-2, 0) (47813 → 47760), the parked
## cars on Plac Centralny cleared under the market's rides and chalets (jarmark.gd JM_PARK_FREE).
## 2026-11-26 (#1099, Rondo Dmowskiego): +194 faces (47760 → 47954), the twelve sunken stairwells' edge
## colliders (site `rondo_wells`), the lifts and the square's beds, less the old tubes and wall lines on
## the rings; measured on a fresh bake of the branch after merging main.
## 2026-11-26 (Ufficio Primo, #1096): -10 faces (47954 → 47944 after #1099), the street block blk_25911097's
## colliders out under the new site (its ring's own walls in their place), `--record` on a fresh bake
## of the branch after merging main; TOTAL_TYPED not measured again here.
## 2026-11-26 (double models, check_sites DRESSES_BLOCK): Marszałkowska 99's street block
## (blk_338542425) no longer drawn under its landmark in (-2, 1): -46 faces, 47944 → 47898, `--record` on
## a fresh bake of the branch after merging main.
## 2026-11-27 (house types, parked cars by zone #1111): -17 faces (47898 → 47881), the parked cars
## the Ściana Wschodnia and Śródmieście Północne zones thin out in (-2, 0) and (-2, 1)
## (HouseTypes.keeps_parked); measured on the runtime path before the merge (47760 → 47743).
## 2026-11-27 (#1107, the metro wells): +66 faces (47881 → 47947), the other stations' 37 sunken wells'
## edge and mouth colliders (sites `mw_*`), less the wall lines on their rings; `--record` on a fresh bake
## of the branch after merging main; TOTAL_TYPED not measured again here.
## 2026-11-30 (#1240, Ethos and Nautilus): +35 faces (47947 → 47982), all fence faces in (0, 0): the black
## bar fence of the palace garden 1-5 m east of Ethos (x -26..-22, z 488..552) is no longer dropped under
## the site now that the model replaces the old photo front b736; `--record` on a fresh bake of the branch
## after merging main; TOTAL_TYPED not measured again here.
## 2026-11-30 (TD-26): unchanged. The soft fences' and hedges' colliders are filed again, but in bodies of
## their own (`SoftHard_<class>`, on while the fences are hard, soft_things.gd turns them off): S1 compares
## them on both paths under "soft:<class>" and keeps them out of TOTAL (printed apart, `soft faces`).
## 2026-12-02 (Eastern Wall towers, Domy Towarowe, Empik): -134 faces (47982 → 47848): the doubled street blocks
## 235884187/89 and the photo fronts b8318 and b78 no longer stand under the whole models (`tower_white`, `dtc`);
## recorded on a fresh bake of the branch; TOTAL_TYPED not measured again here.
## 2026-12-03 (Finlandzka 10, sector 3,-1): +39 faces (47848 → 47887). Pracownia Sztuk replaces
## 63 LoD2 faces with 26 landmark faces and drops four pocket faces. The landmark guard keeps
## 80 nearby fence faces hard. Recorded with the same faces per class on both city paths.
## 2026-12-03 (Restaura Górskiego, sector -2,0): -7 faces (47887 → 47880). The recessed ground-floor
## outline replaces the old shell and street block, with two fewer LoD2, two fewer pocket and
## three fewer landmark faces. The measured classes agree on both city paths.
## 2026-12-03 (rows 52 and 41): Stratos replaces its LoD2 run and street block in (-2, 1),
## removing 187 LoD2, 24 landmark and 6 pocket faces. The landmark guard makes 12 soft fence
## faces hard. Row 41's ministry collider changes are in (-1, 1), outside these six sectors.
## Measured on both city paths: 47880 → 47675 solid faces and 6327 → 6315 soft faces.
## 2026-12-03 (rows 45, 43 and 47): the revised landmark walls fall outside these six sectors.
## Both city paths still measure 47675 solid faces and 6315 soft faces.
## 2026-12-03 (PT-78, Rondo Dmowskiego's stairwells): +74 faces (47675 → 47749), the unseen car wall
## across the twelve `rondo_w*` wells' open mouths (as the other stations' `mw_*` have), in the
## landmark class; measured on a fresh cloud bake of the branch, both city paths equal.
## 2026-12-03 (rows 55–58): the six replacement models and their building walls fall outside
## these sectors; the count stays at the value recorded after PT-78.
## 2026-12-03 (#1313, the round block on the square by Zgoda 13 researched as `none`): -118 faces
## (47749 → 47631), measured on a fresh cloud bake of the branch after merging main, both city paths
## equal. The block's walls were 116 `building` faces in (-2, 0) (376 → 260, measured with and without
## it on the runtime path); the other 2 came in with main's merges since the last record.
## 2026-12-03 (rows 62–64): -321 faces (47749 → 47428 on the fresh bake before #1313 merged; recorded as then-main plus this delta, 47631 → 47310 after it). In (-2, 1) the
## Nowogrodzka exchanges replace their LoD2 shells and the old Telegraph Office street block
## with landmark walls, and the landmark guard hardens nearby fence segments. The Saski Park
## cut and the other row 63 and 64 replacements are outside these six sectors.
## 2026-12-04 (rows 65-67: +0): the Wola hotels, the Royal Route models and the palace's LoD2
## cut, and the three Wola buildings are outside these six sectors. A fresh bake of the branch (before #1321)
## measured the same as its then-main (47749 on both city paths); recorded as 47310 = main after #1321.
## 2026-12-04 (rows 68-70: +0): the replacement building walls fall outside these six sectors.
## The fresh merged bake matched the then-main count on both city paths; recorded at main's 47310 after #1321.
## 2026-12-04 (rows 71-72: -213): the NSA walls replace LoD2 and street-block collision in (-2, 0).
## TVP and the row 72 sites lie outside the six sampled sectors. Both city paths agree on a fresh
## bake: 47631 → 47418 after #1313; rebased onto main's 47310 after #1321/#1327 as 47310 - 213 = 47097.
## 2026-12-04 (rows 73-76: +0): the Foksal palace, Okólnik library and Karowa buildings are outside
## these six sectors, along with the Solec and Royal Route models. A fresh merged bake measured
## the then-main count on both city paths; recorded at main's 47097 after #1329 (+0 here).
## 2026-12-03 (fence check, #1312): -8 faces (first measured 47749 → 47741; recorded as then-main plus this delta, 47310 → 47302 after rows 62–64, 47097 → 47089 after rows 71–72), wall class in (0, 0). The 3.4 m stray
## wall fragment at (181.6, 34.2) that the bake typed `removed` (class G) was still built under the
## classic look; build_barriers now skips removed lines in every look. The fences whose class moved
## (S↔H) and the six removed at the Konopnickiej car park are outside these sectors. Measured on a
## fresh cloud bake of the branch, both city paths equal.
## 2026-12-04 (rows 77-79: +0): the Długa and Ogrodowa models, WSA, Hoserów,
## Warsaw Corporate Centre and the campus models change collision outside these six sectors.
## Recorded as then-main plus this delta (47089 + 0 after #1312), both city paths equal.
## 2026-12-04 (rows 80, 82, 83: -409): ZNP replaces its joint run in (1, -1), -338 faces.
## BFG and DSP replace the old walls in (-2, 1), -71 faces, with the DSP cut keeping the southern
## neighbour's collision. The other models are outside these six sectors. Fresh scoped bakes
## matched on both city paths: then-main 47089 + (-409) = 46680.
## 2026-12-04 (TD-31 PR 4, lids over tunnel mouths): +116 faces, all in the `portal` class of
## (1, -1) (6 → 122): the headwall wings and the lid parapets at the Trasa Łazienkowska mouths,
## measured on a fresh cloud bake of the branch with and without them (47310 → 47426), on the
## bake merged with main at 47089 (47205, both city paths equal), and recorded as then-main plus
## this delta after rows 80, 82, 83 (46680 → 46796).
## 2026-12-04 (rows 84, 85, 86: +0): the Muranów, South Centre and UW walls are outside these sectors.
## The fresh scoped bakes matched on both city paths: then-main 46796 (after #1332) + 0 = 46796.
## 2026-12-04 (rows 87, 88, 91: +0): the replacement walls at Polna, Nowogrodzka,
## Aleje Jerozolimskie, Koszykowa and Oczki lie outside these six sectors. A fresh
## scoped bake measures then-main 46796 + 0 = 46796 solid faces.
## 2026-12-04 (rows 92, 94, 95: +0): the Powiśle, Politechnika, Komuna and Wilcza 64 collision
## changes fall outside these six sectors. The fresh scoped bake measured then-main
## 46796 + 0 = 46796, with identical counts by class on both city paths.
## 2026-12-03 (the low walls, tools/object_types.py v7, v6 before #1312): -416 faces (47749 → 47333): the tram railings,
## 1.2 m yard walls and stairs' balustrades the bake now classes S, and the walls that were S already,
## break (city_barriers.gd SOFT_CLASSES) and file no faces. Both measured with their own `--record` on
## the cloud: before on main's map and scripts (47675 before PT-78, TOTAL_TYPED 47430), after on a fresh
## bake of the branch merged with main (PT-78's +74 in both).
## Both together after the merge: measured 46388 on the runtime path of the branch merged with main after #1297, main 46796 measured the same way: the low walls take -408 on today's main (-416 on the older main).
## 2026-12-04 (rows 96, 97, 98: +0): these five models replace walls outside the sampled sectors.
## Rows 87–95 (#1357) and 96–98 (#1360) are part of then-main; then-main after #1302 is 46388, so 46388 + 0 = 46388.
## 2026-12-04 (rows 99, 100: +0): the replacement walls fall outside these six sectors.
## 2026-12-04 (rows 201, 202: +0): the replacement building walls lie outside these six sectors.
## Together rows 99, 100, 201, 202 add +0 to then-main 46388 = 46388 (the earlier scoped bakes matched by class on both paths).
## 2026-12-05 (rows 203, 204, 205: -11): then-main 46388 - 11 = 46377.
## UOKiK replaces the old LoD2 and OSM wall runs in (-2, 0) with its own perimeter.
## The other ten models lie outside the sampled sectors. A fresh scoped bake matched by class on both paths.
## 2026-12-05 (rows 206, 207: -544): then-main 46377 - 544 = 45833.
## In (-2, 0), Astoria's inset perimeter replaces the old OSM shells, pocket walls
## and partial street block. The other five sites are outside the sampled sectors.
## A fresh scoped bake matched runtime by class in all six sectors.
## 2026-12-05 (rows 208, 209: -373): then-main 45833 - 373 = 45460.
## Lilpopów replaces the old street-block and pocket walls in (-2, 0). Arkada's bay
## perimeters replace LoD2 collision in (0, 0) and (1, -1). The other sites are outside
## the sample. Measured against a fresh scoped bake.
## 2026-12-05 (row 210: +0): then-main 45460 + 0 = 45460.
## The five new model perimeters lie outside the sample. A fresh scoped bake matched runtime by class.
## 2026-12-05 (rows 218, 219: +0): Classic then-main 45460 + 0 = 45460.
## The replacement walls are outside the six sampled sectors. A fresh scoped bake matched both paths by class.
## 2026-12-06 (PR #1394, street fronts on Dobra: -27, as in panels): own `--record --barriers=classic`
## on a fresh classic bake of the PR head merged with main: then-main 45460 - 27 = 45433.
## 2026-12-06 (rows 220, 221: +0): then-main 45433 + 0 (the new perimeters are outside the six sampled sectors).
## 2026-12-06 (rows 230, 231: +0): then-main 45433 + 0 = 45433 in classic.
## The new perimeters are outside the six sampled sectors. A fresh scoped bake matched both paths by class.
## 2026-12-06 (rows 232, 233: +0): then-main 45433 + 0 = 45433 in classic.
## The replacement perimeters are outside the sample. A fresh scoped bake matched both paths by class.
## 2026-12-06 (rows 234, 235: -549): then-main 45433 - 549 = 44884 in classic.
## The Żurawia and Wspólna ranges replace the shared ministry LoD2 collision in (-2, 1).
## Fresh scoped runtime and prebuilt measurements match by class.
## 2026-12-06 (rows 236, 237: +16): then-main 44884 + 16 = 44900 in classic.
## At M36 (2, -1), 22 landmark faces replace 22 LoD2 faces. The new landmark guard
## also moves 16 nearby fence faces from soft to hard collision.
## 2026-12-07 (beaches open, #1376: -1311, the natural banks' shore walls): then-main 44900 - 1311 = 43589 in classic.
const TOTAL := 43589
## W2 of the walls look (2026-11-15): the same sectors built with `--barriers=typed` (until the
## switch-on of 2026-12-05 the palette's key was classic and verify ran TOTAL; since then it runs this,
## the panels look's faces, which are typed's face for face: check_barrier_look 7): -147 faces, the typed fences' rails collide with one face
## per segment as railing_along's do (a slab has two), the `removed` fragments are not drawn. The
## soft lines are the same. Moves with TOTAL (a re-bake): `--record --barriers=typed` prints it.
## 2026-11-15, Plac Defilad (#848): 46355 → 46573 with the same sites (measured with `--record
## --barriers=typed` on a fresh bake after merging main 85090c58).
## W3 of the walls look (2026-11-15, tools/object_types.py v2): both measured again on the retyped map
## (each with its own `--record` run, never one from the other): TOTAL 46762 and TOTAL_TYPED 46573
## (after merging main with Plac Defilad #848), unchanged by W3: the stadium's retyped lines keep their look and class (soft, no faces), and the other
## fixes change no face in these sectors (the planter edges by the Palace of Culture in (-2, 0) keep
## a placed style).
## W8 of the walls look (2026-11-20, tools/barrier_gates.py): measured again with its own `--record
## --barriers=typed` on the gated map: 46459, unchanged (of the 16 gaps in these six sectors 13 cut
## soft fences, which file no faces; the walls' 3 sit on OSM's gate node, a vertex, so the segments on
## each side are shorter but as many; the gate posts file none). TOTAL (classic) ignores the gates.
## 2026-11-26 (double models): 47717 with the same block gone (-46), measured with its own
## `--record --barriers=typed` on a fresh bake after merging main (Rondo #1099, Ufficio #1096).
## 2026-12-03 (the low walls): 47430 measured on main before the change (the landmark rows since 11-26
## had not recorded it), 47004 after (-426, the same lines breaking; rail_tram is a panel row now); 47078 with PT-78's +74.
## 2026-12-05 (the walls look switched on, F: verify now runs this number): measured with its own
## `--record` on a fresh cloud bake of main 9cd6349c in the new default look (panels), both city paths
## equal: 46096 (-982 against 47078). Not a change of this switch: the landmark rows since 12-03
## recorded only TOTAL (rows 80, 82, 83 -409, the tunnel lids +116, rows 203 to 205 -11 among them), so
## this number had drifted unrecorded; TOTAL measured on the same commit with `--record
## --barriers=classic` on a classic bake is 46377, as recorded. `--barriers=typed` measures the same.
## 2026-12-05, after merging main 14a4b494 (rows 206 to 209: TOTAL -917 on main): measured again with its
## own `--record` on a fresh panels bake of the merge, both city paths equal: 45179 (the same -917: those
## rows change building faces, which no barrier look touches).
## 2026-12-05 (rows 211, 212, 213: +0): then-main 45179 + 0 = 45179 in panels.
## The new site colliders are outside these six sectors. Fresh scoped bakes matched by class on
## both paths. The separate classic measurement also kept then-main's 45460 (+0).
## 2026-12-05 (rows 214, 215: +0): the replacement building colliders are outside these six sectors.
## Fresh scoped bakes matched runtime by class. Panels (TOTAL_TYPED): then-main 45179 + 0 = 45179.
## Classic (TOTAL): then-main 45460 + 0 = 45460.
## 2026-12-05 (rows 218, 219: +0): Panels then-main 45179 + 0 = 45179.
## The same six sectors matched on both paths in the fresh panels bake.
## 2026-12-05 (PR #1394, street fronts on Dobra: -27): 13 houses replace their map buildings with
## `_mf_site`'s colliders along the outline simplified to 1 m, so fewer short wall faces. Own
## `--record` on a fresh panels bake of the PR head (merged with main): then-main 45179 - 27 = 45152. Classic: TOTAL 45460 - 27 = 45433 (measured too).
## 2026-12-06 (rows 220, 221: +0): then-main 45152 + 0.
## 2026-12-06 (rows 230, 231: +0): then-main 45152 + 0 = 45152 in panels.
## A separate fresh panels bake matched runtime by class in the same six sectors.
## 2026-12-06 (rows 232, 233: +0): then-main 45152 + 0 = 45152 in panels.
## The replacement perimeters are outside the sample. A fresh scoped bake matched both paths by class.
## 2026-12-06 (rows 234, 235: -551): then-main 45152 - 551 = 44601 in panels.
## The Żurawia and Wspólna ranges replace the shared ministry LoD2 collision in (-2, 1).
## Fresh scoped runtime and prebuilt measurements match by class.
## 2026-12-06 (rows 236, 237: +8): then-main 44601 + 8 = 44609 in panels.
## At M36 (2, -1), 22 landmark faces replace 22 LoD2 faces. The new landmark guard
## also moves 8 nearby fence faces from soft to hard collision.
## 2026-12-07 (beaches open, #1376: -1311, the natural banks' shore walls): then-main 44609 - 1311 = 43298 in panels.
## 2026-12-10 (#1459, +60 in (0, 0): the Kruczkowskiego rail arches' abutments and middle pier, the
## gate towers' and pavilions' stone piers): `--record` 43358.
## 2026-12-10 (build 20 M5, #1462: -16): River Cafe on two hulls and the old kaskada site taken out;
## then-main 43358 - 16 = 43342 in panels, `--record` on the merged head.
## 2026-12-10 (#1472, -18: Nordic Park's landmark site in place of building 5418's typed panels,
## and the deck tram crossings' nose kerbs dropped under the Poniatowski and Gdański viaducts):
## 43342 - 18 = 43324, `--record` on the head merged with main.
## 2026-12-11 Powiśle reel take 3: the south-east gate tower's passage (its pier and base
## colliders split round the opening), the scanned gate's run under the deck dropped, 19 piers moved
## off cycle paths: 43324 → 43279, `--record` on a fresh bake of the branch merged with main.
## 2026-12-11 take 4: the passage gone (the four Kruczkowskiego houses solid, one collider each
## half): 43279 → 43191, `--record` on a fresh bake of the head merged with main (the same).
## 2026-12-11 take 5 (Gemini's rebuild of the four houses: deck loggias and the café arch as their own
## pieces): 43191 → 43199, measured on a fresh bake of the head merged with main (#1530).
## 2026-12-14 Aleje + Smolna reel models (#1594: SOWA moved, Aleje 2/4/4a/6, museum courts, Nowy Świat
## 15/17, Aleje 28, Pałac Branickich, Smolna 10-36 each its own site instead of generic blocks):
## 43199 → 42957, `--record` on a fresh bake of the head merged with main; then 42957 → 42971 with
## Smolna 23 back as its own site and the SOWA, Aleje 6 and Smolna 11 ground floors (same way).
## 2026-12-15 the Jarmark's crystal entrance tree (#1623): its eight-sided car ring, 8 edges of two
## faces each: 42971 → 42987 (the CI's fresh bake confirms it on the PR).
## 2026-12-19 empty ground PR 2 (car-park aisles, #1590): turn-in mouths cut the kerbs where a lot meets the
## street, so those kerb colliders split or go: 42987 → 42971, `--record` on a fresh bake of the head merged with main.
## 2026-12-22 the car park by Młotek (tools/mlotek_carpark.py): 73 parked cars of 8 faces in (0, 0), nothing
## else moves (per class against main b05e2c1): 42971 → 43555, `--record`; CI's fresh bake compares the paths.
## 2026-12-22 Smolna 10 rebuilt (#1867): four overlapping rectangles (16 edges) became one slab and its shop
## (4 + 4 edges), two faces an edge: 43555 → 43539, `--record`, the runtime and the baked sectors the same.
## 2026-12-22 block walls fitted to their roofs (#1880): the measured walls that stood inside a fitted block are
## dropped with their shared runs, all class lod2: (-2, 0) 4704 → 4604, (-2, 1) 8771 → 8563; those past the
## block's outline come back as class landmark, +8 and +12 (fronts.gd `_collide_out`). Nothing else moves (per
## class, against main 1788344d): 43555 - 308 + 20 = 43267, `--record`. Merged after #1867's -16: 43251.
## 2026-12-23 the banks at Most Świętokrzyski (#1935): in (1, -1) the Academy of Fine Arts' new rings replace the
## old ones and its two column bases are solid (+16): 43251 → 43227, `--record`; CI's fresh bake compares the paths.
## 2026-12-22 the viaduct's gate towers by Powiśle (#1869), in (0, 0): the gallery and the pavilion each on
## its own plan in place of one box, and the kiosk a round-ended drum: 18 more collider walls, 36 faces, 43227 → 43263,
## `--record`; CI's fresh bake compares the paths.
## 2026-12-23, the nine houses behind Młotek (landmarks/okolnik.gd, #1877): they stand on their own clean rings
## in place of the map's outlines, 35 faces fewer (`--record` on a fresh bake without the towers: 43227 → 43192):
## 43263 → 43228; CI's fresh bake compares the paths (TOTAL not measured again).
## 2026-12-23 the boulevard from Most Świętokrzyski to the railway bridge (#1969), in (1, -1): the old bank's walls go and
## the rebuilt one's deck edges, step ends, stones and barges are solid: 43228 → 43423, `--record` (+195);
## CI's fresh bake compares.
## 2026-12-23 Młotek and its yard (#1884), per class against main efffc141, all in (0, 0): walls 648 → 474 (nine wall
## lines gone, three now low rails: city_barriers.gd SITE_WALLS), landmarks +56 (its outline and the yard's white wall 8,
## four hedge beds and two planters 48): 43423 → 43305, `--record`; CI's fresh bake compares the paths.
## 2026-12-25 Aleje Jerozolimskie from the Rotunda to the Palm (landmarks/aleje_mid.gd, #2085), per class against main
## c946bae2, all in (-2, 0): the houses' own rings +572 landmark faces in place of the old shells (892 LoD2, 22 building,
## 38 pocket): 43305 -> 42925, `--record`; CI's fresh bake compares the paths (TOTAL not measured again).
## 2026-12-25 Aleje Jerozolimskie 47 to 63 (landmarks/jerozolimskie.gd, #2086), all in (-2, 1): the new houses stand on
## clean rings in place of LoD2 runs: lod2 -126, landmarks -51, pocket +6: 42925 → 42754, `--record` with and without them.
## 2026-12-25 the first race's houses on Bracka and Nowogrodzka (street set nowogrodzka, #2087), in (-2, 0) and (-2, 1):
## 38 houses stand on their own clean rings in place of the old LoD2 walls, two of them in place of the wings of
## aleje11_19 (#2085): 42754 → 41995 (-759), `--record` after joining #2086; CI's fresh bake compares the paths.
## 2026-12-25 the ground round the Palace (tools/pkin_ground.py, #2089), per class against main 45d3d9d48, all in (-2, 0):
## parked 93 → 197 (its new parked cars), no other class moved: 41995 → 42099 (+104), `--record` with and without the pass.
## 2026-12-26 the first race's houses again (street set nowogrodzka: rounded corners and projecting bays move the shells):
## 42099 → 42132 (+33), `--record` on the baked branch; no other collider in the change.
## 2026-12-27 the ground of fifteen places (map batch 3, #2197), per class against main df056e8d: parked 1464 → 8770
## (+7306, its new parked cars, about eight faces each, most of them round Marszałkowska and the stadium), hedge +20 in
## (-2, 1), no other class moved: 42132 → 49458 (+7326), `--record --verbose` on both; both paths agree.
## 2026-12-26 lower Powiśle's houses (street sets powisle_*, #2190), in (0, 0) and (1, -1): they stand on their own clean
## rings in place of LoD2 walls, and what they draw at bumper height is solid: 42132 → 41582 (-550), `--record`;
## CI's fresh bake compares the paths (TOTAL not measured again).
## 2026-12-26 Francuska, Saska Kępa and Rondo Waszyngtona (347 houses in 11 street sets, #2187): the houses stand on their
## own clean rings in place of the old LoD2 walls, plus the fronts of ground-floor balconies and low awnings
## (`_collide_proud`): 42132 → 40661 (-1471), `--record`'s count; CI's fresh bake compares the paths.
## 2026-12-26 Stadion Narodowy's outside, 49 Saska Kępa houses and the hall by the river (#2195), per class against main
## 346009e5, in (3, -1), (2, -1) and (1, -1): landmark +1214 (own walls, the podium's kerb, mast feet, car park gates) in
## place of lod2 -1154, building -80, small_building -80, pocket -198 and fence -8 (now soft): 42132 → 41826 (-306),
## `--record`; CI's fresh bake compares the paths.
## 2026-12-26 the squares by the Palace and Marszałkowska (#2194), all in (-2, 0): the obelisks, the market and the slabs
## behind Domy Centrum stand on their own rings in place of the map's boxes and LoD2 walls: lod2 -1209, small_building
## -134, pocket -104, building -80, landmark +298: 42132 → 40903 (-1229), `--record`; CI's fresh bake compares the paths.
## 2026-12-27 a landmark's wall goes in 4 m pieces where the ground dips under it (landmarks/common.gd `_collide`): a car
## drove in below the straight foot. 42132 → 42250 (+118), landmark class only, in (-2, 0), (-2, 1) and (0, 0).
## 2026-12-27 Nowy Świat, Chmielna, Szpitalna, Krucza, Wspólna and Hoża (eight street sets, 173 houses): they stand on
## their own clean rings in place of the old LoD2 walls and blocks: 42132 → 39466 (-2666), `--record` on a fresh bake
## of the branch, the runtime and the baked sectors the same.
## 39466 → 39502 (+36): Żyletkowiec's row of piers is solid along its six street fronts (2026-12-27).
## 39502 → 39623 (+121, class pocket only, in three of the six sectors): the houses of every street set hand their outline to
## _bridge_pockets, so their notches and slits are closed for a sliding car (check_stuck_spots PT-7).
## 2026-12-27 the houses behind Aleje, Centralna to Marszałkowska (street sets nowogrodzka_zachod and wspolna, landmarks/
## aleje_*.gd), all in (-2, 1): clean rings in place of LoD2 runs: lod2 -3958, landmarks +1475, pocket -204, small
## buildings -8: 42132 → 39437 (-2695), `--record` with and without them (TOTAL not measured again).
## 2026-12-27 the left bank's boulevards (#2222), in (1, -1) and (2, -1): quay walls, rails, seat ends and the moored
## barges by Kopernik and on Solec stop a car, their mapped wall lines go (city_barriers.gd SITE_WALLS):
## 42132 → 42262 (+130), this check's own count on the branch; CI's fresh bake compares the paths.
## 2026-12-27 house batch 1 joined on the squares' ground: the three changes above add up exactly, -1471 -306 -550
## (#2215, #2212, #2192, #2205 and #2180 move no face in SECTORS): 49458 → 47131, `--record` on a fresh bake.
## 2026-12-27 house batch 2 joined on batch 1, by sector: (-2, 1) -3935 (Aleje and Nowy Świat's streets), (-2, 0) -2231
## (the squares by the Palace), (3, -1) +272, (1, -1) +164 (the boulevards), (0, 0) +10, (2, -1) +2. The parts alone add up
## to -6185; the join is 467 faces more, 272 of them pockets at Saska Kępa: #2217 gives every street set its pocket walls,
## and batch 1's sets get them only here: 47131 → 41413 (-5718), `--record` on a fresh bake.
## Map batch 4 (2026-12-27): fewer parked cars behind Aleje: 41413 → 41389 (-24), `--record` on a fresh bake.
## 2026-12-28 (review fixes, #2254): +16 faces (41389 → 41405), Hotel Warszawa's porch wall cut back to the back of the porch
## with solid piers and tubs, `--record` on a fresh bake of the branch.
## 2026-12-31 (Marszałkowska's street fronts, #2292, in the map train #2284): +552 landmark faces, all in (-2, 0)
## (41405 → 41957): the walls of the shop fronts, the arcade's line, kiosk and columns, and the paths kept open
## round the banks. `--record` on the join; Tamka (#2284) and Świętokrzyska (#2291) move no face in SECTORS.
## 2027-01-01 (batch 3, #2331): +1336 (41957 → 43293), by class on the baked sectors: landmarks +750 (raised houses'
## feet and low walls stop a car, Bar a Buu), tram and bus stops +724 (their road railings are solid and end in
## lead-ins), buildings +8, the map's own parked cars that stood on a trunk or a lamp the rest (fewer). The kerbside
## cars of street_cars.json add about 2950 more once bake_street_seats.py writes them again. Fence answers off.
## 2026-12-31 (the street boxes): two little buildings that are gone north-east of Rondo Dmowskiego leave their walls'
## faces, in (-2, 0): 41957 → 41941 (-16), `--record` on the branch.
## 2027-01-01 (things in things, #2324): -438 (43293 → 42855), `--record` on a fresh bake: the parked cars that stood in a tree,
## a post, a bench or a rack are not built. By class, against batch 3, no other class moves.
## 2027-01-01 (sector seams, #2335): +10 (43293 -> 43303), faces that two neighbours used to lose on their border:
## pockets +7 ((-2, 1) 4, (-2, 0) 2, (3, -1) 1), piers +3 in (1, -1). By class on the baked sectors.
## 2027-01-01 (facades, #2297 with #2339): -350 (43293 → 42943), all parked cars ((3, -1) -288, (-2, 1) -62), by class
## against main 548f4e24d: a car whose bay has a fence or another car through it is no longer parked there. No house
## dress is solid. `--record` on a fresh bake.
## 2027-01-01 (map batch 4, #2341): 42985, `--record` on a fresh bake of the join. The branches' changes above overlap
## (the same parked cars), and the street ads' cases (#2309) add 8 faces each.
## 2027-01-01 (the cubes, second pass): 42969 (-16): garages, substations and judged sheds stand as one box on their
## own outline instead of LoD2's many-sided one; the garage ramps' hoods add a few faces. Measured on the join with main.
## 2027-01-02 (map batch 5, #2375): +2938 (42969 -> 45907), the kerbside cars of street_cars.json are written again
## (batch 3 foresaw about 2950). `--record` on a fresh bake of the join.
## 2027-01-02 (street rows, PR 2378, joined with #2375): +440 (45907 -> 46347), landmark faces in (-2, 0): the fronts of Wars, Sawa
## and Junior and Pasaż Wiecha's stair towers stand out and are solid. By class on a fresh full bake, both paths equal.
## Then +80 (46347 -> 46427): the plant boxes at the feet of the five stair towers are solid, a car climbed over them.
## 2027-01-02 (the light batch 5, #2375): -2938 (46427 -> 43489), the kerbside cars of street_cars.json are written empty again.
## 2027-01-02 (Sawa as in real life): +378 (43489 -> 43867), landmark faces in (-2, 0): the store's columns, planters and clipped
## trees are solid, and the metro stair beside it has one set of walls. `--record` on a fresh full bake, both paths equal.
const TOTAL_TYPED := 43867

## The kebab shops' bodies (map_builder.gd `_kebab_solid`, 8 faces each) are counted from the store table and taken
## off before the recorded totals, so a shop moved by its table needs no new record here (2026-12-22: 9 in SECTORS).
const STORES := "res://data/chain_stores.json"
const KEBAB_FACES := 8

var problems: Array[String] = []
var verbose := false
var record := false


func _initialize() -> void:
	# W2 of the walls look: --barriers=classic|typed builds the city in that look (the palette's by default).
	Solidity.barrier_look_from(OS.get_cmdline_user_args())
	CityBarriers.fence_v2 = "--fence-v2" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a == "--verbose":
			verbose = true
		elif a == "--record":
			record = true
	if ResourceLoader.exists("res://map/index.res"):
		var issue := CityBarriers.prebuilt_rules_issue()
		if issue != "":
			print("check_solids: " + issue)
			quit(1)
			return
	var t0 := Time.get_ticks_msec()
	if Solidity.classes().is_empty():
		problems.append("S2 solidity.gd has no classes (%s)" % Solidity.PALETTE)
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/index.json"))
	var runtime: Node3D = MapBuilder.new()
	runtime.name = "City"
	root.add_child(runtime)
	runtime.setup_streamed(index, ShaderMaterial.new(), ShaderMaterial.new())
	var prebuilt: Node3D = null
	if ResourceLoader.exists("res://map/index.res"):
		prebuilt = (load("res://map/index.res") as PackedScene).instantiate()
	else:
		problems.append("S1 no prebuilt city (map/index.res): run tools/setup_map.sh")
	# S1, S2: the sectors on both paths.
	var total := 0
	var baseline_total := 0
	var compare_off := FenceAnswers.enabled() and not CityBarriers.fence_v2
	var soft_total := 0
	var classes_seen := {}
	for key in SECTORS:
		var built: Node3D = runtime.build_sector(key)
		var a := _faces(built, "runtime %s" % key)
		built.free()
		var b := {}
		var path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(key)
		if prebuilt != null and ResourceLoader.exists(path):
			var inst := (load(path) as PackedScene).instantiate()
			b = _faces(inst, "prebuilt %s" % key)
			inst.free()
		elif prebuilt != null:
			problems.append("S1 %s: no prebuilt sector %s" % [key, path])
		for cls: StringName in a:
			if String(cls).begins_with("soft:"):
				soft_total += int(a[cls])  # TD-26: the soft lines' bodies, compared but not in TOTAL
				continue
			total += int(a[cls])
			classes_seen[cls] = int(classes_seen.get(cls, 0)) + int(a[cls])
		if prebuilt != null and a != b:
			problems.append("S1 %s: faces per class differ: runtime %s, prebuilt %s" % [key, a, b])
		if verbose:
			print("  %s: %s" % [key, a])
		if compare_off:
			# Keep the exact baseline guard while comparing the shipping colliders on both paths.
			var saved := FenceAnswers._override
			FenceAnswers.set_override("off")
			var baseline: Node3D = runtime.build_sector(key)
			FenceAnswers._override = saved
			var faces := _faces(baseline, "fence answers off %s" % key)
			baseline.free()
			for cls: StringName in faces:
				if not String(cls).begins_with("soft:"):
					baseline_total += int(faces[cls])
	var want := TOTAL_TYPED if Solidity.barrier_look() != &"classic" else TOTAL
	var kebab_faces := _kebab_faces()
	total -= kebab_faces
	baseline_total = baseline_total - kebab_faces if compare_off else total
	var name := "TOTAL_TYPED" if Solidity.barrier_look() != &"classic" else "TOTAL"
	if not CityBarriers.fence_v2 and baseline_total != want:
		problems.append("S1 the sectors' baseline faces: %d, recorded %d (a re-bake or a collider change: record it in %s)" % [baseline_total, want, name])
	# S6 (PR 1799 audit): the small uses LoD2 covers that map_builder.gd draws from OSM instead
	# (SMALL_OVER_USES): each override drops exactly one LoD2 run (0 leaves the box beside the pavilion,
	# 2 would drop a neighbour). Looked at in the kiosk's sector (the kiosk by Park Odkrywców, OSM 10290), in one full of garages
	# and in one where three slanting garages stand against a house that must stay.
	for at: Vector2 in [Vector2(441.0, -729.0), Vector2(1887.0, -251.0), Vector2(-976.0, 1020.0)]:
		var over_sector := MapBuilder.sector_of(at.x, at.y)
		var over_built: Node3D = runtime.build_sector(over_sector)
		over_built.free()
		var runs: Dictionary = runtime.small_runs_dropped
		if runs.is_empty():
			problems.append("S6 no small LoD2 override in sector %s" % over_sector)
		for k: int in runs:
			if int(runs[k]) != 1:
				problems.append("S6 override %s drops %d LoD2 runs, must be exactly 1" % [k, int(runs[k])])
	# S5: every metro well's open mouth keeps the car out (PT-78).
	var mouths := _mouths(runtime)
	for row: Array in XMAS_SPOTS:
		_xmas(runtime, runtime.build_sector(MapBuilder.sector_of(row[1].x, row[1].y)), row, "runtime")
		var xmas_path := "res://map/sectors/%s.scn" % MapBuilder.sector_name(MapBuilder.sector_of(row[1].x, row[1].y))
		if prebuilt != null and ResourceLoader.exists(xmas_path):
			_xmas(prebuilt, (load(xmas_path) as PackedScene).instantiate(), row, "prebuilt")
	# S3: the map's own bodies.
	_edges(runtime, "runtime")
	if prebuilt != null:
		root.add_child(prebuilt)
		EdgeRoadworks.rebuild(prebuilt)
		_edges(prebuilt, "prebuilt")
	# S4: the dressing scripts (built at runtime on both paths, from the map's heights).
	var dressing := 0
	for maker: Callable in [
			func() -> Node3D: return _dress(StreetDetails.new(), runtime),
			func() -> Node3D: return _dress(ParkDetails.new(), runtime),
			func() -> Node3D: return _dress(Tamka.new(), runtime),
			func() -> Node3D: return _dress(PlacPieciuRogow.new(), runtime),
			func() -> Node3D: return _dress(SkwerZlota.new(), runtime),
			func() -> Node3D: return _dress(RatuszHub.new(), runtime, index)]:
		var node: Node3D = maker.call()
		dressing += _check_bodies(node, "dressing %s" % node.name, false)
		node.free()
	dressing += await _runtime_bodies()
	if record:
		print("solids: --record: %s := %d" % [name, baseline_total])
	var names := classes_seen.keys()
	names.sort()
	var per := PackedStringArray()
	for cls in names:
		per.append("%s %d" % [cls, classes_seen[cls]])
	if problems.is_empty():
		print("solids: OK (%d sectors, %d faces in %d classes, the same on both paths; %d soft faces (TD-26), the same on both paths; %d dressing bodies classed; %d metro well mouths closed to the car; %d ms)" % [
				SECTORS.size(), total, names.size(), soft_total, dressing, mouths, Time.get_ticks_msec() - t0])
		if verbose:
			print("  " + ", ".join(per))
		quit(0)
	else:
		for p in problems:
			print("  PROBLEM " + p)
		print("solids: %d problems" % problems.size())
		quit(1)


## S5 (PT-78, Autopilot 2026-12-02: the car drove down Rondo Dmowskiego's open stairwell 1 and
## stalled): every metro well's mouth (SUNKEN `rondo_w*` and `mw_*` with a stair: the stair's top,
## level with the street) has a landmark collider face standing across it, within 0.5 m of the mouth's
## middle (`a`) in plan and at least 1.2 m tall, on the runtime path. The well's side walls are 2 m and
## more away. The prebuilt path is covered by S1: its faces per class must equal the runtime's in every
## sector, so a mouth wall missing there fails S1. The number of mouths checked.
func _mouths(runtime: Node3D) -> int:
	var by_sector := {}
	for e: Dictionary in MapBuilder.SUNKEN:
		var key := str(e["key"])
		if not (key.begins_with("rondo_w") or key.begins_with("mw_")):
			continue
		var a: Vector2 = e["a"]
		if a.distance_to(e["b"]) < 0.1:
			continue
		var sec := MapBuilder.sector_of(a.x, a.y)
		if not by_sector.has(sec):
			by_sector[sec] = []
		(by_sector[sec] as Array).append(e)
	var n := 0
	for sec: Vector2i in by_sector:
		var built: Node3D = runtime.build_sector(sec)
		var tris: Array[PackedVector3Array] = []
		for body in built.find_children("*", "StaticBody3D", true, false):
			if str(body.get_meta("solid", "")) != "landmark":
				continue
			for cs in body.find_children("*", "CollisionShape3D", true, false):
				var shape := (cs as CollisionShape3D).shape
				if not shape is ConcavePolygonShape3D:
					continue
				var xf := (cs as Node3D).global_transform if (cs as Node3D).is_inside_tree() else Transform3D.IDENTITY
				var f := (shape as ConcavePolygonShape3D).get_faces()
				for k in range(0, f.size() - 2, 3):
					tris.append(PackedVector3Array([xf * f[k], xf * f[k + 1], xf * f[k + 2]]))
		for e: Dictionary in by_sector[sec]:
			n += 1
			var a: Vector2 = e["a"]
			var closed := false
			for t in tris:
				var lo := minf(t[0].y, minf(t[1].y, t[2].y))
				var hi := maxf(t[0].y, maxf(t[1].y, t[2].y))
				if hi - lo < 1.2:
					continue
				for k in 3:
					var p := Vector2(t[k].x, t[k].z)
					var q := Vector2(t[(k + 1) % 3].x, t[(k + 1) % 3].z)
					if Geometry2D.get_closest_point_to_segment(a, p, q).distance_to(a) < 0.5:
						closed = true
						break
				if closed:
					break
			if not closed:
				problems.append("S5 %s: the well's mouth at %.1f, %.1f has no car wall (PT-78): the car can drive down the stair" % [e["key"], a.x, a.y])
		built.free()
	return n


## S7's places: [what, where, the radius looked at].
const XMAS_SPOTS := [["the tree on Plac Zamkowy", Vector2(-692.0, -1522.0), 8.0],
		["the light basilisk", Vector2(-692.5, -1503.0), 4.5], ["the skate hire on the Rynek", Vector2(-820.4, -1756.2), 2.5],
		["the market's tree on Plac Defilad", Vector2(-963.5, 288.4), 8.5]]


## S7 at one place of a sector (which it frees): the set stands there, and goes without a trace.
func _xmas(map: Node3D, sector: Node3D, row: Array, path: String) -> void:
	var what := "S7 %s, %s" % [path, row[0]]
	var at: Vector2 = row[1]
	var top: float = map.roof_height(at.x, at.y)
	for on: bool in [true, false, true]:
		map.show_xmas(on)
		map.show_xmas_in(sector)
		var solid := 0
		var drawn := 0
		for n in sector.get_children():
			if n is StaticBody3D and (n as StaticBody3D).collision_layer != 0 and str(n.get_meta("solid", "")) == "landmark":
				for cs in n.get_children():
					solid += _near(((cs as CollisionShape3D).shape as ConcavePolygonShape3D).get_faces(), at, row[2], map)
			elif n is MeshInstance3D and (n as MeshInstance3D).visible:
				drawn += _near((n as MeshInstance3D).mesh.get_faces(), at, row[2], map)
		if on and (solid == 0 or drawn == 0):
			problems.append("%s: not whole at Christmas (%d solid faces, %d drawn)" % [what, solid, drawn])
		if not on and (solid > 0 or drawn > 0):
			problems.append("%s: %d solid faces and %d drawn stay after Christmas" % [what, solid, drawn])
		var h: float = map.roof_height(at.x, at.y)
		if on and h != top:
			problems.append("%s: the roof grid did not come back (%.1f, was %.1f)" % [what, h, top])
		if not on and h > map.ground_height(at.x, at.y) + 1.5:
			problems.append("%s: the roof grid keeps %.1f m over the ground" % [what, h - map.ground_height(at.x, at.y)])
	sector.free()


## The faces within `r` of `at` in plan that reach more than a metre over the ground.
func _near(faces: PackedVector3Array, at: Vector2, r: float, map: Node3D) -> int:
	var g: float = map.ground_height(at.x, at.y)
	var n := 0
	for i in range(0, faces.size() - 2, 3):
		var c := (faces[i] + faces[i + 1] + faces[i + 2]) / 3.0
		if Vector2(c.x, c.z).distance_to(at) < r and maxf(faces[i].y, maxf(faces[i + 1].y, faces[i + 2].y)) > g + 1.0:
			n += 1
	return n


## A sector root's collider faces by class ({class: faces}), its bodies checked (S2).
func _faces(sector: Node, where: String) -> Dictionary:
	var out := {}
	_check_bodies(sector, where, true)
	for n in sector.find_children("*", "StaticBody3D", true, false):
		if n is AnimatableBody3D:
			continue
		var cls := StringName(str(n.get_meta("solid", "")))
		if str(n.name).begins_with(CityBarriers.SOFT_BODY) and cls != &"parked":
			cls = StringName("soft:" + String(cls))  # TD-26: the soft lines' bodies, counted apart
		for cs in n.find_children("*", "CollisionShape3D", true, false):
			var shape := (cs as CollisionShape3D).shape
			var count := 0
			if shape is ConcavePolygonShape3D:
				count = (shape as ConcavePolygonShape3D).get_faces().size() / 3
			elif shape != null:
				count = 1
			out[cls] = int(out.get(cls, 0)) + count
	return out


## Every StaticBody3D under `node` carries a known class (S2, S3, S4); in a sector, named after
## it. The number of bodies looked at.
func _check_bodies(node: Node, where: String, sector: bool) -> int:
	var n := 0
	for b in node.find_children("*", "StaticBody3D", true, false):
		if b is AnimatableBody3D:
			continue
		n += 1
		if not b.has_meta("solid"):
			problems.append("S2 %s: body %s has no \"solid\" meta" % [where, node.get_path_to(b)])
			continue
		var cls := StringName(str(b.get_meta("solid")))
		if not Solidity.is_known(cls):
			problems.append("S2 %s: body %s's class %s is not in solidity.gd" % [where, node.get_path_to(b), cls])
		if sector and str(b.name) != "Solid_" + str(cls) and str(b.name) != CityBarriers.SOFT_BODY + str(cls) \
				and str(b.name) != MapBuilder.XMAS_BODY + str(cls):
			problems.append("S2 %s: body %s carries class %s" % [where, b.name, cls])
	return n


## Build each runtime body on flat ground, and require its class as well as its presence.
func _runtime_bodies() -> int:
	var map := Fakes.BuilderMap.new()
	var world := Node3D.new()
	root.add_child(world)
	# The builders place nodes by global position: wait until `world` is really in the tree.
	await process_frame
	world.add_child(map)
	var first := _dress(FirstScene.new(), map)
	var tow := EvTow.new()
	tow._collider(world)
	var jobs := Jobs.new()
	jobs.map = Fakes.FlatMap.new()
	world.add_child(jobs.map)
	jobs.graph = LaneGraph.new({"nodes": [0.0, 0.0, 100.0, 0.0], "scc": [1, 1], "ctrl": [], "poles": [], "portals": [],
			"edges": [{"a": 0, "b": 1, "p": [0.0, 0.0, 100.0, 0.0], "k": "primary", "n": 2, "lw": 3.25,
				"o": 1.6, "v": 13.9, "s0": 1.0, "s1": 99.0, "name": "Testowa"}]}, jobs.map)
	var stands := Node3D.new()
	world.add_child(stands)
	jobs._add_stand({"door": [50.0, 5.0], "x": 50.0, "z": 5.0}, null, stands)
	var meet := LoudCars.new()
	world.add_child(meet)
	meet._build_meet()
	var eggs := Eggs.new()
	eggs.map = map
	world.add_child(eggs)
	eggs._build_mermaid(Vector3.ZERO, 0.0)
	var event := EventDay.new()
	world.add_child(event)
	event._build_barriers()
	var total := 0
	for row: Array in [[world, "EV tow", ["parked"], false], [stands, "jobs", ["small_building"], true],
			[meet, "car meet", ["parked"], true], [first, "first scene", ["prop", "shelter"], true],
			[eggs, "Mermaid", ["landmark"], true], [event, "event cordon", ["fence"], true]]:
		var node: Node3D = row[0]
		var expected: Array = row[2]
		var classes: Array[String] = []
		for body: StaticBody3D in node.find_children("*", "StaticBody3D", row[3], false):
			classes.append(str(body.get_meta(&"solid", &"")))
		classes.sort()
		if classes != expected:
			problems.append("C09 %s: wanted runtime classes %s, found %s" % [row[1], expected, classes])
		total += classes.size()
	jobs.free()
	tow.free()
	first.free()
	world.free()
	return total


## The edge walls (Edges) and the roadworks' barriers carry `edge` (S3).
func _edges(map: Node3D, where: String) -> void:
	for path in ["Edges", "EdgeRoadworks/Barriers"]:
		var b := map.get_node_or_null(path)
		if b == null:
			problems.append("S3 %s: no %s on the map" % [where, path])
		elif StringName(str(b.get_meta("solid", ""))) != &"edge":
			problems.append("S3 %s: %s carries %s, not edge" % [where, path, b.get_meta("solid", "nothing")])


func _dress(node: Node3D, map: Node3D, data := {}) -> Node3D:
	node.set("map", map)
	# A place script (place.gd) takes what main.gd hands it from `ctx`; the map's data for ratusz_hub.
	if not data.is_empty():
		node.set("ctx", {"data": data})
	node.name = (node.get_script() as Script).resource_path.get_file().get_basename()
	root.add_child(node)
	node.call("build")
	return node


## The faces of the kebab shops built in SECTORS (an arcade sign has no body).
func _kebab_faces() -> int:
	var n := 0
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(STORES))
	for r: Dictionary in table["stores"]:
		if str(r["chain"]) != "kebab" or str(r["state"]) != "placed" or bool((r["fit"] as Dictionary).get("arcade", false)):
			continue
		if Vector2i(int(r["sector"][0]), int(r["sector"][1])) in SECTORS:
			n += KEBAB_FACES
	return n
