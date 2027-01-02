#!/bin/zsh
# How much there is to see on a drive, district by district: random ways through each district of
# game/data/districts.json, as the road arrow would lead, counted from behind the car (houses hide things).
#   GODOT=/path/to/godot tools/street_districts.sh
#   tools/street_districts.sh --districts=praga,wola --hours=11:00,22:00 --seeds=10 --seconds=600
#   tools/street_districts.sh --out=DIR -- --roof=0      (flags after -- go to the game)
# Needs the JSON sector split (tools/map_pack.py fetch, tools/bake_sectors.py), no city bake and no renderer.
# JOBS runs side by side (4; about 1 GB each); one drive of ten minutes takes about four. The same seed is the
# same way through the city, so two versions of the game can be compared drive by drive.
set -eu

ROOT=${0:A:h:h}
GODOT=${GODOT:-godot}
JOBS=${JOBS:-4}
districts=(praga stare_miasto muranow srodmiescie trakt powisle wola poludnie lazienki)
hours=(11:00 17:00 22:00)
seeds=(10)
seconds=600
out=""
extra=()
while (( $# )); do
	case $1 in
		--districts=*) districts=(${(s:,:)${1#*=}}) ;;
		--hours=*) hours=(${(s:,:)${1#*=}}) ;;
		--seeds=*) seeds=(${(s:,:)${1#*=}}) ;;
		--seconds=*) seconds=${1#*=} ;;
		--out=*) out=${1#*=} ;;
		--) shift; extra=("$@"); break ;;
		*) print -u2 -r -- "unknown option: $1"; exit 2 ;;
	esac
	shift
done
[[ -f $ROOT/game/map/index.json ]] || { print -u2 -r -- "street districts: run tools/bake_sectors.py first"; exit 1 }
[[ -n $out ]] || out=$(mktemp -d "${TMPDIR:-/tmp}/street-districts.XXXXXXXX")
mkdir -p $out
print -u2 -r -- "street districts: logs and JSON in $out"

drive() {
	local stem=$out/$1-$2-${3//:/}
	XDG_DATA_HOME=$stem-user perl -e 'alarm shift; exec @ARGV' 1500 "$GODOT" --headless --path $ROOT/game \
		--audio-driver Dummy --disable-vsync --fixed-fps 30 --quit-after $(( (seconds + 900) * 30 )) -- \
		--nosave --free --notitle --no-input --street-sample --street-geometry-only --road-log --crash-log --camview=7 \
		--quality=high --traffic=normal --clock=$3 --street-route=district:$1 --street-seed=$2 \
		--street-seconds=$seconds --street-report=$stem.json "${extra[@]}" > $stem.log 2>&1 || true
	if [[ ! -s $stem.json ]] || grep -Eq '^SCRIPT ERROR:|^ERROR: (street report:|map:)' $stem.log; then
		print -u2 -r -- "street districts: $stem.log failed"
		touch $out/failed
	fi
}

rm -f $out/failed
reports=()
for hour in $hours; do
	for seed in $seeds; do
		for district in $districts; do
			while (( ${#jobstates} >= JOBS )); do sleep 1; done
			drive $district $seed $hour &
			reports+=($out/$district-$seed-${hour//:/}.json)
		done
	done
done
wait
[[ ! -e $out/failed ]] || exit 1
python3 -I $ROOT/tools/street_beat.py --districts $reports --json $out/districts.json
