#!/bin/zsh
# Films the Karowa loop on the Mac and makes one Instagram file. Run from the film checkout, city near Karowa baked:
#   zsh film.sh bake    -> the map pack, the sectors, and the nine sectors round the frame drawn (4 to 5 minutes)
#   zsh film.sh still   -> build/clips/karowa-still.png  (loop second 12, look at it first)
#   zsh film.sh take    -> build/clips/karowa-master.mkv (lossless, 733 frames) and karowa-loop.mp4 (the file for F)
# About 870 PNG frames (3-4 GB) are written to build/clips/karowa.frames and removed after the encode.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=$PWD; OUT=$ROOT/build/clips; F=$OUT/karowa.frames; GODOT=${GODOT:-godot}
[[ -f $ROOT/game/data/still_reels/karowa.json ]] || { print "run me from the film checkout"; exit 2; }
[[ ! -e $ROOT/game/override.cfg ]] || { print "game/override.cfg exists, move it away first"; exit 2; }
LOOP=${LOOP:-733} FADE=${FADE:-15} HEAD=${HEAD:-120}        # frames: the loop, the seam's crossfade, the lead-in that is dropped
OPEN=${OPEN:-1.5}        # the loop second the file opens on: the red car is on the bridge
mkdir -p $OUT
if [[ $1 == bake ]]; then
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	$GODOT --headless --path game --import > $OUT/karowa-import.log 2>&1 || true
	python3 -I tools/bake_sectors.py > $OUT/karowa-sectors.log
	cp ${0:A:h}/bake_near.gd game/tools/bake_near.gd
	$GODOT --path game --resolution 320x180 --script res://tools/bake_near.gd --quit-after 36000 -- --nosave > $OUT/karowa-bake.log 2>&1
	grep -E 'LOCAL keys|bake_city: (OK|FAIL)' $OUT/karowa-bake.log
	exit 0
fi
case $1 in
	still) start=$(( 12.0 - HEAD / 30.0 )); total=$((HEAD + 2)) ;;
	take) start=$(( (LOOP - HEAD) / 30.0 + OPEN )); total=$((HEAD + LOOP + FADE + 2)) ;;   # the lead-in ends at second OPEN of the next round
	*) print "bake, still or take"; exit 2 ;;
esac
python3 -I tools/safe_rm.py --root $OUT --mkdir $F
trap 'rm -f -- "$ROOT/game/override.cfg"' EXIT INT TERM
# macOS clamps a 1920-tall window, so the picture is 1080x1920 and only the window is half of it.
print -r -- "[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > $ROOT/game/override.cfg
export AW_SS=2
# --life=0: the city's own stray dogs don't loop, one crossed the square and vanished at the seam.
caffeinate -dimsu perl -e 'alarm shift; exec @ARGV' 3000 $GODOT --path $ROOT/game --rendering-method forward_plus --fixed-fps 30 \
	--quit-after $total --write-movie $F/f.png -- --nosave --notitle --nohud --no-touch --no-input --prebuilt --quality=${QUALITY:-max} --governor=off \
	--cam=-401.43,2.14,-938.58 --yaw=79.82 --pitch=-25.50 --size=167.50 --camview=0 --lines=1920 \
	--game-clock --clock=11:32 --date=20261218 --season=summer --weather=clear \
	--no-traffic --people=0 --crowd=0 --bikes=0 --life=0 --no-parodies --reel=still,karowa,$start > $OUT/karowa.log 2>&1
grep -E 'still reel: (layout|second|the bay)|image [0-9]+x' $OUT/karowa.log
grep -q 'still reel: layout OK' $OUT/karowa.log || { print "layout check failed, do not use this take"; exit 1; }
(( $(grep -cE 'still reel: the bay at .* is free' $OUT/karowa.log) == 2 )) || { print "a parking bay is not free, do not use this take"; exit 1; }
grep -qE 'image (1080x1920|1920x1080)' $OUT/karowa.log || { print "NOT full size, do not use this take"; exit 1; }
n=$(ls $F | grep -c '\.png$'); print "$n frames"
if [[ $1 == still ]]; then
	cp "$F/$(ls $F | grep '\.png$' | tail -1)" $OUT/karowa-still.png
	print $OUT/karowa-still.png; exit 0
fi
(( n >= HEAD + LOOP + FADE )) || { print "frames missing"; exit 1; }
first=$(ls $F | grep '\.png$' | sed -n 1p); digits=$(( ${#first} - 5 ))
same=$(cd $F && ls | grep '\.png$' | tail -n +$((HEAD + 1)) | xargs md5 -q | sort | uniq -d | wc -l)
print "repeated pictures: $same (should be 0)"
# The seam: the frames after the loop's end (trees and flags a little further on) melt into its first half second.
ffmpeg -v error -y -framerate 30 -start_number $HEAD -i "$F/f%0${digits}d.png" -filter_complex \
	"[0]format=gbrp,split[a][b];[a]trim=start_frame=0:end_frame=$LOOP,setpts=PTS-STARTPTS[body];[b]trim=start_frame=${LOOP}:end_frame=$((LOOP + FADE)),setpts=PTS-STARTPTS,tpad=stop=-1:stop_mode=clone[tail];[tail][body]blend=all_expr='if(lt(N,$FADE),A*(1-(N+0.5)/$FADE)+B*(N+0.5)/$FADE,B)':shortest=1" \
	-frames:v $LOOP -c:v libx264rgb -qp 0 -preset fast $OUT/karowa-master.mkv
ffmpeg -v error -y -i $OUT/karowa-master.mkv -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" -c:v libx264 -preset veryslow -crf 14 \
	-maxrate 23M -bufsize 46M -colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart -an $OUT/karowa-loop.mp4
python3 -I tools/safe_rm.py --root $OUT $F
ls -la $OUT/karowa-loop.mp4 $OUT/karowa-master.mkv
