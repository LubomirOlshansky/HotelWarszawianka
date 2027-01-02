#!/bin/zsh
# Run the daytime exposure census on the existing S2a routes, keeping JSON and logs per drive.
#   GODOT=/path/to/godot DISPLAY=:83 tools/street_sample.sh
#   tools/street_sample.sh --routes=hoza,powisle --seeds=17,43
#   tools/street_sample.sh --headless --runtime --traffic-census
#   tools/street_sample.sh --clubs --hours=12:55,13:15
# --headless collects geometric projections without a renderer, for diagnostics.
# --runtime uses the JSON sector split. --geometry-only omits sector mesh builds in headless runtime.
# --traffic-census adds minute rows and the crash reaction audit.
# --traffic=busy overrides the Low-traffic street preset.
# --view=behind (the player's default), classic or inside: the camera of the drive (until 2026-12-31
#   none was passed, so every sample measured the Classic view).
# --roof=on adds the roof cargo of road_life.gd, which test runs leave out like the other automatic scenes.
# --seconds=300 runs a longer census on Marszałkowska or Aleje Jerozolimskie.
# NW_STREET_SAMPLE_LIMIT is the wall-clock limit per run, including city startup.
set -eu

ROOT=${0:A:h:h}
GAME=$ROOT/game
GODOT=${GODOT:-godot}
routes=(marszalkowska hoza powisle)
seeds=(17 43)
display_args=()
map_args=(--prebuilt)
census_args=()
geometry_args=()
mode=rendered
city=prebuilt
quality=high
density=low
view=behind
sample_limit=${NW_STREET_SAMPLE_LIMIT:-600}
seconds=120
club_args=()
roof_args=()
hours=(11:00)
hours_set=0
for arg in "$@"; do
	case $arg in
		--routes=*) route_list=${arg#--routes=}; routes=(${(s:,:)route_list}) ;;
		--seeds=*) seed_list=${arg#--seeds=}; seeds=(${(s:,:)seed_list}) ;;
		--headless) display_args=(--headless); mode=headless ;;
		--runtime) map_args=(); city=runtime ;;
		--geometry-only) geometry_args=(--street-geometry-only) ;;
		--traffic-census) census_args=(--traffic-census) ;;
		--clubs) club_args=(--street-clubs) ;;
		--hours=*) hour_list=${arg#--hours=}; hours=(${(s:,:)hour_list}); hours_set=1 ;;
		--roof=*) roof_args=("$arg") ;;
		--quality=high|--quality=low) quality=${arg#--quality=} ;;
		--traffic=low|--traffic=normal|--traffic=busy) density=${arg#--traffic=} ;;
		--view=behind|--view=classic|--view=inside) view=${arg#--view=} ;;
		--seconds=*) seconds=${arg#--seconds=} ;;
		*) print -u2 -r -- "unknown option: $arg"; exit 2 ;;
	esac
done
if (( ${#club_args} )); then
	seconds=300
	if (( ! hours_set )); then
		hours=(12:55 13:15)
	fi
fi
if (( ${#geometry_args} )) && [[ $mode != headless || $city != runtime ]]; then
	print -u2 -r -- "street sample: --geometry-only requires --headless --runtime"
	exit 2
fi
if [[ $sample_limit != <1-> ]]; then
	print -u2 -r -- "street sample: NW_STREET_SAMPLE_LIMIT must be a positive number of seconds"
	exit 2
fi
if [[ $seconds != <1-300> ]]; then
	print -u2 -r -- "street sample: --seconds must be between 1 and 300"
	exit 2
fi
if ! command -v "$GODOT" >/dev/null; then
	print -u2 -r -- "street sample: Godot 4.7.2 is required (set GODOT=/path/to/godot)"
	exit 1
fi
if [[ $city == prebuilt && ( ! -f $GAME/map/index.res || ! -f $GAME/map/proxies.scn || ! -d $GAME/map/sectors ) ]]; then
	print -u2 -r -- "street sample: the prebuilt city is required"
	exit 1
fi
if [[ $city == runtime && ( ! -f $GAME/map/index.json || ! -d $GAME/map/sectors ) ]]; then
	print -u2 -r -- "street sample: the JSON sector split is required (tools/bake_sectors.py)"
	exit 1
fi
if (( ${#routes} == 0 || ${#seeds} == 0 || ${#hours} == 0 )); then
	print -u2 -r -- "street sample: select at least one route, seed and hour"
	exit 2
fi
typeset -A view_numbers=(classic 0 inside 6 behind 7)   # follow_camera.gd VIEW_*
logs=$(mktemp -d "${TMPDIR:-/tmp}/street-sample.XXXXXXXX")
if (( ${#geometry_args} )); then
	print -u2 -r -- "street sample: geometry-only, detailed sector meshes disabled"
fi
print -u2 -r -- "street sample: $mode, $city, $quality, $view view, traffic $density, logs and JSON in $logs"
reports=()
for hour in $hours; do
	if [[ ! $hour =~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' ]]; then
		print -u2 -r -- "invalid street hour: $hour"
		exit 2
	fi
	for route in $routes; do
		case $route in
			marszalkowska|aleje|hoza|powisle) ;;
			*) print -u2 -r -- "unknown street route: $route"; exit 2 ;;
		esac
		for route_seed in $seeds; do
			if [[ $route_seed != <0-2147483647> ]]; then
				print -u2 -r -- "invalid street seed: $route_seed"
				exit 2
			fi
			stem="$logs/$route-$route_seed-${hour//:/}"
			print -u2 -r -- "street sample: $route, seed $route_seed, $hour"
			# Runtime loading pumps engine frames while the streaming worker is busy.
			# The route ends itself at the requested moving time. Both caps cover a stalled run.
			if ! XDG_DATA_HOME="$stem-user" perl -e 'alarm shift; exec @ARGV' "$sample_limit" "$GODOT" \
					"${display_args[@]}" --path "$GAME" --audio-driver Dummy --resolution 960x540 \
					--disable-vsync --fixed-fps 30 --quit-after $(( (seconds + 900) * 30 )) -- \
					--nosave --free --notitle --no-input --street-sample "${map_args[@]}" "${census_args[@]}" "${geometry_args[@]}" \
					"${club_args[@]}" "${roof_args[@]}" "--camview=${view_numbers[$view]}" "--quality=$quality" "--clock=$hour" "--traffic=$density" \
					"--street-route=$route" "--street-seed=$route_seed" "--street-seconds=$seconds" "--street-report=$stem.json" \
					> "$stem.log" 2>&1; then
				tail -30 "$stem.log" >&2
				exit 1
			fi
			if [[ ! -s "$stem.json" ]] || grep -Eq '^SCRIPT ERROR:|^ERROR: (street report:|map:)' "$stem.log"; then
				tail -30 "$stem.log" >&2
				exit 1
			fi
			if (( ${#census_args} )) && ! grep -Eq '^traffic census: ' "$stem.log"; then
				print -u2 -r -- "street sample: missing traffic census in $stem.log"
				exit 1
			fi
			reports+=("$stem.json")
		done
	done
done
python3 -I - "$mode" "$quality" "$city" "$density" "$seconds" "${#club_args}" "${#geometry_args}" "${reports[@]}" <<'PY'
"""Print the completed runs together, preserving zero counts and absent first events."""
from collections import Counter
import json
from pathlib import Path
import sys

mode = sys.argv[1]
quality = sys.argv[2]
city = sys.argv[3]
density = sys.argv[4]
seconds = int(sys.argv[5])
clubs_run = sys.argv[6] != "0"
sector_meshes = sys.argv[7] == "0"
headers = ["Route", "Hour", "Seed", "Moving s", "Pacing s", "Seen", "Ind.", "Prov.", "/min",
           "Curated", "Authored prepared", "Authored seen", "Max active", "Road mean µs", "Road p95 µs",
           "First s", "Quiet moving s", "Quiet wall s", "People view", "People ahead",
           "Walkers view", "Walkers ahead", "Walker mean µs", "Walker p95 µs"]
rows = []
crashes = []
authored_prepared = authored_seen = 0
census_rows = []
club_rows = []
repeat_gaps = []
if clubs_run:
    headers += ["Running", "Cycling", "Packs mean µs", "Packs p95 µs", "Draws mean", "Draws p95"]
for path in sys.argv[8:]:
    with open(path, encoding="utf-8") as report:
        run = json.load(report)
    if not run["completed"] or not seconds - 0.01 <= run["moving_seconds"] <= seconds + 0.04:
        sys.exit(f"street sample: incomplete {seconds} s route in {path}")
    cfg = run["effective_start"]
    end = run["effective_end"]
    for snapshot in (cfg, end):
        if snapshot["quality"].lower() != quality:
            sys.exit(f"street sample: expected {quality} quality in {path}, got {snapshot['quality']}")
        if snapshot["traffic_level"] != density:
            sys.exit(f"street sample: expected {density} traffic in {path}, got {snapshot['traffic_level']}")
        owners = snapshot["owners"]
        road = owners["road_life"]["active"]
        if snapshot.get("sector_meshes", True) != sector_meshes:
            sys.exit(f"street sample: sector mesh mode differed in {path}")
        if snapshot["prebuilt"] != (city == "prebuilt") or not owners["crash_scenes"]["active"]["scheduler"] or not all(
                road[kind] for kind in ("ambulance", "wedding", "pursuit", "elka")):
            sys.exit(f"street sample: city path or a preset street switch differed in {path}")
        if snapshot["car_physics"] or snapshot["car_collision_layer"] or snapshot["car_collision_mask"]:
            sys.exit(f"street sample: the route rig did not disable car physics and collision in {path}")
        if any(day != 20261211 for day in snapshot["scenario_day"].values()):
            sys.exit(f"street sample: roadworks or speed traps used a different day in {path}")
    gaps = run["longest_quiet_seconds"]
    first = run["first_readable_seconds"]
    people = [run["people"][owner] for owner in ("pedestrians", "crowds")]
    walkers = run["people"]["ordinary_walkers"]
    timing = run["pedestrians_usec"]
    moments = run["curated"]["by_category"]
    prepared = sum(moments[key]["prepared"] for key in ("small_authored", "major_authored"))
    seen = sum(moments[key]["exposed"] for key in ("small_authored", "major_authored"))
    authored_prepared += prepared
    authored_seen += seen
    road = run["road_owners_usec"]
    if "crash_reactions" in run:
        events = run["instances"].values()
        scenes = [event for event in events if event["owner"] == "crash_scenes"]
        placed = sum("placed" in event["times"] for event in scenes)
        exposed = sum("exposed" in event["moment_times"] for event in scenes)
        major = sorted(event["moment_times"]["exposed"] for event in events
                       if event["owner"] in {"crash_scenes", "road_life"} and
                       event["category"] == "major_authored" and "exposed" in event["moment_times"])
        major_gap = min((b - a for a, b in zip(major, major[1:])), default=None)
        crash = run["crash_reactions"]
        crashes.append((cfg["route"], cfg["seeds"]["sample"], placed, exposed, crash, major_gap))
    hour = round(float(cfg["hour"]) * 60)
    rows.append([cfg["route"], f'{hour // 60:02}:{hour % 60:02}', str(cfg["seeds"]["sample"]), f'{run["moving_seconds"]:.1f}',
                 f'{run["pacing_moving_seconds"]:.1f}', str(run["exposed"]), str(run["independent"]),
                 str(run["provoked"]), f'{run["events_per_moving_minute"]:.1f}', str(run["curated"]["exposed"]),
                 str(prepared), str(seen), str(run["max_consequential"]), f'{road["mean"]:.1f}', str(road["p95"]),
                 f'{first["elapsed"]:.1f}' if first else "—",
                 f'{gaps["moving"]:.1f}', f'{gaps["wall"]:.1f}',
                 f'{sum(p["mean_in_view"] for p in people):.1f}',
                 f'{sum(p["mean_ahead_30m"] for p in people):.1f}',
                 f'{walkers["mean_in_view"]:.1f}', f'{walkers["mean_ahead_30m"]:.1f}',
                 f'{timing["mean"]:.1f}', str(timing["p95"])])
    if clubs_run:
        clubs = run["clubs"]
        packs, draws = run["packs_usec"], run["draw_calls"]
        club_rows.append((clubs["running"], clubs["cycling"]))
        rows[-1] += [str(clubs["running"]), str(clubs["cycling"]),
                     f'{packs.get("mean", 0):.1f}', str(packs.get("p95", 0)),
                     f'{draws.get("mean", 0):.1f}', str(draws.get("p95", 0))]
        sightings = {}
        for event in run["instances"].values():
            if event["family"] not in ("running_club", "cycling_pack") or "exposed" not in event["times"]:
                continue
            club = event["id"].rsplit("#", 1)[0]
            sightings.setdefault(club, []).append(event["times"]["exposed"])
        for times in sightings.values():
            times.sort()
            repeat_gaps.extend(b - a for a, b in zip(times, times[1:]))
    road = Counter()
    windows = 0
    with Path(path).with_suffix(".log").open(encoding="utf-8") as log:
        for line in log:
            if line.startswith("traffic census: "):
                census = json.loads(line.removeprefix("traffic census: "))
                road.update(census["overtake_road_rejections"])
                windows += 1
    if windows:
        census_rows.append((cfg["route"], cfg["seeds"]["sample"], road))
widths = [max(map(len, column)) for column in zip(headers, *rows)]
print(f"Street exposure ({mode}, {city}, {density} traffic, scenario day 2026-12-11)")
print("Route rig without car physics or collision.")
if not sector_meshes:
    print("Runtime road geometry and camera projection with sector mesh builds omitted.")
if seconds <= 120:
    print("The sample ends before the first automatic ambulance (150 s) and wedding (200 s).")
for row in [headers, ["-" * width for width in widths], *rows]:
    print("  ".join(value.ljust(width) for value, width in zip(row, widths)).rstrip())
if authored_prepared:
    print(f"Authored exposure: {authored_seen}/{authored_prepared} ({authored_seen / authored_prepared:.1%})")
else:
    print("Authored exposure: no prepared situations")
if crashes:
    print("Crash scenes and reactions")
    print("Route Seed Placed Exposed Exposed/5min Negotiated/Approaches MinPace Glances Overlaps Incursions "
          "FollowerBrakes<-4 Releases EmergingThroughPlayer MinMajorGapS")
    for route, seed, placed, exposed, crash, major_gap in crashes:
        pace = crash["min_voluntary_pace"]
        print(route, seed, placed, exposed, f"{exposed * 300 / seconds:.2f}",
              f"{crash['negotiated']}/{crash['eligible_approaches']}", "—" if pace is None else f"{pace:.1%}",
              crash["glances"], crash["overlaps"], crash["incursions"], crash["follower_brakes_below_minus_4"],
              crash["releases"], crash["emerging_through_player"], "—" if major_gap is None else f"{major_gap:.1f}")
    placed = sum(row[2] for row in crashes)
    exposed = sum(row[3] for row in crashes)
    approaches = sum(row[4]["eligible_approaches"] for row in crashes)
    negotiated = sum(row[4]["negotiated"] for row in crashes)
    if placed:
        print(f"Crash scene exposure: {exposed}/{placed} ({exposed / placed:.1%})")
    if approaches:
        print(f"Blocked-lane negotiation: {negotiated}/{approaches} ({negotiated / approaches:.1%})")
if census_rows:
    print("\nPassing-lane rejection terms (a lane request can match several rules)")
    print("Route          Seed   Approach  Turn-only  Bus lane  Short edge  No adjacent")
    for route, seed, road in census_rows:
        print(f"{route:14} {seed:4}  {road['protected_junction_approach']:9}  "
              f"{road['turn_only_lane']:9}  {road['bus_lane']:8}  {road['edge_too_short']:10}  "
              f"{road['no_adjacent_lane']:11}")
if club_rows:
    count = len(club_rows)
    either = sum(bool(a or b) for a, b in club_rows)
    both = sum(bool(a and b) for a, b in club_rows)
    for label, hits, gate in (("Either club", either, 0.7), ("Both kinds", both, 0.4)):
        share = hits / count
        print(f"{label}  {hits}/{count} ({share:.0%}), target {gate:.0%}, {'PASS' if share >= gate else 'BELOW'}")
    count_fast = sum(gap < 120.0 for gap in repeat_gaps)
    print(f"Named club repeats within 120 s  {count_fast}")
PY
print
python3 -I "$ROOT/tools/street_beat.py" "${reports[@]}"
print -u2 -r -- "street sample: finished in ${SECONDS}s"
