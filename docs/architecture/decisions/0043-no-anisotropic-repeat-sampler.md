# ADR-0043: No texture is sampled anisotropic and repeating at once (the A13's 16 samplers)

- Status: proposed (lands with #1695)
- Date: 2026-12-19
- PRs: #1695
- Area: graphics
- Owner: game/shaders (every `sampler2D` uniform's hints) and the code that builds BaseMaterial3D materials (`texture_filter` with `texture_repeat`)
- Guards: verify step `shaderbudget` (check_shader_budget.gd `aniso_repeat`: a spatial shader uniform with an anisotropic filter and `repeat_enable` fails); verify step `padel3dflow` (check_padel3d_flow.gd walks the built court: a BaseMaterial3D with an anisotropic filter and `texture_repeat` fails, and a clamped texture with UVs past 0..1 fails). Both proven by putting the old setting back.

## Context
On 2026-12-18 3D padel's court and signs drew black on the iPhone 11. Its GPU (A13, Apple6, Metal
without argument buffers) has 16 sampler slots in a shader stage. Godot 4.7.2 keeps its default
samplers in fixed slots and puts the anisotropic repeat sampler at 17, so Metal refuses to build
any pipeline that samples a texture anisotropic and repeating ("Compiler failed to build
request"); the iOS lazy shader library prints no reason, and the surface draws black. A probe
scene on the phone, one setting at a time: shadows, MSAA 2x, anisotropy 4x, the environment, an
omni light, a repeating texture, the athletes and the crowd all built; only anisotropic + repeat
failed (the turf shader and a sign material), and the same with clamp passed. Measured on the
iPhone 11 after the fix: 0 pipeline failures in both halls (19 and 14 before), 59.3 and 59.5 fps.
Newer phones (A14 and up, argument buffers) are not hit, so the Mac and the iPhone 16 never show it.
Upstream: godot#121404 (4.7.3 and 4.8) frees samplers for the same limit.

## Decision
- A texture is either anisotropic or repeating, never both:
  - a material keeps its anisotropic filter with `texture_repeat = false`, and any repeat is in
    the geometry (one quad per tile, UVs 0..1, like the padel board signs);
  - a shader that must tile a texture at a slant samples it `filter_linear_mipmap_anisotropic,
    repeat_disable` and wraps by hand: `textureGrad(tex, fract(uv), dFdx(uv), dFdy(uv))` (the
    gradients of the unwrapped UV keep the mip right across the seam);
  - or it keeps repeat with a non-anisotropic filter.
- A clamped texture's UVs stay inside 0..1.

## Consequences
- Hand-wrapped sampling costs a few more instructions (padel turf: 4 to 10 of the 260 budget).
- A clamped tile can show a faint one-texel line where it wraps if the texture is not seamless
  at its edge; none is visible on the padel turf.
- Imported or third-party materials must be checked for the same pair before they ship.

## Revisit when
The engine moves to a version with godot#121404 (4.7.3 or 4.8) and the iPhone 11 builds an
anisotropic repeat material in a probe run, or the game stops supporting A13 phones.

## History
- 2026-12-19: written with the iPhone 11 padel fix (#1695).
