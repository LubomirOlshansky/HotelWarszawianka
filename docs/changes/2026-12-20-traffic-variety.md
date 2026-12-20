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
