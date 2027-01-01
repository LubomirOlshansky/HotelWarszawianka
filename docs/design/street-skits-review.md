**Verdict — shrink the first release.** Fix visibility and measurement first, make the existing dig and argument genuinely funny, then add three new kerb scenes. Keep lane works behind a separate traffic test. The proposed data format is worth building, with narrower responsibilities.

## Ranked findings

| ID | Severity | File:line | Trigger | Fix |
|---|---|---|---|---|
| SK01 | S2 | `traffic_manners.gd:196–234`, `street-skits.md:42` | Lane works consisting of props, cones and a digger publish a scene hint but have no parked traffic leader. The normal scene bypass requires one. | Give the works a real registered obstruction and matching player collision. Prove bypass before enabling random placement. |
| SK02 | S2 | `traffic.gd:2334–2339,7875–7905`, `tiers.gd:74–85` | A scene appears 160 m ahead on an open avenue. It passes the 120 m simulation visibility test but can still be drawn in High, Ultra and Max. | Separate safe appearance from simulation visibility. Check actual projection, far plane and occlusion of the whole scene. |
| SK03 | S2 | `pavement_scenes.gd:386–390`, `follow_camera.gd:870–876` | Replacing `shows` with a ray from the current eye also changes `sees(stand, stand)`. That rejects precisely the hidden sites needed around corners. | Separate site suitability, hidden placement and current readability. Preserve the overhead path. |
| SK04 | S2 | `settings.gd:404–412`, `dev_harness.gd:45–51,1120–1124`, `tools/street_sample.sh:33–47,108–113` | The established measurement runs in Classic at 24–40 km/h with player collisions disabled. It cannot establish the proposed Behind experience. | Add explicit camera and speed choices to the rig, report the actual drawn camera, and test collisions separately. |
| SK05 | S2 | `crash_scenes.gd:535–548,1416–1418,1512–1526`, `street_exposure.gd:283–322` | An occurrence earns its cooldown before the joke happens. The diagnostic can credit a scene behind a building and accumulate interrupted sightings. | Measure the readable action using the same anchors and visibility rule as gameplay. Keep placement, visible setup and witnessed payoff distinct. |
| SK06 | S2 | `scene_cast.gd:90–153,424–453`, `loose_boxes.gd:355–375` | First placement builds resources, allocates drawing nodes and potentially builds a new prop family. Repeated `setup` also appends to existing cast state. | Compile and allocate during loading. Add an explicit reusable placement operation. |
| SK07 | S2 | `pavement_scenes.gd:69–81,368–409`, `scene_cast.gd:93–123,229–246` | A mirrored sofa, crosswise car, moving parcel or escaping actor exceeds the fixed 6.4 × 1.9 m strip. A legal starting pose can still run through a wall or into traffic. | Validate the full motion envelope, escape destinations and car boxes for every allowed variant. |
| SK08 | S2 | `crash_scenes.gd:531–562,607–617,1234–1241`, `map_markers.gd:264–272` | A race starts while a scene is visible, a target changes after preparation, or a pavement slide moves the footprint nearer an entrance. Existing checks do not guarantee section 4. | Revalidate the final footprint at activation. Define immediate hush and safe removal of active obstruction separately. |
| SK09 | S2 | `crash_scenes.gd:1089–1147`, `pavement_scenes.gd:59`, `pacing.json:61–80` | More equally weighted entries dilute road works. The existing dig is daytime only, and a shared five-minute works family limits its frequency. | Weight families before variants, provide a compact works layout, and measure works separately from total moments. |
| SK10 | S3 | `crash_scenes.gd:1548–1554`, `hud.gd:5319–5326` | Every new skit inherits the pulsing amber crash marker, contrary to the inherited no-marker rule. | Keep marks for their existing consequential uses. Suppress them for ambient skits. |

These are design risks and code findings at `a21b45f9c5e6`. I found no demonstrated S1 in the current build from this inspection.

## 1. Why Behind feels quieter

### The four proposed causes

| Cause | Code verdict | What the fix could break above |
|---|---|---|
| Sight test | **Partly right.** The ray is wrong for perspective. It walks to 240 m elevation, including beyond the actual eye. But a roof alone does not normally veto `sees(stand, stand)` because the ghost-window fallback admits its centre. Crowns and camera transitions can veto it. | Replacing the parallel orthographic rays loses the roof window, forward peek and crown handling. |
| Hidden placement | **Right at lower speeds.** At 30 km/h the ordinary window is 50–100 m. At 50 it is already 83–167 m. The 120 m threshold is camera depth, approximately 112 m ahead of the car on level ground. | A global longer search puts scenes beyond turns, holds the slot longer and increases misses. Treating a roof as concealment can make props materialise inside the overhead ghost window. |
| Seen too early | **Right, with several different clocks.** Gameplay credits 0.6 s of continuous visibility, with crash observations on 0.5 s ticks. Pavement patience uses a separate sight sample and accumulates six watched seconds. The diagnostic samples differently again. | A universal 55/85 m cutoff discards readable overhead scenes at wide zoom and changes the established beat. |
| Turn too late | **Right for several acts.** The 13–30 m clamp gives 2.16 s before passing at 50 km/h, less when obstructed. The camera is behind the car, so passing does not itself take the scene out of frame. | A universal four-second trigger plays surprises before overhead roofs uncover them, especially on slow side streets. |

Relevant code is in `follow_camera.gd:833–888`, `crash_scenes.gd:1002–1019`, `pavement_scenes.gd:453–485` and `road_rules.gd:166–230`.

### The sight fix I would build

Use three separate questions.

1. **Can it stand here?** Keep the pavement geometry, footway, crown-over-site, lamp, parked-car, fence, crowd and physics checks. In a lens, remove the overhead `sees(stand, stand)` requirement. Require the relevant sectors to be ready. `soft_things.gd:8–12` indexes loaded sectors, and `sector_streamer.gd:495–502` guarantees immediate loading only close to the vehicle.
2. **Can it appear or disappear unnoticed?** Use conservative bounds around cars, actors, loose props and the tallest moving part. Test the actual camera frustum and opaque occlusion. A blocked centre with a visible boom is insufficient. Avoid claiming that a single 4 m roof-grid cell proves complete concealment.
3. **Can the driver read it now?** Use the actual camera position, level, HUD-safe projection and a bounded sightline to the important action. Reuse `map_builder.gd:8603` `roof_line_clear`. Account for decks and crowns without marching beyond the eye. Respect the tree fade between the camera and car.

Branch on the actual picture. `eye_view.gd:404–416,690–703` changes camera height and distance, ducks under decks and falls back to overhead. Freeze new placement and credit during camera travel.

**The straight-avenue problem needs an explicit decision.** On High, the lens reaches 300 m. The route snapshot ends at 180 m. No search within that snapshot can guarantee invisible creation on an unobstructed straight. Prefer corners, verified opaque cover and already-present actors. If those leave the rate too low, prototype a distant staged reveal and judge its pop-in on a phone before adopting it. Merely raising the search distance to 160 m cannot solve this.

### Other owners the plan misses

| Owner | What to address |
|---|---|
| `road_life.gd:493,1020–1076,1196–1264` | The learner already has a 50 m sight gate, but its placement uses `on_screen`. The wedding tests all four cars at spawn and starts its action near 45 m. Emergency runs use projection and level alone. Preserve their different requirements. |
| `street_pursuit.gd:179–186` | Both pursuit cars being projected triggers memory and the later matching-colour arrest. A distant or obscured pair can promise a sequel the player never understood. |
| `packs.gd:979–982,1141–1186,1326–1333` | Already uses a projected ray origin for roofs. Its deck direction and size-based formation margin still assume overhead geometry. Forecasting lacks a behind-camera rejection. Preserve the three-runner/two-cyclist requirement. |
| `place_scenes.gd:21–32,269–291,368–398` | Already has a better framing forecast, but shares `shows`. It wakes within 220 m using the shorter traffic visibility band. Recheck its tall props and 90 m reach. |
| `city_life.gd:2229–2235,4680–4699,4755–4784` | A mover's broad visibility rectangle plus projection can select a rider behind scenery. It prefers the furthest ahead, up to 80 m from the view focus. Add the expensive sight check only to shortlisted staged riders. |
| `street_exposure.gd:233–270,283–322` | Generic projection misses roofs, and accumulated spans differ from continuous gameplay credit. Keep the general pedestrian census intact. Add a curated-action visibility contract. |

There is also an independent daily dig in `eggs.gd:838–919`. Keep its placement, knockable barriers and discovery conditions separate. Avoid overlapping it with a random works scene.

## 2. Joining the two systems

**Yes. Reuse `scene_cast` as a player of clips. Keep `crash_scenes` in charge of occurrences.** A third scheduler would duplicate the beat, memories and ownership already agreed in ADR-0021 and ADR-0050.

### Exact seams

- **`street_skits.gd`** — load and validate the new rows, prepare local clips, choose a variation and return its footprint, roles, action anchors and performance data. No independent timer.
- **`crash_scenes.gd:595–692,747–754,1089–1147`** — own selection, small/major classification, route requests, preparation, peer arbitration, exposure and retries. Replace scattered kind checks with accessors for room, span, family and importance. An unfamiliar kind currently defaults to a major crash in several paths.
- **`pavement_scenes.gd:304–409`** — generalise the existing site finder to accept dimensions. Keep its six working performances while the new format proves itself.
- **`scene_cast.gd`** — split resource setup from world placement. Bind the new origin, axes, terrain heights, look point, escapes, solid and bounds. Reset clocks, clips, poses and leap state on reuse.
- **`crash_scenes.gd:1299–1424,1561–1591`** — acquire cars transactionally, bind the cast, then publish the occurrence. Roll back every partial acquisition. One cleanup path releases cars, collision, props, bubbles and hint.
- **`place_scenes.gd:161–201,318–359`** — extract reusable cue/clip advancement, dodge and speech behaviour where needed. Fixed places retain their own wake, hours, weather and quest holds.

The coordinate conventions need a test. Pavement `out` points towards the wall, while cast `across` points towards the road. Use an explicit transform, including facing, on both kerbs. Mirror along the street where possible. Never blindly mirror across the kerb.

`scene_cast.dodge()` only protects members with escape entries. Its fallback can leap outside the authored area. Validate landing and return paths. Avoid importing `walkers.reserve()` indiscriminately. It rebuilds reserved stretches at half-metre intervals and removes walkers inside the circle (`pedestrians.gd:1376–1409`).

### What will hitch

| During loading | During an occurrence |
|---|---|
| Parse JSON, validate ids, clips, poses, dimensions, cues and both languages. | Select a prepared variant by index. |
| Warm `SceneProps.people()` and each allowed `things()` family, actor materials and drawing pipelines. | Transform local keys, sampling heights only as needed. |
| Allocate reusable MultiMeshes, buffers, collision shapes, queries, cone and carton meshes. | Rebind bounds and transforms, acquire existing vehicle slots. |
| Prepare a maximum-sized cast or a few reusable configurations. | Animate visible performances at 30 Hz, sight checks around 10 Hz, dormant setups much less often. |

`scene_props.gd:37–62` caches meshes **after first use**. `scene_cast.setup` still duplicates a material, builds MultiMeshes, reads every key in world coordinates and creates a body. `play()` duplicates four arrays. `LooseBoxes._draw_on()` lazily allocates its first batch.

There is a good precedent in `pavement_scenes.gd:283–296`, which prepares the digger during loading.

**Two extra draw calls are a target, not a property of the format.** `scene_props` supports four shapes per family and four person poses. `stage_props.gd:19–20,58–83` draws one family of four instances. The existing dig uses all four plus the separate cone batch. A cast, loose boxes and a digger could easily become three or four draws. Choose one rendering arrangement per scene. Keep the existing pooled figures for the argument, whose current test explicitly requires zero added draws (`check_crash_scenes.gd:1117–1119`).

The A56 allowance is **+0.25 ms for the entire change**, including additional traffic, soft-object work and rendering. The historical +0.11 ms dig measurement was on a cloud computer. It establishes no phone margin.

### Search under 2 ms

Keep `route_ahead.gd:7–12` limits of eight candidates, 15 m sampling, 180 m maximum and eight unguided edges.

1. Select one family and one room variant per tick. For Behind only, extend the far end at low speed within the existing cap. Keep the near range for occluded opportunities.
2. Reject unsuitable roads, insufficient span, restricted lanes, entrances, repeated sites and obviously visible sites before expensive layout construction.
3. Reuse the pavement slide sequence across ticks. Cap expensive physics queries and sightline sets per tick. Continue a search cursor on the next tick with fresh route validation.
4. Start with a **1.5 ms measured work limit** to leave room for a final query and bookkeeping. Measure worst complete ticks separately. A time check cannot interrupt an expensive physics query.
5. Recheck the chosen site next tick, including route revision, motion, occupancy, actual hidden bounds and hours. Do not use the forced-placement whole-map scan at `crash_scenes.gd:1221` in normal play.

Avoid holding peer preparation throughout a multi-tick search. Publish intent only when an actual candidate exists.

### Lane safety

The minor crash is a useful starting point, not a complete lane closure system.

- Require two usable same-direction ordinary lanes, legal outbound **and return** manoeuvres, sufficient approach and recovery room, appropriate width, no junction or crossing conflict, and clearance for the vehicle's swept footprint. Preserve `lane_graph.gd:873–909` restrictions.
- Check both lanes and reservations with `traffic.lane_free`, plus actual vehicle boxes and the player. Recheck before activation. The current adjacent-lane check extends only 10 m upstream (`crash_scenes.gd:1253`).
- Prefer a **real parked works van at the upstream end** with hazards, an approach-facing arrow, then the digger protected behind it. Publish the complete occupied span in `scene_hint`. Prevent traffic merging back through the work area.
- Give the player matching solid bodies for the van and machinery. Cones remain knockable through the existing loose-object owner. Keep all people and the boom outside the passing lane.
- Kerb cars follow the clamp's off-lane `traffic.park()` pattern. A departing car uses the existing signal, `scene_vehicle_clear()` and `unpark_scene_vehicle()` handoff. Never animate a pooled car independently of its registered lane position.
- Check the complete 35 m exclusion against the final footprint, including active navigation and checkpoint targets. On hush, cancel pending events and stop new acts and chatter immediately. Release lane occupation safely, with no visible vanishing or invisible remaining collider.

The earlier 3/8 bypass result in `eventful-drives.md:58` is historical. Today's `check_crash_scenes.gd:996–1057` already demands all six test drivers pass. Extend that test with the actual works configuration, busy adjacent traffic, buses, racers and a chase starting mid-scene.

## 3. Which jokes survive the drive?

At 50 km/h the car covers **41.7 m in three seconds**. With the nominal Behind camera and a 540-pixel-high picture, a 1.7 m person 40 m ahead projects to approximately **20 pixels tall**. A 30 cm cap is about 3 pixels across. A two-metre object is about 23 pixels across.

Those are geometric estimates from `eye_view.gd:29–32`, before obstruction, motion and internal resolution scaling.

My staging rule would be a distinct silhouette visible at 55 m, one big movement around 40 m, a payoff within 1.5–2 seconds, then a held result. Give the driver something funny to discover when stopping as well.

### Recommended order

| Rank | Skit | Read at speed | Change |
|---|---|---|---|
| 1 | **#1 Pavement dig** | Strong | Keep the existing 2.4 m yellow machine and striped sign. Lift the bucket about 1.3 m in 0.8 s. Three supervisors throw their arms up together, then point in opposite directions. Vary the bucket's discovery. |
| 2 | **#6 Bumper argument** | Medium → strong | Keep both hazard cars facing with traffic. Put the drivers face-to-face on the visible kerb. Both take a 0.8 m step forward and fling both arms up, freeze, then either embrace or turn away and immediately restart. Drop the caps. |
| 3 | **#28 Food car** | Strong | A bright 1.6–1.8 m-wide roof pieróg, about 1 m tall, rocks ±25° twice. The driver runs from one end to the other trying to steady it. Park parallel at first. Steps and lawns need verified sites. |
| 4 | **#3 Manhole** | Weak → strong | A head alone disappears. Raise a bright helmet and torso 1.1 m, lifting a 0.9 m lid. As it ducks, a second worker rises 2.5 m away. Repeat once. A compact kerb layout gives road works many more sites. |
| 5 | **#27 Three couriers** | Medium → strong | Three different bright 0.7 m square bags converge. All point the same way, then sprint 2–3 m apart. One doubles back to join the wrong group. Keep the action inside verified pavement. |
| 6 | **#2 Lane works** | Strong, technically expensive | Present a 1.8 m-wide arrow board above the van. Three idle workers begin frantic synchronised digging, then all stop together as the machine lifts one unmistakable white bathtub. Keep the board pointing safely throughout. |
| 7 | **#16 Sofa in gateway** | Strong at a real gate | A 2.1–2.4 m bright sofa turns through 60°, jams, turns back. The third mover sits down and the other two lift him with it. Use surveyed gateways through `place_scenes`, where the gate can actually be seen. |
| 8 | **#26 One-minute van** | Medium | Reuse the current delivery occurrence and livery. Grow a stack to 2.7 m behind the van. The courier adds one last box, the stack tilts 30°, and he catches it against his head. |
| 9 | **#8 Fruit stand** | Weak at ground level | Start with a bright canopy, tip a 1.4 m crate from waist height, send three oversized 0.45–0.55 m melons bouncing 0.6 m high along the kerb. The seller catches two and loses the first. Skip oranges. |
| 10 | **#17 Stalled car** | Strong premise, difficult timing | Two pushers lean together. The car makes a 4–6 m burst only after traffic clearance. Both continue pushing empty air for two steps. If blocked, it coughs and stops. Defer until the release works reliably. |
| 11 | **#25 Parcel locker** | Weak without a real locker | Use one existing locker site. A 1.8 m parcel unfolds upright and hides the entire hatchback. The courier peers round beside it. Fold into the van/parcel family. |
| 12 | **#7 Parking fight** | Drop | Two hatchbacks already need 7.9 m before leaving a gap. People lying flat are difficult to read and look like casualties. Replace with a standing joke if a suitable bay exists. |

The first five give the best improvement per unit of work. I would put #2 into technical development early but release it only after the bypass proof.

The proposed generic clip player cannot currently express a convincing seated pose, a hug or a shovel stroke. `scene_props.gd:10` offers standing/walking, arms up, leap and crouch. Prototype the jokes with these silhouettes before adding poses.

### Three stronger variations using the same parts

- **The inspector arrives.** The digger idles while everyone watches one worker. A white-helmeted supervisor turns around. All four start simultaneously. He turns back and three stop. **Small.**
- **The wrong hole.** Two covers open in succession. A worker passes a bright 1.6 m pipe up through one, and it immediately disappears into the other. Both helmets rise to inspect the result. **Medium.**
- **The parking referee.** Two drivers wave a third car towards the same gap from opposite ends. While they argue, a courier parks a tiny scooter exactly in the middle. Both drivers throw their arms up together. **Medium, surveyed bay only.**

Use recognisable Warsaw details through the paving, red-and-white barriers, amber lamps, delivery bags and absurdly oversized pierogi. Let the movement carry the joke with sound and dialogue disabled.

## 4. Randomness with the fewest parts

Use **one weighted family pick, one physical layout, one shuffled ending**.

- Keep the existing seeded scheduler and give visual variations their own deterministic random stream. Changing a shirt should not change the next five encounters.
- Draw from eligible, rested families. Give works roughly twice the starting weight of an ordinary family, then tune from observed appearances. A failed lane works attempt can try the compact kerb version next tick.
- Preserve the five-minute family rest after a witnessed action. Separate genuinely different works jokes if the owner wants works more than once per five minutes. Paint alone never qualifies.
- Keep a tiny shuffled bag of endings per family. Consume an ending only when its payoff was visible. Refill when the eligible endings are exhausted, avoiding the last one at the boundary.
- Keep a short history of recent successful locations by street stretch and side. Existing `road_rules.gd:234–245` remembers only the last site of each size, so a different intervening event can allow the same corner again.
- Pick the physical variation before validating the site. Cosmetic paint can come afterwards. Never independently randomise dimensions, vehicle orientation and moving paths.

The current dig's nominal share with all eight small kinds eligible is about **12.6%**, before failed placements and competing owners. Adding ten equal-weight entries would roughly halve it. Weighting and a smaller footprint matter more than adding jokes to the catalogue.

The first small attempt currently comes after 15–30 moving seconds. With placement and approach, I would aim for a first readable gag within approximately 25–40 moving seconds on a suitable road. Measure the third drive and the fifth minute as closely as the first minute.

## 5. Build order

| PR | Deliverable | Checks that should catch failure |
|---|---|---|
| 1 | **A trustworthy Behind baseline** | Extend `street_sample.sh`, `dev_harness.gd` and `street_beat.py`. Explicit Behind, Classic and Inside, 50 km/h fixture, drawn camera and owner logged, fixed seeds, visible-act counts, works counts, quiet gaps and rejection reasons. Include `--place-scenes=1` where testing fixed places. |
| 2 | **Sight and timing for existing scenes** | Extend `check_camera`, `check_crash_scenes`, `check_place_scenes`, `check_road_life`. Test a roof beyond the eye, between eye and actor, crown, deck, corner, stopped car, camera switch and interrupted 0.6 s visibility. Compare Classic on identical routes. |
| 3 | **More works and the argument** | Adjust family weighting and improve #1 and #6 with existing pools. Check daytime/night eligibility, loose cones and solid digger, gestures, zero extra argument draws, no ambient marker, default and forced placement. First owner-facing playable result. |
| 4 | **Reusable cast with one new skit** | Build #28. Extend place-scene validation for local clips, both kerbs, motion bounds, escaping actors and bilingual cues. Repeatedly place, clear, relocate and exhaust pools. Check no stale figures, bodies or world bounds. |
| 5 | **Compact works and variety** | Add #3 and #27, plus ending bags. Run long seeded tests beyond five minutes, missed acts, reroutes, street revisits, overnight hours and no legal sites. Measure successful unique works locations. |
| 6 | **Lane occupation proof** | Extend `check_crash_scenes`, `check_traffic_bodies` and route tests. Use the actual machinery and parked obstruction. Require bypass, safe return, no incursions, no stranded reservations, pool rollback, emergency and race transitions. Keep it disabled in ordinary play until proven. |
| 7 | **Release lane works and tune** | Enable #2. Repeat matched route measurements, real deliveries, wrong turns, traffic jams and a job starting mid-event. Only add further content where a measured gap remains. |

### Acceptance numbers

- **Behind** — 1–1.5 readable authored moments per moving minute across the five owners, with the distribution and worst quiet stretch reported separately.
- **Road works** — report witnessed works per ten driving minutes, distinct street stretches, and failed placement reasons. Compare with the new Behind baseline.
- **Repeat protection** — no family repeats within 300 game seconds after credit. No consumed unseen surprise.
- **Performance** — aggregate A56 change at most +0.25 ms. Record idle, active, first-use and worst search separately. Search below 2 ms per tick. Report p50, p95, maximum, draw calls and submitted geometry. The existing road timing counter covers only crash scenes and road life (`dev_harness.gd:1178–1181`).
- **Regression** — both city paths, unchanged overhead readability, no lane scene without a usable bypass, no route or job rendered inaccessible.

### Left for Claude

- Renderer-backed moving captures at 55, 40, 25 and 10 m, day and night, from Behind, Inside and Classic. Include an obscured approach and a busy avenue. Compare runtime and prebuilt cities.
- A56 and iPhone 11 before/after performance checks when authorised, including the first occurrence after launch and the densest simultaneous street activity.
- Real touch driving with collisions, including an interrupted scene, a delivery ring and a race starting while works are visible.

**Checked:** the complete plan, its predecessor, the named scripts, their camera and traffic dependencies, existing checks and measurement tools. Read-only inspection and projection arithmetic only. No game, renderer or device run. The skit rankings are design judgments awaiting moving footage.