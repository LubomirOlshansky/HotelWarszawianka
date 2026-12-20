## Roadmap

- added: "Living street C1: document the traffic seam (T2) and establish the town census (T0)"

## Evidence

### Census

`--traffic-census` uses the debug harness that `main.gd` loads through `dev_flags.gd`. It prints one
JSON line prefixed `traffic census:` per simulated minute and a final partial line at quit. The
normal run can stand or use the street route rig. The census leaves traffic decisions in their
owners and uses the same city and camera during the run.

```sh
godot --headless --path game --fixed-fps 30 --quit-after 7200 -- \
  --nosave --free --notitle --no-input --street-sample --street-seed=17 --traffic-census
GODOT=godot zsh tools/street_sample.sh --headless --runtime --traffic-census
```

Both headless commands use the JSON sector split (`python3 -I tools/bake_sectors.py`). The runner
keeps minute rows in each route log. On the prebuilt city, use `tools/street_sample.sh --traffic-census`.

| Metric | Definition |
| --- | --- |
| Town cars seen | Unique Driver generations in the geometric traffic camera view on the player's level, sampled at 2 Hz or seen committing a lane change. Covers ordinary cars, taxis and vans in town mode. Parked, scripted-route, crazy/race and emergency drivers are outside this population. |
| Speed ratio p10/p50/p90 | Nearest-rank percentiles of `v / e_speed` over the car samples, including stops. `null` for an empty sample. |
| Lane changes per car-minute | Successful `_change_lane` and siren `_change_lane_to` commits in view divided by sampled car-minutes. The JSON gives the two commit counts separately. `null` when car exposure is zero. |
| Town overtakes | A completed pass that was initiated because the lead town car was travelling slower than the follower's desired pace. C1 reports zero because that policy is still S5c work. |
| Horns per minute | Road-car horn one-shots requested in view, after the owning policy's cooldowns and before audio muting or voice culling. A double horn is one request. |
| Long stops | Unique town cars observed below 0.3 m/s for longer than the full 46 s junction signal cycle, from the existing stop clock. |
| Junction lane changes | Commits on a connector or within `PATH_EXIT` (6 m) on the outgoing edge. |
| Walkers on carriageway | Mean ordinary walkers per poll inside the nearest same-level baked lane strip, with a 3 m search radius from the lane centre. This proxy can miss walkers at wide lane edges and in the centre of junction connectors. |
| Trams held | Distinct trams whose nose was in view while stopped by the road-car clearance test. This measures road obstruction; timetable dwell, rail signals and queued trams have their own logic. |

### Baseline

The route preset uses daylight at 11:00 on scenario day 2026-12-11, High quality, Low traffic and
30 fixed frames/s. The route rig drives the existing Marszałkowska, Hoża and Powiśle routes for
120 moving seconds each. It sets the player's pose and velocity directly with collision off. The
sample seeds drive the global and street-event dice. Traffic's spawn generator uses its usual 2026 seed. The
census measures geometric view exposure. The sandbox baseline uses the headless runtime city
from the JSON split of the checked-in map, with GUGiK terrain and LoD2 outputs absent. The
prebuilt-city run requires a rendered city bake.

| Route | Seed | Minute | Cars seen | Speed ratio p10/p50/p90 | Changes/car-min | Overtakes | Horns/min | Long stops | Junction changes | Road walkers, mean | Trams held |
| --- | ---: | ---: | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Marszałkowska | 17 | 1 | 21 | 0.000/0.649/0.965 | 0.000 | 0 | 1 | 0 | 0 | 0.158 | 0 |
| Marszałkowska | 17 | 2 | 14 | 0.029/0.768/0.924 | 0.000 | 0 | 0 | 0 | 0 | 0.192 | 0 |
| Marszałkowska | 43 | 1 | 21 | 0.000/0.649/0.965 | 0.000 | 0 | 1 | 0 | 0 | 0.158 | 0 |
| Marszałkowska | 43 | 2 | 13 | 0.000/0.746/0.924 | 0.000 | 0 | 0 | 0 | 0 | 0.192 | 0 |
| Hoża | 17 | 1 | 7 | 0.689/0.852/0.922 | 0.000 | 0 | 0 | 0 | 0 | 0.000 | 0 |
| Hoża | 17 | 2 | 10 | 0.000/0.597/0.903 | 0.000 | 0 | 0 | 0 | 0 | 0.008 | 0 |
| Hoża | 43 | 1 | 7 | 0.689/0.852/0.922 | 0.000 | 0 | 0 | 0 | 0 | 0.000 | 0 |
| Hoża | 43 | 2 | 9 | 0.000/0.597/0.903 | 0.000 | 0 | 0 | 0 | 0 | 0.008 | 0 |
| Powiśle | 17 | 1 | 5 | 0.740/0.858/0.909 | 0.000 | 0 | 0 | 0 | 0 | 0.050 | 0 |
| Powiśle | 17 | 2 | 7 | 0.000/0.477/0.872 | 0.000 | 0 | 0 | 0 | 0 | 0.008 | 0 |
| Powiśle | 43 | 1 | 5 | 0.740/0.858/0.909 | 0.000 | 0 | 0 | 0 | 0 | 0.050 | 0 |
| Powiśle | 43 | 2 | 6 | 0.000/0.478/0.877 | 0.000 | 0 | 0 | 0 | 0 | 0.008 | 0 |
