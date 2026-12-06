# ADR-0017: Walls and fences use the panels look; Android's prebuilt city is baked with the typed look

- Status: accepted
- Date: 2026-12-05
- PRs: #1368 (panels default); W2-W10a of the walls plan
- Area: graphics
- Owner: game/data/object_palette.json, game/scripts/city_barriers.gd, game/scripts/gpu_quirks.gd, tools/export_android.sh
- Guards: check_barrier_look (DEFAULT_LOOK panels), check_solids (TOTAL_TYPED), `sectorweight`, `workerbuild` (the GPU name is read on the main thread, ADR-0005)

## Context
The true-to-life walls (bar fences, mesh panels, railings, hedges, walls with feet and caps, gates,
graffiti) were built but waited behind `barrier_look` classic. F said "switch it on" on 2026-12-05.
Old Adreno 6xx needs the cheaper typed look, and a prebuilt city carries the look it was baked in.

## Decision
- `panels` is the default; `classic` stays as the fallback (`--barriers=classic`) until the new look
  has shipped in two builds.
- `export_android.sh` bakes Android's prebuilt city with `--barriers=typed`; iOS gets panels.
  `--skip-city` reuses whatever bake is there, so re-bake typed first.

## Consequences
- +128 nodes and pieces in the recorded sector weights; the boot run allows 23 load tokens, not 21.
- A fence by the car shows inside the see-through hole (panel.gdshader is not holed): F to judge on the phone.

## Revisit when
The look has shipped in two builds (then classic can go), or Android phones that can draw panels
are separated from those that cannot.

## History
- 2026-12-05: panels on. 2026-12-06: written (backfilled).
