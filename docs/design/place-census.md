# A0 destination census

Use a debug build with a prebuilt city. The place manifest in `dev_harness.gd` keeps the
39 directed approach seeds, frontage references and source notes. The kiosk, Patelnia,
Schodki and the Daszyńskiego morning rush serve as positive controls. Trzech Krzyży at
02:00 is the quiet control. Muranów records the elevated cinema doors and the forecourt
separately.

```sh
python3 -I tools/place_exposure.py 03a --seed 17 --repeat 2
python3 -I tools/place_exposure.py --matrix core
python3 -I tools/place_exposure.py --matrix supplemental
python3 -I tools/place_exposure.py --matrix winter 03 14 31 kiosk patelnia schodki
python3 -I tools/place_exposure.py --matrix shortlist 03 14 31
python3 -I tools/place_exposure.py --matrix shortlist 03 14 31 --size 65
python3 -I tools/place_exposure.py 03a --seed 17 --production-owner-seeds
python3 -I tools/place_exposure.py --read build/place-census/*.json --json
```

The core matrix runs both directions and seeds 17, 43 and 101 at 40 m, High quality and
Low traffic. It covers Friday 17 July 2026 at 11:00, 13:00, 19:00 and 23:01 in clear
weather, plus 23:01 in rain. The supplemental matrix adds the late club, Centralna bus,
weekend and control timings. The winter matrix uses Friday 11 December with clear and
winter precipitation. The shortlist matrix uses four tier/traffic pairs. Repeat it at 65 m to check
robustness. Save one production-owner-seed control per site.

Every pass is bounded by the engine and the runner's wall timeout. The run writes a
unique JSON report and engine log under the ignored `build/place-census/` directory.
A legal approach traverses 240 m in the kerb lane after a four-second stationary wait.
The report records the actual directed edges and the effective start and end configuration.
When a manifest edge cannot support the full pass, a nearby legal route can supply the
approach. Its selected seed is recorded alongside the manifest seed.
An unavailable direction has no samples. An interrupted run fails validation.

The scored window runs from 60 m before to 40 m after the closest point to the frontage.
Each of the 60 samples records projected people, people in the same-level forward 30 m
half-disc, the intersection and projected people within 18 m of the frontage. Pedestrian
slots and separate human batches are disjoint. Prop and umbrella batches are excluded.
Visible encounter intervals are joined by encounter identity. The continuous diagnostic
restarts on a miss. Quiet gaps include the time before the first and after the last
continuous readable action. Samples retain the number of pending sectors so repeat runs
can be checked against the streamer's readiness.

A frontage needs at least two projected seconds. A quiet candidate needs two of the three
screening seeds with a local median under three, zero continuous readable actions and a
quiet gap of at least nine seconds. The same timing thresholds with a local median of
three or more identify populated, motionless candidates. Short windows, unavailable
directions and the deliberately quiet control stay in the table with their status.

Projection omits building occlusion and the posed rig bypasses player-car physics and
collisions. Check the frontage in phone-sized footage and make a real driving pass
before ranking. Add a `phone_verdict` to reviewed report copies. The summariser ranks
a qualifying `Confirmed failure` by failing seed share, longest gap and visible-ahead
density, then opening or mission relevance. The opening slot defaults to 1 and other
slots default to 0. Reviewed report copies may supply an `opening_mission_relevance`
value for this tiebreak. Keep unavailable and
rejected rows in the published table. Repeat the census after A2–3 before commissioning
a scene.

For the existing street controls, use `tools/street_sample.sh` with the prebuilt city.
Keep Marszałkowska, Hoża and Powiśle at their original 120 moving seconds and the preset
date of 11 December 2026. Run the guided delivery with `--opening-drive` in place of
the route switch, using the same bounded engine command and `--nosave`.
