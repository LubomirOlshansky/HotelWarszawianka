#!/bin/zsh
# Films the Rajd Barborka Story on Karowa (game/data/still_reels/karowa_rally.json) on the Mac, two shots of 6 s:
#   zsh tools/reel/karowa_rally.sh bake    the split and the sectors round the frame (2 to 5 minutes, a window opens)
#   zsh tools/reel/karowa_rally.sh still   build/clips/karowa-rally-1.png and -2.png, look at them first
#   zsh tools/reel/karowa_rally.sh take    build/clips/karowa-rally-master.mkv (lossless, 360 frames, no text or sound)
# It draws the city at twice the picture's size (AW_SS). About 1 GB of PNG frames is removed after the encode.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=${0:A:h:h:h}; OUT=$ROOT/build/clips; F=$OUT/karowa-rally.frames; LOG=$OUT/karowa-rally.log; GODOT=${GODOT:-godot}
SKIP=10 FRAMES=180        # the first frames are still loading
cd $ROOT; mkdir -p $OUT
if [[ $1 == bake ]]; then
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	$GODOT --headless --path game --import > $OUT/karowa-rally-import.log 2>&1 || true
	python3 -I tools/bake_sectors.py > $OUT/karowa-rally-split.log
	# bake_city.gd for the sectors near the camera only; the copy goes again.
	NEAR=game/tools/bake_near_tmp.gd
	trap 'rm -f -- "$ROOT/game/tools/bake_near_tmp.gd" "$ROOT/game/tools/bake_near_tmp.gd.uid"' EXIT INT TERM
	awk '/^\t\tkeys\.append\(Vector2i\(int\(k\[0\]\), int\(k\[1\]\)\)\)$/ { n++
			print "\t\tif absf(float(k[0]) * 512.0 + 256.0 + 440.0) < 760.0 and absf(float(k[1]) * 512.0 + 256.0 + 920.0) < 760.0:"; print "\t" $0; next }
		{ print } END { exit n != 1 }' game/tools/bake_city.gd > $NEAR
	$GODOT --path game --resolution 320x180 --script res://tools/bake_near_tmp.gd --quit-after 36000 -- --nosave > $OUT/karowa-rally-bake.log 2>&1
	grep -E 'bake_city: [0-9]+ sector|bake_city: (OK|FAIL)' $OUT/karowa-rally-bake.log
	exit 0
fi
case $1 in
	still) total=$((SKIP + 8)) ;;
	take) total=$((SKIP + FRAMES + 2)) ;;
	*) print "bake, still or take"; exit 2 ;;
esac
[[ ! -e game/override.cfg ]] || { print "game/override.cfg exists, move it away first"; exit 2; }
python3 -I tools/safe_rm.py --root $OUT --mkdir $F
trap 'rm -f -- "$ROOT/game/override.cfg"' EXIT INT TERM
# macOS clamps a 1920-tall window, so the picture is 1080x1920 and only the window is half of it.
print -r -- "[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > game/override.cfg
export AW_SS=${AW_SS:-2}
awake=(); (( $+commands[caffeinate] )) && awake=(caffeinate -dimsu)
# shot NUMBER CAMERA SIZE FIRST_SECOND
shot() {
	$awake perl -e 'alarm shift; exec @ARGV' 3000 $GODOT --path game --rendering-method forward_plus --fixed-fps 30 \
		--quit-after $total --write-movie $F/s$1.png -- --nosave --notitle --nohud --no-touch --no-input --prebuilt --quality=max --governor=off \
		--cam=$2 --yaw=79.82 --pitch=-25.50 --size=$3 --camview=0 --lines=1920 \
		--game-clock --clock=16:50 --date=20261212 --season=winter --weather=clear \
		--no-traffic --people=0 --crowd=0 --bikes=0 --life=0 --place-scenes=0 --no-parodies --reel=still,karowa_rally,$4 --dummy=0 > $LOG.$1 2>&1
	grep -E 'still reel: (layout|second)|image [0-9]+x' $LOG.$1
	grep -q 'still reel: layout OK' $LOG.$1 || { print "layout check failed, do not use this take"; exit 1; }
	grep -qE 'image (1080x1920|1920x1080)' $LOG.$1 || { print "NOT full size, do not use this take"; exit 1; }
}
shot 1 -406.0,2.14,-965.1 57 0       # round the barrel
shot 2 -325.2,2.14,-916.0 87 11      # one car over the viaduct, the next one under it
one=($F/s1*.png(N)); two=($F/s2*.png(N)); print "$#one and $#two frames"
if [[ $1 == still ]]; then
	cp $one[-1] $OUT/karowa-rally-1.png; cp $two[-1] $OUT/karowa-rally-2.png; exit 0
fi
(( $#one >= SKIP + FRAMES && $#two >= SKIP + FRAMES )) || { print "frames missing"; exit 1; }
n1=${one[1]:t:r}; digits=$(( $#n1 - 2 ))
ffmpeg -v error -y -framerate 30 -start_number $SKIP -i "$F/s1%0${digits}d.png" -framerate 30 -start_number $SKIP -i "$F/s2%0${digits}d.png" \
	-filter_complex "[0]trim=end_frame=$FRAMES,format=rgb24[a];[1]trim=end_frame=$FRAMES,format=rgb24[b];[a][b]concat=n=2:v=1[v]" \
	-map "[v]" -c:v libx264rgb -qp 0 -preset fast $OUT/karowa-rally-master.mkv
python3 -I tools/safe_rm.py --root $OUT $F
ls -la $OUT/karowa-rally-master.mkv
