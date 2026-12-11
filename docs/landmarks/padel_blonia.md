# Padel hall on the Błonia — PALETY PADEL (`padel_blonia`): log

Spec: [specs/padel_blonia.md](specs/padel_blonia.md). Code: `_find_padel_blonia`, `_build_padel_blonia`, `_pb_roof`, `_pb_long_wall`, `_pb_gable_wall`, `_pb_door`, `_pb_fence`, `_pb_sign` in `game/scripts/landmarks/praga.gd`.

- Built 2026-12-11 (L2, first build 1594 triangles at 96 m; after the 58 m refit 1298 triangles, budget 1550; 0 zfight, 0 degenerate, 0 badnormal, 0 float, 0 plain).
- Registered with no OSM outline (hall built 2026): zone polygon from the spec's four corners, `box` grown by 8 m to enclose the east mesh fence and north apron/sign, `SITE_AREAS` box added to `tools/bake_sectors.py`, `PALETY` and `PADEL` added to `neon_signs.gd` `LANDMARK_WORDS`, and real club names added to `game/data/brand_denylist.json`.
- Refit the same day (Claude, after Gemini's flagged conflict): length 96 m → 58 m and 19 → 18 bays (`PB_BAYS`), fence 24 posts / 8 spans, SITE_AREAS box shrunk; the spec's Massing records why.
- Massing (first build): 36 × 96 m rectangle on bearing 164°, concrete kerb grounded on lowest footprint terrain (`-0.6..+0.15 m`), walls to 5.5 m eave, symmetric 14° gable roof to 10.0 m ridge with 0.25 m overhang, eave fascia/gutter, and 18 roof membrane seams. Checked against `refs/rakiety/3dtiles/rakiety_top.png` and eight orbit views before facade work.
- Facades & ground: 19 equal bays with 20 aluminium portal legs per long wall (0.14 m proud of wall, 0.10 m proud of glazing), aluminium rail at 2.20–2.32 m, eave shade, two intermediate gable posts per gable end, 3.0 × 2.4 m north double door and 2.4 × 2.4 m west middle-bay double door, 96 m open dark green-black mesh fence 2 m east (39 terrain-grounded posts + 4 horizontal rails so glazing remains visible through it), 4 × 2 m north concrete apron, and 3.2 × 1.4 m dark navy sign board on two terrain-grounded posts with `M_LAMP` red racket arc and white `PALETY / PADEL` neon words.
- Night and hours (`Profile: glass_lantern`): continuous lower glazed band on all four sides and both double doors use `kit_lobby(..., closes = true)` (lit cool blue-white at dusk and evening, dark in dead of night after 24:00); `PALETY / PADEL` neon letters and `M_LAMP` red racket arc stay brightest at the north entrance.

What still differs from the spec / photos:
- Street View (2026-09, `E1UY h240/h260/h280`) shows the finished hall open to the south (~58 m, 18 bays visible) rather than the full 96 m frame of the older 3D Tiles (`rakiety_top.png`): fixed in the refit, the model is now 58 m with 18 bays.
- North and south gable photos in `refs/rakiety/photos/` are obstructed by trees or face away from the gable ends, and no 2026 photo exists for the west wall; north door, north sign board, gable posts, and west wall symmetry follow the spec.
- East mesh fence uses open posts and four horizontal rails (no solid wire fill) so the lower court glazing stays visible by day and night within the 1800-triangle budget.
- Subtle vertical dark rain-downpipe pairs along the east wall in `E1UY h260` are omitted at L2.
- Membrane upper wall glow ("membrane glows evenly from inside") is not a separate shader mode yet and waits for Part B if desired; night identity is carried by the bright lower glazed band (`kit_lobby(..., closes = true)`) and the neon sign.
