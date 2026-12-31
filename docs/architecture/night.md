# Night lighting: one clock, many layers

How the city lights up after sunset, which script owns the decision, and where a new light goes.
From the night system audit of 2026-11-30 (main at 38754de); its PR 1 added this page and
`game/tools/check_night_sync.gd` (verify step `nightsync`), its PR 2 the table of night numbers
`game/scripts/night_look.gd` and the globals `night_hours` and `night_sky` (neither changed anything
on screen), its PR 3 the shared "is it night" (`tod.lit()`, `tod.is_night()`) and the edge windows'
hours, its PR 4 the phases by name (`NightLook.NAMES`, `--night-phase=`) for the sheet tools and
each fixed look's own phase; with it the audit's four PRs are done. The plan behind the hours is docs/design/night-build-plan.md; the shader list is
[graphics.md](graphics.md).

## 1. The owner: `time_of_day.gd`, and its numbers: `night_look.gd`

`game/scripts/time_of_day.gd` is the night's only clock. It picks the look (day, dusk, night, the
live clock, the dawn), blends between looks, works out the night clock's lit shares from the hour
and the weekday (`NIGHT_PHASES`, `night_share_at`), and is the **only writer** of the shader
globals below (`_apply`, `update_night_share`, and `_build_looks` for `night_sky`; a film rig with its own night goes
through `film_lights` and `film_sky`). It also emits
`lights_switched(lit)` when the lights go on or off (`lit()`), which `main.gd`
`_show_night_nodes` turns into showing and hiding the night-only nodes. Scripts ask it "is it night"
with two methods (PR 3): `lit()`, the city's lights are on at all (`lights_on > NightLook.LIT`,
0.001), and `is_night()`, night for the game's rules (the fixed Night look, or the Live and game
clock with `lights_on > NightLook.NIGHT`, 0.5): night races, the rides' night pay, the ladder's final.

**The night's numbers live in `game/scripts/night_look.gd`** (`NightLook`, constants and static
helpers only): the five phases `PHASES` with their indices (`DUSK`, `EVENING`, `LATE`, `DEAD`, `DAWN`) and
names (`NAMES`, `phase_index()`: `dusk` ... `dawn`, what `--night-phase=` and the sheet tools pass),
`hours()` (a share over the Evening), the two "is it night" thresholds `LIT` and `NIGHT`, and the street lamps' colours (`STREET_WARM`,
`STREET_WARM_POOL`, `LED` for the pools and the wash, `WARM_GLOW`, `LED_GLOW` for the heads and halos).
`time_of_day.gd` `NIGHT_PHASES` and `map_builder.gd` `WARM_GLOW` / `LED_GLOW` are aliases of it. A
shader cannot read GDScript, so `night.gdshaderinc` writes the three lamp colours as text, and
`check_night_sync` holds them equal to the table: change the table, then the shader.

| Global (project.godot `[shader_globals]`) | Type | What it means |
| --- | --- | --- |
| `lights_on` | float | How far the city's lights are on: 0 by day, 0.8 at dusk, 1 at night (blended between looks). Fades the city's lights. Scripts read the same number as `tod.lights_on`. |
| `daylight` | float | How much day is in the light: 1 by day, 0.36 at dusk, 0 at night. Cloud shadows, sky reflections, the dimming of glass. Not the inverse of `lights_on` (see rule 6). |
| `sky_colour` | vec3, sRGB | The sky the glass and the river reflect, from the look and the colour grade (`grades.gd`): pale blue by day, slate or pink at dusk, navy `(0.12, 0.13, 0.32)` at night. |
| `glass_sky_top`, `glass_sky_bottom` | vec3, linear | A2 glass reflects this gradient. `_apply` blends from the graded `sky_colour` in linear light (0.72 at the zenith, 1.03 at the horizon) to the graded post sky endpoints with `sky_amount`. |
| `night_share` | vec4 | The night clock: the share of windows lit now, (homes, work, shops, spare), from `NightLook.PHASES` (the Evening row is the `project.godot` default). Work takes the weekend column on Saturday and Sunday nights. A fixed look started without `--clock=` (shots, sheets, `--time=`) pins its own phase (`fixed_phase`: Dusk the dusk, Dawn the dawn, Night and Day the Evening, PR 4); Promo Mode pins the Evening; `--night-phase=NAME` or `--night-share=` pin any. |
| `night_hours` | vec4 | `night_share` over the Evening per class, spare 0 (`NightLook.hours`): 1, 1, 1, 0 in the Evening, so a window rule written for the always-Evening city (`rank < k * night_hours.x * lights_on`) keeps its look then and empties by the hour. Written with `night_share`. `building.gdshader` reads it as `HOUR_SHARE`. |
| `night_sky` | vec3, linear | The current grade's Night look `sky_colour`, made linear, whatever the hour: the walls' sky lift (`building.gdshader`), which must not follow `sky_colour` (nine times brighter at dusk). Written when the looks are built (`setup`, `set_grade`), not every frame. |

Shaders read them through `game/shaders/night.gdshaderinc` (which declares them as `global
uniform`) or declare the one they need as `global uniform` themselves.

Deferred: the audit's `night_amount` (one "how dark" scalar for new code) is not added until a shader
or script would read it; an unread global is one more number to keep in sync.

## 2. The layers and where their numbers live

Everything below the clock is a layer with numbers of its own. Checked against the code on
2026-11-30; `check_night_sync` holds the copies that must equal the clock's.

| Layer | Code | Its own numbers | Reads |
| --- | --- | --- | --- |
| Ordinary house windows | `building.gdshader` `facade`, `house_facade`, `old_town_facade` | `HOUSE_N` rows from `house_types.json`, per-house spread `0.35 + 1.3 * fract(...)` | `night_share`, `lights_on` |
| Rooms behind the windows (Ultra and Max, `tiers.gd` `lived_in`) | `building.gdshader`: each wall path only fills `behind` (the place in the pane, a home's or office's code, the pane's width); `fragment()` paints it once with `lived_in_room` or `office_room` | `HOME_FLAT`, `HOME_MEAN`: a room averages to its flat pane, so the city's light does not change with distance; homes melt at 3 to 6 pixels, offices at 4 to 8 | the pane's own `glow`: never which windows are lit |
| Tower skins (16 slots) | `building.gdshader` `skin` | a literal share per skin (`0.10`, `0.15`, `0.42` ...) times `HOUR_SHARE` | `night_hours` through `HOUR_SHARE`, `lights_on` |
| Kit panes on landmarks | `facade_kit.gd` `kit_night`, `pack_pane` | 8 `NIGHT_PROFILES`, 32 ranks (`PANE_RANKS`) baked into the mesh | `night_share` |
| Floodlit stone | `facade_kit.gd` `FLOODLIT_SITES`, `FLOOD_SOFT/CREAM/WARM/COOL`. The shader uses `palace_flood` and `floodlight` | four presets packed into material codes | `lights_on` |
| Palace of Culture | `map_builder.gd` `_set_floodlit`, `palace_lights.gd`, `event_day.gd` | `flood_mode`, `flood_a/b` per date | `lights_on`, the date |
| Street lamps: pools on the ground | `tools/bake_lights.py` to `lights.bin`, `night.gdshaderinc` `lamp_pool` | `STREET_WARM`, `STREET_WARM_POOL`, `LED` (equal to `night_look.gd`'s), `POOL_*` | `lights_on` |
| Bridge night profile | `landmarks/river.gd` and `building.gdshader` for Świętokrzyski, `tools/bake_lights.py` to `lights.bin` for bridge decks | Graded stays, deck-relative pylon uplight, and a directional `BRIDGE_POOL_*` lamp profile on bridge decks | `lights_on` |
| Street lamps: heads and halos | `map_builder.gd` `WARM_GLOW`, `LED_GLOW` (aliases of `night_look.gd`'s), `fixture.gdshader`, `glow.gdshader` | colours baked per instance | `lights_on` |
| Lamp wash on walls, trees, people | `building`, `foliage`, `actor`, `steps_props` shaders | gains 1.6, 2.0, 1.4, 1.4 | `lamp_light()` |
| Aviation lamps (C1) | `map_builder.gd` `AVIATION_*` | 7 constants | group `night_lights` |
| Sky lift on walls (C3) | `building.gdshader` `sky_lift` | 1.2 (F's pick on C3's sheet) | `night_sky`, `daylight` |
| Neon and shop signs | `neon_signs.gd`, `storefronts.gd`, `neon.gdshader` | `max(lights_on, 0.7)` for some | `lights_on` only |
| LED screens | `dtc_screen`, `led_screen`, `spire_ticker`, `fountain_jets` shaders | own gain curves | `lights_on` only |
| Beyond the map edge | `map_edge.gdshader` | 42 % of windows lit in the Evening, times the homes' hours; colour `(1.0, 0.72, 0.38)` | `night_hours`, `lights_on` |
| River, wet road, reflections | `ground.gdshader`, `post.gdshader` | many `mix(x, y, daylight)` | `daylight`, `sky_colour`, `lights_on` |
| Street lamps' streaks on wet streets | `wet_streaks.gdshader` (`wet_streaks.gd`, ADR-0036) | fades in with `lights_on` and `wetness` | `wetness`, `lights_on` |
| Sky, stars, grade, glow | `time_of_day.gd` `LOOKS`, `grades.gd`, `post.gdshader` | per look and per grade | the look |
| Vehicles | `car.gd` and `heli.gd` `lights` (set by `main.gd` from `tod.lights_on`), traffic's headlight pools | | `tod.lights_on`, group `night_lights` |
| Game rules that ask "is it night" | `rides.gd`, `rivals.gd`, `police.gd`, `main.gd` (storefronts', event day's and the night nodes' tests, the ladder's final) | `NightLook.LIT`, `NightLook.NIGHT` | `tod.lit()`, `tod.is_night()` |
| Sheets and shots | `tools/closeups.sh`, `turntable.sh`, `shots.sh` | `--time=`, `--night-phase=NAME` (closeups' `dusk` and `dead` rows); no numbers | fixed looks, `NightLook.NAMES` |

The only real lights are the player's car spot (`car.gd`, a `SpotLight3D`) and the garage stage
(`car_stage.gd`); everything else is emission, as the performance rules ask. The lite building
shader for Adreno 6xx (`gpu_quirks.gd`) uses the shared source with the lite `render_mode` and
the full-only A2 blocks removed before compilation.

The six A1a curtain profiles reflect an analytic skyline at Medium and above. Orthographic
reflections use the camera axis and each facade point's position relative to its site anchor.
The shader softens the silhouette and compresses sky contrast with the existing `rain` global
from `weather.gd`. The original pane and trim palette carries the grid at distance. The reflection
adds more sky light higher on the pane while the skyline reduces that lift lower down. A2 caps
each pane's linear luminance lift to 15% of its pre-A2 value. Close up, a small share goes into
emission before ghost fading, alongside the existing night emission. At turntable distance the
lift runs through albedo and shadows. `glass_mode` comes from the resolved quality tier and is
zero on Low and Adreno lite.

## 3. The rules: a new light element plugs in here

1. **Read the globals, never copy them.** A shader that changes with the hour reads `lights_on`,
   `daylight`, `night_share`, `night_hours`, `sky_colour`, `night_sky` or the `glass_sky_*`
   endpoints through `night.gdshaderinc`
   (or its own `global uniform` line), never a plain `uniform` of the same name. A script reads
   `tod.lights_on` for "how much" and asks `tod.lit()` / `tod.is_night()` for "whether" (rule 6).
   Only `time_of_day.gd` sets these globals.
2. **Numbers live in `night_look.gd`; never copy a phase number, the night sky colour or the
   Evening base.** No phase row, no division of `night_share` by the Evening (read `night_hours`)
   and no `vec3(0.12, 0.13, 0.32)` (read `night_sky`) in a shader or a tool; a script reads
   `NightLook`. If you need a number the clock has and no global carries it, a new global written
   by `time_of_day.gd` from the table is the fix, not a literal.
3. **Lit windows follow `night_share`.** A window rolls its rank once (a hash of its cell) and
   lights while `rank < share * lights_on`; the share is the class's column of `night_share`
   (homes `.x`, work `.y`, shops `.z`), times the element's own density; a rule written for the
   Evening reads `night_hours` instead (`map_edge.gdshader`: `0.42 * night_hours.x`), which the one
   writer derives from `night_share`, so it counts as the night clock. Windows that stay lit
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
6. **"Is it night" in a script:** ask `tod.lit()` (the lights are on at all: signs, night nodes,
   light bars) or `tod.is_night()` (night for a game rule: night races, the rides' night pay), listen
   to `tod.lights_switched`, or reuse a callable `main.gd` already hands out (`storefronts.lit`,
   `event_day.lit`). Never test `lights_on` against a number or as a truth value (`not
   tod.lights_on`): `check_night_sync` fails on any such line outside `time_of_day.gd`. A test
   double of the clock in a check gives `lit()` and `is_night()` too, through
   `TimeOfDay.night_at`. In shaders, prefer `lights_on` for "how dark"; `1 - daylight` is a
   different curve (0.64 at dusk, against `lights_on` 0.8).
7. **Lamp colours keep their families.** Warm street lamps are r >= g >= b (`STREET_WARM`,
   `STREET_WARM_POOL`, `WARM_GLOW`), the white LED is b >= g >= r (`LED`, `LED_GLOW`). The heads'
   colours are baked into the prebuilt city's instances, the pools' are shader constants: change
   both and rebuild the prebuilt sectors.

`check_night_sync.gd` checks rules 1 to 3, 6 (scripts) and 7 (the shader's lamp colours equal the
table, the builder's are aliases of it), the one writer, the `project.godot` defaults of
`night_share`, `night_hours`, `night_sky` and the glass sky endpoints. It checks the graded
dusk and night endpoints and the clear-day navy pane colour inputs. It also checks that the sheet
tools name their phases
(`--night-phase=`, a `NightLook.NAMES` entry; no numeric `--night-share=` in `tools/*.sh`, which
stays legal on the command line for one-off experiments) and that each fixed look pins its own
phase. Its doc comment says how it recognises a shader that rolls lit windows.

## 4. Known exceptions and open drift risks

Facade sheets made before 2026-11-30 (PR 4) have a dusk row at the Evening shares (offices 30 %, homes 55 %), not the game's dusk (60 %, 35 %); their night and dead rows are unchanged. Re-render a site's sheet only when a lamp or window rule being judged depends on the dusk row.

No exception is left in `check_night_sync.gd` (PR 4 removed the last one, closeups' `dead` row
written as numbers, and made the dusk row the game's dusk). The audit's remaining drift risks are
written down here and not checked:

- **Other answers to "is it night"** outside the ratchet: the shaders' `lights_on > 0.001`,
  `spire_ticker`'s `< 0.05`, `drift_venue`'s `step(0.3, lights_on)`, the sun below -6 degrees
  (`look_mode`) and plain hours (`rave.gd`, `street_meet.gd`, `crowds.gd`). At the golden hour
  (`lights_on` 0.15) `lit()` is true (halos and headlight pools on) while `is_night()` says day for
  night races and rides: two questions on purpose, not a drift.
- **Two scalars for "how dark"**: `lights_on` in some shaders, `1 - daylight` in others
  (`building.gdshader`'s skins and sky lift, `drift_venue`, the river); they differ at dusk and
  sunrise. The audit's `night_amount` global is deferred until a reader exists (section 1).
- **The lamp colours** are one table now (`night_look.gd`), but a shader cannot read it: the
  three pool colours are written as text in `night.gdshaderinc`, held equal by rule g. The edge
  windows' own warm `(1.0, 0.72, 0.38)` (`map_edge.gdshader`) is not in the table, and
  `bake_lights.py` still calls the warm channel "sodium".
- **Neon and LED screens have no hours**: shop windows fall to 15 % at 03:00, the signs above them
  stay fully on. A question for F (default: leave as is, on all night).
- **A fixed look switched by hand** (N in a test run without the game clock) changes its phase at
  once while the look blends over 2 s: Dusk to Night drops the offices from the dusk's share to the
  Evening's at the start of the blend. Test runs only (a normal launch runs the game clock).

## 5. Planned follow-ups (night system audit, section 4)

| PR | What | Look changes |
| --- | --- | --- |
| 2 (done, 2026-11-30) | `night_look.gd` (constants only: the phases, the Evening base, the lamp colours) read by `time_of_day.gd`, `map_builder.gd` and the checks; two more globals, `night_hours` (behind `HOUR_SHARE`) and `night_sky` (replaces #1238's literal); `night_amount` deferred until a reader exists; the "night is on" thresholds move with PR 3's predicate. | none: before and after shots matched |
| 3 (done, 2026-11-30) | `tod.lit()` and `tod.is_night()` replace the scripts' thresholds (one invisible difference: the police light bars' halos switch at `lights_on` 0.001, not 0.01); `check_night_sync` rule h fails on any script test of `lights_on`; the `map_edge` windows follow the homes' hours (`night_hours.x`). Night races and rides keep their start hours. | the edge windows thin out late at night; Evening shots matched pixel for pixel |
| 4 (done, 2026-11-30) | `--night-phase=NAME` (`NightLook.NAMES`); `closeups.sh` rows name their phase (`dusk`, `dead`), `check_night_sync` rule c fails on a numeric `--night-share=` in `tools/*.sh`; a fixed Dusk or Dawn look without `--clock=` pins its own phase (`fixed_phase`), Night and Day keep the Evening. | sheets and `--time=dusk` / `--time=dawn` runs only: the dusk row shows the game's dusk (more office windows, fewer homes); night and dead rows matched pixel for pixel |

Each removed its rows from section 4 and its exception from `check_night_sync.gd` in the same change; the audit's four PRs are complete.
