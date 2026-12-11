# ADR-0029: On wet roads the street lamps' pools blend smooth and their streaks lead; dry nights keep the pixel bands

- Status: proposed (lands with #1441)
- Date: 2026-12-08
- PRs: #1441 (F's night reel, 2026-12-08)
- Area: graphics
- Owner: game/shaders/night.gdshaderinc (`lamp_pool`, its `soft` argument), game/shaders/ground.gdshader (the call and the wet streak)
- Guards: game/tools/check_deck_surface.gd (verify step `decksurface`): lamp_pool takes `soft`, ground passes the wetness, the wet pool dims and the streak brightens

## Context
The look loop (2026-10-28) made every lamp pool pixel light: four hard bands with a dithered seam.
On a dry night that reads as the game's style. F, filming a rainy 2 a.m. reel (2026-12-08): the
lamps light the road "in circles, one after another". On real wet asphalt the round pool almost
disappears and each lamp shows as a long streak towards the viewer.

## Decision
- `lamp_pool(xz, frag, soft)`: `soft` 0..1 blends the band level into a smooth falloff of the same
  light map value (`POOL_LEVELS.w * smoothstep(0.03, 1.0, s) * 0.8`), so pools run into each other.
- ground.gdshader passes `smoothstep(0.1, 0.6, wetness)`: dry roads keep the bands exactly.
- Wet, the pool's level drops by up to 45 % and the lamp streak (`lamp_reflection`) grows by up to
  90 % (look D of four rendered side by side for F; F picked "softer in the rain").
- Cost: no texture reads, no draw calls; a few arithmetic operations; shader budget 251/260.

Chosen against:
- Smooth pools on every night (look B always): loses the October pixel style F kept for dry nights.
- More reflection steps or more lamp taps: more bandwidth, and they catch thin bright things (the
  bridge stays) rather than fixing the pools (Codex review 2026-12-08).

## Consequences
- Rainy nights and their reels read as wet asphalt: soft light along the street, lamp streaks.
- Showers fade the pools between the two looks as the road dries (wetness lags the rain).
- The bands' code stays the dry path; a change to POOL_STEPS or POOL_LEVELS moves the wet top level too.

## Revisit when
F reviews the reel or the phone check 20zzwetpools1, or the rain gets a strength setting.

## History
- 2026-12-08: written (F picked "softer in the rain", then look D of four cloud renders).
- 2026-12-10: the ground's lamp pools (and the under-deck lamps') are smooth on every night, dry too (F: "smooth always"); dry pools use a fuller curve (sqrt), wet keeps the reel's. Guard: check_deck_surface.
- 2026-12-11: drop rings land on all wet road and paving, not only in standing water (they had vanished with the noise puddles); PR "Rain look v2". Guard: check_showers (rain drift), shader budget ground 243/260.
