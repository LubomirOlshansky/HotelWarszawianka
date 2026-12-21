# Ride the Jarmark chair swing — implementation plan

21 December 2026 · Around Warsaw · F's request

**Status:** plan by Codex Astra 6.3, reviewed by Opus 5.5 (section 11, which wins where they differ). Waits on F's go; not for build 22.

Research: [Riding the Jarmark chair swing tower](docs/research/2026-12-21-fair-swing-ride.md)

## Decisions

| Question | Recommendation |
|---|---|
| Experience | Option B. One boarding prompt, perspective seat camera, outside orbit camera, automatic return, immediate voluntary exit. |
| Owner | A new Activity-kit activity registered with the existing venue hooks. |
| Duration | 52 seconds, including 24 seconds at the top. |
| Chair | Reserve existing empty green chair 3, zero-based. |
| Synchronisation | One CPU pose sample drives the camera, player rider and entire tower carrier through a material uniform during the visit. |
| Driving | Keep the player's car visible and parked exactly where they stopped. |
| Comfort | Level horizon, eased motion, fixed foreground, 10-second revolution, optional 15-second revolution through `Access.calm`. |
| Reward | Free entertainment. No payment, progression or saved ride. Optional Fotka integration. |
| Season | Available year-round while the physical tower exists. Follow the future Christmas set when implemented. |
| Estimate | **4 agent-days** for the ride, plus **0.5–0.75** for Fotka. |

The first implementation milestone should prove that the perspective view actually looks good on the existing city. That is the largest uncertainty.

All proposed camera values and performance targets below require measurement.

## 1. Ownership and integration

Paths in this section are relative to `game/scripts/`.

### `fair_swing.gd` — new Activity

Extend `activity.gd`. Follow the walk-up pattern in `chair_race.gd:196–225,664–688` and the vehicle handover in `main.gd:3494–3527`.

The Activity owns:

- Proximity and boarding eligibility.
- The visit's elapsed time and view selection.
- The temporary player rider and controls.
- Taking and returning camera ownership.
- Parking, sound state and cleanup.

Use the kit's existing `IDLE` and `RUN` phases. The load, ascent, top and descent are intervals of the ride clock. They need no second activity state machine.

Implement these hooks.

| Hook | Responsibility |
|---|---|
| `install(ctx)` | Copy services, set tag and rescue policy, decline installation when the tower is unavailable. |
| `setup_in(ctx)` | Perform normal Activity setup and connect the context-button signal. |
| `joined(ctx)` | Finish wiring after director registration. |
| `_idle_tick(dt)` | Poll the boarding position at 5 Hz instead of running a call clock. |
| `_begin()` | Capture state, park the car, prepare the view and take the tower. |
| `_run_tick(dt)` | Advance ride time, detect phase crossings and request automatic completion. |
| `inside()` | Report whether the visit owns the player. |
| `view(cam, pitch, dt)` | Apply the current pose and camera through `venues.gd`. |
| `_ended()` | Restore every acquired resource and state exactly once. |

Set `rescue_calls = RescueCalls.HOLD`, `default_result = Result.NONE`, `is_job = false` and `flown = true`.

No invitation, telephone call, marker, target, status strip, score, payment or QUESTS entry.

The Activity director already handles mutual exclusion, other activities receiving start/end notifications and the quiet period after completion.

### `jarmark_rides.gd` — retain the existing place

The moving fair is already a place built on both city paths. Keep it that way.

At `jarmark_rides.gd:25–82`, retain references to:

- The unique ShaderMaterial created by `build()`.
- The tower's world axis.
- The terrain height used to construct the carrier.
- The moving mesh.

Expose a small interface for readiness, applying the temporary tower pose and clearing it.

The place remains responsible for the visual machinery. It has no boarding logic, cards, sound controller or separate activity clock.

### `places.gd` and `game_ctx.gd`

`Places.TABLE` already registers `jarmark_rides` at `places.gd:59`.

Add a generic lookup of successfully built place instances by table ID. Populate it in the existing build loop alongside `facts`. Keep the numeric performance facts separate.

Expose that lookup through `GameCtx`.

This avoids hard-coding a place script into main, which `check_place_scripts.gd:142–147` explicitly guards against.

### `main.gd` and `venues.gd`

There is already an appropriate integration point.

`venues.gd:25–51` accepts an object with `inside()` and `view()`, and supplies the vehicle sound mode during its visit.

Register the Activity alongside the chair race and drift stadium at approximately `main.gd:1906–1908` using `_join` and `venues.join`, with sound mode `foot`.

Main's existing venue hooks cover:

- Camera precedence in `_update_camera`.
- Vehicle switching.
- City command availability.
- Activity admission.
- Vehicle engine and tyre sound modes.

Document that a venue can temporarily use the live city.

Parent the Activity and controls under the root viewport. Put the rider's 3D geometry under `ctx.world`.

Extend `GameCtx` with only the missing services needed for camera restoration, place lookup, controls release, streamer access and optional photo capture.

Keep the implementation out of main. `tools/check_architecture.py:182–186` has a 7,448-line band for main, which currently contains 7,427 lines.

### `fair_swing_pose.gd` — new pure helper

Put the geometry, analytical motion curve and camera transforms here. Both the Activity and checks should use this helper.

Keep UI separate if needed in `fair_swing_ui.gd`.

Register every new script in `docs/architecture/systems.md`.

## 2. Boarding and return

### Locate the tower correctly

`landmarks/shared.gd:1133` gives `JM_TOWER = (137.7, 63.2)` in the market's local coordinates.

Convert using `Kit._jm_world()` from `shared.gd:1199–1201`.

Useful calculated reference points:

| Reference | Value |
|---|---:|
| Tower world XZ | −1034.29, 251.19 |
| Tower sector | −3, 0 |
| Distance from the eastern sector boundary | 10.29 m |
| Palace reference centre | −1214.25, 247.30 |
| Distance to Palace reference centre | Approximately 180 m |

Derive these in implementation from the existing constants.

`_jm_tower` builds a solid 5 m base. The chairs extend to 10 m. The ticket booth stands at local offset (+7.5, −2).

Start with an approach annulus of **14–20 m** from the tower centre. This keeps most of the vehicle outside the chair sweep.

Survey the open plaza approach, verifying walls, stalls, the maze, other attractions and the longest car's footprint. Restrict the prompt to verified approach arcs if necessary.

A candidate survey position is market-local `(125.7, 52.6)`, approximately 16 m from the tower. Treat this as unverified until driven on both city paths.

### Entry conditions

Poll at 5 Hz while idle.

Require:

- Normal car on the plaza's driving surface.
- Total speed at most 1 km/h for 0.4 seconds.
- No airborne vehicle, water, tunnel, bike activity or active vehicle transition.
- Visible driving HUD.
- No chase, running activity, waiting offer or incompatible camera moment.
- Tower, material and immediate sectors available.

Use `ctx.vehicle`, `free_now` and `start_blocker` from the director. Check the physical conditions again on the actual press.

Use 2 km/h as the moving-away threshold and modest outer-distance hysteresis.

### One context button

Add `fair_swing` to `hud.gd:PILL_RANK` at rank 1, matching the existing walk-up activities.

Use `pill_free_for`, `pill_shown`, `show_pill` and `context_pressed`.

The existing M key and pad A already reach the context button through `main.gd:_primary`.

**One press boards the player.** No confirmation card.

Never hide a context button owned by another system. If a rescue or tow takes precedence, withdraw the ride prompt and reacquire it when eligible.

### Parking transaction

On boarding:

1. Capture the car transform, parked state and processing mode.
2. Capture the helicopter state if changed.
3. Release held controls, touch pointers, brake, throttle and nitro input.
4. Call the car's `reset_motion()` and `reset_stall()`.
5. Set parked and disable its processing.
6. Keep the vehicle visible and solid.
7. Save driving camera configuration and HUD visibility.
8. Hide ordinary driving UI and enable the ride controls.
9. Prepare the necessary sectors.
10. Cover the camera cut with a short fade.

Keep the car parked through the `_read_input` branch around `main.gd:6420–6450`. Disabling the car alone does not prevent main from rewriting its input fields.

Do not move the car to the tower or to the seat.

The ordinary save/resume owner continues to see the parked car.

### Exit

The exit control works throughout boarding, ascent, the top, descent and camera swaps.

On voluntary exit:

- Freeze the ride at the current pose.
- Fade to opaque within approximately 0.15 seconds.
- Call `drop(true)` and run shared cleanup.
- Return to driving immediately.

At the end of 52 seconds, use `finish()` and the same cleanup.

There is no requirement to wait for descent after pressing Exit.

Cleanup restores:

- The tower's ambient shader animation.
- Rider and foreground visibility.
- Sound loops and radio duck.
- Camera projection, clipping planes, transform, aspect policy and view configuration.
- HUD visibility and hush.
- The parked vehicle's transform if disturbed, motion and processing.
- Helicopter state.
- Streaming requests.
- Normal controls after held inputs have been released.

Call `_cut_camera()` to reset the driving follow lead and recenter.

Use a saved-state validity flag and visit serial. Cleanup must be safe twice. Activity `_end()` sets the phase to IDLE before invoking `_ended()`, so cleanup cannot depend on `inside()` still being true.

### Pause and interruptions

Keep the city's simulation running during the visit.

Do not apply the padel court's `set_city_drawn(false)` behaviour. The ride needs the live city.

Ordinary external pause reasons should freeze the ride's elapsed clock. Never release someone else's pause reason.

Handle Escape, Android Back and gamepad B as voluntary exit before normal driving-menu routing.

On application suspension or focus loss, cancel the visit and restore the driving state immediately. Preserve existing wallet flush and car-position saving. No ride-time catch-up when the app returns.

## 3. Exact seat geometry and shader synchronisation

### What the current tower actually does

The geometry is defined by `landmarks/jarmark.gd:1351–1385`. The movement is applied by `game/shaders/jarmark_rides.gdshader`.

There are sixteen chairs, twelve occupied.

A crucial detail is that **the swing-out angle is already built into the mesh**. The shader rotates and translates the carrier. It does not animate the radial extension of the chairs.

| Part | Existing geometry |
|---|---:|
| Mast | 38 m |
| Carrier at top | 26 m |
| Carrier travel | 18.9 m |
| Spoke tip radius | 7.8 m |
| Chair radius | 10 m |
| Chair below carrier | 6 m |
| Chain sideways offsets | ±0.30 m |
| Chain radial spread | 2.2 m |
| Chain vertical separation | 5.1 m |

Preserve this geometry for the first version.

### Shared pose calculation

Move the repeated chair dimensions into shared constants or a pure chair descriptor used by `_jm_tower_spin` and `fair_swing_pose.gd`.

For chair index \(j\):

\[
\theta_j=2\pi(j+0.5)/16
\]

Let \(C\) be the tower's world XZ position, \(g\) the original terrain height, \(a\) the carrier angle and \(u\) the normalized lift.

\[
d=(\cos(\theta_j+a),\sin(\theta_j+a))
\]

\[
q=(-d_z,d_x)
\]

\[
Y_{carrier}=g+26-18.9(1-u)
\]

\[
XZ_{seat}=C+10d
\]

\[
Y_{seat}=Y_{carrier}-6
\]

The cushion top is 0.12 m above the seat bottom. The seat back is offset inward by 0.26 m.

The upper chain endpoints are at \(C+7.8d\pm0.3q\), 0.3 m below the carrier. The lower endpoints are at \(C+10d\pm0.3q\), 0.6 m above the seat bottom.

The shader's positive XZ rotation sends +X toward +Z. Godot's positive Y-axis yaw has the opposite sign. Use the actual rotation pair or construct the basis directly.

### Eye height

The existing rider's head is 0.52–0.74 m above the cushion.

Start the camera at seat bottom +0.76 m, about 0.04 m behind the centre, then tune against the model.

| Position | Height above terrain |
|---|---:|
| Lowest carrier | 7.10 m |
| Highest carrier | 26.00 m |
| Lowest cushion | 1.22 m |
| Highest cushion | 20.12 m |
| Lowest proposed eye | 1.86 m |
| Highest proposed eye | 20.76 m |

The requested 8–26 m inspection range matters for city quality, particularly for the outside camera. The actual seat view also needs testing below 8 m. An eye at 26 m would be inside the carrier.

### Which chair

Use **chair 3**, whose original spoke angle is 78.75°.

`_jm_tower_spin` currently adds riders only when `j % 4 != 3`. Chairs 3, 7, 11 and 15 are already empty.

Preserve chair 3 as the reserved seat, with an explicit exclusion from future crowd changes.

This avoids dynamically removing a rider from the combined mesh.

Build a small reusable player rider for the outside camera, with:

- Distinctive winter coat and hat.
- Seated body.
- Bent legs and boots.
- Hands on the safety bar.

For first person, show a mutually exclusive small foreground mesh containing the bar, hands, boots and short side chain sections. Exclude the player's head and torso.

Use the existing vertex-colour materials. Aim for one additional visible surface with shadows disabled.

The original chains slope inward above the seat. They may disappear behind an outward-facing eye. Attach two matching front restraint segments to the bar so they remain visible near the edges.

### Synchronisation mechanism

The ambient shader currently uses:

- TIME + 60 seconds.
- 150-second cycle.
- 20 seconds loading.
- 30 seconds ascending.
- 70 seconds at the top.
- 30 seconds descending.
- Angular speed 1.05 rad/s outside loading.

Retain that path whenever nobody is riding.

During a visit, add **one material-local vec4 uniform** to `jarmark_rides.gdshader`.

| Component | Meaning |
|---|---|
| X | Cosine of the carrier angle |
| Y | Sine of the carrier angle |
| Z | Signed vertical translation |
| W | Override enabled |

Use the override only for the tower's existing ride ID.

Apply the same supplied cosine and sine to vertices and normals, and the same signed translation to vertex height.

Leave carousel horses, teacups, Christmas-tree carousel and their TIME animation unchanged.

The Activity computes the pose once per rendered frame. Pack the values into the actual uniform vector, then use those same values for the CPU chair transform, rider and camera.

This removes dependence on matching two independently advancing clocks. It also prevents cumulative angular drift.

Do not introduce:

- Shader TIME readback.
- Per-frame mesh reconstruction.
- Separate camera and carrier accumulators.
- Physics interpolation between independent ride poses.
- Another moving tower mesh.

The existing `custom_aabb` already covers the full carrier drop and swept radius. Confirm it remains valid.

At boarding, cover the transition from the ambient phase to the stationary loading pose. At exit, clear the override behind the return fade.

This permits the ambient tower to be at another height when driving resumes. A continuous public carousel across boarding and return would require changing the ambient animation owner, with additional idle cost and complexity.

## 4. Ride timing and comfort

### Recommended cycle

| Seconds | Vertical movement | Rotation |
|---|---|---|
| 0–2 | Stationary at bottom | Still |
| 2–8 | Begin eased ascent | Still |
| 8–14 | Finish ascent | Ease into rotation |
| 14–38 | Hold at top | Constant rotation |
| 38–44 | Begin descent | Ease to rest |
| 44–50 | Finish descent | Still |
| 50–52 | Stationary | Return to driving |

Use smoothstep for both twelve-second vertical legs.

Starting the spin after six seconds of ascent places the seat approximately 10.55 m above ground. This reduces close passes beside the ticket hut.

Verify all sixteen chairs and their chains remain clear during the stationary loading pose.

### Analytical rotation

Use a smooth speed ramp with a closed-form integral.

Define \(H(x)\):

- 0 for \(x\le0\).
- \(x^3-x^4/2\) for \(0<x<1\).
- \(x-1/2\) for \(x\ge1\).

Then effective spinning time is:

\[
E(t)=6[H((t-8)/6)-H((t-38)/6)]
\]

\[
a(t)=a_0+\omega E(t)
\]

| Profile | Cruise speed | Revolution | Total turns |
|---|---:|---:|---:|
| Standard | 0.628 rad/s | 10 s | 3 |
| Calm | 0.419 rad/s | 15 s | 2 |

Both complete an integer number of turns and finish at the loading orientation.

Set \(a_0\) using the bearing to `PKIN_O`, chair 3's initial spoke angle and the integrated rotation at 26 seconds. This makes the Palace pass directly ahead at the midpoint of the ride.

The actual Palace model's framing may justify a small adjustment.

Use `Access.calm` for the slower profile and default to the outside camera there. Keep both cameras available.

Comfort rules:

- Zero roll.
- Fixed pitch.
- No artificial head bob or shake.
- No sudden yaw changes.
- Wide, stable FOV.
- Visible restraint hardware.
- Immediate exit.
- Optional subtle edge shading only if testing demonstrates a benefit.

The proposed speeds still require phone comfort testing.

## 5. Camera and city rendering

### Use the existing city camera

The current driving camera is orthographic, nominally 500 m back. `camera_shots.gd` uses a manually driven Phantom Camera host with orthographic resources.

Temporarily change the current city Camera3D to perspective through `venues.view()`.

This preserves the existing city SubViewport, post-processing quad, environment and streaming camera reference.

Wait for active and queued cinematic moments to finish before offering the ride.

During the visit:

- Return early from the normal camera update through the existing venue hook.
- Skip follow-camera lead, zoom and yaw updates.
- Skip `_snap_to_pixels`.
- Skip the orthographic `_camera_far` calculation.
- Suppress new cinematic target looks.
- Retain driving settings unchanged.

Restore the original camera configuration before exposing the first driving frame.

### Seat camera

| Parameter | Starting value |
|---|---:|
| Projection | Perspective |
| Aspect policy | Keep height |
| Vertical FOV | 66° |
| Horizontal FOV at 16:9 | Approximately 98° |
| Near plane | 0.08 m |
| Downward pitch | 7° |
| Roll | 0° |

Look outward along the chair's radial direction.

Frame the safety bar roughly 0.35–0.45 m forward and 0.18–0.25 m below the eye.

The Palace façade and clock should sweep through the centre. The upper spire may crop at this distance. Adjust framing after viewing the actual model.

### Outside camera

Begin with:

- Perspective, 55° vertical FOV.
- Near plane 0.3 m.
- Radius 24 m around the tower.
- Height 6 m above the chair.
- Aim point approximately 1.5 m above the chair, near the tower axis.
- Slow independent orbit of roughly 0.10 rad/s, eased with the ride.

Compose at least one peak pass with the rider visible in front of the Palace.

For this composition the camera should be east of the tower, with the player on the near side. The optimal moment differs from the outward-facing seat shot.

Use a short dip to dark for camera swaps. Keep the ride clock running. Avoid flying the camera through the mast.

### Streaming

`sector_streamer.gd` already computes the real frustum and clipped view box using camera rays. Its normal load reach is 704 m, keep reach 960 m and vehicle safety reach 40 m.

Keep `cam_focus` fixed at the tower centre. Continue passing the actual parked vehicle position separately.

This prevents the orbit from generating false driving look-ahead.

Before boarding:

1. Verify the tower and Palace sectors are loaded.
2. Determine the sector footprint covering a complete turn in either camera.
3. Include the far-plane corners at the widest supported aspect ratio.
4. Check residency during approach.
5. If necessary, add a bounded region request through the existing `_add_expect` queue.

`expect_shot()` constructs orthographic planes. It needs a separate region-based helper if perspective prefetch is required.

Release requests by identity with `drop_expected()`.

Avoid synchronous `finish_view()` during boarding. Allow up to 1.5 seconds of additional preparation on the driving view. If necessary geometry is still missing, return safely and allow another attempt.

The whole-city path needs no streaming wait.

### Far plane and quality

Proposed initial settings:

| Tier | Far plane | Haze range | Existing quality retained |
|---|---:|---:|---|
| Low | 260 m | 190–250 m | 0.5 MP, no shadows/glow, 30 fps |
| Medium | 280 m | 200–270 m | 0.5 MP, existing shadow tier |
| High | 320 m | 215–310 m | 0.96 MP, 2048 shadows |
| Ultra | 320 m | 215–310 m | Existing MSAA and shadows |
| Max | 320 m | 215–310 m | Manual quality extras |

Add any quality-dependent values to `tiers.gd`. Resolve Auto through the existing owner.

The Palace reference centre is about 180 m away. Check its entire visible silhouette against the Low far plane.

### Post-processing

`game/shaders/post.gdshader` already reconstructs view-space position using inverse projection and division by W.

Use the existing pass for an optional ride-specific depth fade into the current sky gradient.

- Blend distant surfaces and their outlines before grading.
- Preserve the current day, dusk and night sky colours.
- Reach full haze before the far plane.
- Disable the existing orthographic reflection march during the perspective visit.
- Avoid new full-screen passes and building shader changes.

Keep `time_of_day.gd` in control of lighting, emission and night appearance.

Inspect wet-road streak cards and rain parallax. Temporarily suppress effects that assume the driving camera's projection.

### Vehicle-specific rendering

Main continues doing work after `_update_camera`.

Reuse Fotka's suppression of the vehicle-centred building and foliage holes at `main.gd:5946–5955`.

Also suppress the tunnel cut, vehicle x-ray, car marker and driving peek.

`map_builder.gd:update_fine` uses an orthographic view width. Supply an explicit stable ride detail width, initially 180 m, to suppress fine groups above `FINE_VIEW = 170`. Trial 120 m on High and above if foreground quality requires it.

Restore ordinary detail selection on return.

### Visual inspection priorities

Review a continuous sweep for:

- Roof undersides and missing back faces.
- Floating architecture and unfinished building backs.
- Streets ending against the background.
- Proxy buildings replacing the Palace.
- Billboard foliage seen horizontally.
- Pole and wire aliasing.
- Night lighting, emission and atmospheric visibility.
- Ticket booth, chairs and chains intersecting.
- Jumps between loading, ascent and return.

Fix composition, camera distance and haze first. Add local backing geometry only where unavoidable.

Any static geometry changes require the normal bake and parity workflow.

## 6. Sound, HUD, language and photography

### Sound

Use `sfx.gd` and the established mixer.

| Sound | Implementation |
|---|---|
| Wind | Seamless Ambience loop driven by height and angular speed. |
| Fair music | Quiet original music-box phrase on Music, receding during ascent. |
| Safety latch | Existing suitable one-shot or a new registered Sfx shot. |
| Radio | Named duck, initially −18 dB, faded in and out. |
| Vehicle | Venue `foot` mode suppresses engine and tyres. |

Create original synthesised material through `tools/make_sfx.py`.

Keep positional city sounds anchored near the tower. Avoid rapidly rotating the sound listener with the chair.

Acquire the radio duck once and release it on every exit. Preserve other active ducking reasons.

### Haptics

Use `Access.buzz`.

One light latch pulse and one gentle landing pulse. Start with approximately 18 ms at 0.25 strength.

Respect vibration settings. No continuous vibration.

### HUD

Hide the ordinary driving HUD and hush its messages.

Create a separate root CanvasLayer with two controls, using `ui_kit.gd`, safe-area positioning and Access text scaling.

- Persistent Exit.
- Destination-labelled camera swap.

Minimum 44-point touch targets. Preserve visibility during transitions.

Support touch, keyboard C for camera, Escape for exit, pad X for camera and pad B for exit.

### Polish and English

Store the new pairs in `game/data/dialogue.json` under a `fair_swing` group with tagged entries.

Use the current `Lang.pick` behaviour to display the selected language.

| Purpose | Polish | English |
|---|---|---|
| Board | NA KARUZELĘ | RIDE THE SWINGS |
| Exit | WYSIĄDŹ | GET OFF |
| Outside | Z ZEWNĄTRZ | OUTSIDE VIEW |
| Seat | Z KRZESEŁKA | SEAT VIEW |
| Preparation failed | Chwilka, karuzela się szykuje. | The ride’s getting ready. Try again in a moment. |
| Optional photo | Przytrzymaj, żeby zrobić fotkę | Hold for a photo |
| Photo saved | Pałac w kadrze? Fotka zapisana. | Got the Palace in shot? Photo saved. |

Keep the ride quiet enough for the player to enjoy the city. No radio host interruption or compulsory dialogue.

### Optional Fotka

A photo owner already exists in `fotka.gd`.

Its normal path opens an orthographic camera, hides the HUD, saves an image and evaluates Kadr rewards.

Extract the reusable image-saving portion of `shoot()` at `fotka.gd:381–415`.

During the plateau, allow one deliberate hold of the camera-swap button for 0.6 seconds. A normal short press still swaps views.

Capture the existing rendered city SubViewport after post-processing and before root UI.

Requirements:

- No extra camera takeover.
- No Kadr evaluation, respect or notebook stamp.
- No automatic photograph.
- One photograph per visit.
- No disk writes under `--nosave`.
- Exit remains responsive.
- Discard stale callbacks using the visit serial.
- Defer PNG encoding and file writing until return if needed for smoothness.

Keep this in a separate optional PR. Drop it if the readback produces a noticeable hitch.

## 7. Season and save behaviour

**The Jarmark currently exists all year.**

The relevant evidence is:

- `landmarks.gd:2570,3364` finds and builds the market.
- `places.gd:59` installs its moving parts.
- `places.gd:283–293` switches summer meshes.
- `weather.gd:106–121` implements the Lato/Zima setting.
- `crowds.gd:1846` governs the market's shoppers between 11:00 and 22:00.

Market attendance and physical availability are separate.

Allow the player to ride even when the shoppers have gone home.

`docs/design/seasons-switch-plan.md` proposes a Christmas set from 1 December through the end of February. When that owner lands, follow its effective availability.

Off season:

- No prompt, rider, sound or ride-specific streaming.
- Return safely before live removal.
- Release the old place reference.
- Rebind once on the next appearance.

Do not introduce a calendar inside the Activity.

### Persistence

No new wallet or settings fields.

The existing car-position save continues normally. Closing the game during a ride resumes through the ordinary vehicle recovery behaviour.

The optional explicit photograph is the only additional persistent output.

## 8. Verification and performance

### Extend existing checks

| Check | Coverage to add |
|---|---|
| `check_place_scripts.gd` | Tower axis, reserved empty seat, single surface, AABB, runtime/phone-map parity and override reset. |
| `check_camera.gd` | Chair transforms, camera framing, zero roll, analytical timing, equal poses across frame rates and restoration. |
| `check_activity.gd` | Admission, competing calls, HOLD policy, early exit, automatic completion, repeated visits and unchanged rewards. |
| `check_stuck_offer.gd` | Context-button ranking and withdrawal. |
| `check_hud.gd` | Both controls, safe areas, large text, languages and optional photo gesture. |
| `check_gamepad.gd` | Single action per press, swap and exit. |
| `check_pause.gd` | External pause, focus loss and cleanup. |
| `check_heli_switch.gd` | Vehicle switching blocked during visit and restored afterward. |
| `check_streaming.gd` | Sector seam, perspective footprint, timeout and request release. |
| `check_tiers.gd` | Quality values and Low cap. |
| `check_shader_budget.gd` | Ride and post shader budgets. |
| `check_sfx.gd`, `check_mixer.gd` | Loop imports, bus ownership, duck stacking and cleanup. |
| `check_dev_flags.gd` | Flag parsing, harness selection and release behaviour. |
| `check_save.gd` | Unchanged save schema and parked-car recovery. |

Use `game/tools/fakes.gd` for existing stand-ins.

Test exits at 0, 1, 8, 26, 44 and 51.9 seconds, during a swap and on the exact automatic-end frame.

Run twenty consecutive visits and inspect retained nodes, material state, controls and memory.

Test the pose at 30, 60 and 120 Hz and irregular intervals. Require CPU geometry agreement within 1 mm. Renderer-based chair alignment should remain within approximately one native city pixel.

### Debug harness

Add a proposed `--fair-swing=` selector to `dev_flags.gd:parse_with`.

| Value | Behaviour |
|---|---|
| `door` | Start at the verified boarding spot and wait. |
| `seat` | Press the real prompt and ride in first person. |
| `outside` | Start the ride in outside view. |
| `swap` | Swap at 12 and 32 seconds. |
| `abort` | Exit at 26 seconds. |
| `calm` | Exercise the slower motion profile. |

Register it in `wants_harness()` and document it in the archive's flags table.

Implement test driving in `dev_harness.gd`. Exercise normal eligibility and the actual button. Reject incompatible ghost-route or camera modes.

Log the first visible ride frame, phase milestones, chair position, eye height, view, Palace bearing and return.

### Phone limits

Use the archive's Performance budgets section at `docs/archive/DEVELOPMENT-full.md:5336`.

| Metric | Acceptance |
|---|---|
| Total frame draws | Existing absolute ceiling of 500. |
| Typical High view | Proposed working target of 360 or fewer. |
| Additional idle draw calls | Zero. |
| Additional player geometry | One visible 3D surface, no shadow caster. |
| Reference phone | 60 fps, 16.67 ms, 1% low ≥55. |
| Low tier | Respect 30 fps cap, proposed 1% low ≥28. |
| Incremental ride script cost | Proposed p95 ≤0.2 ms. |
| Streaming main-thread work | Existing 3 ms guidance. |
| Sector-loading frame | Existing 33 ms ceiling. |

The static fair is already documented at 190,815 triangles against its 192,000 budget. The moving place has one draw item and a 4,500-triangle allowance.

Measure the entire scene from the seat. The different frustum can dominate frame cost even with almost no new geometry.

Use `bench.gd:passes`, `sample` and `report`. Capture main, shadow and canvas draws separately, triangle counts, script time, worst frame, p95/p99, pipeline compilation and memory.

Extend the ride probe to measure boarding through return. The ordinary 240-frame settle and default 600-frame measurement would crop the experience.

Run matched parked baselines, ride views and standard ghost-route regression benches.

## Left for Claude

All renderer and device measurements remain outstanding.

### Renderer runs

After implementing the proposed flags, use commands of this form.

**Parked baseline**, after verifying the proposed spot:

```sh
godot --path game --rendering-driver metal --rendering-method mobile --resolution 2868x1320 --quit-after 6000 -- --nosave --notitle --free --prebuilt --quality=high --at=-1048.4,243.6 --probe --bench-frames=1200 --bench-seconds=20
```

**Full seat probe:**

```sh
godot --path game --rendering-driver metal --rendering-method mobile --resolution 2868x1320 --disable-vsync --quit-after 30000 -- --nosave --prebuilt --quality=high --time=night --fair-swing=seat --probe --bench-frames=25000 --bench-seconds=75
```

**Shots**, assuming the first ride frame is 300:

```sh
godot --path game --rendering-driver metal --rendering-method mobile --resolution 2868x1320 --fixed-fps 60 --quit-after 6000 -- --nosave --prebuilt --quality=high --time=night --fair-swing=seat --shots=300,780,1140,1560,1710,1860,2010,2160,2580,2940,3300,3480 --out=shots/fair-seat
```

**Ordinary regression bench:**

```sh
godot --path game --rendering-driver metal --rendering-method mobile --resolution 1920x1080 --disable-vsync --quit-after 12000 -- --nosave --prebuilt --quality=high --bench
```

Adjust shot frames from the logged first visible ride frame. Capture quarter-turn intervals around the 26-second Palace pass.

Repeat for:

- Runtime and prebuilt cities.
- Seat, outside, swap, abort and calm.
- Day, dusk, night, rain and winter.
- Low through Max and Auto.
- Wide and narrow screens.
- Slow streaming with `--stream-slow=100 --stream-log`.
- Cold entry and repeated visits.

Inspect motion continuously as well as stills.

Run renderer-backed `bake_city`, turntables and closeups if static art changes require them.

### Phone verification

With F's device-run approval, measure the real capped experience on representative 30 and 60 fps hardware.

The archive specifically calls for a near-Palace phone benchmark for this market.

Check comfort, sustained pacing, thermal behaviour, audio balance, emergency exit, re-entry and return to driving.

Keep ordinary entry gated until the perspective experience passes.

## 9. PR split

| PR | Agent-days | Deliverable |
|---|---:|---|
| 1. Pose and perspective proof | 1.0 | Shared geometry, material override, minimal gated Activity, reversible camera and debug start. Prove Palace framing and full sweep. |
| 2. Playable round trip | 1.25 | Boarding, parking, timing, view swap, player rider, controls, language and interruption handling. |
| 3. City and phone readiness | 1.75 | Streaming, haze, LOD, quality, sound, haptics, checks, shots and performance evidence. Enable normal entry. |
| 4. Optional Fotka | 0.5–0.75 | Reusable capture, deliberate gesture, deferred save and regression checks. |
| **Total** | **4.5–4.75** | Including optional photo. |

Each PR includes its corresponding change note, architecture bookkeeping, checks and relevant audit evidence.

The estimate assumes the existing city can support the view with modest local corrections. A substantial skyline or fair geometry rebuild needs separate estimation.

## 10. Open questions for F

| Question | Working default |
|---|---|
| Is the slower rotation exciting enough compared with the reel? | Ten seconds per revolution, with a fifteen-second calm profile. |
| Does the Palace need to fit completely in frame? | Prioritise the authentic seat height, clock and façade. Tune FOV after viewing the actual shot. |
| Should the ride close with the market crowds? | Keep it available whenever the tower exists. |
| Is a top photograph worth another gesture? | Ship the core ride first. Add Fotka independently. |

**Recommendation:** Start with PR 1. The decisive proof is a continuous night-time revolution from the actual seat, with the Palace passing behind stable chair hardware at an acceptable frame cost. Once that works, the remainder fits the existing game architecture.

## 11. Opus review (21 Dec): go with changes

Almost every file, line and API the plan names was checked and exists (activity hooks, venues,
PILL_RANK, Fotka, streamer, FINE_VIEW, the chair geometry, the shader's cycle and rotation sign,
the material uniform). The gameplay wiring and the shader override are sound. The weak part is the
perspective seat camera: the city has never been drawn in perspective.

| Severity | Weak spot | Evidence | Change to the plan |
|---|---|---|---|
| high | The outline pass marks any depth jump over a fixed 1.5 m; in perspective, ground at a shallow angle crosses that from ~35 m (eye 2 m) to ~110 m (eye 20 m): far ground outlined everywhere | `post.gdshader` `depth_threshold` | relative (depth-scaled) threshold during the ride, in PR 1 |
| high | Traffic and pedestrians spawn and cull against an orthographic view box; in the seat view they pop in and out every turn | `traffic.gd` ~1425-1448, `pedestrians.gd` ~810/868/1049 | freeze their view inputs to the pre-ride camera; haze hides the far |
| high | main.gd has no room: functions 258 of a 258 band (lines 7427/7448) | `tools/check_architecture.py` band | one shared "a venue owns the city camera" test joined to the existing Fotka conditions, no new main function |
| med | One ortho shadow map up to 900 m gives coarse, crawling shadows near the seat | main.gd shadow distance | cut the shadow distance to ~80-120 m while riding, measure |
| med | Road and marking layers are pulled toward the camera (up to 0.46 m); fine in ortho, slides in perspective | `ground.gdshader` | depth-only offset in perspective, or test on the low pass |
| med | 7° down tilt + 66° FOV: frame top at 180 m is ~108 m up, so the Palace spire and maybe the clock are cut off | section 5 | tilt up at the top of the ride, or accept the crop |
| med | No pixel snap in perspective: chains, poles, outlines shimmer at 0.5 MP | | judged in the PR 1 spike, not polish |
| low | Streaming over-specified: the 3x3 sectors round the parked car already cover a 320 m far plane | `sector_streamer.gd` | assert the sectors are loaded; drop the region helper and wait |
| low | `flown = true` means "not in the car" and lets it start from the helicopter | `activities.gd` | drop `flown` |

Revised order and estimate (replaces section 9):

| Step | Agent-days | What |
|---|---:|---|
| A. Ride loop, game camera | 1-1.5 | board, car parked, player in chair 3, tower pose override, get out; the normal (orthographic) camera zoomed in and following the chair round and up. Ships "sit in, spin, rise, get out" with no rendering risk |
| B. Seat-view spike | 0.5 | dev flag: city camera in the seat in perspective, with the outline fix and traffic freeze; night shots + Mac bench; go/no-go for C |
| C. Seat view | 2.5-3 | perspective seat + outside cams, haze, shadows, traffic/walkers, checks, phone evidence |
| D. Photo at the top (optional) | 0.5-0.75 | Fotka capture |
| **Total** | **4.5-5 (+0.5-0.75)** | |
