# The north-east corner: build plan

Owner: F. Plan written by Opus, critiqued by Fable (three passes), Opus (two passes) and an Astra–Fable council;
approved by F on 3 Dec 2026 ("Approve, start now"). Full plan with the reasoning: the project's plan doc (final
version, 3 Dec). This file is the repo's copy of what the build follows; change it in the pull request that changes
the method.

## Goal

Do not rebuild the existing map. Build the missing north-east corner so the map becomes one rectangle up to Arkadia's
line, very good from its first build: roads, lanes, pavements, crossings, courtyards, stairs, railways, street objects
and the map's edge. Buildings and landmarks come after F accepts the streets.

## The area

- centrum.json `outside` = `[-1706.12, -2775.4, 2181.7, -2045.62]` (x0, z0, x1, z1): lat 52.2525..52.2591,
  lon 20.99897..21.0560, 3.9 x 0.73 km, 2.84 km². The map grows from 21.2 to about 24 km².
- West to east: north Nowe Miasto (Konwiktorska, Polonia's stadium, Sanguszki and PWPW, Zakroczymska, Freta's north end,
  Rynek Nowego Miasta across today's edge, St Kazimierz), Multimedialny Park Fontann and the escarpment, Wisłostrada and
  the boulevards, the Vistula, Most Gdański's south approach (cut at the edge); Praga: Ratuszowa, the ZOO's south part,
  Park Praski, the Orthodox cathedral, Dworzec Wileński, Galeria Wileńska and the rail yard, Targowa's north end,
  Ząbkowska, Koneser, Nowa Praga, Warszawa Wschodnia's north side.
- Already in the map: Barbakan and Brama Nowomiejska, St Florian's cathedral, Brzeska, Bazar Różyckiego, Port Praski.
- Past the edge: the Cytadela and the Muzeum Historii Polski (backdrop landmarks).
- **Test piece first:** x -1706..-450 (Nowe Miasto, Polonia, PWPW, Park Fontann, the escarpment, ~0.9 km²). Its east
  edge x -450 is a second seam (mid-river, no road crosses it).

## Method

1. **Pin the baseline:** the main commit after the empty-ground PRs 1-3, the input hashes (export, rasters, LoD2,
   terrain) and the map-pack digest. A **control bake** of that baseline with the unchanged chain shows what the chain
   alone would change; the graft must not carry any of it.
2. **Scratch bake** of the whole rectangle on the Mac, with the unchanged chain and the same October 2026 export the
   current map came from, so roads run across the seam and every general fix pass runs on the new ground. The scratch
   bake also writes each element's OSM id (centrum.json keeps none), so the seam is matched by id, not by guesswork.
3. **Graft:** one pass copies into main's centrum.json only the piece plus a collar along the seams. Old elements keep
   their indexes; new ones are appended at list ends; old graph edges that cross a seam are replaced whole in place
   (stubs) only where a dependency is shown: a junction, signal or stop within ~55 m past the seam, or a lane link,
   marking or signal controller that needs it. Opus decides each stub with a plot; every stub has a reason line.
4. **Proof:** `tools/graft_proof.py` (this PR) compares base and merged map index by index: every old element outside
   the stub list identical, appends only in listed lists and only inside the piece plus collar, raster pixels identical
   outside named re-bake windows, nothing removed. `tools/diff_map.py` cannot prove this: it compares lists as
   multisets, so an edge swap or a stray append passes it. The graft PR runs it on the real map with every stub
   listed with its reason, then the full re-bake chain (bake_sectors, bake_city) and check_map_data with the new counts.
5. **Two publishes only:** the test piece, then the rest (the map Shape allows one notch in `outside`).

Why not a lone bake of the corner: it treats the seam as the map's edge on both sides (road ends, kerb caps, cut walls,
doubled buildings). Why not fresh OSM: it would not match the old map at the seam; fresh data waits for the post-demo
re-stamp (TD-25).

## The join (seam contract)

**F, 3 Dec 2026: the old map may be adjusted in the connecting areas.** A seam band (about 60 m deep on the old side,
more at a junction) is rebuilt from the scratch bake whole: old elements touching it may change or go, so there is no
per-element stub list. Everything outside the band stays unchanged (graft_proof's `band` rule). The rules below still
hold for the band's outer edge and for the rest of the map.

- **Seam report** first (read-only): every element touching a seam, matched to the scratch bake; Opus gives each a
  rule; the list is the seam spec's appendix and the graft-proof spec's `stubs` and `why`.
- **Roads:** seam join nodes; collar two-sided only where a junction lies within 40 m past the seam; new edges appended;
  portals and connected groups (inline in bake_osm today) become a function that runs on a finished map
  (`rewrite` paths in the proof); old seam portals go.
- **Union pieces** (carriage polygons, medians, surfaces, platforms) crossing a seam are replaced whole, listed with plots.
- **Areas** split by the seam stay two polygons; old buildings and landmark outlines that reach into the corner keep
  winning, their scratch twins are dropped.
- **Ground:** the 10 m height row on the seam is frozen; AO, lights and water are re-baked in named windows reaching a
  little into the old side (water at least 120 m and 10 rows).
- **Bookkeeping:** passes are region-scoped and stamp per piece; street and park details refreshed; new map pack version;
  the roof grid anchor and the edge RNG (seed 87031, per segment) pinned before `outside` changes, else the 4 m roof grid
  shifts 1.8 m map-wide; lane_graph's in_play / in_works_band retargeted; road_objects.json keys must still resolve;
  turn bans enforced as their own step.
- **Gate 1:** graft proof green; map checks with new counts on purpose; sector order; drive across every seam road both
  ways on both city paths; shots at each crossing.

## Very good from day one

- Inventory first (CITY_INVENTORY section for the corner, ranked, with reference photos).
- Fix inputs, not outputs: wrong or missing OSM tags corrected in a corner-only patch to the export in
  prepare_demo.py, registered so the re-stamp keeps it.
- New tag passes, each registered in check_post_passes and dry-run on the old map first: crossings (every crossing node
  gets a zebra or lowered kerbs; signals add stop lines), kerbs, street parking (parking:*), road surface (OSM surface to
  a layer code: setts, paving, concrete, asphalt; replaces the four hard-coded shader tables after reproducing them),
  pavements (sidewalk width and surface).
- Courtyards: yard_finder (holes in the union of OSM and LoD2 footprints, building_passage gateways, inner rings kept),
  dressed by era (Nowe Miasto sett yards, Praga tenement yards, block yards); props merged per sector with budgets.
- Hand tables extended to the corner (street-details corridors, Park Fontann details, house-type zones, light rules).
- Lessons from 1,873 fix records: general fixes reach the corner through the chain; place-bound ones become steps
  (road_profiles scan, real-depth stairs, subway wells, fence types, stuck-spot lane bot, old edge removed).
- Lanes checked against photos on Targowa and Solidarności; zero R8/R10 in the corner; lane_changes stays off (TD-27).
- Escarpment and Park Fontann from NMT 1 m and NMPT 0.5 m; terraces, retaining walls, the fountain basin; gate 2 after
  TD-31 phase 1.
- Fences by census (OSM kind, LiDAR height, photos); unknown = thin dark 1.4 m railing; no fence closing a stair or footway.
- Railways with a measured profile per track (cutting, embankment, bridge, tunnel), viaducts with piers, railway land classified.
- Gate before F looks: zero corner faults (continuity, foot on road, R3/R8/R10, pockets, walk falls), every OSM crossing
  drawn, no unclassed bare ground outside plazas, objects per km against the neighbouring box, shots day and night on
  both city paths, an Autopilot drive, the bench.

## The edge of the map

Keep the rectangle (F). A playable line inside it, set per crossing at the last junction or block end, drives closures,
edge walls and the heli limit. The first ~200 m past the edge is the real city as cheap masses (ortho roof colours,
streets, rails, river, tree clumps), a generic ring beyond in the haze, backdrop landmarks. It needs a ring fetch: today's
data ends 44 m past the north edge. Budget: ~2,000 masses, ~50k triangles, 1-2 MB, 1-2 draw calls with an edge in view.

## Codex

Sol (default): fetch stages, tag passes, the courtyard prop kit, Park Fontann furniture, audits, second-opinion reviews.
Astra: seam-report matching, yard_finder geometry, review of the seam spec and the graft diff. Never Codex: the Mac bake,
the graft, lane graph and traffic, accepting looks, the phone. Each run has a written brief with checks.

## Order

| Step | What | Who |
| --- | --- | --- |
| 1 | Heights fetch (NMT 1 m, NMPT 0.5 m) for the corner; prepare_demo keeps the corner and restriction relations; north ring fetch for the test piece; graft-proof tool | Codex fetch stages, Opus, Mac |
| 2 | Seam report, inventory, input audit for the test piece | Codex (Astra), Opus |
| 3 | Seam spec, portals/groups as a function, stamp rule, graft tool, roof anchor | Opus, Astra review |
| 4 | Tag passes, yard_finder, surface code, dry-run on the old map | Codex, Opus |
| 5 | Graft the test piece (Mac); gate 1 | Opus |
| 6 | Dress the test piece; gate before F looks | Codex kit, Opus |
| 7 | Escarpment gate 2 after TD-31 phase 1 | Opus |
| 8 | Edge: playable line, real backdrop near the corner first | Opus, Codex |
| 9 | Rest of the corner with the same tools; then buildings and landmarks | all |
| 10 | Game hooks: GPS, traffic, trams on Targowa, buses, crowds, jobs | Sonnet/Opus |

Defaults: the ZOO is a fenced park you drive past; Most Gdański's approach is cut at the edge; the Cytadela and the museum
are backdrop. F's yes is needed for the Mac bake and graft runs.
