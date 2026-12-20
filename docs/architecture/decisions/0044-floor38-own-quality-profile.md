# ADR-0044: Floor 38 (Circle Back) has its own quality profile per tier, separate from the city budget

- Status: proposed (lands with #1757)
- Date: 2026-12-20
- PRs: #1757
- Area: graphics
- Owner: game/scripts/tiers.gd (`FLOOR38`, `floor38()`, `floor38_scale()`); applied by chair3d/floor.gd and lobby_room.gd before the lobby builds its lights
- Guards: verify step `tiers` (check_tiers.gd `_check_floor38`: the table, the pixel cap, Max = Ultra, and High/Ultra never cap the 3D scale on a phone screen); verify step `chair3dflow` (check_chair3d_flow.gd `_profiles`: the floor's viewport, sun and lights match the profile on every tier)

## Context
The Circle Back chair race renders in its own SubViewport. The city's per-tier budget (pixel image,
shadow map, overrides) does not describe it, and before this record the floor drew the same scene
on every tier (MSAA 2x, 22 m two-split shadow, full scale). Only High and up are offered the 3D
race (`chair_race.gd offers_3d`), so Low and Medium phones get the 2D race. To ever offer 3D on
Low/Medium Android (A56, Nothing) the floor needs a lighter profile that can be benched.

## Decision
- One table in `tiers.gd`, `FLOOR38`, gives floor 38 its 3D scale, pixel cap, MSAA, sun shadow,
  lobby lights, rider detail ranges, lobby staff and office detail per tier. Max uses Ultra.
- Low: scale .75, no MSAA, no shadow, closer LOD, simple skyline. Medium: scale .85, one 12 m split.
- High and Ultra keep the shipped look (full scale, MSAA 2x, 22 m two splits) until phone benches
  show a pixel cap is worth it.
- The profile is applied before the lobby builds lights and again on rematch and return from
  the promotion; visibility, calm and quality stay independent.
- The public gate stays High+; Low/Medium run only with the `--tier` test flag until benches pass.

## Consequences
- Floor 38 quality is tuned in one place; the city tiers can change without touching it.
- Low/Medium need their own phone benches before `offers_3d` opens to them.

## Revisit when
A56 and Nothing benches of Low/Medium meet the plan's targets (Low 30 fps p95 35 ms, Medium 60 fps
p95 18.2 ms, under 450 draws), or High needs a pixel cap on a measured phone.

## History
- 2026-12-20: proposed with #1757 (Circle Back polish Round 1); High/Ultra kept at the shipped look after the audit asked.
