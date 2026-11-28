#!/bin/zsh
# The facade sheet: ONE landmark's four sides at the size the player sees them, by day and at night,
# on one PNG. The turntable (tools/turntable.sh) shows the whole model small: right for massing and
# the roof, too small to judge windows, balconies and colours. This sheet is the look gate for the
# facade (docs/design/facade-kit.md section 9): put it beside the Street View of the same side.
#
#   tools/closeups.sh KEY [--span=46] [--out=DIR] [--at=X,Z] [-- game flags]
#
# KEY is a landmark site key. Each tile is 1266x585 (a phone's shape) and shows `span` metres of
# the side across (46 m: the driving camera's zoom), aimed at the middle of that side, 10 m up or
# half the height when lower: yaw 0, 90, 180, 270 by day (row 1) and at night (row 2). --at=X,Z aims
# somewhere else (a long site's far wing, one tower of a group). Output in DIR (default
# shots/closeups_KEY/): the single PNGs and KEY_closeups.png, whose path is the last line printed.
# Every run passes --nosave and quits by itself; with no display (Linux) it runs under xvfb-run.

emulate -L zsh
zmodload zsh/datetime
ROOT=${0:A:h:h}
GAME=$ROOT/game
GODOT=${GODOT:-godot}
FRAME=30

key=""; out=""; span=46; at=""; extra=()
while (( $# )); do
	case $1 in
		--span=*) span=${1#--span=} ;;
		--out=*) out=${1#--out=} ;;
		--at=*) at=${1#--at=} ;;
		-h|--help) sed -n '2,15p' $0; exit 0 ;;
		--) shift; extra=("$@"); break ;;
		-*) print -r -- "unknown option $1 (try --help)"; exit 2 ;;
		*) [[ -z $key ]] && key=$1 || { print -r -- "one KEY only"; exit 2; } ;;
	esac
	shift
done
[[ -n $key ]] || { print -r -- "usage: tools/closeups.sh KEY [--span=46] [--out=DIR] [--at=X,Z]"; exit 2; }
[[ $key =~ ^[a-z0-9_]+$ ]] || { print -r -- "KEY '$key' is not a site key"; exit 2; }
[[ -z $out ]] && out=$ROOT/shots/closeups_$key
[[ $out == /* ]] || out=$PWD/$out
mkdir -p $out || exit 1
[[ $OSTYPE == linux* && -z $VK_ICD_FILENAMES && -f /usr/share/vulkan/icd.d/lvp_icd.json ]] && export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
wrap=()
if [[ $OSTYPE == linux* && -z $DISPLAY && -z $WAYLAND_DISPLAY ]]; then
	(( $+commands[xvfb-run] )) || { print -r -- "no display and no xvfb-run"; exit 1; }
	wrap=(xvfb-run -a -s "-screen 0 1280x720x24")
fi
guard() { local secs=$1; shift; perl -e 'alarm shift; exec @ARGV or die "cannot run $ARGV[0]: $!\n"' $secs "$@" }

t0=$EPOCHREALTIME
# 1. where the site is and how tall (the turntable's own measure)
guard 120 $GODOT --headless --path $GAME --script res://tools/site_cams.gd -- --site=$key > $out/site_cams.log 2>&1
line=$(grep -m1 '^site_cams: .* centre ' $out/site_cams.log)
[[ -n $line ]] || { grep -m1 '^site_cams:' $out/site_cams.log || tail -3 $out/site_cams.log; exit 1; }
print -r -- $line
centre=${${line#* centre }%% size*}
height=${${${line#* size }%% m,*}##* x }
[[ -n $at ]] && centre=$at
lift=$(( height * 0.5 < 10.0 ? height * 0.5 : 10.0 ))
size=$(( span * 585.0 / 1266.0 ))  # the camera's size is the view's height
# Aim at the middle of the side that faces each camera (yaw 0 looks from the south, 90 from the
# east, 180 from the north, 270 from the west), not at the box's centre: an L or a court would
# show its roof there. With --at the aim is that point for all four.
dims=${${line#* size }%% m,*}
half_w=$(( ${dims%% x*} * 0.5 )); rest=${dims#* x }; half_d=$(( ${rest%% x*} * 0.5 ))
[[ -n $at ]] && { half_w=0; half_d=0 }
cx=${centre%,*}; cz=${centre#*,}
cams=""
for yaw in 0 90 180 270; do
	case $yaw in
		0) x=$cx; z=$(( cz + half_d )) ;;
		90) x=$(( cx + half_w )); z=$cz ;;
		180) x=$cx; z=$(( cz - half_d )) ;;
		270) x=$(( cx - half_w )); z=$cz ;;
	esac
	cams+="${cams:++}f$(printf '%03d' $yaw):$(printf '%.1f' $x),,$(printf '%.1f' $z),$yaw,-14,$size"
done

# 2. two game runs, side by side: day and night
for tod in day night; do
	mkdir -p $out/.tmp_$tod
	( cd $GAME && $wrap perl -e 'alarm shift; exec @ARGV or die "cannot run $ARGV[0]: $!\n"' 600 \
		$GODOT --path . --resolution 1266x585 --fixed-fps 60 --quit-after $(( FRAME + 3000 )) \
		-- --nosave --nohud --no-traffic --quality=low --time=$tod --shots=$FRAME --out=$out/.tmp_$tod \
		--solo=$key --solo-look=lit --lift=$lift "--cams=$cams" $extra ) > $out/.tmp_$tod/log.txt 2>&1 &
done
wait

# 3. the sheet: row 1 day, row 2 night; columns yaw 0 (from the south), 90, 180, 270
files=()
for tod in day night; do
	for yaw in 000 090 180 270; do
		src=$out/.tmp_$tod/f${yaw}_$(printf '%04d' $FRAME).png
		dst=$out/${key}_${tod}_${yaw}.png
		[[ -f $src ]] && mv $src $dst
		files+=($dst)
	done
	got=($out/${key}_${tod}_*.png(N))
	if (( $#got < 4 )); then
		print -r -- "MISSING $tod: $(grep -m1 -E '^(ERROR|SCRIPT ERROR)' $out/.tmp_$tod/log.txt || tail -1 $out/.tmp_$tod/log.txt) (log $out/.tmp_$tod/log.txt)"
	else
		rm -rf $out/.tmp_$tod
	fi
done
sheet=$out/${key}_closeups.png
guard 120 $GODOT --headless --path $GAME --script res://tools/shot_sheet.gd -- --out=$sheet --cols=4 $files > $out/shot_sheet.log 2>&1
[[ -f $sheet ]] || { print -r -- "no sheet: $(tail -2 $out/shot_sheet.log)"; exit 1; }
printf '%s  (%.0f s)  rows: day, night; columns: yaw 0 90 180 270; %s m across\n' $sheet $(( EPOCHREALTIME - t0 )) $span
