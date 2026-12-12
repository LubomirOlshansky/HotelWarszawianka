#!/bin/zsh
# Run the S2a daytime baseline on the prebuilt city, keeping JSON and logs in a fresh directory.
#   GODOT=/path/to/godot DISPLAY=:83 tools/street_sample.sh
#   tools/street_sample.sh --routes=hoza,powisle --seeds=17,43
#   tools/street_sample.sh --headless --quality=low
# --headless collects geometric projections without a renderer, for diagnostics.
set -eu

ROOT=${0:A:h:h}
GAME=$ROOT/game
GODOT=${GODOT:-godot}
routes=(marszalkowska hoza powisle)
seeds=(17 43)
display_args=()
mode=rendered
quality=high
for arg in "$@"; do
	case $arg in
		--routes=*) route_list=${arg#--routes=}; routes=(${(s:,:)route_list}) ;;
		--seeds=*) seed_list=${arg#--seeds=}; seeds=(${(s:,:)seed_list}) ;;
		--headless) display_args=(--headless); mode=headless ;;
		--quality=high|--quality=low) quality=${arg#--quality=} ;;
		*) print -u2 -r -- "unknown option: $arg"; exit 2 ;;
	esac
done
if ! command -v "$GODOT" >/dev/null; then
	print -u2 -r -- "street sample: Godot 4.7.2 is required (set GODOT=/path/to/godot)"
	exit 1
fi
if [[ ! -f $GAME/map/index.res || ! -f $GAME/map/proxies.scn || ! -d $GAME/map/sectors ]]; then
	print -u2 -r -- "street sample: the prebuilt city is required"
	exit 1
fi
if (( ${#routes} == 0 || ${#seeds} == 0 )); then
	print -u2 -r -- "street sample: select at least one route and seed"
	exit 2
fi
logs=$(mktemp -d "${TMPDIR:-/tmp}/street-sample.XXXXXXXX")
print -u2 -r -- "street sample: $mode, $quality, logs and JSON in $logs"
reports=()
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
		stem="$logs/$route-$route_seed"
		print -u2 -r -- "street sample: $route, seed $route_seed"
		# Engine quit is a frame cap including load. The route ends itself at 120 moving seconds.
		if ! XDG_DATA_HOME="$stem-user" perl -e 'alarm shift; exec @ARGV' 600 "$GODOT" \
				"${display_args[@]}" --path "$GAME" --audio-driver Dummy --resolution 960x540 \
				--disable-vsync --fixed-fps 30 --quit-after 7200 -- \
				--nosave --prebuilt --free --notitle --no-input --street-sample \
				"--quality=$quality" \
				"--street-route=$route" "--street-seed=$route_seed" "--street-report=$stem.json" \
				> "$stem.log" 2>&1; then
			tail -30 "$stem.log" >&2
			exit 1
		fi
		if [[ ! -s "$stem.json" ]] || rg -q '^SCRIPT ERROR:|^ERROR: street report:' "$stem.log"; then
			tail -30 "$stem.log" >&2
			exit 1
		fi
		reports+=("$stem.json")
	done
done
python3 -I - "$mode" "$quality" "${reports[@]}" <<'PY'
"""Print the completed runs together, preserving zero counts and absent first events."""
import json
import sys

mode = sys.argv[1]
quality = sys.argv[2]
headers = ["Route", "Seed", "Moving s", "Seen", "Ind.", "Prov.", "/min",
           "First s", "Quiet moving s", "Quiet wall s", "People view", "People ahead",
           "Walkers view", "Walkers ahead", "Walker mean µs", "Walker p95 µs"]
rows = []
for path in sys.argv[3:]:
    with open(path, encoding="utf-8") as report:
        run = json.load(report)
    if not run["completed"] or not 119.99 <= run["moving_seconds"] <= 120.04:
        sys.exit(f"street sample: incomplete 120 s route in {path}")
    cfg = run["effective_start"]
    end = run["effective_end"]
    for snapshot in (cfg, end):
        if snapshot["quality"].lower() != quality:
            sys.exit(f"street sample: expected {quality} quality in {path}, got {snapshot['quality']}")
        owners = snapshot["owners"]
        road = owners["road_life"]["active"]
        if not snapshot["prebuilt"] or not owners["crash_scenes"]["active"]["scheduler"] or not all(
                road[kind] for kind in ("ambulance", "wedding", "elka")):
            sys.exit(f"street sample: prebuilt city or a preset street switch was off in {path}")
        if snapshot["car_physics"] or snapshot["car_collision_layer"] or snapshot["car_collision_mask"]:
            sys.exit(f"street sample: the route rig did not disable car physics and collision in {path}")
        if any(day != 20261211 for day in snapshot["scenario_day"].values()):
            sys.exit(f"street sample: roadworks or speed traps used a different day in {path}")
    gaps = run["longest_quiet_seconds"]
    first = run["first_readable_seconds"]
    people = [run["people"][owner] for owner in ("pedestrians", "crowds")]
    walkers = run["people"]["ordinary_walkers"]
    timing = run["pedestrians_usec"]
    rows.append([cfg["route"], str(cfg["seeds"]["sample"]), f'{run["moving_seconds"]:.1f}',
                 str(run["exposed"]), str(run["independent"]), str(run["provoked"]),
                 f'{run["events_per_moving_minute"]:.1f}', f'{first["elapsed"]:.1f}' if first else "—",
                 f'{gaps["moving"]:.1f}', f'{gaps["wall"]:.1f}',
                 f'{sum(p["mean_in_view"] for p in people):.1f}',
                 f'{sum(p["mean_ahead_30m"] for p in people):.1f}',
                 f'{walkers["mean_in_view"]:.1f}', f'{walkers["mean_ahead_30m"]:.1f}',
                 f'{timing["mean"]:.1f}', str(timing["p95"])])
widths = [max(map(len, column)) for column in zip(headers, *rows)]
print(f"Street exposure ({mode}, scenario day 2026-12-11)")
print("Route rig without car physics or collision.")
print("The 120 s window precedes the first automatic ambulance (150 s) and wedding (200 s).")
for row in [headers, ["-" * width for width in widths], *rows]:
    print("  ".join(value.ljust(width) for value, width in zip(row, widths)).rstrip())
PY
print -u2 -r -- "street sample: finished in ${SECONDS}s"
