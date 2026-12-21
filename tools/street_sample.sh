#!/bin/zsh
# Run the S2a daytime baseline on the prebuilt city, keeping JSON and logs in a fresh directory.
#   GODOT=/path/to/godot DISPLAY=:83 tools/street_sample.sh
#   tools/street_sample.sh --routes=hoza,powisle --seeds=17,43
#   tools/street_sample.sh --headless --runtime --traffic-census
#   tools/street_sample.sh --clubs --hours=12:55,13:15
# --headless collects geometric projections without a renderer, for diagnostics.
# --runtime uses the JSON sector split. --traffic-census adds minute rows to the route logs.
set -eu

ROOT=${0:A:h:h}
GAME=$ROOT/game
GODOT=${GODOT:-godot}
routes=(marszalkowska hoza powisle)
seeds=(17 43)
display_args=()
map_args=(--prebuilt)
census_args=()
mode=rendered
city=prebuilt
quality=high
club_args=()
hours=(11:00)
hours_set=0
for arg in "$@"; do
	case $arg in
		--routes=*) route_list=${arg#--routes=}; routes=(${(s:,:)route_list}) ;;
		--seeds=*) seed_list=${arg#--seeds=}; seeds=(${(s:,:)seed_list}) ;;
		--headless) display_args=(--headless); mode=headless ;;
		--runtime) map_args=(); city=runtime ;;
		--traffic-census) census_args=(--traffic-census) ;;
		--clubs) club_args=(--street-clubs) ;;
		--hours=*) hour_list=${arg#--hours=}; hours=(${(s:,:)hour_list}); hours_set=1 ;;
		--quality=high|--quality=low) quality=${arg#--quality=} ;;
		*) print -u2 -r -- "unknown option: $arg"; exit 2 ;;
	esac
done
seconds=120
frames=7200
if (( ${#club_args} )); then
	seconds=300
	frames=14400
	if (( ! hours_set )); then
		hours=(12:55 13:15)
	fi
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
logs=$(mktemp -d "${TMPDIR:-/tmp}/street-sample.XXXXXXXX")
print -u2 -r -- "street sample: $mode, $city, $quality, logs and JSON in $logs"
reports=()
for hour in $hours; do
	if [[ ! $hour =~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' ]]; then
		print -u2 -r -- "invalid street hour: $hour"
		exit 2
	fi
	for route in $routes; do
		case $route in
			marszalkowska|hoza|powisle) ;;
			*) print -u2 -r -- "unknown street route: $route"; exit 2 ;;
		esac
		for route_seed in $seeds; do
			if [[ $route_seed != <0-2147483647> ]]; then
				print -u2 -r -- "invalid street seed: $route_seed"
				exit 2
			fi
			stem="$logs/$route-$route_seed-${hour//:/}"
			print -u2 -r -- "street sample: $route, seed $route_seed, $hour"
			# Engine quit is a frame cap including load. The route ends itself at its moving-time target.
			if ! XDG_DATA_HOME="$stem-user" perl -e 'alarm shift; exec @ARGV' 600 "$GODOT" \
					"${display_args[@]}" --path "$GAME" --audio-driver Dummy --resolution 960x540 \
					--disable-vsync --fixed-fps 30 --quit-after "$frames" -- \
					--nosave --free --notitle --no-input --street-sample "${map_args[@]}" "${census_args[@]}" \
					"${club_args[@]}" "--quality=$quality" "--clock=$hour" \
					"--street-route=$route" "--street-seed=$route_seed" "--street-report=$stem.json" \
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
python3 -I - "$mode" "$quality" "$city" "$seconds" "${reports[@]}" <<'PY'
"""Print the completed runs together, preserving zero counts and absent first events."""
import json
import sys

mode = sys.argv[1]
quality = sys.argv[2]
city = sys.argv[3]
seconds = int(sys.argv[4])
headers = ["Route", "Hour", "Seed", "Moving s", "Seen", "Ind.", "Prov.", "/min",
           "First s", "Quiet moving s", "Quiet wall s", "People view", "People ahead",
           "Walkers view", "Walkers ahead", "Walker mean µs", "Walker p95 µs"]
rows = []
club_rows = []
repeat_gaps = []
if seconds == 300:
    headers += ["Running", "Cycling", "Packs mean µs", "Packs p95 µs", "Draws mean", "Draws p95"]
for path in sys.argv[5:]:
    with open(path, encoding="utf-8") as report:
        run = json.load(report)
    if not run["completed"] or not seconds - 0.01 <= run["moving_seconds"] <= seconds + 0.04:
        sys.exit(f"street sample: incomplete {seconds} s route in {path}")
    cfg = run["effective_start"]
    end = run["effective_end"]
    for snapshot in (cfg, end):
        if snapshot["quality"].lower() != quality:
            sys.exit(f"street sample: expected {quality} quality in {path}, got {snapshot['quality']}")
        owners = snapshot["owners"]
        road = owners["road_life"]["active"]
        if snapshot["prebuilt"] != (city == "prebuilt") or not owners["crash_scenes"]["active"]["scheduler"] or not all(
                road[kind] for kind in ("ambulance", "wedding", "elka")):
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
    hour = round(float(cfg["hour"]) * 60)
    rows.append([cfg["route"], f'{hour // 60:02}:{hour % 60:02}', str(cfg["seeds"]["sample"]), f'{run["moving_seconds"]:.1f}',
                 str(run["exposed"]), str(run["independent"]), str(run["provoked"]),
                 f'{run["events_per_moving_minute"]:.1f}', f'{first["elapsed"]:.1f}' if first else "—",
                 f'{gaps["moving"]:.1f}', f'{gaps["wall"]:.1f}',
                 f'{sum(p["mean_in_view"] for p in people):.1f}',
                 f'{sum(p["mean_ahead_30m"] for p in people):.1f}',
                 f'{walkers["mean_in_view"]:.1f}', f'{walkers["mean_ahead_30m"]:.1f}',
                 f'{timing["mean"]:.1f}', str(timing["p95"])])
    if seconds == 300:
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
widths = [max(map(len, column)) for column in zip(headers, *rows)]
print(f"Street exposure ({mode}, {city}, scenario day 2026-12-11)")
print("Route rig without car physics or collision.")
if seconds == 120:
    print("The 120 s window precedes the first automatic ambulance (150 s) and wedding (200 s).")
for row in [headers, ["-" * width for width in widths], *rows]:
    print("  ".join(value.ljust(width) for value, width in zip(row, widths)).rstrip())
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
print -u2 -r -- "street sample: finished in ${SECONDS}s"
