# Night lighting: one clock, many layers

How the city lights up after sunset, which script owns the decision, and where a new light goes.
From the night system audit of 2026-11-30 (main at 38754de); its PR 1 added this page and
`game/tools/check_night_sync.gd` (verify step `nightsync`), and changed nothing on screen. The
plan behind the hours is docs/design/night-build-plan.md; the shader list is [graphics.md](graphics.md).

## 1. The owner: `time_of_day.gd`

`game/scripts/time_of_day.gd` is the night's only clock. It picks the look (day, dusk, night, the
live clock, the dawn), blends between looks, works out the night clock's lit shares from the hour
and the weekday (`NIGHT_PHASES`, `night_share_at`), and is the **only writer** of the four shader
globals below (`_apply` and `update_night_share`). It also emits `lights_switched(lit)` when the
lights go on or off (`lights_on > 0.001`), which `main.gd` `_show_night_nodes` turns into showing
and hiding the night-only nodes.

| Global (project.godot `[shader_globals]`) | Type | What it means |
| --- | --- | --- |
| `lights_on` | float | How far the city's lights are on: 0 by day, 0.8 at dusk, 1 at night (blended between looks). Fades every glow; the scripts' `tod.lights_on` is the same number. |
| `daylight` | float | How much day is in the light: 1 by day, 0.36 at dusk, 0 at night. Cloud shadows, sky reflections, the dimming of glass. Not the inverse of `lights_on` (see rule 6). |
| `sky_colour` | vec3, sRGB | The sky the glass and the river reflect, from the look and the colour grade (`grades.gd`): pale blue by day, slate or pink at dusk, navy `(0.12, 0.13, 0.32)` at night. |
| `night_share` | vec4 | The night clock: the share of windows lit now, (homes, work, shops, spare). The Evening is 0.55, 0.3, 0.8; the Dead of night about 0.06, 0.03, 0.15. Work takes the weekend column on Saturday and Sunday nights. A fixed look started without `--clock=` (shots, sheets, `--time=night`) and Promo Mode pin the Evening. |

Shaders read them through `game/shaders/night.gdshaderinc` (which declares all four as `global
uniform`) or declare the one they need as `global uniform` themselves.

## 2. The layers and where their numbers live

Everything below the clock is a layer with numbers of its own. Checked against the code on
2026-11-30; `check_night_sync` holds the copies that must equal the clock's.

| Layer | Code | Its own numbers | Reads |
| --- | --- | --- | --- |
| Ordinary house windows | `building.gdshader` `facade`, `house_facade`, `old_town_facade` | `HOUSE_N` rows from `house_types.json`, per-house spread `0.35 + 1.3 * fract(...)` | `night_share`, `lights_on` |
| Tower skins (16 slots) | `building.gdshader` `skin` | a literal share per skin (`0.10`, `0.15`, `0.42` ...) times `HOUR_SHARE` | `night_share` through `HOUR_SHARE`, `lights_on` |
| Kit panes on landmarks | `facade_kit.gd` `kit_night`, `pack_pane` | 8 `NIGHT_PROFILES`, 32 ranks (`PANE_RANKS`) baked into the mesh | `night_share` |
| Floodlit stone | `facade_kit.gd` `FLOODLIT_SITES` (27 sites), `FLOOD_CREAM/WARM/COOL`; shader `palace_flood`, `floodlight` | three presets, baked as material codes | `lights_on` |
| Palace of Culture | `map_builder.gd` `_set_floodlit`, `palace_lights.gd`, `event_day.gd` | `flood_mode`, `flood_a/b` per date | `lights_on`, the date |
| Street lamps: pools on the ground | `tools/bake_lights.py` to `lights.bin`, `night.gdshaderinc` `lamp_pool` | `STREET_WARM`, `STREET_WARM_POOL`, `LED`, `POOL_*` | `lights_on` |
| Street lamps: heads and halos | `map_builder.gd` `WARM_GLOW`, `LED_GLOW`, `fixture.gdshader`, `glow.gdshader` | colours baked per instance | `lights_on` |
| Lamp wash on walls, trees, people | `building`, `foliage`, `actor`, `steps_props` shaders | gains 1.6, 2.0, 1.4, 1.4 | `lamp_light()` |
| Aviation lamps (C1) | `map_builder.gd` `AVIATION_*` | 7 constants | group `night_lights` |
| Sky lift on walls (C3) | `building.gdshader` `sky_lift` | 0 on main, 1.2 in #1238 | `sky_colour` on main, a literal in #1238 |
| Neon and shop signs | `neon_signs.gd`, `storefronts.gd`, `neon.gdshader` | `max(lights_on, 0.7)` for some | `lights_on` only |
| LED screens | `dtc_screen`, `led_screen`, `spire_ticker`, `spire_jets` shaders | own gain curves | `lights_on` only |
| Beyond the map edge | `map_edge.gdshader` | 42 % of windows lit, colour `(1.0, 0.72, 0.38)` | `lights_on` only |
| River, wet road, reflections | `ground.gdshader`, `post.gdshader` | many `mix(x, y, daylight)` | `daylight`, `sky_colour`, `lights_on` |
| Sky, stars, grade, glow | `time_of_day.gd` `LOOKS`, `grades.gd`, `post.gdshader` | per look and per grade | the look |
| Vehicles | `car.gd` and `heli.gd` `lights` (set by `main.gd` from `tod.lights_on`), traffic's headlight pools | | `tod.lights_on`, group `night_lights` |
| Game rules that ask "is it night" | `rides.gd`, `rivals.gd`, `police.gd`, `main.gd` (storefronts', event day's and the night nodes' tests), the HUD | own thresholds | `tod.lights_on`, `tod.mode` |
| Sheets and shots | `tools/closeups.sh`, `turntable.sh`, `shots.sh` | `--time=`, a hardcoded `--night-share=` (closeups' `dead` row) | fixed looks |

The only real lights are the player's car spot (`car.gd`, a `SpotLight3D`) and the garage stage
(`car_stage.gd`); everything else is emission, as the performance rules ask. The lite building
shader for Adreno 6xx (`gpu_quirks.gd`) is the same source with one `render_mode` line swapped,
so it cannot drift from the full one at night.

## 3. The rules: a new light element plugs in here

1. **Read the globals, never copy them.** A shader that changes with the hour reads `lights_on`,
   `daylight`, `night_share` or `sky_colour` through `night.gdshaderinc` (or its own `global
   uniform` line), never a plain `uniform` of the same name. A script reads `tod.lights_on`.
   Only `time_of_day.gd` sets the four globals.
2. **Never copy a phase number, the night sky colour or the Evening base.** No `0.55`, `0.06,
   0.03, 0.15` or `vec3(0.12, 0.13, 0.32)` in a shader or a tool. If you need a number the clock
   has and no global carries it, the next free global is the fix (PR 2 below adds three), not a
   literal.
3. **Lit windows follow `night_share`.** A window rolls its rank once (a hash of its cell) and
   lights while `rank < share * lights_on`; the share is the class's column of `night_share`
   (homes `.x`, work `.y`, shops `.z`), times the element's own density. Windows that stay lit
   all night by design (stairwells, lobbies, lanterns: the plan's Q2) are listed as such in
   `check_night_kit.gd`.
4. **`lights_on` is applied twice to windows, on purpose.** Once to how many are lit (the rank
   test above) and once to how bright they are (`EMISSION = glow * lights_on` at the end of
   `building.gdshader`). At night both are 1. At dusk (0.8) 80 % of the Evening's share is lit,
   each at 80 % brightness, so a facade gives about 64 % of its Evening light, and as the lights
   fade out the windows thin out and dim together. Do not "fix" either one.
5. **Night-only nodes join the group `night_lights`.** `main.gd` `_show_night_nodes` shows and
   hides the group (and the holders `Neon` and `LampHalos`) on `lights_switched`, on both city
   paths (the prebuilt sectors' nodes in `_on_sector_ready`). No node polls the clock itself.
6. **"Is it night" in a script:** listen to `tod.lights_switched`, or reuse a callable `main.gd`
   already hands out (`storefronts.lit`, `event_day.lit`). Do not add a new `lights_on > x` test:
   `check_night_sync` counts them per script and fails on a new one; the shared `tod.lit()` and
   `tod.is_night()` come in PR 3. In shaders, prefer `lights_on` for "how dark"; `1 - daylight`
   is a different curve (0.64 at dusk, against `lights_on` 0.8).
7. **Lamp colours keep their families.** Warm street lamps are r >= g >= b (`STREET_WARM`,
   `STREET_WARM_POOL`, `WARM_GLOW`), the white LED is b >= g >= r (`LED`, `LED_GLOW`). The heads'
   colours are baked into the prebuilt city's instances, the pools' are shader constants: change
   both and rebuild the prebuilt sectors.

`check_night_sync.gd` checks rules 1 to 3, 6 (scripts) and 7, the one writer, and that the sheet
tools' night shares are rows of `NIGHT_PHASES`. Its doc comment says how it recognises a shader
that rolls lit windows.

## 4. Known exceptions, each with the PR that removes it

| Where | What | Held by | Removed by |
| --- | --- | --- | --- |
| `map_edge.gdshader` | 42 % of the windows past the map edge light whenever `lights_on > 0`, also at 03:00 (the city shows 6 % of homes then) | `WINDOW_EXCEPTIONS` | PR 3: the edge windows follow the homes' share |
| `building.gdshader` | #1238 writes the night sky `vec3(0.12, 0.13, 0.32)` for the walls' sky lift (the `sky_colour` global is nine times brighter at dusk); tolerated whether or not it is there | `SKY_EXCEPTIONS` | PR 2: a `night_sky` global |
| `building.gdshader` `HOUR_SHARE` | divides `night_share` by the Evening (0.55, 0.3, 0.8), a copy of `NIGHT_PHASES[1]`; `project.godot` and `time_of_day.gd`'s first `night_share` hold it too | rule b, equal to the table | PR 2: a `night_hours` global |
| `tools/closeups.sh` `dead` row | `--night-share=0.06,0.03,0.15`, a copy of the Dead of night | rule c, equal to `NIGHT_PHASES[3]` | PR 4: rows name their phase |
| `main.gd` (3), `police.gd`, `rides.gd`, `rivals.gd` (1 each) | "is it night" as `lights_on` against a number: `> 0.001`, `< 0.01`, `> 0.5` with the look's mode numbers 2 and 3 | `PREDICATES`, a ratchet | PR 3: `tod.lit()` / `tod.is_night()` |

The audit's other drift risks are written down here and not checked yet:

- **The dusk row of every facade sheet is not the game's dusk.** A fixed look pins the Evening
  shares, for the Dusk look too; the game's own dusk is phase 0 (offices 60 %, homes 35 %), the
  sheet shows offices 30 %, homes 55 %. PR 4.
- **`night.gdshaderinc`'s comment** quotes the Evening and 03:00 shares by number; it goes stale
  when #1237 retunes the Dead of night. Fixed with PR 2 (the file is in #1237's and #1238's area).
- **Other answers to "is it night"** outside the ratchet: the shaders' `lights_on > 0.001`,
  `spire_ticker`'s `< 0.05`, `drift_venue`'s `step(0.3, lights_on)`, the sun below -6 degrees
  (`look_mode`), plain hours (`rave.gd`, `street_meet.gd`, `crowds.gd`), and `not tod.lights_on`
  (`main.gd`, the ladder's final). At the golden hour (`lights_on` 0.15) halos and headlight pools
  are on while night races and rides say day. PR 3.
- **Two scalars for "how dark"**: `lights_on` in some shaders, `1 - daylight` in others
  (`building.gdshader`'s skins, `drift_venue`, the river, #1238); they differ at dusk and sunrise.
  PR 2 adds `night_amount` for new code.
- **The lamp colour is five constants in three files** (plus the edge windows' warm); `bake_lights.py`
  still calls the warm channel "sodium". PR 2 puts them in one table; rule g only keeps their families.
- **Neon and LED screens have no hours**: shop windows fall to 15 % at 03:00, the signs above them
  stay fully on. A question for F (default: leave as is).

## 5. Planned follow-ups (night system audit, section 4)

| PR | What | Look changes |
| --- | --- | --- |
| 2 | `night_look.gd` (constants only: the phases, the Evening base, the lamp colours, the "night is on" thresholds) read by `time_of_day.gd`, `map_builder.gd` and the checks; three more globals, `night_hours` (replaces `HOUR_SHARE`), `night_sky` (replaces #1238's literal), `night_amount` (one "how dark" scalar); lamp colours from one place. After #1237, #1238 and C4 merge. | none: before and after shots must match |
| 3 | `tod.lit()` and `tod.is_night()` replace the scripts' thresholds; the `map_edge` windows follow the night clock. Night races and rides keep their start hours (`check_game_time`, the autopilot row). | the edge windows thin out at night |
| 4 | `closeups.sh` rows take phases by name from the table (`--night-phase=dusk` and so on), so the dusk row shows the real dusk. | sheets only |

Each removes its rows from section 4 and its exception from `check_night_sync.gd` in the same change.
