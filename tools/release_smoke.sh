#!/usr/bin/env bash
# The release smoke (tech-debt TD-40, architecture plan PR-H): the game on the RELEASE engine, the
# one TestFlight and Play ship (TD-21), where a call on a null typed value, a call on a freed
# object or an integer division by zero ends the app with no script line. Every other check runs
# the editor binary, a debug engine that reports those and carries on.
#
# Usage (Linux, from the repository root, after tools/setup_map.sh: it needs the prebuilt city):
#   GODOT=/path/to/godot-4.7.2 tools/release_smoke.sh [--seconds=60] [--out=DIR] [--plant] [--only=launch,drive]
#
# Steps:
#   1. tools/release_template.py: the Linux release template only (about 28 MB of the 1.3 GB
#      archive, by byte ranges), into the editor's export template folder.
#   2. The editor exports the pack with the "Linux release smoke" preset (game/export_presets.cfg):
#      the iOS preset's include and exclude filters, so the pack holds what ships, plus the export
#      feature `release_smoke`, the only way a release build reads flags (release.gd; check_credits
#      fails if a player's preset carries it).
#   3. Two runs of the release engine on the prebuilt city, headless, --fixed-fps 60, --nosave:
#        launch  a player's launch: the boot scene, the title, "continue" (--boot)
#        drive   the first rescue mission, driven by the game's own autopilot, busy traffic
#      each for --seconds of game time.
#   A run passes when it exits 0 by --quit-after with a "city built in" line and no crash line.
#   Engine and push_error lines are counted and shown (WARN), not failed on: the debug runs own them.
#
# --plant: proves the smoke catches what it is for. It puts a call on a null typed value into
# release.gd's game_args() (the first script code both runs reach) for this export only, restores
# the file after, and expects both runs to FAIL as crashes; exits 0 only if they do.
#
# Prints one PASS / WARN / FAIL table (the shape of tools/verify.sh's) and the time of each part.
# Exit codes: 0 every run passed (or, with --plant, every run crashed), 1 a run failed, 2 setup.
set -u
cd "$(dirname "$0")/.."
ROOT=$PWD
GODOT=${GODOT:-godot}
SECONDS_RUN=60
OUT=$ROOT/build/release-smoke
PLANT=0
ONLY="launch,drive"
for a in "$@"; do
	case $a in
		--seconds=*) SECONDS_RUN=${a#--seconds=} ;;
		--out=*) OUT=${a#--out=} ;;
		--plant) PLANT=1 ;;
		--only=*) ONLY=${a#--only=} ;;
		*) sed -n '2,30p' "$0"; exit 2 ;;
	esac
done
VERSION=$("$GODOT" --version 2>/dev/null | head -1 | cut -d. -f1-3)
[[ -n $VERSION ]] || { echo "release_smoke: no Godot at GODOT=$GODOT" >&2; exit 2; }
[[ -f game/map/index.res ]] || { echo "release_smoke: no prebuilt city (game/map/index.res): run tools/setup_map.sh first" >&2; exit 2; }
mkdir -p "$OUT"
LIMIT=$(( SECONDS_RUN * 6 + 300 ))  # a run's wall-clock limit: a hang is a FAIL, never a stuck job
now() { date +%s; }
ROWS=()
row() { ROWS+=("$(printf '%-5s %-22s %5ss  %s' "$1" "$2" "$3" "$4")"); }

# 1. The template.
t0=$(now)
python3 -I tools/release_template.py --version "$VERSION" || exit 2
DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
TEMPLATE=$DATA_HOME/godot/export_templates/$VERSION.stable/linux_release.x86_64
row PASS "template" $(( $(now) - t0 )) "$(du -h "$TEMPLATE" | cut -f1) Linux release engine $VERSION"

# 2. The pack (with --plant: a null typed call in game_args, for this export only).
t0=$(now)
REL=game/scripts/release.gd
if (( PLANT )); then
	cp $REL "$OUT/release.gd.keep"
	trap 'mv "$OUT/release.gd.keep" "$ROOT/$REL"' EXIT
	perl -0pi -e 's/(static func game_args\(\) -> PackedStringArray:\n)/$1\tvar planted: Node = null\n\tplanted.get_name()  # release_smoke --plant\n/' $REL
	grep -q 'release_smoke --plant' $REL || { echo "release_smoke: could not plant" >&2; exit 2; }
fi
rm -f "$OUT/AroundWarsaw.pck"
( cd game && "$GODOT" --headless --path . --export-pack "Linux release smoke" "$OUT/AroundWarsaw.pck" ) \
	> "$OUT/export.log" 2>&1
code=$?
if (( PLANT )); then mv "$OUT/release.gd.keep" "$ROOT/$REL"; trap - EXIT; fi
if (( code != 0 )) || [[ ! -s $OUT/AroundWarsaw.pck ]]; then
	tail -20 "$OUT/export.log"; echo "release_smoke: the export failed (exit $code, $OUT/export.log)" >&2; exit 2
fi
row PASS "export" $(( $(now) - t0 )) "$(du -h "$OUT/AroundWarsaw.pck" | cut -f1) pack ($OUT/export.log)"
# The engine finds the pack named like itself, next to it.
cp "$TEMPLATE" "$OUT/AroundWarsaw.x86_64" && chmod +x "$OUT/AroundWarsaw.x86_64"

# 3. The runs. A user data folder of their own: nothing reaches a real save.
FAILS=0
CRASHES=0
run() {
	local name=$1; shift
	local logf=$OUT/run_$name.log t0 code secs
	python3 -I "$ROOT/tools/safe_rm.py" --root "$OUT" "$OUT/userdata_$name" || exit 2  # never `rm -rf $var` (CLAUDE.md)
	t0=$(now)
	XDG_DATA_HOME=$OUT/userdata_$name timeout -k 10 $LIMIT "$OUT/AroundWarsaw.x86_64" --headless \
		--fixed-fps 60 --quit-after $(( SECONDS_RUN * 60 )) -- --nosave "$@" > "$logf" 2>&1
	code=$?
	secs=$(( $(now) - t0 ))
	local crash built nerr first
	crash=$(grep -m1 -E 'Program crashed with signal|handle_crash|Segmentation fault|Floating point exception' "$logf")
	built=$(grep -m1 '^city built in' "$logf")
	# The engine's leak line at exit is known (TD-22) and not the smoke's business.
	nerr=$(grep -E '^(ERROR|WARNING|SCRIPT ERROR|USER ERROR|USER WARNING)' "$logf" | grep -cv 'ObjectDB instances were leaked at exit')
	first=$(grep -E '^(ERROR|WARNING|SCRIPT ERROR|USER ERROR|USER WARNING)' "$logf" | grep -v 'ObjectDB instances were leaked at exit' | head -1 | cut -c1-120)
	if (( code == 124 || code == 137 )); then
		row FAIL "run: $name" $secs "HANG: still running after ${LIMIT}s, killed ($logf)"; FAILS=$(( FAILS + 1 ))
	elif [[ -n $crash ]] || (( code >= 128 )); then
		row FAIL "run: $name" $secs "CRASH exit $code: ${crash:-killed by signal $(( code - 128 ))} ($logf)"
		FAILS=$(( FAILS + 1 )); CRASHES=$(( CRASHES + 1 ))
	elif (( code != 0 )); then
		row FAIL "run: $name" $secs "exit $code ($logf)"; FAILS=$(( FAILS + 1 ))
	elif [[ -z $built ]]; then
		row FAIL "run: $name" $secs "no 'city built' line: the city never finished building ($logf)"; FAILS=$(( FAILS + 1 ))
	elif (( nerr > 0 )); then
		row WARN "run: $name" $secs "$SECONDS_RUN s, no crash · $built · $nerr error/warning lines, first: $first"
	else
		row PASS "run: $name" $secs "$SECONDS_RUN s, no crash · $built"
	fi
}
RUNS=0
[[ ,$ONLY, == *,launch,* ]] && { run launch --boot --title-choice=continue; RUNS=$(( RUNS + 1 )); }
[[ ,$ONLY, == *,drive,* ]] && { run drive --notitle --mission=1 --autopilot --traffic=busy; RUNS=$(( RUNS + 1 )); }

echo
echo "release smoke (Godot $VERSION release template, prebuilt city, headless)$( (( PLANT )) && echo ', PLANTED null call')"
printf '%s\n' "${ROWS[@]}"
if (( PLANT )); then
	if (( CRASHES == RUNS )); then
		echo "release_smoke: OK (the planted null call crashed every run: the smoke catches it)"; exit 0
	fi
	echo "release_smoke: the planted null call was NOT caught as a crash in every run"; exit 1
fi
if (( FAILS == 0 )); then echo "release_smoke: OK"; exit 0; fi
echo "release_smoke: $FAILS run(s) failed"; exit 1
