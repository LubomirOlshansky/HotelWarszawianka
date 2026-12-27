- Light nudges make a small tap, harder crashes kick the view and buzz, and metal throws sparks while softer surfaces raise dust. Calm keeps the camera steady.

## Evidence

| Tier | Effective closing speed (m/s) | Sound | Metal sparks / other-surface dust | Shake | Vibration |
| --- | ---: | --- | ---: | ---: | --- |
| None | Below 2.5 | — | 0 / 0 | — | — |
| Tap | 2.5 | Soft thump | 3 / 3 | — | — |
| Knock | 5.0 | Hard thump | 10 / 7 | 120 ms | 50 ms at 0.60 |
| Crash | 10.5 | Crash | 20 / 13 | 200 ms | 85 ms at 0.75 |
| Big | 18.0 | Lower-pitched crash | 32 / 20 | 300 ms | 135 ms at 0.95 |

Light, standard and heavy classes scale measured closing speed by 0.8, 1.0 and 1.2. Per tick, the highest tier among newly opened contact episodes supplies the cues, with closing speed breaking ties. Continuous contact keeps its episode open. Each hit uses one particle pool suited to the surface. The camera shares the boat camera's view-plane translation. It uses squared decay, with a 40 ms directional punch on crash and big. The peak shake share before the punch is 0.18%, 0.38% and 0.70% of the view for knock, crash and big.

The three sound samples come from the existing one-shots. Big uses the crash sample at 0.87× base pitch and 2 dB above crash. The next impact replaces the previous impact's voice. **Open audio question** — does the deeper take read as a distinct big hit on the phone speaker?

`check_juice` passed the tier sweep, held contact and re-arm on all five presets, Calm, vibration routing and time-scale guard. `check_sfx` passed the sample, gain, pitch and single-voice checks. `check_collide_rules` passed the simultaneous-contact case and 36 wall cases. `check_handling` and all 155 `check_police` cases passed. The real-car race guard passed all four marks, matching the PR 3 Medium finishes to the tick.

The collision bench ran five alternating HEAD/candidate pairs per batch on headless Godot 4.7.2. Each run used 2,700 measured ticks and the same fixed tape. The combined column is the median of each pair's car-plus-traffic delta.

| Preset and batch | Car Δ µs/tick | Traffic bodies Δ µs/tick | Combined Δ µs/tick | Hit-frame p99 Δ µs |
| --- | ---: | ---: | ---: | ---: |
| Medium, concurrent checks | +10.71 | +6.15 | +16.86 | +12 |
| Medium, dedicated repeat | +2.63 | +2.36 | +4.99 | +17 |
| Mid2 | +2.30 | +1.77 | +4.07 | −20 |

The dedicated Medium repeat and the Mid2 batch met the +10 µs/tick budget. Every Medium run recorded 131 hit frames, 215 contacts and three junction passes. Every Mid2 run recorded 104 hit frames, 152 contacts and five junction passes. The route measures car physics and traffic bodies. It has no presentation listeners.

The headless draw structure measured two shadowless, single-surface particle MultiMeshes with 72 spark slots and 28 dust slots, using the same shared material before and after. Fifty hits left both node counts at two. The visible pool counts for idle, metal and mixed hits were 0/2/2 at HEAD and 0/1/2 in this change. The bench's headless counters returned zero rendered calls in both trees.

## Left for Claude

- Run the baseline and candidate rendered bench with the same Mac or phone settings. On Mac, from `game`, use `godot --path . --disable-vsync --quit-after 12000 -- --bench --nosave`. Record main, shadow and 2D passes. The normal bench runs a ghost route, so also record idle, one metal hit, one masonry hit and a mixed burst from the same camera and quality settings.
- Capture a dusk guard-rail scrape and a hard car hit so the sparks read, then a daylight wall or kerb hit for dust. Record a held contact and a separate second hit in one clip.
- Record the same hard hit with Calm off and on at the same zoom, with game audio. Use the phone check for haptic onset, touch control and feel after a ten-minute drive.
