#!/usr/bin/env bash
# The Pałac Saski reel's cut (docs/saski-reel/README.md): three takes of the same 12 s (one per
# era, the same car and camera frame for frame) cut into one loop: 1930 for 0-4 s, 2026 for
# 4-8 s, 2030 for 8-12 s, each change a short diagonal wipe, each era its grade and its year.
#
# Usage: tools/reel/saski_cut.sh OUT.mp4 TAKE1930 TAKE2026 TAKE2030 [FONT]
#   TAKEs are 12 s videos (or frame patterns like dir/f%08d.png with -start_number set in
#   START_1930 / START_2026 / START_2030, the frame where the take's reel clock is 0: promo_reel.gd
#   prints "reel: t 0 at frame N").
#   FONT: a .ttf/.otf/.woff2 for the year captions (default tools/reel/fonts/russoone.woff2).
set -euo pipefail
out=${1:?usage: saski_cut.sh OUT.mp4 TAKE1930 TAKE2026 TAKE2030 [FONT]}
a=${2:?} b=${3:?} c=${4:?}
font=${5:-$(dirname "$0")/fonts/russoone.woff2}
fps=${FPS:-30}
w=${W:-1080} h=${H:-1920}
wipe=${WIPE:-0.33}

input() {  # one take as ffmpeg input args: a video, or a frame pattern from its start frame
	local src=$1 start=$2
	if [[ $src == *%* ]]; then
		echo "-framerate $fps -start_number $start -i $src"
	else
		echo "-i $src"
	fi
}

# The grades: 1930 black and white with grain and a vignette; 2026 as shot; 2030 warm gold.
g1930="hue=s=0,eq=contrast=1.06:brightness=0.03,noise=alls=10:allf=t,vignette=PI/4.5"
g2026="eq=contrast=1.04:saturation=1.06"
g2030="colorbalance=rs=0.06:gs=0.02:bs=-0.08:rm=0.05:bm=-0.05:rh=0.04:bh=-0.04,eq=saturation=1.12:brightness=0.02"
cap() {  # the year, low in the safe zone, in for the era's first second
	local year=$1 from=$2
	echo "drawtext=fontfile=$font:text=$year:fontsize=$((h / 14)):fontcolor=white@0.92:shadowcolor=black@0.6:shadowx=3:shadowy=3:x=(w-text_w)/2:y=h*0.72:enable='between(t,$from,$(echo "$from + 3.6" | bc))'"
}

ffmpeg -v error -y \
	$(input "$a" "${START_1930:-0}") $(input "$b" "${START_2026:-0}") $(input "$c" "${START_2030:-0}") \
	-filter_complex "
[0:v]trim=0:12,setpts=PTS-STARTPTS,scale=$w:$h,fps=$fps,$g1930,format=yuv420p[a];
[1:v]trim=$(echo "4 - $wipe" | bc):12,setpts=PTS-STARTPTS,scale=$w:$h,fps=$fps,$g2026,format=yuv420p[b];
[2:v]trim=$(echo "8 - $wipe" | bc):12,setpts=PTS-STARTPTS,scale=$w:$h,fps=$fps,$g2030,format=yuv420p[c];
[a][b]xfade=transition=diagtl:duration=$wipe:offset=$(echo "4 - $wipe" | bc)[ab];
[ab][c]xfade=transition=diagtl:duration=$wipe:offset=$(echo "8 - $wipe" | bc),trim=0:12,
$(cap 1930 0.15),$(cap 2026 4.0),$(cap 2030 8.0)[v]" \
	-map "[v]" -r $fps -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p -movflags +faststart -an "$out"
echo "saski_cut: $out"
