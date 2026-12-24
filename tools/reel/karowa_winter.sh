#!/bin/zsh
# Films the winter Karowa still-shot reel (game/data/still_reels/karowa_winter.json) on the Mac, 8 s without a loop:
#   zsh tools/reel/karowa_winter.sh bake    the split and the sectors round the frame (2 to 5 minutes, a window opens)
#   zsh tools/reel/karowa_winter.sh still   build/clips/karowa-winter-still.png, look at it first
#   zsh tools/reel/karowa_winter.sh take    build/clips/karowa-winter-master.mkv (lossless, 240 frames) and
#                                           karowa-winter-clean.mp4 (near-lossless; text and sound go on top of it)
# It draws the city at twice the picture's size (AW_SS). About 1 GB of PNG frames is removed after the encode.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=${0:A:h:h:h}; OUT=$ROOT/build/clips; F=$OUT/karowa-winter.frames; LOG=$OUT/karowa-winter.log; GODOT=${GODOT:-godot}
SKIP=10 FRAMES=240        # the first frames are still loading
cd $ROOT; mkdir -p $OUT
if [[ $1 == bake ]]; then
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	$GODOT --headless --path game --import > $OUT/karowa-winter-import.log 2>&1 || true
	python3 -I tools/bake_sectors.py > $OUT/karowa-winter-split.log
	# bake_city.gd for the sectors near the camera only; the copy goes again.
	NEAR=game/tools/bake_near_tmp.gd
	trap 'rm -f -- "$ROOT/game/tools/bake_near_tmp.gd" "$ROOT/game/tools/bake_near_tmp.gd.uid"' EXIT INT TERM
	awk '/^\t\tkeys\.append\(Vector2i\(int\(k\[0\]\), int\(k\[1\]\)\)\)$/ { n++
			print "\t\tif absf(float(k[0]) * 512.0 + 256.0 + 440.0) < 760.0 and absf(float(k[1]) * 512.0 + 256.0 + 920.0) < 760.0:"; print "\t" $0; next }
		{ print } END { exit n != 1 }' game/tools/bake_city.gd > $NEAR
	$GODOT --path game --resolution 320x180 --script res://tools/bake_near_tmp.gd --quit-after 36000 -- --nosave > $OUT/karowa-winter-bake.log 2>&1
	grep -E 'bake_city: [0-9]+ sector|bake_city: (OK|FAIL)' $OUT/karowa-winter-bake.log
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
$awake perl -e 'alarm shift; exec @ARGV' 3000 $GODOT --path game --rendering-method forward_plus --fixed-fps 30 \
	--quit-after $total --write-movie $F/f.png -- --nosave --notitle --nohud --no-touch --no-input --prebuilt --quality=max --governor=off \
	--cam=-401.43,2.14,-938.58 --yaw=79.82 --pitch=-25.50 --size=167.50 --camview=0 --lines=1920 \
	--game-clock --clock=10:45 --date=20261218 --season=winter --weather=clear \
	--no-traffic --people=0 --crowd=0 --bikes=0 --life=0 --place-scenes=0 --no-parodies --reel=still,karowa_winter,0 --dummy=0 > $LOG 2>&1
grep -E 'still reel: (layout|second)|image [0-9]+x' $LOG
grep -q 'still reel: layout OK' $LOG || { print "layout check failed, do not use this take"; exit 1; }
grep -qE 'image (1080x1920|1920x1080)' $LOG || { print "NOT full size, do not use this take"; exit 1; }
pics=($F/*.png(N)); print "$#pics frames"
if [[ $1 == still ]]; then
	cp $pics[-1] $OUT/karowa-winter-still.png; print $OUT/karowa-winter-still.png; exit 0
fi
(( $#pics >= SKIP + FRAMES )) || { print "frames missing"; exit 1; }
first=${pics[1]:t:r}; digits=$(( $#first - 1 ))
same=$(python3 -I -c 'import hashlib, sys; h = [hashlib.md5(open(p, "rb").read()).digest() for p in sys.argv[1:]]; print(len(h) - len(set(h)))' $pics[SKIP+1,SKIP+FRAMES])
print "repeated pictures: $same (should be 0)"
in=(-framerate 30 -start_number $SKIP -i "$F/f%0${digits}d.png" -frames:v $FRAMES)
ffmpeg -v error -y $in -c:v libx264rgb -qp 0 -preset fast $OUT/karowa-winter-master.mkv
ffmpeg -v error -y $in -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv444p" -c:v libx264 -preset slow -crf 6 \
	-colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart -an $OUT/karowa-winter-clean.mp4
python3 -I tools/safe_rm.py --root $OUT $F
ls -la $OUT/karowa-winter-master.mkv $OUT/karowa-winter-clean.mp4
