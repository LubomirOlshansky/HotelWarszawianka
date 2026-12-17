#!/bin/bash
# Christmas tram reel (reel-only branch, never merged): renders the numbered winter takes at
# Plac Bankowy, Andersa and Kino Muranów with the festive tram (promo_xmas_tram.gd).
# usage: tools/reel/xmas_tram_takes.sh OUT_DIR [N ...]   (no N = all; a take already in OUT_DIR is skipped)
# Each take: 4 s, 1080x1920, 30 fps, clip build/clips/xt6_N.mp4, copied to OUT_DIR/xmas_tram_take_NN.mp4.
# Needs the baked map (bake_sectors + bake_city) because it runs --prebuilt. One Godot at a time.
set -u
cd "$(dirname "$0")/../.."
OUT=${1:?usage: xmas_tram_takes.sh OUT_DIR [N ...]}; shift
mkdir -p "$OUT"
WANT=" $* "
L="--date=20261212 --clock=11:30 --season=winter --winter-cover=0.9 --weather=clear --nohud --no-touch --no-hints --quality=high --lines=1920 --prebuilt --camview=0"
# N  markX markZ dirX dirZ yaw pitch size ahead follow   (camera focus = mark + ahead m along the view)
T=(
"1 -1506 -1090 -0.585 -0.811 250 -12 45 25 1"
"2 -1506 -1090 0.585 0.811 250 -12 45 25 1"
"3 -1506 -1090 -0.585 -0.811 250 -10 30 20 1"
"4 -1506 -1090 -0.585 -0.811 240 -15 60 30 1"
"5 -1506 -1090 -0.585 -0.811 230 -12 50 25 1"
"6 -1506 -1090 0.585 0.811 260 -15 40 20 1"
"7 -1506 -1090 0.585 0.811 270 -20 70 50 1"
"8 -1506 -1090 -0.585 -0.811 270 -25 50 30 1"
"9 -1506 -1090 -0.585 -0.811 285 -25 45 25 1"
"10 -1506 -1090 0.585 0.811 300 -30 60 20 1"
"11 -1506 -1090 -0.585 -0.811 250 -20 25 15 1"
"12 -1506 -1090 -0.585 -0.811 250 -12 45 25 0"
"13 -1506 -1090 0.585 0.811 270 -20 70 50 0"
"14 -1506 -1090 -0.585 -0.811 240 -35 90 30 1"
"15 -1506 -1090 0.585 0.811 297 -45 60 10 1"
"16 -1506 -1090 0.585 0.811 230 -20 35 20 1"
"17 -1378 -935 0.36 0.93 140 -20 50 14 1"
"18 -1420 -985 0.62 0.78 30 -10 36 10 1"
"19 -1441 -1009 0.62 0.78 100 -40 90 40 1"
"20 -1378 -935 0.36 0.93 140 -40 70 10 1"
"21 -1441 -1009 0.62 0.78 128 -60 45 0 1"
"22 -1441 -1009 -0.62 -0.78 38 -10 40 10 1"
"23 -1420 -985 0.62 0.78 15 -25 70 10 1"
"24 -1378 -935 0.36 0.93 280 -18 24 8 1"
"25 -1395 -955 0.62 0.78 30 -15 60 40 1"
"26 -1490 -1070 -0.585 -0.811 270 -30 90 20 1"
"27 -1525 -1112 0.585 0.811 323 -15 70 10 1"
"28 -1490 -1070 0.585 0.811 300 -12 50 10 1"
"29 -1490 -1070 -0.585 -0.811 270 -12 60 10 1"
"30 -1490 -1070 0.585 0.811 300 -20 30 6 1"
"31 -1590 -1215 0.44 0.9 93 -15 50 25 1"
"32 -1590 -1215 0.44 0.9 75 -15 50 25 1"
"33 -1590 -1215 0.44 0.9 93 -25 70 30 1"
"34 -1590 -1215 -0.44 -0.9 93 -15 50 25 0"
"35 -1590 -1215 -0.44 -0.9 80 -12 40 20 1"
"36 -1405 -965 0.62 0.78 75 -35 110 60 0"
"37 -1405 -965 0.62 0.78 75 -40 100 50 1"
"38 -1405 -965 -0.62 -0.78 90 -40 90 55 0"
"39 -1405 -965 0.62 0.78 65 -45 120 60 1"
"40 -1590 -1215 0.44 0.9 80 -20 80 40 1"
"41 -1590 -1215 0.44 0.9 85 -15 70 45 1"
)
for row in "${T[@]}"; do
	read -r N X Z DX DZ Y P S A F <<< "$row"
	if [ "$WANT" != "  " ] && [[ "$WANT" != *" $N "* ]]; then continue; fi
	DEST=$(printf "%s/xmas_tram_take_%02d.mp4" "$OUT" "$N")
	[ -f "$DEST" ] && continue
	read -r CX CZ < <(python3 -I -c "import math;y=math.radians($Y);print(round($X-math.sin(y)*$A,1), round($Z-math.cos(y)*$A,1))")
	FL=""; [ "$F" = 1 ] && FL="--xmas-follow"
	zsh tools/clip.sh "xt6_$N" 1080x1920 4 --fps=30 --skip=8 -- $L --cam=$CX,$CZ --yaw=$Y --pitch=$P --size=$S --xmas-tram=$X,$Z,10,$DX,$DZ,5 --xmas-clear=30,-20,40 $FL </dev/null > "build/clips/xt6_$N.run.log" 2>&1
	if [ -f "build/clips/xt6_$N.mp4" ]; then cp "build/clips/xt6_$N.mp4" "$DEST"; echo "take $N ok"; else echo "take $N FAILED (build/clips/xt6_$N.run.log)"; fi
done
