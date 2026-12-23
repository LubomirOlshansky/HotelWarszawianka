#!/bin/zsh
# Films the Karowa before-and-after reel on the Mac. Run from a checkout of the game that has
# main up to date, with NOW_MASTER = the lossless Max take of the moving Karowa scene (1080x1920).
#   NOW_MASTER=/path/karowa-master.mkv zsh /path/to/this/film.sh
# Everything goes into build/ba (gitignored). The old versions are worktrees there.
emulate -L zsh
setopt err_exit pipe_fail
ROOT=$PWD; HERE=${0:A:h}; W=$ROOT/build/ba; GODOT=${GODOT:-godot}
[[ -f ${NOW_MASTER:-} ]] || { print "set NOW_MASTER to the Max take of the moving scene"; exit 2; }
[[ -f $ROOT/game/fonts/title/PixelifySans.ttf ]] || { print "run me from the game checkout"; exit 2; }
free=$(df -g $ROOT | awk 'NR==2 {print $4}'); (( free >= 5 )) || { print "need 5 GB free, have $free"; exit 2; }
mkdir -p $W/seq
for v sha in d2 f8ba22d3 w4 31e94427; do
	[[ -d $W/$v ]] || git -C $ROOT worktree add -q $W/$v $sha
	cd $W/$v
	[[ -f game/map/lod2.bin && -f game/map/terrain.json ]] || python3 -I tools/map_pack.py fetch
	python3 -I tools/bake_sectors.py > $W/$v-sectors.log
	# the 25 November import can loop on an add-on font: after 10 minutes start from today's cache
	perl -e 'alarm shift; exec @ARGV' 600 $GODOT --headless --path game --import > $W/$v-import.log 2>&1 || {
		python3 -I $ROOT/tools/safe_rm.py --root $W/$v/game $W/$v/game/.godot
		cp -R $ROOT/game/.godot game/.godot
		perl -e 'alarm shift; exec @ARGV' 600 $GODOT --headless --path game --import > $W/$v-import.log 2>&1 }
	print -r -- "[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode=\"viewport\"
window/size/always_on_top=true" > game/override.cfg
	q=ultra; [[ $v == w4 ]] && q=max
	mkdir -p $W/seq/$v
	AW_SS=2 AW_SEQ=$W/seq/$v AW_N=100 AW_AT=60 caffeinate -dimsu perl -e 'alarm shift; exec @ARGV' 1800 $GODOT --path $W/$v/game --fixed-fps 30 -s $HERE/shoot.gd -- --nosave --notitle --at=-190,-938 --nohud --lines=1920 --time=day --date=20260715 --season=summer --weather=clear --no-touch --quality=$q --governor=off --no-ghost > $W/$v.log 2>&1
	grep -E 'shoot: ' $W/$v.log
	grep -q 'shoot: image 1080x1920' $W/$v.log
	grep -q 'shoot: done 100' $W/$v.log
	cd $ROOT
done
mkdir -p $W/seq/now
ffmpeg -y -loglevel error -i $NOW_MASTER -frames:v 160 -start_number 0 $W/seq/now/%04d.png
[[ -f $W/seq/now/0159.png ]]
python3 -m venv $W/venv && $W/venv/bin/pip install -q pillow
$W/venv/bin/python -I $HERE/cut.py $W/seq $ROOT/game/fonts/title/PixelifySans.ttf drift $W/karowa-8-weeks-max.mp4 $ROOT/game/audio/radio/nocna_fm/kb1_palma_de_gaulle_a.ogg 101
ffprobe -v error -show_entries format=duration:stream=width,height -of csv=p=0 $W/karowa-8-weeks-max.mp4
print "OK: $W/karowa-8-weeks-max.mp4"
