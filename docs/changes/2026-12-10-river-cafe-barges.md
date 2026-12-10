- River Cafe below the Śląsko-Dąbrowski bridge is no longer a 14 m house in the Vistula: it is two white riverboats moored side by side, Kaskada has one hull again, and the floating sauna in the Praga harbour sits on a hull.

## Backlog
- fixed (build 20 map row M5): River Cafe (`buildings[13508]`, a mapped `boat`) was missing from the barge list (`river.gd BARGE_NAMES`) and fell back to the generic 14 m building; now site `barka_rzeczna` "Rzeczna Kawka", two hulls cut from its one outline (`_barge_split`: an outline wider than 13 m is cut at two corners into two hulls).
- fixed (build 20 hunt C17): Kaskada's outline held two whole boats (the old guessed `kaskada` vessel and the concert barge `barka_kaskada`); the old site, its builder and its card are gone, spec kaskada.md marked retired.
- fixed (build 20 hunt C21): Sauna Wisła (a 3.6 m `pavilion` on the water) is a houseboat hull and cabin. The sectored city reads sites from `index.json site_parts`, which only carried kind `boat`/`houseboat`, so `tools/bake_sectors.py` now also carries it by name (SITE_BUILDING_NAMES).
- guard: check_sites `boats`: every `boat`/`houseboat` outline and the sauna lie in a barge or houseboat site, are in `site_parts` when the derived index is present, River Cafe is two hulls, the old `kaskada` site stays gone (red on main: 4 problems).
- found: a building mapped on the water with any other name would still fall back to a building; the check names the boat kinds only.
- phone check: none needed beyond the usual look; the barges add no material or draw call (same barge builder).

## Roadmap
- v1.0 checklist: "Beta feedback build 20 fixes" (map row M5 of /mnt/project-files/build20-feedback/PLAN.md v3)

## Decisions
- none: applies the existing barge pattern (spec barki.md, `_find_barges`) to one more boat; ADR-0034 status set to accepted now that #1451 merged.
