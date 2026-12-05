#!/usr/bin/env bash
# The Pałac Saski rebuild reel's cut (docs/saski-reel/README.md, story of 5 Dec): one camera turn
# (promo_reel.gd --reel=saski,1,quit,build) shot twice, today's square (era 2026) and the rebuild
# (era 2030: fence, cranes, walls rising grey, roofs, facades coloured, cranes leave). The cut opens
# on 2026, crossfades into the 2030 take while the dig is still open, holds the finished palace and
# ends on the Around Warsaw card. Time is told only by the year counter: one grade, no day/night.
#
# Usage: tools/reel/saski_build_cut.sh OUT.mp4 TAKE2026 TAKE2030 CARD [FONT]
#   TAKEs are videos or frame patterns (dir/f%08d.png) starting at START_2026 / START_2030, the
#   frame where the reel clock is 0 (promo_reel.gd prints "reel: t 0 at frame N"; usually 31).
#   CARD: the animated end card frames, e.g. build/card/card/f_%04d.png from
#   `node tools/reel/render.mjs build/card --card-frames=2.5 --tag="SIGN UP FOR EARLY ACCESS"`.
#   FONT: the year's font (default tools/reel/fonts/russoone.woff2). SUBFONT: a fontconfig name for
#   the place line, which needs Polish letters (default "DejaVu Sans:style=Bold").
set -euo pipefail
out=${1:?usage: saski_build_cut.sh OUT.mp4 TAKE2026 TAKE2030 CARD [FONT]}
a=${2:?} b=${3:?} card=${4:?}
font=${5:-$(dirname "$0")/fonts/russoone.woff2}
subfont=${SUBFONT:-DejaVu Sans\\:style=Bold}
fps=${FPS:-30}
w=${W:-1080} h=${H:-1920}
mix=${MIX:-2.7}       # the 2026 -> 2030 crossfade starts here (s), while the cranes rise
mixlen=${MIXLEN:-0.6}
end=${END:-13.8}      # the 2030 take's last second (the reel clock)
cardlen=${CARDLEN:-2.5}
cardmix=0.35

input() {  # one take as ffmpeg input args: a video, or a frame pattern from its start frame
	local src=$1 start=$2
	if [[ $src == *%* ]]; then
		echo "-framerate $fps -start_number $start -i $src"
	else
		echo "-i $src"
	fi
}

grade="eq=contrast=1.05:saturation=1.08"
year() {  # the year counter, high in the safe zone; each year from..to seconds of the cut
	echo "drawtext=fontfile=$font:text=$1:fontsize=$((h / 11)):fontcolor=white@0.95:shadowcolor=black@0.55:shadowx=4:shadowy=4:x=(w-text_w)/2:y=h*0.13:enable='between(t,$2,$3)'"
}
place() {  # a small place line under the year
	echo "drawtext=font='$subfont':text='$1':fontsize=$((h / 32)):fontcolor=white@0.9:shadowcolor=black@0.6:shadowx=2:shadowy=2:x=(w-text_w)/2:y=h*0.13+$((h / 8)):enable='between(t,$2,$3)'"
}

hold=$(echo "$end" | bc)
cardat=$(echo "$hold - $cardmix" | bc)
ffmpeg -v error -y \
	$(input "$a" "${START_2026:-0}") $(input "$b" "${START_2030:-0}") -framerate $fps -i "$card" \
	-filter_complex "
[0:v]trim=0:$(echo "$mix + $mixlen" | bc),setpts=PTS-STARTPTS,scale=$w:$h,fps=$fps,$grade,format=yuv420p[a];
[1:v]trim=$mix:$end,setpts=PTS-STARTPTS,scale=$w:$h,fps=$fps,$grade,format=yuv420p[b];
[2:v]scale=$w:$h,fps=$fps,tpad=stop_mode=clone:stop_duration=$cardlen,trim=0:$cardlen,setpts=PTS-STARTPTS,format=yuv420p[c];
[a][b]xfade=transition=fade:duration=$mixlen:offset=$mix,
$(year 2026 0 3.4),$(year 2027 3.4 5.6),$(year 2028 5.6 7.6),$(year 2029 7.6 9.6),$(year 2030 9.6 $hold),
$(place 'Plac Piłsudskiego · Warszawa' 0 3.4),$(place 'Pałac Saski · odbudowa / rebuilt' 10.4 $hold)[ab];
[ab][c]xfade=transition=fade:duration=$cardmix:offset=$cardat[v]" \
	-map "[v]" -r $fps -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p -movflags +faststart -an "$out"
echo "saski_build_cut: $out"
