#!/bin/zsh
# Films the final of the Krakowskie boar reel (12 shots) on the Mac at Max. Run from the film checkout's root:
#   zsh scratch/boar-series/film_mac.sh bake    the whole city, drawn once ("bake_city: OK")
#   zsh scratch/boar-series/film_mac.sh still   build/handoff/krakowskie/still-NAME.png, one per shot (look at them first)
#   zsh scratch/boar-series/film_mac.sh film    build/handoff/krakowskie/NAME.mkv, lossless, one per shot, then "ALL OK"
# `film d02c d05b` films only those. The cut and the sound are made afterwards by cut.py. About 2 GB for the pictures.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=$PWD; HERE=${0:A:h}; OUT=$ROOT/build/handoff/krakowskie; F=$ROOT/build/clips/krakowskie.frames; GODOT=${GODOT:-godot}
W=${W:-1080}; H=${H:-1920}; Q=${Q:-max}
[[ -f $HERE/krak_final.json && -f $ROOT/game/project.godot ]] || { print "run me from the film checkout"; exit 2; }
step=${1:-}; shift 2>/dev/null || true
all=(d01 d02c d04 d05b d09 d10 d11 d13 n05 d14 d15 d16); late=(n05 d14 d15 d16)  # late: these four at 11:00, the rest at 12:20
names=($@); (( $#names )) || names=($all)
mkdir -p $OUT $ROOT/build/clips
free=$(df -Pk $ROOT | awk "NR==2 {print int(\$4/1048576)}")
(( free >= ${NEED:-5} )) || { print "only $free GB free, stop"; exit 1; }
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
# macOS clamps a 1920-tall window, so the picture is full size and only the window is half of it.
print -r -- "[display]
window/size/viewport_width=$W
window/size/viewport_height=$H
window/size/window_width_override=$(( W / 2 ))
window/size/window_height_override=$(( H / 2 ))
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > $ROOT/game/override.cfg
export AW_SS=${AW_SS:-2} AW_SHOTS=$HERE/krak_final.json AW_OUT=$F
[[ $step == still ]] && export AW_STILL=0.5
awake=(); (( $+commands[caffeinate] )) && awake=(caffeinate -dimsu)
python3 -I tools/safe_rm.py --root $ROOT/build/clips $F > /dev/null 2>&1 || true
mkdir -p $F
for clock in 12:20 11:00; do
	[[ $clock == 11:00 ]] && part=(${names:*late}) || part=(${names:|late})
	(( $#part )) || continue
	log=$OUT/$step-${clock/:/}.log
	AW_ONLY=${(j:,:)part} $awake perl -e 'alarm shift; exec @ARGV' 5400 $GODOT --path $ROOT/game --rendering-method forward_plus --fixed-fps 30 \
		-s $HERE/fly.gd -- --nosave --notitle --nohud --no-touch --no-input --prebuilt --sectors=all --quality=$Q --governor=off --camview=0 \
		--size=300 --lines=$H --weather=clear --people=60 --traffic=none --game-clock --clock=$clock --date=20261229 --season=winter --winter-cover=0.6 > $log 2>&1
	! grep -qE "SCRIPT ERROR|can't load" $log || { print "errors in $log, stop"; exit 1; }
done
for n in $names; do
	got=$(ls $F | grep -c "^${n}_.*png$" || true); (( got > 0 )) || { print "$n: no pictures, stop"; exit 1; }
	if [[ $step == still ]]; then cp "$F/$(ls $F | grep "^${n}_" | tail -1)" $OUT/still-$n.png; print "$n: OK, still-$n.png"; continue; fi
	python3 -I -c 'import hashlib,pathlib,struct,sys
p=sorted(pathlib.Path(sys.argv[1]).glob(sys.argv[2]+"_*.png")); b=[q.read_bytes() for q in p]
want=[s for s in __import__("json").load(open(sys.argv[3])) if s["name"]==sys.argv[2]][0]["n"]
size=set(struct.unpack(">II",q[16:24]) for q in b); same=len(b)-len(set(hashlib.md5(q).digest() for q in b))
bad=len(b)!=want or size!={(int(sys.argv[4]),int(sys.argv[5]))} or same
print(sys.argv[2]+":", "FAULT" if bad else "OK", len(b), "of", want, "pictures,", size, "repeated", same, "(is the game window covered?)" if same else ""); sys.exit(bool(bad))' $F $n $HERE/krak_final.json $W $H
	ffmpeg -v error -y -framerate 30 -start_number 0 -i "$F/${n}_%04d.png" -c:v libx264rgb -qp 0 -preset fast $OUT/$n.mkv
done
python3 -I tools/safe_rm.py --root $ROOT/build/clips $F > /dev/null
[[ $step == film ]] && { ls -la $OUT/*.mkv; print "ALL OK"; }
exit 0
