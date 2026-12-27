# ADR-0049: Street furniture comes from one catalogue and one factory, with declared head sockets

- Status: proposed (lands with #1806)
- Date: 2026-12-21
- PRs: #1806
- Area: graphics
- Owner: game/data/street_furniture.json (kinds, sockets, budgets) and game/scripts/furniture_models.gd (`make`, `head_sockets`, `validate_catalogue`); MapBuilder places them in its existing per-tile MultiMesh batches
- Guards: verify step `furniture` (tools/check_furniture.py: catalogue schema, a factory per kind, budgets; game/tools/check_furniture.gd: one emissive region per declared socket within 0.25 m, facing, triangle budget, the city batch's material, caster membership and halo/wet positions = transform x socket)

## Context
Lamp meshes were private functions inside map_builder.gd, and every consumer (halos, wet streaks,
the light bake) hard-coded the head position (1.2, 6.85, 0). Changing a lamp's shape meant finding
every copy. The street furniture plan (Astra 6.3, reviewed by Opus) adds new lamps, signs and stop
equipment by street class.

## Decision
- Every street furniture kind is a catalogue row with its factory name, head sockets, facing and
  triangle budget; its mesh comes only from FurnitureModels.
- Anything that needs a lamp's head (halo, wet streak, light pool, placement resolver) asks
  `head_sockets(kind)`; nothing hard-codes a head position.
- A new kind reuses the fixture material and an existing batch kind; a new draw call needs its
  own budget line in the PR.

## Consequences
- Legacy lamps moved out of map_builder.gd unchanged (mesh hashes equal to main).
- Until the PR 3 resolver lands, the light bake's pool keeps the 1.2 m arm while halos sit at the
  LED head (1.6 m): pool and halo are 0.4 m apart along the arm.

## Revisit when
Furniture placement records (plan §8.2) carry their own resolved heads for the whole city.

## History
- 2026-12-21: written with the new LED lamp (street furniture PR 2).
