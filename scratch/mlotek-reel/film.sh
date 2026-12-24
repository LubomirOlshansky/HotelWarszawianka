#!/bin/zsh
# The Młotek reel's final take on the Mac GPU: F's pick of 23 Dec, V13 with the train (`two_step_breath`), 8 s, 60 fps.
#   scratch/mlotek-reel/film.sh OUTDIR [test]     test: 4 stills only
# Writes OUTDIR/frames/*.png (lossless, 1080x1920, the city drawn at twice that) and OUTDIR/film.log.
# Runs the runtime city (no --prebuilt, no bake needed beyond tools/setup_map.sh). Then grade.py.
emulate -L zsh
setopt err_exit
ROOT=${0:A:h:h:h}
out=${1:?usage: film.sh OUTDIR [test]}
mkdir -p $out/frames
out=${out:A}
shots=$(seq -s, 2 481 | sed 's/,$//')
[[ ${2:-} == test ]] && shots=2,130,200,300
[[ -e $ROOT/game/override.cfg ]] && { print "game/override.cfg is there already: another take is running?"; exit 1 }
trap 'rm -f $ROOT/game/override.cfg' EXIT
print '[display]\nwindow/size/viewport_width=1080\nwindow/size/viewport_height=1920\nwindow/size/window_width_override=540\nwindow/size/window_height_override=960\nwindow/stretch/mode="viewport"' > $ROOT/game/override.cfg
caffeinate -dims ${GODOT:-godot} --path $ROOT/game --fixed-fps 60 --disable-vsync -- --nosave --notitle --nohud --no-touch --no-traffic --governor=off \
	--quality=max --shots=$shots --out=$out/frames --camview=0 --game-clock --clock=23:30 --date=20261218 --weather=clear --lines=1920 \
	--cam=55.30,4.75,28.13 --yaw=61.25 --pitch=-14.75 --size=154.23 --reel=mlotek,0,mist45,ss2,deep,two_step_breath > $out/film.log 2>&1
grep -E "SCRIPT ERROR|image [0-9]+x" $out/film.log || true
ls $out/frames | wc -l
