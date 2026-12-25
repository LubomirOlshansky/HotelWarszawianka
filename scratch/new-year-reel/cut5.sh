# cut3.sh OUT.mp4 : second cut, seven shots on the 2-second bars; tl 0 = frame 63; W_ = tree, A_ (if there) = antlers with ANT=1
cd /tmp/ny; rm -f list5.txt
for q in "chase 120" "clock 60" "mirror 60" "party 60" "front 60" "rocket 60" "finale 120"; do set -- $q
 D=B_$1; [ -d C_$1 ] && D=C_$1
 for k in $(seq 0 $(($2-1))); do printf "file '/tmp/ny/$D/f%08d.png'\nduration 0.0333333\n" $((k+63)) >> list5.txt; done; done
grep -c file list5.txt
ffmpeg -v error -y -f concat -safe 0 -i list5.txt -i snd5.wav -vf "fps=30,fade=t=in:st=14:d=0.17:color=white:enable='gte(t,13.99)',scale=${S:-1080:1920}:flags=lanczos,format=yuv420p" -c:v libx264 -crf 20 -preset medium -c:a aac -b:a 256k -t 18 -movflags +faststart $OUT
