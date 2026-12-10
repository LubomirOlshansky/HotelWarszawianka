- River Cafe below the Śląsko-Dąbrowski bridge is no longer a 14 m house in the Vistula: it is two white riverboats moored side by side, Kaskada has one hull again, and the floating sauna in the Praga harbour sits on a hull. At Warszawa Ochota no overhead-wire portal runs through the hall's roof any more, and the WARSZAWA OCHOTA letters are on the hall's glass front instead of over the rails.

## Backlog
- fixed (build 20 map row M5): River Cafe (`buildings[13508]`, a mapped `boat`) was missing from the barge list (`river.gd BARGE_NAMES`) and fell back to the generic 14 m building; now site `barka_rzeczna` "Rzeczna Kawka", two hulls cut from its one outline (`_barge_split`: an outline wider than 13 m is cut at two corners into two hulls).
- fixed (build 20 hunt C17): Kaskada's outline held two whole boats (the old guessed `kaskada` vessel and the concert barge `barka_kaskada`); the old site, its builder and its card are gone, spec kaskada.md marked retired.
- fixed (build 20 hunt C21): Sauna Wisła (a 3.6 m `pavilion` on the water) is a houseboat hull and cabin. The sectored city reads sites from `index.json site_parts`, which only carried kind `boat`/`houseboat`, so `tools/bake_sectors.py` now also carries it by name (SITE_BUILDING_NAMES).
- guard: check_sites `boats`: every `boat`/`houseboat` outline and the sauna lie in a barge or houseboat site, are in `site_parts` when the derived index is present, River Cafe is two hulls, the old `kaskada` site stays gone (red on main: 4 problems).
- fixed (build 20 map row M2): a catenary portal's lattice beam ran through Ochota's hall (and one through the kiosk roof at Plac Zawiszy, -2363,951), because `_place_gantry` only tested the legs; `map_builder.beam_hit` now tests the beam against landmark models on ground under it and the roof grid, and such a portal is not built (the wire hangs from the roof, as under a deck). 342 -> 338 mast feet.
- guard: check_rail_network MAST why 4: a gantry beam through a roof is a hard problem whatever the baseline (red on main: 2 problems).
- fixed (build 20 map row M2): the WARSZAWA OCHOTA letters stood on a frame on the deck along the tracks; they are now on the hall's camera-facing glass wall (spec ochota.md).
- found: Ochota's deck and hall sit at track level under the Aleje's retaining wall (the street is higher); the bank and platforms are the railway thread's (PLAN T6 split).
- found: a building mapped on the water with any other name would still fall back to a building; the check names the boat kinds only.
- phone check: 21zzbarges1 (the two hulls from the river and the heli, the sauna houseboat, the Ochota hall without a gantry through it).

## Roadmap
- v1.0 checklist: "Beta feedback build 20 fixes" (map rows M5 and M2 of /mnt/project-files/build20-feedback/PLAN.md v3)

## Decisions
- none: applies the existing barge pattern and the existing mast rules (railway step 1, `_under_deck`) to the beam (spec barki.md, `_find_barges`) to one more boat; ADR-0034 status set to accepted now that #1451 merged.

## Specs

barki.md and kaskada.md stay as they are: both are on the pre-rule legacy lists (S5-S7), and
touching them needs their full 3D, night and sides sections first. For the record: River Cafe is
site `barka_rzeczna` "Rzeczna Kawka", two white riverboats split from one outline by
`_barge_split` (35 x 8.4 m and 55 x 8.8 m, BARGE_ONE_W 13 m) per Mapillary 2007 and 2020; Sauna
Wisła joins `houseboats` by name (river.gd SAUNA_NAME, bake_sectors.py SITE_BUILDING_NAMES); the
guessed `kaskada` vessel (kaskada.md) is retired, `barka_kaskada` is the one built there.
