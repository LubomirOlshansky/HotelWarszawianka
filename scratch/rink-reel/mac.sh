#!/bin/zsh
# The winter rink reel at Max. From the repo root on a Mac with a built map:
#   GODOT=<godot 4.7.2> zsh scratch/rink-reel/mac.sh OUTDIR
# Leaves OUTDIR/rink-silent-master.mp4 (300 frames, 1080x1920, 30 fps). Changes nothing in the game.
set -e
H=${0:A:h}
O=${1:A}
mkdir -p $O/frames
[[ -e game/override.cfg ]] && { echo "game/override.cfg is already there: stop"; exit 1 }
trap 'rm -f game/override.cfg' EXIT
printf '[display]\nwindow/size/viewport_width=1080\nwindow/size/viewport_height=1920\nwindow/size/window_width_override=1080\nwindow/size/window_height_override=1920\nwindow/stretch/mode="viewport"\n' > game/override.cfg
python3 -I $H/shots.py > $O/shots.json
AW_OUT=$O/frames AW_SHOTS=$O/shots.json AW_SS=2 ${GODOT:-godot} --path game --fixed-fps 30 -s $H/skate.gd -- \
  --nosave --notitle --nohud --no-touch --no-input --prebuilt --quality=max --governor=off --lines=1920 --weather=clear --people=60 \
  --cam=-808.28,3.89,-1758.88 --yaw=9.41 --pitch=-39.75 --size=117.37 --camview=0 --game-clock --clock=11:29 --date=20261218 \
  --season=winter --winter-cover=0.6 --traffic=none > $O/godot.log 2>&1
grep -E "fly:|SCRIPT ERROR" $O/godot.log
ffmpeg -v error -y -framerate 30 -i $O/frames/top_%04d.png -vf scale=out_color_matrix=bt709:out_range=tv,format=yuv420p \
  -c:v libx264 -crf 12 -preset slow -colorspace bt709 -color_primaries bt709 -color_trc bt709 $O/rink-silent-master.mp4
echo done
