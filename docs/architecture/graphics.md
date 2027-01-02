# Graphics: how a frame is drawn

The full plan, numbers and device tiers are in docs/design/graphics.md; the budgets in the archive
section "Performance budgets" (`grep -n "^## Performance budgets" docs/archive/DEVELOPMENT-full.md`).
This page is the map.

## 1. The pipeline

```
3D city (Mobile renderer, Metal on iPhone, Vulkan on Android)
   drawn into a low-resolution SubViewport (main.gd `sv`, the "pixel image")
        │  size from tiers.gd: whole-pixel scale `view.stretch_shrink`
        ▼
post.gdshader on that image: outlines where depth jumps, colour levels, saturation
        │  (vhs.gdshader: the KASETA tape pulse only)
        ▼
scaled up with sharp pixels to the screen
        ▼
HUD (hud.gd, CanvasLayer) at full resolution on top: text, bubbles, cards, minimap
```

The pixel-art look comes from rendering the 3D small and scaling it up. Text and bubbles are drawn
after the scale-up, so they stay sharp and need no 3D transparency.

## 2. Materials and shaders (`game/shaders/`)

| Shader | Draws |
| --- | --- |
| `ground.gdshader` | Ground, parks, paths, roads, markings, rails (layers in UV.x) |
| `building.gdshader` | LoD2 and OSM buildings and landmarks; a lite copy on Adreno 6xx (`gpu_quirks.gd`) |
| `actor.gdshader` | Everything that moves: cars, trams, people (legs swing in the shader) |
| `foliage.gdshader` | Tree crowns and the parked cars' paint. Trees: the kind (instance custom r, `map_builder.gd` TreeKind) bends the crown into its silhouette; the leaves left come from the shader global `tree_season` and the kind's row of `tree_look` (`map_builder.gd` TREE_LOOK): full, thin (the whole crown fading evenly towards twig brown, no patches, no discard) or bare (a warm brown twig crown keeping 18 % of its leaf tint, short limbs, UV 1, 1, width in world metres from CUSTOM0); nothing seasonal in the instance data; `limbs` 0 on Low (`tiers.gd` tree_limbs) |
| `fixture.gdshader`, `glow.gdshader`, `neon.gdshader` | Lamps, additive light cones, neon signs (night only); a billboard halo keeps its instance's scale (the towers' red aviation lamps, map_builder.gd `_aviation_lamps`, ride in the street lamps' halo MultiMesh at 0.42 size) |
| `map_edge.gdshader` | Land past the map edge |
| `snow_field.gdshader` | The snow mission's opaque snow, banks and cleared asphalt, plus the heap carried by the blade. Uses the shared daylight and lamp map. |
| `panel.gdshader` | W4 and W5 of the walls look: every light fence and hedge (W5: all light rows but the tram's railing) as instanced 2 m panels (one `Panels` MultiMesh a sector, `barrier_look` `panels` only): posts, rails, bars and a tint fill by the pixel rule (`panel_rule.gd`), the row's numbers from a rows texture, `discard` holes (`tiers.gd` panel_holes), no shadow; W5: sagging and leafy tops, closed rows (wood, hoarding, hedges) with joints and no holes, leaves on a green fence, the gap (squashed in vertex) and a wood gap's two boards; 3 of the lit budget |
| `poster.gdshader`, `led_screen.gdshader`, `spire_*.gdshader`, `event_fog.gdshader` | Single landmarks and events |
| `chain_front.gdshader` | The chain stores' fronts (one `ChainFronts` mesh a sector, `front_kit.gd` boxes, both city paths): own colour, lit glazing and glowing word and mark at night, cut by the see-through ghost with the wall they hang on (OP21-F1; `main.gd` feeds it through `map_builder.gd` `ghost_extras()`), no shadow |
| `wall_mark.gdshader` | W9 of the walls look: the words painted on walls and the hoardings' banners (one `Slogans` mesh a sector, `barrier_look` `typed` and `panels` only; `wall_marks.gd` draws the atlas): poster.gdshader's day look with no emission (paint darkens at night with its wall), holed and ghosted with the wall as building.gdshader is (`main.gd` sets its values); no shadow; 14 of the lit budget |
| `post.gdshader`, `vhs.gdshader` | Full-screen passes |
| `title.gdshader`, `chrome.gdshader`, `solo.gdshader` | Title screen, wordmark, landmark review look |
| `common`, `night`, `city_maps`, `ghost`, `tunnel_cut` `.gdshaderinc` | Shared code: noise macros, time of day, baked AO / light / surface maps, the see-through ghost, the tunnel cutaway |

**Global shader uniforms** (project.godot `[shader_globals]`): `lights_on`, `daylight`,
`night_share` (the night clock: the share of homes, work and shops windows lit now, by the hour
and the weekday, time_of_day.gd `night_share_at`; a lit-window rule compares its rank with it),
`night_hours` (that share over the Evening, 1 at 19:00-22:00: `building.gdshader`'s `HOUR_SHARE`),
`sky_colour`, `night_sky` (the grade's night sky, linear, at every hour: the walls' sky lift), `wetness`, `rain`, `edge_haze`, the `city_*` maps and slots. `time_of_day.gd` and
`weather.gd` write them; every city shader reads them. A new look that depends on the hour or the
rain reads these, never its own copy; the night's numbers behind them are one table,
`night_look.gd`. The night's globals, the layers that read them and the rules for a new light
element: [night.md](night.md) (`check_night_sync`).

### Curtain wall profiles

`glass_mode` is a global integer with a project default of 0. `main.gd` writes it from
the resolved tier in `_set_quality`. Mode 0 uses the legacy skin. Medium uses mode 1
and High, Ultra and Max use mode 2. Modes 1 and 2 share the A1a module and occupancy
treatment. Low and lite always use mode 0.

`game/data/glass_profiles.json` is the 64-row ledger. Run
`python3 -I tools/glass_profiles.py` to regenerate the named IDs in `glass_profiles.gd`
and the constants in `building.gdshader`. The shader IDs check runs the generator
with `--check` and exercises the serialized mesh and lite material swap. Both city
digests include the ledger and the generated IDs.

| ID | Pilot surface | Family | Bay × storey (m) | Datum above grade (m) | Use |
| ---: | --- | --- | --- | ---: | --- |
| 8 | Skyliner shaft | Navy | 1.50 × 4.00 | 0 | Office |
| 9 | UNIT shaft | Navy | 1.50 × 4.05 | 27 | Office |
| 20 | Spire shaft | Navy | 1.50 × 3.90 | 10 | Office |
| 28 | Cosmopolitan shaft and overhang | Navy | 3.00 × 3.20 | 17.5 | Flat |
| 31 | Plater49 hotel shaft | Silver-blue | 1.60 × 3.80 | 16.5 | Hotel |
| 33 | Q22 shaft and wing | Green/charcoal | 1.50 × 3.70 | 0.4 | Office |

The shared encoder writes `M_GLASS + id / 128.0` to `UV2.x`. The shader decodes
from the flat varying and checks the range and step before looking up a row.
Row 0 has safe dimensions and zero profile effect. The unbound rows are reserved
for later work. Palace, Złota 44, Warsaw Towers and Asbud keep profile zero.
Physical `M_PANE` retains its class, rank and tone fields.

## 3. Quality: tiers and the governor

- `tiers.gd` defines Low, Medium, High, Ultra and Max. Auto starts from the device class and
  saved drops. Max is manual. Each level budgets pixels, shadows, reflections, glow and population.
- `Tiers.image_scale` caps the effective Low Behind and Inside image at 0.26 MP.
  Blocks keeps 0.12 MP. Full, explicit lines and the HUD retain their sizes. The Low
  and Blocks lens draws one precipitation layer. Ordinary bench batches go out at
  40 m on Low or 25 m on Blocks and return inside 90% of the range. Governor and
  zoom cuts still apply. The overhead camera restores the usual rules.
- `governor.gd` trims traffic, walkers, reflection steps, decorative batches or small casters
  under pressure. It skips inactive cuts and restores the most recent effective cut first.
  Flight and wide views can temporarily trim further. The governor keeps the pixel scale, shadow
  map size, landmarks, ghost and night lights intact.
- `quality_keep.gd` owns sustained Auto changes, heat and session learning
  ([ADR-0035](decisions/0035-auto-live-steps-heat.md)). Both windows use measured ground play.
  Manual Low retains the governor. Other manual levels normally hold it.
- The game clock predicts one solar sample ahead and holds the sun's direction until it has moved
  `SUN_HOLD_TEXELS` (4) shadow texels, capped at `SUN_HOLD_MAX_DEG` (0.112°, so Medium's 1024 map
  turns after one texel). Each turn redraws the shadow map on a new grid at a fixed
  shimmer cost, so the hold sets how often shadows twitch, not how much (#1680 measurements).
  Driving keeps the directional shadow fit in steps with hysteresis. Rising uses the widest speed
  zoom and shallowest driving angle for its fit.
  Medium and High stay hard by default. `--gfx=pcf=on` tries Soft Low at their existing map sizes.
- New extras belong in the tier table. Features never classify the device themselves.

## 4. Budgets (the gate)

- **Draw calls**: default views 124-190, helicopter 245, ceiling 500 at any view.
  Measure with `--probe` at 2868x1320 on the Mobile renderer.
- **Tiles** ([ADR-0053](decisions/0053-culling-tiles.md)): what is drawn is what the culling lets
  through. Houses and ground are cut in 128 m tiles with shared corners (`chunked_surface.gd`), heavy
  tree, lamp and parked-car batches and the places' dressing in 256 m cells
  (`map_builder.gd` INSTANCE_CELL). A batch over the whole map is never culled: split it by area.
- **Scripts**: all systems about 1 ms a frame on the Mac at the spawn.
- **Adreno shader budget**: the Android driver fails to link fragment shaders past a
  control-flow ceiling. The full building shader and its generated lite copy each count 352 of 505
  after A0.5a (2026-12-20). The lite copy changes only the render mode. All 16 skin slots are taken
  (slot 1 is Warsaw UNIT's Dragon Skin, `S_SCALES`). Prefer `step`, `mix`, and `all()`/`any()`
  over `if`. The checker counts both variants with includes resolved.
- **Streaming**: a frame that loads a sector at most 33 ms; the main thread per frame at most 3 ms.

## 5. Cheap ways to add things

| Want | Do |
| --- | --- |
| Many copies of a thing | One MultiMesh (instance colour in custom data). `instance_buffers.gd` writes it. |
| More people | Rent slots in pedestrians' MultiMesh (+0 draw calls). |
| Static props | Append boxes to the shared props surface (props.gd style) in the actors' material. A place script's dressing is poured to `places.gd`, which merges it into one mesh per 512 m sector (one draw call per sector, shadow casters and non-casters apart). |
| A detail only close up | Its own visibility range (`fine_detail` hidden beyond 170 m, 240 m on Ultra). |
| Night-only light | `glow.gdshader` or the lamp map, gated by `lights_on`. Avoid real lights. |
| Something in the static city | It must appear on **both city paths**: the runtime build (`map_builder.gd`) and the prebuilt sectors (`tools/bake_city.gd`). Check with `--prebuilt`. |

## 6. What only the phone can show

Thermal throttling over a long drive, real touch feel, the Metal frame time, Android driver
failures. The Mac and the cloud give draw calls and script time; anything per-frame names in its PR
what still needs a phone run.
