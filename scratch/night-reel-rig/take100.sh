#!/bin/zsh
# usage: take100.sh tNNN -> /tmp/rn/h/tNNN.frames ; env RAIN (default 0.45,1). Take json may carry date, season, flags.
N=$1; RAIN=${RAIN:-0.45,1}
read WT X DATE XF <<< $(python3 -I -c "import json;t=[k for k in json.load(open('/tmp/rn/takes100.json')) if k['name']=='$N'][0];p=t['line'][0];print(t['wt'], f\"{p[0]},{p[1]}\", t.get('date','20261204'), t.get('flags','--crash=0'))")
case $WT in reel) R=/home/user/wt_reel; PB=--prebuilt;; mdm) R=/home/user/wt_mdm; PB=;; pharm) R=/home/user/wt_pharm; PB=;; v2) R=/home/user/wt_v2; PB=--prebuilt;; zb) R=/home/user/wt_zb; PB=--prebuilt;; ced) R=/home/user/wt_ced; PB=;; br) R=/home/user/wt_br; PB=;; esac
F=/tmp/rn/h/$N.frames; mkdir -p $F
cd $R/game
AW_SCENE_ANY=1 AW_NO_PALM_SIGN=1 AW_MDM_ONLY=1 AW_MUTE_PEOPLE=${MUTE:-0.65} xvfb-run -a -s "-screen 0 1080x1920x24" godot --path . --fixed-fps 30 --quit-after 2400 --write-movie $F/f.png -- \
  --nosave --nohud --notitle --no-touch --no-input $PB --quality=${Q:-max} --time=night --clock=02:00 --date=$DATE \
  --weather=rain --wet-hold=$RAIN --people=60 --cam=$X --reel=night,/tmp/rn/takes100.json,$N,quit ${=XF} > /tmp/rn/h/$N.log 2>&1
echo "$N $WT $(ls $F | wc -l)"
