# ADR-0030: Lit shop fronts come from the lamp-light map; chain fronts are one MultiMesh a sector

- Status: proposed (lands with this PR)
- Date: 2026-12-08
- PRs: this PR
- Area: graphics
- Owner: tools/bake_lights.py (`SHOP_STREETS`, `shop_fronts`), game/shaders/building.gdshader (`SHOP_FRONT_ON`, `sf` in `facade` and `house_facade`), game/scripts/storefronts.gd (chain fronts from game/data/chain_fronts.json), game/shaders/actor.gdshader (parts 11-14)
- Guards: check_chain_fronts (names against the brand deny list, spacing, keys), check_shader_budget (building.gdshader stays under the Adreno budget), check_night_sync

## Context
At night Marszałkowska and the Aleje read only by their street lamps: the ground floors were as
dark as side streets (night-drive reel, F 2026-12-07). F also asked for the bright chain-store
fronts (drugstores, cheap-stuff stores, clothing ground floors) that light Warsaw's high streets.
The phone's frame grows with draw calls (iPhone 11 floor, A56 GPU-bound), so new lights or
per-shop nodes were out.

## Decision
- The shop windows' warm spill on the pavement is baked into the warm channel of `lights.bin`
  along the named high streets (`SHOP_STREETS`: 6.5 m units, a stable hash lights a share), at a
  level over what street lamps alone reach at a facade.
- `building.gdshader` reads the light map once a fragment (the read the lamp wash already did) and
  where the warm level passes `SHOP_FRONT_ON` the ground floor shows every axis as a lit, warmer
  shop window, and the wash above the ground floor keeps a dim lamp's level (no glowing upper floors).
- Parody chain fronts (ROSOMAK, HEJ BEJBE, PO GROSZU, SZAFISKO) are data (`chain_fronts.json`),
  placed at runtime by storefronts.gd's wall ray on both city paths: one shared mesh in one
  MultiMesh a sector (+1 draw call where any stand), letters as rows in the sector's Neon
  MultiMesh (+0). Their parts hide when the wall faces away from the camera (the ghost cut showed
  their backs).

## Consequences
- A change to the high streets' list or the spill level re-runs `bake_lights.py` and the prebuilt
  city (the light map is in the sectors' slices).
- Another light-map painter (MDM's arcades, #1442) shares the warm channel: keep its level under
  `SHOP_FRONT_ON` or it turns its walls into shop fronts.

## Revisit when
The phone checks show the extra light-map level wash out the lamp pools, or a street needs real
shop names (then the chain fronts' data grows, not the shader).

## History
- 2026-12-08: written with this PR.
