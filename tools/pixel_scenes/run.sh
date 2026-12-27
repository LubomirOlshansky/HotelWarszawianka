#!/bin/bash
# The stage of the pixel scenes (skill `pixel-scene`): start it once, then draw scenes on it.
#   tools/pixel_scenes/run.sh start WORK "X,Z,R;X,Z,R"          the city within R metres of each spot
#   tools/pixel_scenes/run.sh draw WORK SCENE.gd PART OUT [test]  PART "-" for none; test = every tenth picture
#   tools/pixel_scenes/run.sh quit WORK
# WORK is a folder of its own outside the repo. Needs a renderer (xvfb-run where there is no display).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
work=$2
log=$work/stage.log
lines() { grep -cE "^JOB [0-9]+ (DONE|BAD)" "$log" || true; }
case $1 in
start)
	mkdir -p "$work"
	: > "$work/jobs"
	run=()
	if [ -z "${DISPLAY:-}" ] && command -v xvfb-run > /dev/null; then run=(xvfb-run -a -s "-screen 0 800x600x24"); fi
	nohup ${run[@]+"${run[@]}"} "${GODOT:-godot}" --path "$here/../../game" --resolution 320x180 --script "$here/stage.gd" \
		-- --nosave "--here=$here" "--work=$work" "--near=$3" > "$log" 2>&1 &
	pid=$!
	until grep -q "STAGE READY" "$log"; do
		kill -0 $pid 2> /dev/null || { tail -20 "$log"; exit 1; }
		sleep 1
	done
	echo "stage ready"
	;;
draw)
	was=$(lines)
	from=$(($(wc -l < "$log") + 1))
	echo "$(realpath "$3") $4 $(realpath -m "$5") ${6:-full}" >> "$work/jobs"
	for _ in $(seq 300); do
		if [ "$(lines)" -gt "$was" ]; then break; fi
		sleep 1
	done
	tail -n +"$from" "$log" | grep -v ALSA
	;;
quit) echo quit >> "$work/jobs" ;;
esac
