## Traffic variety

- Moving traffic gains twelve silhouettes across the four existing chassis, 28 weighted swatches, and four roof, trim and hub treatments. Learners, wedding cars and scripted cars use the original cabin bank. Ordinary delivery vans get the fleet paints while retaining their existing bodies. The developer lineup shows every cabin and both wild cars.
- The loud supercar has a low splitter, shoulder intakes, a supported wing and four exhaust mouths. The Pasatini has a lower sill, windscreen visor, silver wheels, stacked tail lamps and asymmetric twin exhausts. The city taxi keeps its checker and illuminated sign. Łuber keeps its roof phone and has a smooth nose.
- The shape picker skips zero-share rows even at a roll of 1.0. The loud, Pasatini, laweta and fire-engine slots remain behind their existing gates. A 400-attempt spawn fixture matches the parent digest and repeats the same appearance digest from the same seed.
- The five moving MultiMeshes still submit one body surface each. Packed CAR RGB carries cabin and finish through the same buffer. Custom alpha still controls chassis and mode, including the glow-beam roots. Browary and Party House explicitly use lean TAXI meshes. Moving CAR, TAXI and POLICE meshes follow manual and Auto quality changes with their occupied slots intact.

## Indexed geometry per instance

Counts include collapsed parts. The full-pool rows count one body pass. The four existing beam pools are separate.

| Family | Lean triangles / vertices | Rich triangles / vertices |
|---|---:|---:|
| CAR | 224 / 516 | 316 / 712 |
| TAXI | 372 / 800 | 442 / 940 |
| VAN | 562 / 1,049 | 562 / 1,049 |
| BUS day | 764 / 1,528 | 764 / 1,528 |
| BUS night | 868 / 1,723 | 868 / 1,723 |
| POLICE | 698 / 1,366 | 758 / 1,494 |
| Full moving pool, day | 51,728 / 110,528 | 63,632 / 135,744 |
| Full moving pool, night | 52,560 / 112,088 | 64,464 / 137,304 |

The parent lean CAR measured 242 triangles and 520 unique vertices. Centralna's fixed-white rank taxi uses 234 triangles with sign emission only. The lean moving pool submits 2,784 fewer triangles than the parent at full occupancy.

## Headless verification

- `check_traffic_bodies` samples the submitted slots at First10, Centralna and Książęca through Ultra. It checks family winding, the lineup, paint packing, Compatibility buffer widening, pool reuse, and geometry contact and occlusion for ribbons, plates, tread and wild-car bumpers.
- `check_road_life`, `check_shader_budget`, `check_tail_streaks`, `check_crash_scenes`, `check_crazy_drivers`, `check_loud_cars`, `check_centralna_taxis`, `check_tiers` and `check_quality_keep` cover their existing contracts. The quality check swaps an occupied TAXI pool. The Browary check also builds the Party House and both promotional taxi consumers.

## Left for Claude

- Capture daytime and wet-night lineup shots, turntables and closeups for the twelve cabins, the two wild cars, and the learner and wedding fittings. Check the silhouettes at driving zoom and both taxi displays.
- Validate Mobile and Compatibility shader rendering and paint readback. Run the white instance-colour assertion in `check_loud_cars` with a renderer. Measure matched parent and candidate main and shadow draw calls, vertex cost, and CPU and GPU frame times on target phones.
- Run renderer-backed `bake_city` when validating the later prebuilt-map work. The checks here used the existing map.
- Re-run the manners integration checks with PRs #1744–#1756 present.

## Batch 5 — Rivals, street meet and quest coupé

- Janusz’s 3.40 m wagon fits its existing driver box, including the roof, rear glass and grounded wheels. The meet beam roots use the same lengths as their bodies, including the 3.95 m Show A and the 4.60 m Show B. Two uprights join Show B’s deck to its wing.
- The rivals, meet cars and quest Porsze each use one cached body surface. Traffic’s detail change swaps their existing meshes in place. Lean downgrades apply immediately and rich upgrades wait until stopped. The quest Porsze uses the same mesh resource as Lena’s car at either detail.
- The six race-signal sets retain their anchors within 10 cm of the bodywork. The existing Seba neon and meet underglow stay on their original nodes and slots. The campus cart holds at 362 triangles. The developer lineup includes all six rivals, the five meet designs and a rear view of the quest Porsze.

| Body | Lean triangles | Rich triangles |
|---|---:|---:|
| Seba | 186 | 236 |
| Mike | 142 | 192 |
| Janusz | 164 | 214 |
| Słoik | 222 | 272 |
| Zbyszek | 180 | 230 |
| Bartek | 192 | 242 |
| Bawarka | 148 | 198 |
| Porsze, meet and quest | 184 | 234 |
| Skajlajner | 184 | 234 |
| Show A | 146 | 196 |
| Show B | 162 | 212 |
| Campus cart | 362 | 362 |

`check_rivals`, `check_street_meet`, `check_race_signals`, `check_campus` and `check_race_bench` cover body budgets and winding, live swaps, beam roots, wing contact, lamp placement, the fixed cart and race replay parity. The 44-race quick matrix passed with its recorded Honest car failure. Janusz’s route, finish time, top speed and result matched at both detail levels. `check_traffic_bodies` verified all 54 lineup footprints at both levels. `check_tajny`, `check_quality_keep`, `check_shader_budget` and `check_architecture` also passed.

### Left for Claude

- Capture front and rear lineup shots, turntables and closeups, plus the six-rival start, the meet and the quest Porsze at 15–30 px. Check daylight and wet-night readability at Low and High.
- Measure main and shadow submissions and matched frame times on target devices. Renderer-backed `bake_city` remains part of the later prebuilt-map gate.

## Batches 4A and 4B — delivery and service traffic

- The tall panel van and short-cab box van have split rear doors, side seams and a paint-tinted courier diagonal. The 60/40 shape split, V0/V1 swatch weights and scripted paints follow the existing seeded selection. The laweta uses a fixed hatch with four tyres on the deck at `TOW_LOAD_AT`. The truck supplies the powered lighting, and the separate lift and exit paths still use the same anchors. All four hazard corners keep their phase tag.
- The compact guard wagon has a squarer cabin and rear band. The ambulance has a raised cabin, patient-side glass and an upper red stripe. The patrol van’s dark rear window follows its flanks. The estate pilot, pixel lettering, bar housing and production blue/red patrol pattern carry across detail levels. The guard keeps amber and the ambulance and fire engine keep blue, with Calm and colour-safe handling through the shared lighting path.
- The 18 m articulated bus retains its bellows and the 12 m solo bus and articulated bus each have three right-side doors. The 8.4 m fire engine has nine single-quad ladder rungs. Each N sign uses two bars and two pixels above its plate. The articulated bus’s rear plate now clears the body. Four displays add 40 submitted triangles, and their slots collapse on the fire engine. The clock switches the bus mesh at 22:30 and 05:00.
- VAN and both BUS meshes join the existing detail cache. Loading warms the lean fallback. Manual and Auto quality drops swap the mesh in place and upgrades wait until stopped. The five moving body pools each use one surface and retain their existing instances, buffers, materials and caster flags.

Indexed triangles include folded parts. Full-pool totals count one body pass across 160 slots.

| Family | Lean triangles / vertices | Rich triangles / vertices |
|---|---:|---:|
| CAR | 224 / 516 | 316 / 712 |
| TAXI | 372 / 800 | 442 / 940 |
| VAN | 452 / 937 | 536 / 1,099 |
| POLICE | 686 / 1,358 | 746 / 1,486 |
| BUS day | 700 / 1,400 | 772 / 1,520 |
| BUS night | 740 / 1,493 | 812 / 1,613 |
| Full moving pool, day | 49,360 / 107,648 | 63,184 / 136,416 |
| Full moving pool, night | 49,680 / 108,392 | 63,504 / 137,160 |

### Headless verification

- `check_traffic_bodies` covers indexed ceilings, raw colour and UV parity, decoded winding, lineup footprints and submitted slots at First10, Centralna and Książęca through Ultra. The 400-attempt spawn and paint digests match the parent.
- `check_road_life` covers the grounded cargo and both tow handoffs. `check_crash_scenes` checks four tagged hazard corners per VAN shape and the live delivery van’s packed mode. `check_buses` checks the sign mask, exterior faces, bus lengths, doors, bellows and ladder. `check_police`, `check_night_sync` and `check_settings` exercise legacy, Calm and colour-safe channels, including the patrol van and fire engine.
- `check_quality_keep` exercises both N transitions on an occupied bus, a moving downgrade, a cancelled upgrade and a stopped upgrade with all five pools occupied. `check_tiers` verifies saved detail selection. `check_shader_budget`, `check_tail_streaks` and `check_architecture` also pass.

### Left for Claude

- Capture lineup and driving-distance shots, turntables and closeups of the vans, tow handoff, service vehicles and Centralna’s day-to-N transition. Check the legacy, Calm and colour-safe lamps at night.
- Measure matched main and shadow submissions and CPU/GPU frame times on target devices. Run renderer-backed `bake_city` when verifying the prebuilt map.

## Batch 3C — Parked Warsaw

- Ordinary map and MDM cars share a 32-triangle mesh with hatch, saloon, estate and crossover outlines. A hash of the bay coordinates in centimetres and the existing map paint index or MDM row seed samples the fleet sheet once. Each tile or placed group keeps one MultiMesh and one surface.
- Map tiles put the sRGB swatch and the preset in instance colour. MDM puts the same swatch and integer preset in custom data. Both shaders use the same outlines, normals, fixed glass and tyre colours and finish palette. For tagged map meshes, opaque instance alpha selects preset zero. Older untagged sectors retain their original appearance until rebaked.
- Runtime streaming and `bake_city` build their rows through the same code. The bay order, IDs, drawn transforms and collider faces carry through unchanged. The checks cover the packed alpha round trip, geometry and winding, hard and soft slots, a shove through sector unload and return, MDM on both city indexes, and the authored rank, patrol and tow assets.
- Headless streaming checked 40 runtime bays with ten presets across two sectors and verified slot compatibility in two legacy tiles. MDM's 15 place cars cover all four outlines and three finishes.
- Backlog fixed: pushed parked cars returned sideways. Parking filters compact the draw slots, so each accepted bay now keeps its original yaw with its transform. The streaming check compares every owned soft and guarded record with its draw slot. The shove check covers an angled bay in a nonzero slot through unload, reload and return.
- The Python bake-input manifest now matches the Godot manifest. The parked material receives tunnel cut uniforms on entry and closes its cut on exit.
- Use `check_streaming --only=parked-legacy` for the older untagged sectors. Refreshed-bake acceptance uses `check_streaming --only=parked` and requires zero legacy tiles and readable MultiMesh buffers.

### Left for Claude

- Run renderer-backed `bake_city` and `check_streaming --only=parked` on the refreshed sectors with Mobile and Compatibility. Compare colour and preset readback and capture residential and MDM parking rows in daylight, snow, tunnel cutaway and occlusion fade. Capture outline turntables, finish closeups and a shove and return. Compare main and shadow draw calls with the parent.
