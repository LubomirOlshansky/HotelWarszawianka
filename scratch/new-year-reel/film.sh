#!/bin/zsh
# Films the New Year reel's six takes on the Mac at the best quality. Run from the film checkout's root:
#   zsh scratch/new-year-reel/film.sh bake    the whole city, drawn once ("bake_city: OK")
#   zsh scratch/new-year-reel/film.sh still   build/handoff/new-year/still-NAME.png, one per take (look at them first)
#   zsh scratch/new-year-reel/film.sh film    build/handoff/new-year/NAME.mkv, lossless, one per take, then "ALL OK"
# `film chase front` films only those takes. Each take's frames (under 1.5 GB) go before the next one starts.
# The join and the sound are made afterwards by cut7.py and sound7.py.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=$PWD; HERE=${0:A:h}; OUT=$ROOT/build/handoff/new-year; F=$ROOT/build/clips/new-year.frames; GODOT=${GODOT:-godot}
[[ -f $HERE/final/takes.json && -f $ROOT/game/project.godot ]] || { print "run me from the film checkout"; exit 2; }
step=${1:-}; shift 2>/dev/null || true
names=($@); (( $#names )) || names=(chase clock mirror party front finale)
mkdir -p $OUT $ROOT/build/clips
if [[ $step == bake ]]; then
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	$GODOT --headless --path game --import > $OUT/import.log 2>&1 || true
	python3 -I tools/bake_sectors.py > $OUT/sectors.log
	$GODOT --path game --resolution 320x180 --script res://tools/bake_city.gd --quit-after 36000 -- --nosave > $OUT/bake.log 2>&1
	grep -E 'bake_city: (OK|FAIL)' $OUT/bake.log; exit 0
fi
[[ $step == still || $step == film ]] || { print "bake, still or film"; exit 2; }
[[ ! -e $ROOT/game/override.cfg ]] || { print "game/override.cfg exists, move it away first"; exit 2; }
trap 'rm -f -- "$ROOT/game/override.cfg"' EXIT INT TERM
# macOS clamps a 1920-tall window, so the picture is 1080x1920 and only the window is half of it.
print -r -- "[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > $ROOT/game/override.cfg
export AW_SS=${AW_SS:-2}
awake=(); (( $+commands[caffeinate] )) && awake=(caffeinate -dimsu)
for n in $names; do
	total=112; [[ $n == finale ]] && total=142        # 63 of lead-in, then the shot, then a few to spare
	[[ $step == still ]] && { total=90; [[ $n == finale ]] && total=118; }
	cover=0.9; [[ $n == chase || $n == mirror ]] && cover=0.5
	python3 -I tools/safe_rm.py --root $ROOT/build/clips $F > /dev/null 2>&1 || true
	mkdir -p $F
	$awake perl -e 'alarm shift; exec @ARGV' 3000 $GODOT --path $ROOT/game --rendering-method forward_plus --fixed-fps 30 \
		--quit-after $total --write-movie $F/f.png -- --nosave --notitle --nohud --no-touch --no-input --governor=off --prebuilt --sectors=all \
		--quality=max --lines=1920 --time=night --date=20261230 --clock=23:59 --night-phase=evening --season=winter --winter-cover=$cover \
		--weather=clear --life=0 --camview=0 --cam=-1100,150 --reel=night,$HERE/final/takes.json,$n,quit \
		--film-fireworks=$HERE/final/show-$n.json > $OUT/$n.log 2>&1
	! grep -qE "SCRIPT ERROR|can't load" $OUT/$n.log || { print "$n: errors in $OUT/$n.log, stop"; exit 1; }
	grep -qE 'image (1080x1920|1920x1080)' $OUT/$n.log || { print "$n: NOT full size, stop"; exit 1; }
	got=$(ls $F | grep -c '\.png$'); (( got >= total )) || { print "$n: only $got of $total pictures, stop"; exit 1; }
	if [[ $step == still ]]; then
		cp "$F/$(ls $F | grep '\.png$' | tail -1)" $OUT/still-$n.png; print "$n: OK, $OUT/still-$n.png"; continue
	fi
	same=$(python3 -I -c 'import hashlib,pathlib,sys
h=[hashlib.md5(p.read_bytes()).digest() for p in sorted(pathlib.Path(sys.argv[1]).glob("*.png"))[50:]]
print(len(h)-len(set(h)))' $F)
	(( same == 0 )) || { print "$n: $same repeated pictures (is the game window covered?), stop"; exit 1; }
	# Every picture from the start, so that number k in the file is picture k of the take.
	ffmpeg -v error -y -framerate 30 -start_number 0 -i "$F/f%08d.png" -c:v libx264rgb -qp 0 -preset fast $OUT/$n.mkv
	print "$n: OK, $got pictures, repeated 0"
done
python3 -I tools/safe_rm.py --root $ROOT/build/clips $F > /dev/null
[[ $step == film ]] && { ls -la $OUT/*.mkv; print "ALL OK"; }
exit 0
