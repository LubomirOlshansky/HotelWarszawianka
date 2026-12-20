- Nearby drivers brake for cars cutting into their path. Their brake lights come on, the car dips under hard braking, and a hard hit sets off the hazards while the driver recovers.

## Roadmap

- added: "Living street S5b: predictive braking, brake lights, nose dip and bump recovery"

## Decisions

- ADR-0047

## Evidence

Traffic Manners owns the two-second look and adds braking for a predicted physical conflict. The existing lane look supplies the physical leader and bumper gap on each drive step. A newly registered lane entrant can enter that look immediately. Crossing checks advance through traffic in round-robin order, examining up to eight driver slots and running up to four crossing looks per frame. A driver holding its lane reads adjacent traffic from the small list of vehicles currently moving across. The footprint sweep follows the committed lane or connector in four segments where the path bends. A player crossing uses the supplied yaw and velocity. The existing emergency clamp, tram and walker clearance, scripted holds and race traffic policy still apply.

Brake lamps follow measured deceleration with a 0.25 s hold and stay lit while waiting at a stop. The body instance pitches around its front ground contact. The road-light pools receive the flat transform first, and the collision body keeps its yaw. The change uses the existing MultiMeshes and lamp bits with zero added draw calls. The original 0.24 s skid chirp comes from `tools/make_sfx.py` and plays through Sfx at −20 dB, with an eight-second driver cooldown, a three-second shared cooldown, and one positional voice.

Lane changes already commit by updating the lane registration. A hit clears the obstruction episode that could request a new change, and the existing offset controller resumes the committed move after the shove and daze. The bump signal still goes to its existing listeners. Dialogue's nine-second cooldown allows one line during a recovery.

### Reviewer verification

```sh
tools/verify.sh --only=trafficbodies,racebench,raceplanner,rivals,police,crashes,roadlife,buses,devflags,architecture,tailstreaks,sfx
godot --headless --path game --quit-after 200000 --script res://tools/check_traffic_bodies.gd -- --nosave --runtime-levels
tools/street_sample.sh --headless --runtime --traffic-census --routes=marszalkowska,hoza --seeds=17
```

The runtime level check uses the JSON sector index. The cut-in fixture exercises 60 Hz, 30 Hz and an accumulated 0.12 s step. It recorded 12 contacts with the look disabled and zero with it enabled. All 12 conflicts were recognized on the first step.

The verification set passed 11 checks and reported the existing architecture ratchet warning for private busy tests in `main.gd`. The simulation results agreed with the baseline across all 44 race-bench races, the planner checks and the 1,020 rivals checks.

In three interleaved Linux headless runs per version, the 90 s traffic stand at Książęca and Kruczkowskiego averaged 27 drivers with 17.2 visible. The median run mean was 0.716 → 0.730 ms per frame (+0.014 ms) and the median p95 was 0.945 → 0.957 ms (+0.012 ms). Both deltas meet the 0.025 ms mean and 0.080 ms p95 limits. The traffic footprint overlap audit counted 36 pair occurrences in 800 samples for each run. The timing covers the full traffic step on the dummy renderer. The `_path_gap` rewrite in the existing junction look is a behaviour-neutral optimisation: a projection bound skips out-of-corridor work while keeping its metre samples, and `check_traffic_bodies` guards it by comparing 2,000 deterministic junction sweeps with the original sampler (results must be equal).

The headless runtime census compared seed 17 against the starting commit for 120 moving seconds per route. It counts the start of a braking episode above 9 m/s with actual deceleration stronger than 7.5 m/s². The denominator is sampled town-profile exposure within 60 m on the player's level and in view.

| Route | Hard brakes before → after | Eligible car-minutes before → after | Hard brakes per car-minute before → after |
| --- | ---: | ---: | ---: |
| Marszałkowska | 7 → 7 | 2.992 → 3.175 | 2.340 → 2.205 |
| Hoża | 0 → 0 | 2.108 → 2.592 | 0.000 → 0.000 |

Before the optimization, the S5b replay on Hoża recorded two onsets on edge 4357 at census times 88.867 s and 89.367 s. The existing gap solver requested −90.18 and −734,046.57 m/s² before the emergency limits. The predictive cap was inactive at the first onset and requested −8 m/s² at the second, where the near-zero-gap velocity clamp applied. The starting commit also used that solver. At 89.367 s it had a 15.24 m binding gap and requested −2.34 m/s² in its own traffic sequence. The optimized replay recorded zero hard brakes and retained the legacy gap and velocity limits. The route rig drives the player's pose directly with collisions disabled, so the replay measures hard-brake frequency and the synthetic cut-ins supply the contact comparison.

On the rendered city, capture the same cut-in by day and at night. Check the front wheels against the road, the brake lamps at a red light, and the road-light pools during a hard stop. Repeat the timing comparison on iPhone 11 with the same traffic density and camera view. The target is an added 0.025 ms average and 0.080 ms p95.
