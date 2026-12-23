#!/bin/zsh
# The helicopter reel's final (Around Warsaw, 24 Dec 2026), on the Mac, from the root of its own checkout:
#   zsh scratch/heli-reel/film.sh bake    -> the map pack, the sectors, and the twelve sectors in the picture (4 to 10 minutes)
#   zsh scratch/heli-reel/film.sh still   -> build/clips/heli-still-{pick,heli,land}.png, one picture of each take: LOOK at them
#   zsh scratch/heli-reel/film.sh film    -> build/clips/heli-reel.mp4, the finished reel (13.8 s), and four stills of it
# Each take's PNG frames are removed once its seconds are packed losslessly; about 4 GB at the most.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=$PWD; HERE=${0:A:h}; OUT=$ROOT/build/clips; GODOT=${GODOT:-godot}
[[ -f $ROOT/game/data/still_reels/heli_land.json ]] || { print "run me from the film checkout"; exit 2; }
[[ ! -e $ROOT/game/override.cfg ]] || { print "game/override.cfg exists, move it away first"; exit 2; }
mkdir -p $OUT
awake=(caffeinate -dimsu); md5=(md5 -q)
[[ $(uname) == Darwin ]] || { awake=(env); md5=(md5sum) }
if [[ $1 == bake ]]; then
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	$GODOT --headless --path game --import > $OUT/heli-import.log 2>&1 || true
	python3 -I tools/bake_sectors.py > $OUT/heli-sectors.log
	cp $HERE/bake_near.gd game/tools/bake_near.gd
	$GODOT --path game --resolution 320x180 --script res://tools/bake_near.gd --quit-after 36000 -- --nosave > $OUT/heli-bake.log 2>&1
	grep -E 'bake_city: (OK|FAIL)' $OUT/heli-bake.log
	grep -q 'bake_city: OK' $OUT/heli-bake.log
	exit 0
fi
trap 'rm -f -- "$ROOT/game/override.cfg"' EXIT INT TERM

# take NAME FRAMES SECONDS WHERE: frames in $OUT/heli-NAME.frames/f00000000.png and f.wav
take() {
	local name=$1 total=$2 only=$3 where=$4 dir=$OUT/heli-$1.frames log=$OUT/heli-$1.log
	python3 -I tools/safe_rm.py --root $OUT --mkdir $dir
	# macOS clamps a 1920-tall window, so the picture is 1080x1920 and only the window is half of it.
	print -r -- "[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > $ROOT/game/override.cfg
	AW_SS=${AW_SS:-2} AW_ONLY=$only $awake perl -e 'alarm shift; exec @ARGV' ${LIMIT:-3000} $GODOT --path $ROOT/game --rendering-method forward_plus --fixed-fps 30 \
		--quit-after $total --write-movie $dir/f.png -- --nosave --notitle --prebuilt --quality=${QUALITY:-max} --governor=off --lines=1920 \
		--no-touch --no-hints --nohud --lang=en --weather=clear --game-clock --clock=13:40 --date=20261223 --syrenki=all --heli --traffic=none \
		--reel=play,$name --at=$where > $log 2>&1
	rm -f -- $ROOT/game/override.cfg
	grep -oE 'image [0-9]+x[0-9]+' $log | tail -1
	grep -qE 'image (1080x1920|1920x1080)' $log || { print "$name: NOT full size, do not use"; exit 1; }
	grep -q 'still reel: second' $log || { print "$name: the small scenes did not start"; exit 1; }
	! grep -iE 'script error|parse error' $log || { print "$name: errors in $log"; exit 1; }
	(( $(ls $dir | grep -c '\.png$') >= total - 1 )) || { print "$name: frames missing"; exit 1; }
}
png() { print -r -- $1/$(ls $1 | grep '\.png$' | sed -n $(( $2 + 1 ))p) }

case $1 in
still)
	# One look each: 3.4 s on the road, 15.5 s by the Bristol, 24.0 s at the charger.
	take pick 105 3.3-4 260,-950;    cp "$(png $OUT/heli-pick.frames 103)" $OUT/heli-still-pick.png
	take heli 468 15.3-16 -440,-540; cp "$(png $OUT/heli-heli.frames 466)" $OUT/heli-still-heli.png
	take land 723 23.8-25 67.7,-838.1; cp "$(png $OUT/heli-land.frames 721)" $OUT/heli-still-land.png
	for n in pick heli land; do python3 -I tools/safe_rm.py --root $OUT $OUT/heli-$n.frames; done
	ls -la $OUT/heli-still-*.png ;;
film)
	# part FILE TAKE FRAME COUNT: the cut's frames and their sound, lossless
	part() {
		local dir=$OUT/heli-$2.frames; local first=$(ls $dir | grep '\.png$' | sed -n 1p); local digits=$(( ${#first} - 5 ))
		local a=$(( $3 / 30.0 )) d=$(( $4 / 30.0 ))
		local same=$(cd $dir && ls | grep '\.png$' | tail -n +$(( $3 + 1 )) | head -$4 | xargs $md5 | awk '{print $1}' | sort | uniq -d | wc -l)
		print "$1: repeated pictures $(( same )) (should be 0)"
		ffmpeg -v error -y -framerate 30 -start_number $3 -i "$dir/f%0${digits}d.png" -frames:v $4 -c:v libx264rgb -qp 0 -preset fast $OUT/heli-$1.mkv
		ffmpeg -v error -y -ss $a -t $d -i $dir/f.wav -af "aresample=48000,afade=t=in:d=0.03,afade=t=out:st=$(( d - 0.03 )):d=0.03" -c:a pcm_s16le $OUT/heli-$1.wav
	}
	take pick 220 3.2-9 260,-950;                    part s1 pick 102 110
	python3 -I tools/safe_rm.py --root $OUT $OUT/heli-pick.frames
	take heli 1260 15-18,39-42 -440,-540;            part s2 heli 456 74; part s3 heli 1176 74
	python3 -I tools/safe_rm.py --root $OUT $OUT/heli-heli.frames
	take land 725 20-26 67.7,-838.1;                 part s4 land 606 110
	python3 -I tools/safe_rm.py --root $OUT $OUT/heli-land.frames
	gunzip -c $HERE/overlay.mov.gz > $OUT/heli-overlay.mov
	ffmpeg -v error -y -i $OUT/heli-s1.mkv -i $OUT/heli-s2.mkv -i $OUT/heli-s3.mkv -i $OUT/heli-s4.mkv -i $HERE/card.mkv -i $OUT/heli-overlay.mov \
		-i $OUT/heli-s1.wav -i $OUT/heli-s2.wav -i $OUT/heli-s3.wav -i $OUT/heli-s4.wav -i $HERE/bed.flac -filter_complex \
		"[0]format=gbrp,setsar=1[a];[1]format=gbrp,setsar=1[b];[2]format=gbrp,setsar=1[c];[3]format=gbrp,setsar=1[d];[4]scale=in_color_matrix=bt601,format=gbrp,setsar=1[e];[a][b][c][d][e]concat=n=5:v=1:a=0[v];[v][5]overlay=0:0:eof_action=pass:format=gbrp,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p[o];[6][7][8][9]concat=n=4:v=0:a=1,aformat=channel_layouts=stereo,volume=-4dB,apad[g];[10]aformat=channel_layouts=stereo,volume=6dB[m];[m][g]amix=2:normalize=0:duration=first,volume=1dB,alimiter=limit=0.89:level=0[s]" \
		-map "[o]" -map "[s]" -t 13.8 -r 30 -c:v libx264 -preset veryslow -crf 14 -maxrate 23M -bufsize 46M -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
		-c:a aac -b:a 256k -movflags +faststart $OUT/heli-reel.mp4
	for t in 1.2 4.6 7.0 11.9; do ffmpeg -v error -y -ss $t -i $OUT/heli-reel.mp4 -frames:v 1 $OUT/heli-reel-$t.png; done
	rm -f -- $OUT/heli-overlay.mov
	ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,nb_frames -of csv=p=0 $OUT/heli-reel.mp4
	print "OK: $OUT/heli-reel.mp4 (keep heli-s1..s4.mkv until F is happy)" ;;
*) print "bake, still or film"; exit 2 ;;
esac
