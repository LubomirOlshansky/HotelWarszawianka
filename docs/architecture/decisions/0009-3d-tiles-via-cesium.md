# ADR-0009: Building shape comes from Photorealistic 3D Tiles through Cesium ion, as reference only

- Status: accepted
- Date: 2026-11-28
- PRs: #1086 (render tool), #1168 (Cesium ion first)
- Area: pipeline
- Owner: tools/tiles3d/render.mjs; token in env `CESIUM_ION_TOKEN` (never in a file)
- Guards: `check_spec.py` rule S5 (a spec's Massing section holds the 3D check and volumes); repo rule: no Google imagery in tracked files, project files, PRs or posts

## Context
OSM outlines and LoD2 boxes gave wrong storeys, setbacks and roofs, and models from memory drifted.
Google's Map Tiles API served 3D Tiles from 2026-11-26, but from 2026-11-28 it returned 403 for our
key: Google's EEA terms block 3D and satellite tiles for a project whose billing address is in the
EEA once it is new or modified. Street View still works.

## Decision
- `render.mjs` renders orbit, top and face-ring views of a building or an area into `refs/` from
  Google's tiles through F's Cesium ion Community account first, Google's key only as a fallback.
- Renders are reference to look at: never exported, cached as meshes, traced, committed, put in
  project files or posted.
- Every building is checked against them for shape, whole block with its neighbours (ADR-0010).

## Consequences
- Cloud sessions need `api.cesium.com` and `assets.ion.cesium.com` allowed and the token secret.
- Community-tier limits apply; a lapse of the account stops shape checks (fall back to Street View,
  Mapillary, Panoramax, GUGiK open 3D).

## Revisit when
The Cesium account or Google's EEA terms change, or the city has its own open 3D source good enough.

## History
- 2026-11-26: tool with Google's key.
- 2026-11-28: Google 403 in the EEA; Cesium ion first.
- 2026-12-06: written (backfilled).
