# Petrol stations: plan (20 Dec 2026, Astra 6.3 plan + Opus review, scaled down)

Full plan: Astra's 56 KB plan and the Opus review live on the project mount (`codex/2026-12-20-petrol/`). This file keeps the decisions.

- 12 stations today (ledger: `docs/inventory/fuel_stations.json`), 9 ORLĄTKO, KÓŁECZKO, MUSZLA, BEZ PALIWA. Canopies drawn as plain `building=roof` ways are dropped by `tools/bake_osm.py`; canopy posts get no collision (`small_buildings.gd`).
- Scope (F, 20 Dec "ok"): shared kit (canopy on posts, pumps, price pylon, shop, night light) with a measured layout per site; full model-from-photos gate only for tier A (Sanguszki, 3 Maja, Solidarności 100, Stawki). About 15-22 agent-days. Claude models first; Gemini only after F rejects a version.
- Order: PR 1 ledger and denylist words (this one); PR 2 layout schema and check; PR 3 kit; PR 4 replacement and collision; pilot on Solidarności 100 (a typical site), then 3 Maja and Sanguszki; batches of two.
- Owner (built with the pilot, 22 Dec): the quiet landmarks part `game/scripts/landmarks/fuel.gd` builds the whole station, pumps and dressing too, from its row in `game/data/fuel_stations.json`. The first plan put pumps in a Place; they are in the landmark mesh instead, so they cost no draw call, bake into both city paths and fade with the canopy over the car. A new station = a measured row there, a spec in `docs/landmarks/specs/`, a `BUDGET` row; `check_fuel_stations.gd` checks it.
- No whole-extract commerce re-bake from this work: one joint re-bake with the chain-shops thread after #1745 merges. The Mac census run only logs why each fuel-tagged element was kept or dropped.
- Shell and BP stay out of the denylist for now: ordinary words and PKO BP; handled by cleaning real names out of building records at bake time.
- Not before build 23. Gameplay (refuelling, tankers) is a separate decision.

## Census run (read-only)
`python3 -I tools/fuel_census.py mazowieckie-latest.osm.pbf --out=build/fuel_census/census.json` (pyosmium; Mac slot, about 30 min, writes only that folder). Each fuel-tagged element is listed with its status (matches a POI, outside the map, or missed and why). The container cannot download the extract (Geofabrik and Overpass both close the connection).
