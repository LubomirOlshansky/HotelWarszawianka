#!/bin/bash
# run.sh FILE TAKE SIZE OUTDIR [extra game flags]
F=$1; N=$2; SZ=$3; O=$4; shift 4
mkdir -p $O; rm -f $O/*
cd /home/user/hotelwarszawianka/game
W=${SZ%x*}; H=${SZ#*x}
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\n' $W $H $W $H > override.cfg
xvfb-run -a -s "-screen 0 ${SZ}x24" godot --path . --resolution $SZ --fixed-fps 30 --quit-after 2400 --write-movie $O/f.png -- \
  --nosave --nohud --notitle --no-touch --no-input --prebuilt --quality=max --time=night --clock=02:00 --date=20261204 \
  --film-car --upgrades=bolonez --paint=red --no-traffic --weather=clear --wet-hold=0,0.5 --lines=$H --governor=off --life=0 --no-circles --cam=880,-1000 --reel=night,$F,$N,quit "$@" > $O.log 2>&1
rm -f override.cfg
echo "$N $(ls $O/*.png 2>/dev/null | wc -l) frames"
