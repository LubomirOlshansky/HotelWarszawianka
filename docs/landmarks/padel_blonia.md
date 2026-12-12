# Padel hall on the Błonia — PALETY PADEL (`padel_blonia`): log

Spec: [specs/padel_blonia.md](specs/padel_blonia.md). Code: `_find_padel_blonia`, `_build_padel_blonia`, `_pb_roof`, `_pb_long_wall`, `_pb_gable_wall`, `_pb_door`, `_pb_fence`, `_pb_clubhouse`, `_pb_kiosk` in `game/scripts/landmarks/praga.gd`.

- Pass 1 (2026-12-11): Built 36 × 96 m (19-bay) hall from the older 3D Tiles bare frame; flagged the conflict that Street View 2026-09 (`E1UY h240/h260`) showed an 18-bay (~58 m) finished hall open to the south.
- Shortening pass (2026-12-11, Claude): Shortened footprint to 36 × 58 m (`PB_BAYS := 18`, 24 fence posts / 8 spans, budget 1550, 1298 tris) and re-baked sectors.
- Close-photo refit (2026-12-11, from new Street View 2026-09 photos `44cq h096`, `53nu h131`, `KkLF h032` and June 2026 court photos `3N5U h190`, `Ha5Y h211`):
  - **Pitch & heights:** Raised eave to `6.0 m` and ridge to `12.8 m` (`20.7°` pitch on the kept 36 m width, matching `22.8°` on `53nu h131` and `20.5°` on `KkLF h032`).
  - **Wall bands (`44cq h096`):** Matched the measured ~45 % / ~55 % split (`0.12–0.24 m` white bottom PVC skirt, `0.24–2.70 m` clear lower glazing with cobalt-blue court turf `#2f63b8`, `2.66–2.88 m` bright-white horizontal valance hem, `2.88–6.00 m` white upper membrane, crisp white roof fascia). Removed the invented protruding framed west door.
  - **Gables (`53nu h131`, `KkLF h032`):** Upgraded both gable ends from 3 panels (2 posts) to 6 equal bays (5 intermediate posts, including the full-height centre ridge post). Shifted the north double entrance door to bay 2 from the NE corner (matching `53nu h131`).
  - **South navy clubhouse (`_pb_clubhouse`, `KkLF h032`):** Replaced the invented freestanding north sign board with the 24.0 × 5.0 × 3.2 m flat-roofed dark navy modular clubhouse along the south gable (starting 3.5 m east of SW corner), grounded on its own terrain sample with collision, container bay seams, three pale-grey south-wall AC condensers, an east-end south service door, a lit east reception window, and the west-facing indigo sign panel (`KORTY DO PADLA` + `PALETY / PADEL` neon words, white QR/info block, and `M_LAMP` red racket arc).
  - **NW red-and-white kiosk (`_pb_kiosk`, `53nu h131`):** Added the 3.0 × 3.0 × 2.65 m modular kiosk container 4.5 m east of NW and 5.2 m north of the north gable, grounded on its own terrain sample with collision, thick signal-red outer steel frame (`#b82927`), recessed off-white panels (`#d8dad6`), north window, and west service/ticket window (both closing lit at night).
  - **Budget & box:** `site["box"]` grown to `10.0 m`, `SITE_AREAS` updated to `(1635.0, -964.0, 1707.0, -877.0)`, sectors re-baked. Total **1,366 / 1,550 triangles** (0 zfight, 0 degenerate, 0 badnormal, 0 float, 0 plain).

What still differs from the photos:
- The hall footprint keeps the spec's 36 m width (from the older 3D Tiles frame), whereas the finished 2026-09 hall may be narrower (~25 m) while keeping the measured ~21° gable pitch and 58 m length.
- West wall rolled-up wavy clear PVC curtains (`44cq h096`) are represented by the continuous bright-white horizontal valance band at 2.66–2.88 m at L2.
- East mesh fence uses open posts and four horizontal rails (no solid wire fill) so the lower court glazing stays visible by day and night within the 1,550-triangle budget.
- Subtle vertical dark rain-downpipe pairs along the east wall (`E1UY h260`) and the tiny triangular gable apex vents (`53nu h131`, `KkLF h032`) are omitted at L2.
- Upper membrane interior glow waits for Part B if added to the shader; night identity is carried by `kit_lobby(..., closes = true)` around all four sides, the kiosk and clubhouse windows, and the west clubhouse neon sign.
