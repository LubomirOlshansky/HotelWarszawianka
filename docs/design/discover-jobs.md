# Discover jobs: send jobs to new, best-built places

F, 2026-12-10: kebab stands only where the city is well built, no 4 km slogs, and a memory of
where the player has driven, so the next kebab order or ŁUBER ride goes somewhere new and good to
look at. Plan doc: https://claude.ai/artifact/19hWkLc8j6DUn47t26hkhn (F chose "build all 5 PRs").

This is the "where" rule inside the one-offer model (one slot, one job, CO TERAZ?): it lives in
`jobs.gd` (`_pick_address`, which both the kebab orders and ŁUBER call) and adds no offer path.

## How "well built" was measured

Every one of the 1,490 sites the game builds (`game/tools/export_sites.gd --list`), models and
towers weighted 1, street-block skins less, plus the 79 notebook places, on a 100 m grid; a road
counts as well built where it runs within 35 m of a model or tower. A stand's score is half the
share of well-built road within 1.2 km by road, half the detail of its own square. Stands scoring
under 0.6 close; a named stand (U Zdzicha) and the Zagłębie pavilions stay open.

## The five PRs

| # | What | State |
| --- | --- | --- |
| 1 | `game/data/kebab_stands.json`: 23 map stands closed (shop kept, no ring, no map mark, no orders), 3 new stands (Senatorska, Plac Trzech Krzyży, Wilcza); a döner icon for the stands on both maps, shown on the full map at every zoom | #1489 |
| 2 | `job_places.gd`: a built-street score per road piece, worked out at load from `landmark_info`; `_pick_address` (kebab and ŁUBER) takes one of the best 5 of 12 fitting doors by the way's well-built share and the door's detail; kebab 600-1,800 m, across the river max 2,200 m (so only from stands near a bridge) | PR 2 |
| 3 | `seen` in the save: a bit per 100 m square over a fixed 64 x 48 frame (job_places.gd SEEN_*, 384 bytes), set by the districts timer for the car and the heli below 60 m; old saves start with the squares of their notebook places | PR 3 |
| 4 | The pick (job_places.gd `score`): 0.35 built share + 0.45 x novelty x the share of the way's squares not visited + 0.1 the door's detail + 0.1 a notebook place not found yet within 150 m of the door; the novelty fades as the well-built squares get seen; one of the best 5 of 12. The order card says when a "?" is near the door. ŁUBER uses the same pick; its bands stay (no ride was over 2.5 km, and check_ride_play's hand-made rides are tied to them), no long fare | this PR |
| 5 | CO TERAZ? ranks its suggestion by the same score ("nowe miejsce") | after the one-offer PR 5 |

## Measured before the build (simulation on the lane graph, 40 players x 15 orders)

| | today | new rule |
| --- | --- | --- |
| kebab median trip | 1.0 km | 1.25 km |
| kebab orders over 2.5 km | 16 % | 0 % |
| drive past modelled buildings (kebab) | 31 % | 84 % |
| drive on streets not driven before | 58 % | 77 % |
| notebook places passed in 15 orders | 5 | 24 |
| drive past modelled buildings (ŁUBER) | 54 % | 83 % |

## Reopening a stand

Delete its line from `closed` once its area is modelled. `check_delivery.gd` fails on a `closed`
line that matches no map stand, so a re-bake that moves a stand shows up.

## Where a stand stands (F, 2026-12-22)

F: the booths "generically scattered" over the city look odd; build them into houses. The map's kebab
pois are real shops, and nearly all of them lie inside a real building; the game drew a 3 m kiosk with a roof
board on the kerb outside it. Now:

- **A front in its house** (`game/data/chain_stores.json`, chain `kebab`): the same pipeline as the chain
  stores (`tools/chain_stores.py` + `front_walls.gd`), drawn by `map_builder.gd` in the sector's one
  `ChainFronts` mesh. Name and look of each stand: `game/data/chain_cards/kebab.json`; the six
  looks: `front_kit.gd` `KEBAB_LOOKS`. `at` in a card names the house when the poi stands in a yard.
- **A booth** (`front_kit.gd` `kebab_booth`, drawn and solid in `jobs.gd`) only where the real one stands free:
  the Śródmieście station's stairs, the WKD stairs at Ochota, the tram stop under Rondo Czterdziestolatka and Rondo
  Waszyngtona. Where a house's ground floor is set back under its upper floors, the card's `unit` builds the shop out to the street line.
- **`gone`** in `kebab_stands.json`: two pois in the open with no shop near. They stay in the stand list,
  because best times are saved by a stand's number.

The driving camera looks along the street, so a shop front is seen edge-on: the sign out over the pavement
(`KEBAB_BLADE`, 2.9 m, the spit and KEBAB on both faces) is what a driver reads.

The ring on the road, the lane and the order stay where they were; only the shop moved. `check_delivery`
(fronts) fails on an unnamed kiosk, a front that turns its back on its ring, a repeated name, or two neighbours that
look the same.
