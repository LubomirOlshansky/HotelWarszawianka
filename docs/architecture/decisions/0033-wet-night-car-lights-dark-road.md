# ADR-0033: Wet nights: every car's headlights blend soft on wet asphalt, every car's tail lamps cast short red streaks, and the wet road mirrors mainly in puddles

- Status: proposed (lands with #1448)
- Date: 2026-12-10
- PRs: #1448 (F's night reel, look samples of 2026-12-08)
- Area: graphics
- Owner: game/shaders/glow.gdshader (`player_beams`, `braking`, `soft_fan`), game/scripts/models.gd (`headlight_pools`, `_tail_streaks`, `_streak_pair`), game/scripts/car.gd (`_apply_brake_lights`), game/scripts/traffic.gd (beam MultiMesh), game/shaders/ground.gdshader and post.gdshader (puddles, lamp streaks)
- Guards: game/tools/check_shader_budget.gd (ground 251/260, glow under 320), game/tools/check_deck_surface.gd (no puddles or mirrors on decks, ADR-0029 pools)

## Context
F's 2 a.m. rainy reel (2026-12-07/08). Astra ranked the wet-night ideas by vibe per cost; eight
looks (L0-L7) were rendered side by side on the Mac. Every car threw the same flat, ringed fan;
the wet road read as lacquer, brighter than the lamps; the road's lamp streaks drifted while the
car stood still.

## Decision
- Headlight fans (player and traffic, the same mesh family and material): two near lobes merging
  into the beam 5-7 m ahead; on wet roads the three hard bands blend to smooth vertex alpha.
- The player's two tail lamps cast red streaks on the wet road on the existing beam surface:
  0.7 m cruising, 1.6 m braking (F picked "A" over 3.6 m and 1.0 m), tail emission 3 -> 5
  braking. Traffic gets the same two streaks (one mesh path, `twin`), always at cruising length:
  its beams are one MultiMesh per kind, so there is no per-car brake state (F, 2026-12-10: the
  round red blob behind other cars read as "rear lights only on our car").
- The wet road (L6, F's pick): damp asphalt mirrors 0.1 (was 0.3), puddles 0.55 (was 0.4) and a
  little larger; the lamp streak floor drops to 0.05 and is weighted to puddles.
- The road's lamp streaks hold still in world space; river shimmer at half speed; drizzle admits
  about 1 in 5 drop rings at rain 0.2, all at 1.0.
- `--wet-hold=AMOUNT,WET` pins the weather for reel takes (no look change without it).
- Cost: no lights, draw calls, triangles or fragment texture reads; budgets unchanged.

Chosen against:
- Orange sodium street lamps (L7): F kept the warm-white LED of 2026-11-29 (night plan C2).
- A real light per car, bloom, more reflection steps: cost for little vibe (Astra review).

## Consequences
- Rainy nights read darker, with light where puddles and cars are; dry nights are unchanged
  except the river's slower shimmer and the still road streaks.
- Traffic beams and the player's share one material: a change to glow.gdshader's beam path moves
  both (the instance flags tell them apart).

## Revisit when
The phone bench of this look (phone-perf thread) shows a cost, or the phone check 20zzwetcars1
says the brake streaks or puddles read wrong at the phone's size.

## History
- 2026-12-10: written (F picked L6 and brake length A; all cars soft from the 2026-12-08 sheet).
- 2026-12-10: traffic gets the tail streaks too (F on the reel takes); guard game/tools/check_tail_streaks.gd (verify step `tailstreaks`).
- 2026-12-10: every car's headlight fan is smooth on every night, dry too (F: "always, not only in rain"); the tail streaks stay wet-only. Guard: check_tail_streaks.
