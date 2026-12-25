#!/bin/bash
# run.sh OUT TAKE SHOW FRAMES [extra flags]; env W H Q
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json
OUT=$1; TAKE=$2; SHOW=$3; N=$4; shift 4
mkdir -p /tmp/ny/$OUT; rm -f /tmp/ny/$OUT/f*.png
G=${G:-/home/user/hotelwarszawianka/game}
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\n' ${W:-540} ${H:-960} ${W:-540} ${H:-960} > $G/override.cfg
xvfb-run -a -s "-screen 0 2000x2000x24" godot --path $G --fixed-fps ${FPS:-30} --quit-after $N --write-movie /tmp/ny/$OUT/f.png -- --nosave --notitle --nohud --no-touch --no-input --governor=off --prebuilt --quality=${Q:-high} --time=night --date=20261230 --clock=${CLOCK:-23:59} --night-phase=evening --season=winter --winter-cover=${COVER:-0.9} --weather=clear --camview=0 --lines=${H:-960} --cam=-1100,150 --reel=night,${TAKES:-/tmp/ny/v3_takes.json},$TAKE,quit --film-fireworks=/tmp/ny/$SHOW "$@" > /tmp/ny/$OUT.log 2>&1

grep -iE "error|fireworks:" /tmp/ny/$OUT.log | grep -v ALSA | head -8; ls /tmp/ny/$OUT | wc -l
