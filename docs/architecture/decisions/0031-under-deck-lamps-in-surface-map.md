# ADR-0031: The lamps under a viaduct live in the surface map's G byte, read only under a deck

- Status: proposed (lands with #1444)
- Date: 2026-12-08
- PRs: #1444
- Area: graphics
- Owner: tools/bake_lights.py (`under_deck_lamps`, `under_deck_light`, `UNDER_*`), tools/bake_water.py (G on dry ground under a deck), game/shaders/ground.gdshader (`under_lamps`), game/shaders/night.gdshaderinc (`pool_bands`)
- Guards: check_water (the river's flow and the water test keep R and the river's G), check_shader_budget, check_night_sync

## Context
The lamp-light map (`lights.bin`) is flat: one value a metre. Under a bridge deck its pixels hold the
deck's own lamps, on top, so the ground shader gives the ground under a deck almost none of them
(`under_deck`, x 0.05) and every street under a viaduct was a black hole at night: Kruczkowskiego
under the Al. Jerozolimskie viaduct (night-drive reel n25/n26), Solec, the boulevards under Most
Poniatowskiego. Two values a pixel were needed, without a new texture (one more sampler and memory
per loaded sector on the phone) or lights (draw calls).

## Decision
- `bake_lights.py` finds the stretches of ground streets (no bridge, deck or tunnel way) with a deck's
  road more than `UNDER_AIR` (4 m) over them and hangs a lamp every `UNDER_SPACING` (12 m) under the
  slab: pools only, no post, nothing in `lights.bin`'s trailer.
- `bake_water.py` writes their pools into the surface map's G byte (`water.bin`, 2 m texels) on dry
  ground under a deck, two texels clear of any water. G is the river's flow and is read only on the
  river; R (the shore distance, never 0 on water) stays the water test.
- `ground.gdshader` under a deck takes its pool from that G (through `pool_bands`, the same bands as
  every lamp pool) instead of the light map; where the filter reaches a water texel (R > 0) it takes
  none.

## Consequences
- A change to the decks or the streets under them re-runs `bake_water.py` and the prebuilt city (the
  surface map is in the sectors' slices).
- In the rain the wet-road dimming (`pool.a *= 1.0 - 0.45 * wetness`, ADR-0029) also dims the pools under a deck,
  though the ground under a slab stays dry: a small shading difference, left unguarded because
  ground.gdshader is at its 260-instruction budget.
- G means two things by place: a reader of G off the river must check R and the deck height first.

## Revisit when
Something else needs a value on dry ground in the surface map, or the ground under decks needs
light from more than street lamps (then a third light-map channel, measured on the phone).

## History
- 2026-12-08: written with #1444.
