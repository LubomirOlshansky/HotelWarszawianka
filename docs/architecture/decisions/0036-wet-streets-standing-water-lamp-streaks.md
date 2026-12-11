# ADR-0036: Wet streets: standing water lives in the surface map, and street lamps' streaks are cards at their mirror points

- Status: proposed (lands with #1460)
- Date: 2026-12-10
- PRs: #1460 (F, 2026-12-10: "real build of option 3", after the option sheets and drive videos)
- Area: graphics
- Owner: tools/bake_water.py (`standing_water`, surface map G byte), game/shaders/city_maps.gdshaderinc (`city_standing_water`), game/shaders/ground.gdshader and post.gdshader (dark wet street, water only where the map holds it), game/scripts/wet_streaks.gd + game/shaders/wet_streaks.gdshader (the streaks), game/scripts/map_builder.gd (`_wet_lamp_records`, sector meta `wet_lamps`)
- Guards: game/tools/check_wet_streaks.gd (verify step `wetstreaks`), game/tools/check_deck_surface.gd (land mask, no noise puddles, no lamp_reflection), tools/check_ground.py G4, game/tools/check_shader_budget.gd

## Context
F disliked the wet ground at night: cream blobs that "barely read as wet". The cause was
ground.gdshader's `lamp_reflection`: an offset copy of the whole baked lamp light map, multiplied
up in value-noise puddles that sat anywhere, uncapped warm white. The research doc
(https://claude.ai/artifact/EUwMA1ZjrAGDEBKchoggSr) ranked four options; F saw sheets and drive
videos and asked for option 3 (true streaks), Astra critiqued the plan.

## Decision
- Standing water is data, not noise: bake_water.py writes it into the surface map's G byte where
  the river flow is 0 (broken gutter strips along the road's edges, a few dips on road and
  paving), never within 6 m of a deck or water (the G byte under decks stays ADR-0031's lamps).
  `city_standing_water(surf, wet)` grows the wet part as the wetness rises; ground and post read
  only that.
- The wet street goes darker and only the standing water mirrors (post SSR); the old offset light
  map term is gone.
- Each street lamp head near the view gets one flat card in one shared MultiMesh (one draw call),
  placed by the shader at the lamp's mirror point for the camera (foot - h * f.xz / -f.y),
  stretched towards the camera, broken by noise, drawn only on wet road and paving (not water,
  not a deck), strongest over standing water, fading in with wetness and lights_on. The lamp list
  is baked per sector from map_builder's real heads (tile owner only), saved with the prebuilt
  scene, so both city paths read the same list. Cap per tier: Low 64, Medium 160, else 256.
- Amends ADR-0031 (G byte holds standing water off the decks) and supersedes the land streak and
  noise puddle parts of ADR-0029 and ADR-0033 (car lights unchanged).

Chosen against:
- Keep the offset light map, tuned (option 0/1 of the doc): the shape is wrong at any tuning.
- Planar reflection or a second camera: a full extra scene pass on the phone.
- Signals and neon streaks now: a second PR once this one is seen on the phone.

## Consequences
- A light path a wall blocks still draws a streak (no visibility test); acceptable at the game's
  pitch, noted for later.
- Re-baking water.bin changes the puddle pattern for every bake.
- One more draw call on wet nights only (hidden otherwise).

## Revisit when
The phone check 20zzwetstreaks1 or a bench shows a cost or a wrong read, or signals/neon join.

## History
- 2026-12-10: written.
- 2026-12-11: fewer puddles (city_standing_water threshold mix(0.9, 0.62, smoothstep(0.4, 1.0, wet)), was mix(0.8, 0.36, smoothstep(0.25, 0.9, wet))) and the streaks weigh standing water 0.8 + 0.2 pool (was 0.4 + 0.6): the reflections lie on the whole wet asphalt (F, with reference photos); PR "Rain look v2".
- 2026-12-11: rain mist in post.gdshader (fog uniform, weather.gd), off at Low by Tiers "mist"; phone bench owed (21zzrainmist).
- 2026-12-11: the mist is off by default (F: reels first); DEV Mgła · Mist or --fog= turns it on.
