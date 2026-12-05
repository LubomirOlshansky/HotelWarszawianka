#!/usr/bin/env bash
# One take of the Pałac Saski reel (docs/saski-reel/README.md) for one era, on the runtime city
# (the eras are not in the prebuilt sectors): Movie Maker frames at WxH from the game's start; the
# rig (promo_reel.gd) prints "reel: t 0 at frame N" and quits after one 12 s loop. Linux or macOS;
# give GODOT if godot is not on the PATH. One render at a time.
#
# Usage: tools/reel/saski_take.sh ERA WxH OUTDIR [extra game flags...]
#   e.g. tools/reel/saski_take.sh 1930 1080x1920 build/reel/1930
# Prints the take's first frame (pass it to saski_cut.sh as START_<ERA>).
set -euo pipefail
era=${1:?usage: saski_take.sh ERA WxH OUTDIR [flags]}
size=${2:?} outdir=${3:?}
shift 3
root=$(cd "$(dirname "$0")/../.." && pwd)
godot=${GODOT:-godot}
w=${size%x*} h=${size#*x}
if [[ -e $root/game/override.cfg ]]; then
	echo "saski_take: game/override.cfg already exists; move it away first" >&2
	exit 1
fi
trap 'rm -f -- "$root/game/override.cfg"' EXIT INT TERM
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\n' \
	"$w" "$h" "$w" "$h" > "$root/game/override.cfg"
outdir=$(mkdir -p "$outdir" && cd "$outdir" && pwd)
# OUTDIR is wiped, so it must be under build/ or a temp dir (never `rm -rf $var`, CLAUDE.md).
python3 -I "$root/tools/safe_rm.py" --root "$root/build" --root /tmp --root "${TMPDIR:-/tmp}" --mkdir "$outdir"
# The car reels drive an empty city; the rebuild reel (`build`) keeps the traffic (F 2026-12-05:
# "some cars going by") and has no car to see through to, so no see-through hole (a dithered tree
# crown over the hidden player car read as a green stain between the palace wings).
traffic=--no-traffic
[[ " $* " == *,build* ]] && traffic=--no-ghost
# The reel's frame (the camera keys in promo_reel.gd take over from the first frame).
"$godot" --path "$root/game" --audio-driver Dummy --fixed-fps 30 --quit-after 30000 \
	--write-movie "$outdir/f.png" -- --nosave --notitle --nohud $traffic --governor=off \
	--time=day --clock=16:30 --era="$era" --cam=-880,-720 --yaw=270 --pitch=-35 --size=170 \
	--reel=saski,1,quit "$@" > "$outdir/take.log" 2>&1 || true
start=$(sed -n 's/^reel: t 0 at frame \([0-9]*\).*/\1/p' "$outdir/take.log" | head -1)
if [[ -z $start ]]; then
	echo "saski_take: no reel clock in $outdir/take.log" >&2
	exit 1
fi
echo "$start"
