#!/bin/zsh
# The facade sheet: ONE landmark's four sides at the size the player sees them, by day, at dusk and
# at night, on one PNG. The turntable (tools/turntable.sh) shows the whole model small: right for massing and
# the roof, too small to judge windows, balconies and colours. This sheet is the look gate for the
# facade (docs/design/facade-kit.md section 9): put it beside the Street View of the same side.
#
#   tools/closeups.sh KEY|--furniture=KIND [--span=46] [--out=DIR] [--at=X,Z] [--rows=day,dusk,night] [--rain] [-- game flags]
# KIND is a street furniture catalogue ID, such as lamp.led.single.
#
# KEY is a landmark site key. Each tile is 1266x585 (a phone's shape) and shows `span` metres of
# the side across (46 m: the driving camera's zoom), aimed at the middle of that side, 10 m up or
# half the height when lower: yaw 0, 90, 180, 270, one row per hour. The rows (night build plan,
# 2026-11-29, Part A3): day, dusk (the low sun: which face goes gold, which glass mirrors the
# sky; the windows at the game's dusk, offices still in, homes filling), night (the spec's "Night
# and hours": every light element in its colour and place, at Evening: a fixed Night look pins
# it), dead (the same night at 01:00 to 05:00: offices empty, a few flats lit; crowns, floods and
# letters stay on).
# --rows= picks them (day, dusk, night, dead, rain; --rows=day,night is the sheet before 29 Nov);
# --rain adds a wet night row (for L3 sites and street fronts: what the street reflects).
# --at=X,Z aims somewhere else (a long site's far wing, one tower of a group). Output in DIR
# (default shots/closeups_KEY/): the single PNGs (KEY_ROW_YAW.png) and KEY_closeups.png, whose
# path is the last line printed. At most 3 game runs at once (4 at software Vulkan run out of
# memory in the cloud; CLOSEUPS_JOBS=N overrides). Every run passes --nosave and quits by itself;
# with no display (Linux) it runs under xvfb-run.

emulate -L zsh
zmodload zsh/datetime
ROOT=${0:A:h:h}
GAME=$ROOT/game
GODOT=${GODOT:-godot}
FRAME=30

key=""; furniture=""; out=""; span=46; at=""; extra=(); rows=(day dusk night dead); rain=0
jobs_max=${CLOSEUPS_JOBS:-3}
while (( $# )); do
	case $1 in
		--furniture=*) furniture=${1#--furniture=} ;;
		--span=*) span=${1#--span=} ;;
		--out=*) out=${1#--out=} ;;
		--at=*) at=${1#--at=} ;;
		--rows=*) rows=(${(s:,:)${1#--rows=}}) ;;
		--rain) rain=1 ;;
		-h|--help) sed -n '2,23p' $0; exit 0 ;;
		--) shift; extra=("$@"); break ;;
		-*) print -r -- "unknown option $1 (try --help)"; exit 2 ;;
		*) [[ -z $key ]] && key=$1 || { print -r -- "one KEY only"; exit 2; } ;;
	esac
	shift
done
if [[ -n $furniture ]]; then
	[[ -z $key && $furniture =~ '^[a-z0-9_]+(\.[a-z0-9_]+)+$' ]] || { print -r -- "use one furniture catalogue ID"; exit 2; }
	key=$furniture
	measure=("--furniture=$furniture")
	subject=("--furniture=$furniture")
else
	[[ $key =~ ^[a-z0-9_]+$ ]] || { print -r -- "usage: tools/closeups.sh KEY|--furniture=KIND [--span=46] [--out=DIR] [--at=X,Z]"; exit 2; }
	measure=("--site=$key")
	subject=("--solo=$key")
fi
(( rain )) && (( ! ${rows[(I)rain]} )) && rows+=(rain)
for r in $rows; do
	[[ $r == (day|dusk|night|dead|rain) ]] || { print -r -- "unknown row '$r' (day, dusk, night, dead, rain)"; exit 2; }
done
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
guard 120 $GODOT --headless --path $GAME --script res://tools/site_cams.gd --quit-after 3600 \
	-- --nosave "${measure[@]}" > $out/site_cams.log 2>&1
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

# 2. one game run per row, side by side (at most jobs_max at once). A row is a fixed look and
# its weather: rain is the night look on a wet street. The night clock's phase is named, never
# written as numbers (night audit PR 4; check_night_sync rule c): dusk is the game's dusk (a fixed
# Dusk look pins it anyway, the flag says what the row shows), dead the Dead of night; night and
# rain keep the Evening, which a fixed Night look pins by itself.
row_flags() {
	case $1 in
		rain) print -r -- "--time=night --weather=rain" ;;
		dusk) print -r -- "--time=dusk --night-phase=dusk" ;;
		dead) print -r -- "--time=night --night-phase=dead" ;;
		*) print -r -- "--time=$1" ;;
	esac
}
running=0
for tod in $rows; do
	python3 -I $ROOT/tools/safe_rm.py --root $out --mkdir $out/.tmp_$tod || exit 3  # never `rm -rf $var` (CLAUDE.md)
	( cd $GAME && $wrap perl -e 'alarm shift; exec @ARGV or die "cannot run $ARGV[0]: $!\n"' 600 \
		$GODOT --path . --resolution 1266x585 --fixed-fps 60 --quit-after $(( FRAME + 3000 )) \
		-- --nosave --nohud --no-traffic --quality=low ${=$(row_flags $tod)} --shots=$FRAME --out=$out/.tmp_$tod \
		"${subject[@]}" --solo-look=lit --lift=$lift "--cams=$cams" $extra ) > $out/.tmp_$tod/log.txt 2>&1 &
	running=$(( running + 1 ))
	(( running >= jobs_max )) && { wait; running=0 }
done
wait

# 3. the sheet: one row per hour in the order asked; columns yaw 0 (from the south), 90, 180, 270
files=()
rm -f $out/${key}_*_(000|090|180|270).png(N)
for tod in $rows; do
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
		python3 -I $ROOT/tools/safe_rm.py --root $out $out/.tmp_$tod || exit 3
	fi
done
sheet=$out/${key}_closeups.png
guard 120 $GODOT --headless --path $GAME --script res://tools/shot_sheet.gd --quit-after 3600 \
	-- --nosave --out=$sheet --cols=4 $files > $out/shot_sheet.log 2>&1
[[ -f $sheet ]] || { print -r -- "no sheet: $(tail -2 $out/shot_sheet.log)"; exit 1; }
printf '%s  (%.0f s)  rows: %s; columns: yaw 0 90 180 270; %s m across\n' $sheet $(( EPOCHREALTIME - t0 )) "${(j:, :)rows}" $span
