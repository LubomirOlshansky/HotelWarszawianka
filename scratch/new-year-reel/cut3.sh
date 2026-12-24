# cut3.sh OUT.mp4 : second cut, seven shots on the 2-second bars; tl 0 = frame 63; W_ = tree, A_ (if there) = antlers with ANT=1
cd /tmp/ny; rm -f list3.txt
for q in "clock 60" "side 60" "party 60" "mirror 60" "front 60" "rocket 60" "finale 120"; do set -- $q
 D=W_$1; [ -n "$ANT" ] && [ -d A_$1 ] && D=A_$1
 for k in $(seq 0 $(($2-1))); do printf "file '/tmp/ny/$D/f%08d.png'\nduration 0.0333333\n" $((k+63)) >> list3.txt; done; done
grep -c file list3.txt
ffmpeg -v error -y -f concat -safe 0 -i list3.txt -i snd3.wav -vf "fps=30,fade=t=in:st=12:d=0.17:color=white:enable='gte(t,11.99)',scale=1080:1920:flags=lanczos,format=yuv420p" -c:v libx264 -crf 20 -preset medium -c:a aac -b:a 256k -t 16 -movflags +faststart $OUT
