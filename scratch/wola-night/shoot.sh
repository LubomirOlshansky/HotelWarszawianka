#!/bin/bash
# shoot.sh CAMS.json OUT DATA CLOCK [SIZE] [extra flags]: street-level looks of the Wola drive at night.
C=$(realpath $1); O=$2; D=$3; K=$4; S=${5:-720x720}; shift 5
mkdir -p $O; O=$(realpath $O); cd "$(dirname "$0")/../../game"
xvfb-run -a -s "-screen 0 ${S}x24" godot --path . --resolution $S --fixed-fps 30 --quit-after 9000 -- --nosave --nohud --notitle --no-touch --no-input \
 --prebuilt --quality=${Q:-high} --time=night --clock=$K --date=20261204 --no-traffic --weather=clear --wet-hold=0,0.6 --governor=off --life=0 --no-circles \
 --cam=-2200,250 --film-street=$D,shoot:$C:$O "$@" > $O/run.log 2>&1
ls $O/*.png | wc -l
