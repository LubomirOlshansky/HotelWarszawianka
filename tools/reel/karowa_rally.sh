#!/bin/zsh
# Films the Rajd Barborka reel on Karowa (game/data/still_reels/karowa_rally.json) on the Mac, 14 clips of 2 s from 14 cameras
# (karowa_rally/shots.json; karowa_rally/direct.gd puts up the stage and moves the camera):
#   zsh tools/reel/karowa_rally.sh bake           the split and the sectors round the frame (5 minutes or so, a window opens)
#   zsh tools/reel/karowa_rally.sh still [a,b]    one picture a clip, build/clips/karowa-rally/still/NAME_0000.png: look at them first
#   zsh tools/reel/karowa_rally.sh take [a,b]     build/clips/karowa-rally/NAME.mkv (lossless, 60 frames each, no text or sound)
# It draws the city at twice the picture's size (AW_SS). Each clip's PNG frames are removed before the next clip.
# While it films, karowa_rally/lens.patch lies on ground.gdshader (a lens far above the road would draw the asphalt over the cars); it comes off again.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=${0:A:h:h:h}; OUT=$ROOT/build/clips; DONE=$OUT/karowa-rally; F=$DONE/frames; LOG=$OUT/karowa-rally.log; RIG=$ROOT/tools/reel/karowa_rally; GODOT=${GODOT:-godot}
cd $ROOT; mkdir -p $OUT
if [[ $1 == bake ]]; then
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	$GODOT --headless --path game --import > $OUT/karowa-rally-import.log 2>&1 || true
	python3 -I tools/bake_sectors.py > $OUT/karowa-rally-split.log
	# bake_city.gd for the sectors near the camera only; the copy goes again.
	NEAR=game/tools/bake_near_tmp.gd
	trap 'rm -f -- "$ROOT/game/tools/bake_near_tmp.gd" "$ROOT/game/tools/bake_near_tmp.gd.uid"' EXIT INT TERM
	awk '/^\t\tkeys\.append\(Vector2i\(int\(k\[0\]\), int\(k\[1\]\)\)\)$/ { n++
			print "\t\tif absf(float(k[0]) * 512.0 + 256.0 + 440.0) < 1300.0 and absf(float(k[1]) * 512.0 + 256.0 + 920.0) < 1300.0:"; print "\t" $0; next }
		{ print } END { exit n != 1 }' game/tools/bake_city.gd > $NEAR
	$GODOT --path game --resolution 320x180 --script res://tools/bake_near_tmp.gd --quit-after 36000 -- --nosave > $OUT/karowa-rally-bake.log 2>&1
	grep -E 'bake_city: [0-9]+ sector|bake_city: (OK|FAIL)' $OUT/karowa-rally-bake.log
	exit 0
fi
[[ $1 == still || $1 == take ]] || { print "bake, still or take"; exit 2; }
[[ ! -e game/override.cfg ]] || { print "game/override.cfg exists, move it away first"; exit 2; }
git diff --quiet -- game/shaders/ground.gdshader || { print "ground.gdshader is changed, put it back first"; exit 2; }
mkdir -p $DONE; python3 -I tools/safe_rm.py --root $DONE --mkdir $F
trap 'rm -f -- "$ROOT/game/override.cfg"; git -C "$ROOT" apply -R "$RIG/lens.patch" 2>/dev/null || true' EXIT INT TERM
git apply $RIG/lens.patch
# macOS clamps a 1920-tall window, so the picture is 1080x1920 and only the window is half of it.
print -r -- "[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > game/override.cfg
export AW_SS=${AW_SS:-2} AW_OUT=$F AW_SHOTS=$RIG/shots.json AW_STAGE=$RIG AW_AT=30
[[ $1 == still ]] && export AW_STILL=1
awake=(); (( $+commands[caffeinate] )) && awake=(caffeinate -dimsu)
film() {     # film NAME: that clip's pictures into the frames folder ("" = every clip)
	AW_ONLY=$1 $awake perl -e 'alarm shift; exec @ARGV' 1800 $GODOT --path game --rendering-method forward_plus --fixed-fps 30 -s $RIG/direct.gd -- \
		--nosave --notitle --nohud --no-touch --no-input --prebuilt --quality=max --governor=off \
		--cam=-380,2.14,-940 --yaw=79.82 --pitch=-25.50 --size=167.50 --camview=0 --lines=1920 \
		--game-clock --clock=18:30 --date=20261212 --season=winter --weather=clear \
		--no-traffic --people=0 --crowd=0 --bikes=0 --life=0 --place-scenes=0 --no-parodies --reel=still,karowa_rally,0 --dummy=0 > $LOG 2>&1 || true
	grep -E 'direct: |SCRIPT ERROR' $LOG || true
	grep -q 'still reel: layout OK' $LOG || { print "layout check failed, do not use this take: $LOG"; exit 1; }
	! grep -q 'SCRIPT ERROR' $LOG || { print "script errors, do not use this take: $LOG"; exit 1; }
	first=($F/*_0000.png(N)); (( $#first > 0 )) || { print "no pictures"; exit 1; }
	size=$(ffprobe -v error -show_entries stream=width,height -of csv=p=0 $first[1]); [[ $size == 1080,1920 ]] || { print "NOT full size: $size"; exit 1; }
}
if [[ $1 == still ]]; then
	film "$2"; mkdir -p $DONE/still; cp $first $DONE/still/; print "$#first pictures in $DONE/still"
	python3 -I tools/safe_rm.py --root $DONE $F; exit 0
fi
# One clip at a time, and its pictures go before the next: the disk needs about 0.3 GB for them and 1.5 GB for all the clips.
names=($(python3 -I -c 'import json, sys; print(*[s["name"] for s in json.load(open(sys.argv[1]))])' $RIG/shots.json))
[[ -n $2 ]] && names=(${(s:,:)2})
for name in $names; do
	film $name; all=($F/${name}_*.png)
	(( $#all == 60 )) || { print "$name: $#all pictures, not 60"; exit 1; }
	ffmpeg -v error -y -framerate 30 -i "$F/${name}_%04d.png" -c:v libx264rgb -qp 0 -preset medium $DONE/$name.mkv
	same=$(ffmpeg -v error -i $DONE/$name.mkv -f framemd5 - | grep -v '^#' | awk '{ print $NF }' | sort | uniq -d | wc -l)
	(( same == 0 )) || { print "$name: $same repeated pictures, film it again (keep the window uncovered)"; exit 1; }
	python3 -I tools/safe_rm.py --root $DONE --mkdir $F
done
python3 -I tools/safe_rm.py --root $DONE $F
print "$#names clips, 0 repeated pictures: OK"; ls -la $DONE/*.mkv
