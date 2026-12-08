# ADR-0032: A material id decoded with int() reaches the fragment through a flat varying

- Status: proposed (lands with this PR)
- Date: 2026-12-08
- PRs: (this PR)
- Area: graphics
- Owner: game/shaders/building.gdshader (`style_x`)
- Guards: check_shader_ids (verify step `shaderids`, with `--selftest` on the old lines), check_shader_budget

## Context
building.gdshader packs a mode and its parameter in UV2.x (M_GOLD 4, M_DIAL 5, M_LAMP 10, plus a
fraction; or a building's 0..1 style seed) and decodes it in the fragment with `int(style.x)` and
`fract(style.x)`. The value is the same on a triangle's three corners, so with the game's orthographic
camera the interpolated value was exact. A perspective camera (the castle's street-level shot for an X
reply, 8 Dec) divides by w per pixel: 5.0 came out as 4.9999995 on some pixels, int() read the mode
below, and the Clock Tower's dials speckled as polished steel (M_GOLD + 0.99) and the Bazyliszek's
lamp gold as attic stone. The speckle crawled as the camera moved. Codex (read-only review) named the
cause; the tests had already ruled out shadows, depth precision, the outline pass and the see-through
dither.

## Decision
- `varying flat float style_x` carries UV2.x unblended; every fragment read of the id or the seed uses
  it. `style` (smooth) stays for `style.y`, the wall top.
- Any shader that fills a varying from UV2 and passes it to int() declares it `flat`
  (check_shader_ids scans every shader under res://shaders).

## Consequences
- No cost on the phone (no control flow; building.gdshader stays at 403 of its 505 budget).
- A mesh that writes different UV2.x on a triangle's corners would now take the provoking vertex's
  value: every emitter writes one value a triangle (facade_kit.gd `_tri`, map_builder.gd).
- Any future perspective view (cinematics, photo mode) reads the same modes as the game camera.

## Revisit when
A shader needs a blended UV2.x on purpose (then give it a second channel, not the id's).

## History
- 2026-12-08: proposed (the castle street-level shot; Codex named the cause).
