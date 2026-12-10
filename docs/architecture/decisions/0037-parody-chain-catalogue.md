# ADR-0037: Real brands stay bake-side; the game knows chains only by parody id from one catalogue

- Status: proposed (lands with the living-city phase 2 PR)
- Date: 2026-12-10
- PRs: the living-city phase 2 PR (commerce bake, chain catalogue)
- Area: pipeline
- Owner: game/data/chains.json and game/scripts/chain_catalogue.gd (the catalogue); tools/chain_aliases.json and tools/bake_street_pois.py (`add_commerce`, the real-brand mapping)
- Guards: check_chain_fronts (every catalogue sign and gloss denylist-clean and in the pixel font and neon atlas; every baked `c` known to the catalogue for its kind), check_pois Q7 (ids, doors, types, chain ids, locker poses)

## Context
F asked for Warsaw's real high-street mix (the discounters, the frog corner shops, the bison bank,
the parcel lockers with cars on hazards) at the real places, and for counts per chain. The map
had no shop, food, bank or locker pois, the four chain styles lived as a const in storefronts.gd,
and every content rule says no real brand name may reach the screen. The Codex Sol review of the
living-city plan (2026-12-10) named one new owner for this: a parody-only catalogue.

## Decision
- The OSM brand, operator and name of a shop, café, restaurant, bank, ATM, filling station or
  parcel locker are mapped to a parody chain id at bake time only (`tools/chain_aliases.json`).
  Baked pois carry the id as `c`; no real name enters game/ or the shipped data.
- `game/data/chains.json` is the one list of invented chains: sign, English gloss, the commerce
  kinds it may stand for, fascia colour and interior, neon tube colour. Everything that draws or
  names a chain (storefronts.gd's chain fronts, later the lockers, the corner,
  plates, radio and jobs) asks `chain_catalogue.gd`. `chain_fronts.json` only places hand-picked
  fronts by id (overrides).
- A new chain is a catalogue row plus an alias row; its name passes warsaw-tone and the deny list.

## Consequences
- The catalogue is data the checks read in CI; a sign that does not fit the neon atlas or is
  denylisted fails `chainfronts`.
- A rename is one row; a brand that changes hands or name in OSM is one alias row, re-baked with
  `bake_street_pois.py --commerce`.
- The real-brand list is in the (private) repository's tools/, never in a build.

## Revisit when
A chain needs per-site variation the catalogue can't express (a flagship look), or the repository
becomes public (then the alias list moves out of the repository).

## History
- 2026-12-10: written with the commerce bake (living-city phase 2).
